// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get tray_photo => 'Photo';

  @override
  String get photo_settingsTitle => 'Photos';

  @override
  String photo_enableHint(String size) {
    return 'Envoyez et voyez des photos par la radio. Nécessite le modèle pour les photos ($size) sur ce téléphone.';
  }

  @override
  String photo_sendTitle(String channel) {
    return 'Photo pour $channel';
  }

  @override
  String get photo_squareIntro =>
      'Choisissez une photo, puis le carré à envoyer.';

  @override
  String get photo_takePhoto => 'Prendre une photo';

  @override
  String get photo_choosePhoto => 'Choisir une photo';

  @override
  String get photo_chooseAnother => 'Choisir une autre photo';

  @override
  String get photo_cropHint =>
      'Déplacez et zoomez jusqu\'à ce que l\'essentiel remplisse le carré.';

  @override
  String get photo_preview => 'Aperçu';

  @override
  String get photo_changeCrop => 'Modifier le cadrage';

  @override
  String get photo_checkingAndCoding => 'Vérification et encodage de la photo…';

  @override
  String get photo_modelMissing =>
      'Le modèle pour les photos n\'est pas sur cet appareil. Activez Photos dans Paramètres de l\'application, Messagerie, pour le télécharger.';

  @override
  String get photo_previewNoMemory =>
      'Pas assez de mémoire ici pour montrer ce que les autres verront. Vous pouvez quand même l\'envoyer.';

  @override
  String get photo_rebuildingPreview =>
      'Reconstruction de ce que les autres verront… environ 20 secondes';

  @override
  String photo_prepareFailed(String error) {
    return 'Impossible de préparer la photo : $error';
  }

  @override
  String get photo_flaggedNotSent =>
      'Cette photo ne peut pas être envoyée : le contrôle de sécurité l\'a signalée.';

  @override
  String get photo_tagTitle => 'Étiquette (facultative)';

  @override
  String get photo_blurFaces => 'Flouter les visages';

  @override
  String photo_facesBlurred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count visages floutés',
      one: '1 visage flouté',
    );
    return '$_temp0';
  }

  @override
  String photo_facesDarkened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count visages couverts de gris : floutée, la photo ne passait pas le contrôle de sécurité',
      one: '1 visage couvert de gris : floutée, la photo ne passait pas le contrôle de sécurité',
    );
    return '$_temp0';
  }

  @override
  String get photo_includePosition => 'Inclure la position';

  @override
  String get photo_noPosition => 'Votre radio n\'a pas de position';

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
    return '$position, à $distance près environ';
  }

  @override
  String get photo_zeroHop => 'Zéro saut';

  @override
  String get photo_subjectOnly => 'Sujet seul';

  @override
  String get photo_autoCrop => 'Recadrage auto';

  @override
  String get photo_tapWhatMatters =>
      'Appuyez sur l\'essentiel. Appuyez sur d\'autres éléments pour les ajouter.';

  @override
  String get photo_outlining => 'Détourage…';

  @override
  String get photo_clearTaps => 'Effacer';

  @override
  String get photo_nothingThere =>
      'Rien à détourer ici. Appuyez au centre de l\'objet.';

  @override
  String get photo_zeroHopNearbyOnly =>
      'Ce canal est réglé sur « À proximité seulement »';

  @override
  String get photo_repairPacket => 'Paquet de réparation';

  @override
  String photo_sendFigures(int packets, String sendTime) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets paquets',
      one: '1 paquet',
    );
    return '$_temp0 · environ $sendTime d\'envoi';
  }

  @override
  String photo_seconds(String seconds) {
    return '$seconds s';
  }

  @override
  String photo_blockedWaitRepeaters(int packets, int gap, int minutes) {
    return 'Sur les fréquences MeshCore, une radio envoie une photo via des répéteurs toutes les $gap minutes. Vous pourrez en envoyer une autre via des répéteurs dans $minutes min, ou une en zéro saut dès maintenant.';
  }

  @override
  String get photo_send => 'Envoyer';

  @override
  String get photo_sending => 'Envoi…';

  @override
  String photo_sendingPacket(int sent, int total) {
    return 'Paquet $sent sur $total';
  }

  @override
  String photo_sendingRepairPacket(int sent, int total) {
    return 'Paquet $sent sur $total (réparation)';
  }

  @override
  String photo_sendingPacketAgain(int sent, int total) {
    return 'Paquet $sent sur $total, de nouveau';
  }

  @override
  String photo_askingObservers(int sent, int total) {
    return 'Paquet $sent sur $total : interrogation des observateurs';
  }

  @override
  String photo_waitingForHearer(int sent, int total) {
    return 'Paquet $sent sur $total : en attente d\'un répéteur qui entend cette radio';
  }

  @override
  String photo_waitTitle(int minutes) {
    return 'Prochaine photo via des répéteurs dans $minutes min';
  }

  @override
  String photo_waitBody(int packets, int gap) {
    return 'Sur les fréquences MeshCore, les photos partagent les ondes avec tout le monde : après une photo de $packets paquets via des répéteurs, la suivante attend $gap minutes. Une photo en zéro saut n\'atteint que les radios proches de vous, et peut partir maintenant.';
  }

  @override
  String get photo_zeroHopWaiting =>
      'Les photos via des répéteurs attendent après votre dernière';

  @override
  String photo_getPhotosHint(String size) {
    return 'Pour la voir, ce téléphone a besoin du modèle pour les photos : $size.';
  }

  @override
  String get photo_photosOffHint =>
      'Les photos sont désactivées sur ce téléphone.';

  @override
  String get photo_getPhotos => 'Activer les photos';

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
  String get photo_getPhotosTitle => 'Activer les photos ?';

  @override
  String photo_getPhotosBody(String size) {
    return 'MeshTrax télécharge le modèle pour les photos, $size, pour pouvoir afficher les photos que vous recevez. Gardez MeshTrax ouvert jusqu\'à la fin ; la progression s\'affiche aussi dans Paramètres de l\'application, Messagerie, Photos.';
  }

  @override
  String get photo_getPhotosWifi => 'Le téléchargement attend le Wi‑Fi.';

  @override
  String photo_receivingFacts(String id, int got, int total) {
    return '$id · $got paquets sur $total';
  }

  @override
  String photo_receivingLost(int lost) {
    String _temp0 = intl.Intl.pluralLogic(
      lost,
      locale: localeName,
      other: '$lost perdus',
      one: '$lost perdu',
    );
    return '$_temp0';
  }

  @override
  String get photo_askForRest => 'Demander le reste';

  @override
  String photo_askIn(String time) {
    return 'Demander dans $time';
  }

  @override
  String photo_askedFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paquets demandés',
      one: '1 paquet demandé',
    );
    return '$_temp0';
  }

  @override
  String get photo_asking => 'Demande…';

  @override
  String get photo_othersAsked => 'Quelqu\'un a demandé ; en attente';

  @override
  String get photo_askFailed => 'Impossible de demander le reste';

  @override
  String get photo_waitingToSend => 'En attente d\'envoi';

  @override
  String photo_passedOnSome(int heard, int total) {
    return 'Envoyée · les répéteurs ont relayé $heard de ses $total paquets';
  }

  @override
  String get photo_stopSending => 'Arrêter l\'envoi';

  @override
  String get photo_sendStopped => 'Envoi arrêté';

  @override
  String photo_notSent(String error) {
    return 'Non envoyée : $error';
  }

  @override
  String get photo_errorNotConnected => 'aucune radio connectée';

  @override
  String get photo_errorNoAnswer => 'la radio n\'a pas répondu';

  @override
  String get photo_errorUnheard => 'aucun répéteur n\'a entendu cette radio';

  @override
  String photo_errorRefused(int code) {
    return 'la radio a refusé un paquet (erreur $code)';
  }

  @override
  String get photo_confirmTitle => 'Envoyer la photo';

  @override
  String photo_openChannelTitle(String channel) {
    return 'Photos sur $channel';
  }

  @override
  String get photo_openChannelNotEveryone =>
      'La plupart des gens ici ne la verront pas : seul MeshTrax affiche les photos.';

  @override
  String photo_openChannelAirtime(String airtime, int messages) {
    return 'Cette photo occupe les ondes pendant $airtime, autant que $messages messages texte.';
  }

  @override
  String get photo_openChannelRepeaters =>
      'Chaque répéteur qui la relaie la renvoie en entier, sur une fréquence que partagent tous ceux qui vous entourent.';

  @override
  String get photo_openChannelBetter =>
      'Mieux : zéro saut quand les personnes sont proches, ou un canal privé avec ceux qui veulent des photos. Cadrez serré : une image plus simple, c\'est moins de paquets.';

  @override
  String get photo_dontShowAgain => 'Ne plus afficher';

  @override
  String photo_confirmAirtime(int packets, String airtime, int messages) {
    return '$packets paquets, $airtime sur les ondes : autant que $messages messages texte.';
  }

  @override
  String photo_confirmOpenChannel(String channel) {
    return 'Toute personne sur $channel qui utilise MeshTrax peut la voir. Les autres applications n\'affichent pas les photos.';
  }

  @override
  String get photo_confirmFlood => 'Chaque répéteur qui l\'entend la renvoie.';

  @override
  String get photo_confirmZeroHop =>
      'Zéro saut : seules les radios à portée directe la reçoivent.';

  @override
  String get photo_label => 'Reconstruite par IA';

  @override
  String get photo_tapToView => 'Appuyez pour voir';

  @override
  String get photo_enhance => 'Améliorer 4×';

  @override
  String get photo_enhancing => 'Amélioration…';

  @override
  String get photo_save => 'Enregistrer';

  @override
  String get photo_saved => 'Enregistrée dans vos photos';

  @override
  String get photo_saveFailed => 'Impossible d\'enregistrer la photo.';

  @override
  String get photo_details => 'À propos de cette photo';

  @override
  String photo_caption(int bytes) {
    return 'Reconstruite par un modèle d\'IA à partir de $bytes octets. Les détails fins sont générés, pas envoyés : les panneaux et le texte ne passent pas. Ce n\'est pas un enregistrement de ce qui était là.';
  }

  @override
  String get photo_enlargedNote =>
      'Améliorée 4× sur ce téléphone : les détails fins peuvent être inventés.';

  @override
  String get photo_enlargeNoMemory =>
      'Pas assez de mémoire libre pour l\'agrandir maintenant. Fermez d\'autres applications, puis réessayez.';

  @override
  String get photo_enlargeFlagged =>
      'L\'image agrandie n\'a pas passé le contrôle de sécurité, elle n\'est donc pas affichée.';

  @override
  String get photo_enlargeFailed => 'Impossible d\'agrandir la photo.';

  @override
  String get photo_enlargeAutomatically =>
      'Agrandir automatiquement les photos';

  @override
  String get photo_enlargeAutomaticallyHint =>
      'Désactivé : appuyez sur une photo en plein écran pour l\'agrandir 4×. Activé : elle s\'agrandit à l\'ouverture.';

  @override
  String get photo_liftWaits => 'Urgence : pas d\'attente entre les photos';

  @override
  String get photo_liftWaitsHint =>
      'Pendant une heure, vos photos passent via des répéteurs sans l\'attente après votre dernière photo. Ensuite, l\'attente revient.';

  @override
  String photo_liftWaitsLeft(int minutes) {
    return 'Activé : encore $minutes min, puis l\'attente revient';
  }

  @override
  String get photo_liftWaitsTitle => 'Lever l\'attente entre les photos ?';

  @override
  String get photo_liftWaitsBody =>
      'Sur les fréquences MeshCore, les photos partagent les ondes avec tout le monde, et l\'attente entre elles les garde libres pour les messages. Ne la levez qu\'en cas d\'urgence : pendant l\'heure qui suit, vos photos passent via des répéteurs sans attendre. Ensuite, l\'attente revient.';

  @override
  String get photo_liftWaitsOn => 'Activer';

  @override
  String get photo_rebuilding => 'Reconstruction… environ 20 s';

  @override
  String get photo_hiddenFlagged =>
      'Image masquée : signalée comme inappropriée';

  @override
  String get photo_hiddenReported => 'Photo masquée : vous l\'avez signalée';

  @override
  String get photo_noMemory =>
      'Pas assez de mémoire pour reconstruire cette photo pour l\'instant. Fermez d\'autres applications ou redémarrez MeshTrax, puis réessayez.';

  @override
  String get photo_rebuildFailed =>
      'Cette photo n\'a pas pu être reconstruite.';

  @override
  String get photo_report => 'Signaler';

  @override
  String photo_block(String name) {
    return 'Bloquer $name';
  }

  @override
  String photo_blockedSender(String name) {
    return 'Vous avez bloqué $name';
  }

  @override
  String get photo_reportTitle => 'Signaler cette photo';

  @override
  String get photo_reportBody =>
      'La photo est masquée sur ce téléphone tout de suite et pour de bon, et un signalement part de l\'application vers le développeur de MeshTrax, maintenant ou dès qu\'il y a internet. Rien d\'autre de votre téléphone n\'est envoyé.';

  @override
  String get photo_reportInclude => 'Inclure la photo';

  @override
  String get photo_reportIncludeHint =>
      'Son code, quelques centaines d\'octets, à partir duquel elle peut être reconstruite. Pas l\'image elle-même.';

  @override
  String get photo_reportReason => 'Quel est le problème ? (facultatif)';

  @override
  String get photo_reportedSent =>
      'Photo masquée, et le signalement est envoyé. Merci.';

  @override
  String get photo_reportedQueued =>
      'Photo masquée. Le signalement sera envoyé dès qu\'il y aura internet.';

  @override
  String photo_reportPending(String name) {
    return 'Signalement de photo : $name';
  }

  @override
  String get photo_reportPendingHint => 'En attente d\'internet pour l\'envoi';

  @override
  String get photo_reportStillWaiting =>
      'Toujours pas d\'internet. Il sera envoyé plus tard.';

  @override
  String get photo_autoRebuild =>
      'Reconstruire automatiquement les photos reçues';

  @override
  String get photo_autoRebuildHint =>
      'Désactivé : appuyez sur une photo pour la reconstruire. Activé : chaque photo est reconstruite à son arrivée, tant que MeshTrax est ouvert et que le téléphone a assez de mémoire.';

  @override
  String get photo_modelTitle => 'Modèle pour les photos';

  @override
  String photo_modelProgress(String done, String total) {
    return '$done sur $total';
  }

  @override
  String get photo_modelChecking => 'Vérification du téléchargement…';

  @override
  String get photo_modelRetrying => 'Nouvel essai…';

  @override
  String get photo_modelPaused => 'En pause';

  @override
  String get photo_modelWaitingWifi =>
      'En attente : les téléchargements attendent le Wi‑Fi';

  @override
  String get photo_modelWaiting => 'En attente…';

  @override
  String photo_modelInstalled(String size) {
    return 'Sur cet appareil ($size)';
  }

  @override
  String photo_modelFailed(String error) {
    return 'Échec du téléchargement : $error';
  }

  @override
  String get photo_modelNoReason => 'aucune raison indiquée';

  @override
  String photo_modelNeeded(String size) {
    return 'Nécessaire pour envoyer et reconstruire des photos : $size';
  }

  @override
  String get photo_keepOpen =>
      'Gardez MeshTrax ouvert jusqu\'à la fin du téléchargement. La progression s\'affiche aussi dans « Cartes hors ligne ».';

  @override
  String photo_licencesLink(String poweredBy) {
    return '$poweredBy · Licences';
  }

  @override
  String get photo_cancelDownload => 'Annuler le téléchargement';

  @override
  String get photo_downloadModel => 'Télécharger le modèle pour les photos';

  @override
  String get photo_tryAgain => 'Réessayer';

  @override
  String get photo_deleteModel => 'Supprimer le modèle pour les photos';

  @override
  String get photo_downloadLicences => 'Télécharger les textes des licences';

  @override
  String get photo_deleteModelTitle => 'Supprimer le modèle pour les photos ?';

  @override
  String photo_deleteModelBody(String size) {
    return 'Les photos ne pourront plus être envoyées ni reconstruites tant qu\'il n\'aura pas été téléchargé à nouveau ($size).';
  }

  @override
  String get photo_keep => 'Garder';

  @override
  String photo_downloadName(int index, int count) {
    return 'Modèle pour les photos ($index sur $count)';
  }

  @override
  String photo_downloadLicenceName(int index, int count) {
    return 'Licence du modèle pour les photos ($index sur $count)';
  }

  @override
  String get photo_licencesTitle => 'Licences du modèle pour les photos';

  @override
  String get photo_licencesIntro =>
      'Le modèle qui reconstruit les photos repose sur SD-Turbo de Stability AI, avec le codec d\'image AEIC et le décodeur d\'AdcSR ; le contrôle de sécurité utilise un classificateur d\'images basé sur SwiftFormer. Voici l\'avis et les licences qui les accompagnent.';

  @override
  String get photo_licencesMissing =>
      'Les textes des licences se téléchargent avec le modèle pour les photos.';

  @override
  String photo_message(String id) {
    return '📷 Photo $id';
  }

  @override
  String photo_messageWithTag(String id, String tag) {
    return '📷 Photo $id · $tag';
  }

  @override
  String photo_incomplete(String id, int got, int total) {
    return '📷 Photo $id incomplète : $got paquets sur $total';
  }

  @override
  String get photo_incompleteTitle => 'Photo incomplète';

  @override
  String photo_unreadable(String id) {
    return '📷 Photo $id illisible';
  }

  @override
  String photo_needsNewer(String id) {
    return '📷 Photo $id : nécessite un MeshTrax plus récent';
  }

  @override
  String photo_unknownSender(String id) {
    return 'Nœud $id';
  }

  @override
  String get photo_chatPhoto => '📷 Photo';

  @override
  String get photo_cameraDenied =>
      'MeshTrax ne peut pas utiliser l\'appareil photo. Vous pouvez autoriser l\'accès dans les paramètres du téléphone.';

  @override
  String photo_pickFailed(String error) {
    return 'Pas de photo : $error';
  }

  @override
  String get appTitle => 'MeshTrax';

  @override
  String get nav_chats => 'Discussions';

  @override
  String get chats_title => 'Discussions';

  @override
  String get newChat_title => 'Choisir un contact';

  @override
  String newChat_contactCount(int count) {
    return '$count contacts';
  }

  @override
  String get newChat_myContacts => 'Mes contacts';

  @override
  String get newChat_discovered => 'Découverts';

  @override
  String get repeaters_title => 'Gérer les répéteurs';

  @override
  String repeaters_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count répéteurs',
      one: '1 répéteur',
    );
    return '$_temp0';
  }

  @override
  String repeaters_countOf(int shown, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count répéteurs',
      one: '1 répéteur',
    );
    return '$shown sur $_temp0';
  }

  @override
  String get repeaters_deleteTitle => 'Supprimer des répéteurs';

  @override
  String get repeaters_olderThan => 'Plus anciens que';

  @override
  String get repeaters_anyAge => 'Toute ancienneté';

  @override
  String repeaters_age(int hours, int days) {
    return '$hours h ($days jours)';
  }

  @override
  String get repeaters_favoritesKept => 'Les favoris sont conservés.';

  @override
  String repeaters_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count répéteurs supprimés',
      one: '1 répéteur supprimé',
    );
    return '$_temp0';
  }

  @override
  String get nav_contacts => 'Contacts';

  @override
  String get nav_channels => 'Canaux';

  @override
  String get nav_map => 'Carte';

  @override
  String get common_cancel => 'Annuler';

  @override
  String get common_syncing_device_info =>
      'Lecture des infos de l\'appareil...';

  @override
  String get common_syncing_contacts => 'Lecture des contacts...';

  @override
  String get common_syncing_channels => 'Lecture des canaux...';

  @override
  String get common_syncing_messages => 'Lecture des messages...';

  @override
  String get common_ok => 'OK';

  @override
  String get common_experimental => 'EXPÉRIMENTAL';

  @override
  String get common_connect => 'Connecter';

  @override
  String get common_unknownDevice => 'Appareil inconnu';

  @override
  String get common_save => 'Enregistrer';

  @override
  String get common_delete => 'Supprimer';

  @override
  String get common_deleteAll => 'Supprimer tout';

  @override
  String get common_close => 'Fermer';

  @override
  String get common_edit => 'Modifier';

  @override
  String get common_add => 'Ajouter';

  @override
  String get common_settings => 'Paramètres';

  @override
  String get common_disconnect => 'Déconnecter';

  @override
  String get common_connected => 'Connecté';

  @override
  String get common_disconnected => 'Déconnecté';

  @override
  String get common_connectionLost => 'Connexion perdue. Reconnexion...';

  @override
  String get common_reconnecting => 'Reconnexion...';

  @override
  String get common_create => 'Créer';

  @override
  String get common_continue => 'Continuer';

  @override
  String get common_share => 'Partager';

  @override
  String get common_copy => 'Copier';

  @override
  String get common_retry => 'Réessayer';

  @override
  String get common_hide => 'Masquer';

  @override
  String get common_remove => 'Supprimer';

  @override
  String get common_enable => 'Activer';

  @override
  String get common_disable => 'Désactiver';

  @override
  String get common_reboot => 'Redémarrer';

  @override
  String get common_loading => 'Chargement...';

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
  String get tcpScreenTitle => 'Établir une connexion via TCP';

  @override
  String get tcpHostLabel => 'Adresse IP';

  @override
  String get tcpHostHint => '192.168.40.10';

  @override
  String get tcpPortLabel => 'Port';

  @override
  String get tcpPortHint => '5000';

  @override
  String get tcpStatus_notConnected =>
      'Entrez l\'adresse de destination et connectez-vous.';

  @override
  String tcpStatus_connectingTo(String endpoint) {
    return 'Connexion à $endpoint...';
  }

  @override
  String get tcpErrorHostRequired => 'Une adresse IP est obligatoire.';

  @override
  String get tcpErrorPortInvalid =>
      'La taille du port doit être comprise entre 1 et 65535.';

  @override
  String get tcpErrorUnsupported =>
      'Le protocole TCP n\'est pas pris en charge sur cette plateforme.';

  @override
  String get tcpErrorTimedOut => 'La connexion TCP a expiré.';

  @override
  String tcpConnectionFailed(String error) {
    return 'Échec de la connexion TCP : $error';
  }

  @override
  String get usbScreenTitle => 'Connectez via USB';

  @override
  String get usbScreenSubtitle =>
      'Sélectionnez un périphérique série détecté et connectez-vous directement à votre nœud MeshCore.';

  @override
  String get usbScreenStatus => 'Sélectionnez un périphérique USB';

  @override
  String get usbScreenNote =>
      'La communication série USB est active sur les appareils Android et les plateformes de bureau compatibles.';

  @override
  String get usbScreenEmptyState =>
      'Aucun périphérique USB n\'a été trouvé. Veuillez en brancher un et rafraîchir la page.';

  @override
  String get usbErrorPermissionDenied => 'L\'accès via USB a été refusé.';

  @override
  String get usbErrorDeviceMissing =>
      'Le périphérique USB sélectionné n\'est plus disponible.';

  @override
  String get usbErrorInvalidPort => 'Sélectionnez un périphérique USB valide.';

  @override
  String get usbErrorBusy =>
      'Une autre demande de connexion USB est déjà en cours.';

  @override
  String get usbErrorNotConnected => 'Aucun appareil USB n\'est connecté.';

  @override
  String get usbErrorOpenFailed =>
      'Impossible d\'ouvrir l\'appareil USB sélectionné.';

  @override
  String get usbErrorConnectFailed =>
      'Impossible de se connecter à l\'appareil USB sélectionné.';

  @override
  String get usbErrorUnsupported =>
      'La communication série USB n\'est pas prise en charge sur cette plateforme.';

  @override
  String get usbErrorNativeLibraryMissing =>
      'Il manque à cette version sa bibliothèque série USB : les appareils USB ne peuvent pas être ouverts. Réinstallez MeshTrax ou signalez cette version comme défectueuse.';

  @override
  String get usbErrorBrowserUnsupported =>
      'Ce navigateur ne prend pas en charge Web Serial. Utilisez Chrome ou Edge en HTTPS (ou localhost).';

  @override
  String get usbErrorAlreadyActive => 'Une connexion USB est déjà établie.';

  @override
  String get usbErrorNoDeviceSelected =>
      'Aucun appareil USB n\'a été sélectionné.';

  @override
  String get usbErrorPortClosed => 'La connexion USB n\'est pas établie.';

  @override
  String get usbErrorConnectTimedOut =>
      'La connexion a expiré. Assurez-vous que l\'appareil dispose du firmware USB Companion.';

  @override
  String get usbFallbackDeviceName => 'Périphérique série USB';

  @override
  String get usbStatus_notConnected => 'Sélectionnez un périphérique USB';

  @override
  String get usbStatus_connecting => 'Connexion au périphérique USB...';

  @override
  String get usbStatus_searching => 'Recherche de périphériques USB...';

  @override
  String usbConnectionFailed(String error) {
    return 'Échec de la connexion USB : $error';
  }

  @override
  String get scanner_scanning => 'Recherche de périphériques...';

  @override
  String get scanner_connecting => 'Connexion en cours...';

  @override
  String get scanner_disconnecting => 'Déconnexion...';

  @override
  String get scanner_notConnected => 'Non connecté';

  @override
  String scanner_connectedTo(String deviceName) {
    return 'Connecté à $deviceName';
  }

  @override
  String get scanner_showAllDevices => 'Afficher tous les appareils Bluetooth';

  @override
  String get scanner_showMeshCoreOnly =>
      'Afficher uniquement les radios MeshCore';

  @override
  String get scanner_radioNotResponding =>
      'La radio ne répond pas. Elle doit peut-être être appairée : ouvrez les paramètres Bluetooth, ajoutez la radio et saisissez son code PIN, puis réessayez.';

  @override
  String get scanner_pairingFailed =>
      'L\'appairage Bluetooth a été annulé ou a échoué. Vérifiez que rien d\'autre (comme votre téléphone) n\'est connecté à la radio, puis réessayez et saisissez son code PIN.';

  @override
  String scanner_connectionFailed(String error) {
    return 'Échec de la connexion : $error';
  }

  @override
  String get scanner_stop => 'Arrêter';

  @override
  String get scanner_scan => 'Scanner';

  @override
  String get scanner_scanFromImage => 'Scanner depuis une image';

  @override
  String get scanner_noQrFoundInImage =>
      'Aucun QR code valide trouvé dans l\'image';

  @override
  String get scanner_bluetoothOff => 'Le Bluetooth est désactivé.';

  @override
  String get scanner_bluetoothOffMessage =>
      'Veuillez activer le Bluetooth pour rechercher des appareils.';

  @override
  String get scanner_chromeRequired => 'Navigateur Chrome requis';

  @override
  String get scanner_chromeRequiredMessage =>
      'Cette application web nécessite Google Chrome ou un navigateur basé sur Chromium pour le support Bluetooth.';

  @override
  String get scanner_enableBluetooth => 'Activer le Bluetooth';

  @override
  String get device_quickSwitch => 'Basculement rapide';

  @override
  String get device_meshcore => 'MeshCore';

  @override
  String get healthCheck_title => 'Bilan de santé';

  @override
  String get healthCheck_subtitle =>
      'Vérifier les paramètres de l\'application et de la radio';

  @override
  String get healthCheck_running => 'Vérification des paramètres…';

  @override
  String get healthCheck_waitingForSync =>
      'La radio est encore en cours de synchronisation. La vérification commencera une fois celle-ci terminée.';

  @override
  String get healthCheck_noRadio =>
      'Aucune radio n\'est connectée : ses paramètres n\'ont pas été vérifiés.';

  @override
  String get healthCheck_partial =>
      'Certains paramètres de la radio n\'ont pas pu être lus : ces résultats ne sont peut-être pas à jour. Réessayez dans un instant.';

  @override
  String get healthCheck_allClear => 'Tout semble correct.';

  @override
  String get healthCheck_problems => 'Problèmes';

  @override
  String get healthCheck_suggestions => 'Suggestions';

  @override
  String get healthCheck_tips => 'Conseils';

  @override
  String healthCheck_passed(int count) {
    return 'Vérifications réussies : $count';
  }

  @override
  String get healthCheck_runAgain => 'Vérifier à nouveau';

  @override
  String get healthCheck_fix => 'Corriger';

  @override
  String get healthCheck_fixFailed =>
      'La modification n\'a pas abouti. Vérifiez la connexion à la radio et réessayez.';

  @override
  String get healthCheck_openFailed =>
      'Impossible d\'ouvrir cette page de paramètres. Modifiez cela dans les paramètres de votre appareil.';

  @override
  String get healthCheck_hide => 'Ne plus afficher';

  @override
  String healthCheck_showHidden(int count) {
    return 'Afficher les éléments masqués : $count';
  }

  @override
  String healthCheck_fixAll(int count) {
    return 'Tout corriger ($count)';
  }

  @override
  String get healthCheck_fixAllConfirm => 'Effectuer ces modifications ?';

  @override
  String get healthCheck_promptTitle => 'Lancer un bilan de santé ?';

  @override
  String get healthCheck_promptBody =>
      'Voyez ce qui pourrait mieux fonctionner dans les paramètres de l\'application et de la radio, notamment pour recevoir moins de notifications.';

  @override
  String get healthCheck_promptBodyDesktop =>
      'Voyez ce qui pourrait mieux fonctionner dans les paramètres de l\'application et de la radio.';

  @override
  String get healthCheck_promptRun => 'Lancer le bilan';

  @override
  String get healthCheck_promptLater => 'Plus tard';

  @override
  String get settings_title => 'Paramètres';

  @override
  String get trax_title => 'TRAX';

  @override
  String get trax_isOn => 'Le mode TRAX est activé';

  @override
  String get trax_isOff => 'Le mode TRAX est désactivé';

  @override
  String get trax_intro =>
      'Passe votre radio sur la fréquence du groupe. Le maillage habituel ne vous entend pas jusqu\'à votre sortie.';

  @override
  String get trax_now => 'Maintenant';

  @override
  String get trax_inTrax => 'En mode TRAX';

  @override
  String get trax_repeatOn => '« Répétition hors réseau » activée';

  @override
  String get trax_savedNote => '« Quitter TRAX » rétablit vos paramètres.';

  @override
  String trax_until(String time) {
    return 'Jusqu\'à $time';
  }

  @override
  String get trax_noEnd =>
      'Indiquez la fin de la sortie dans les paramètres TRAX.';

  @override
  String get trax_tellsNot => 'Ne prévient pas le groupe.';

  @override
  String get trax_noChannel =>
      'Choisissez un canal de sortie dans les paramètres TRAX, ou désactivez « Prévenir le groupe ».';

  @override
  String get trax_trailhead =>
      'Basculez au point de départ, une fois que la radio a une position GPS.';

  @override
  String get trax_settings => 'Paramètres TRAX';

  @override
  String get trax_switch => 'Passer en TRAX';

  @override
  String trax_heard(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Entendus sur TRAX ($count) : $names',
      zero: 'Personne entendu sur TRAX pour l\'instant',
    );
    return '$_temp0';
  }

  @override
  String get trax_checkAgain => 'Vérifier à nouveau';

  @override
  String get trax_noSaved =>
      'Aucun paramètre enregistré sur ce téléphone : « Quitter TRAX » demande vers quel préréglage revenir.';

  @override
  String get trax_leave => 'Quitter TRAX';

  @override
  String get trax_unsupported =>
      'Le firmware de cette radio ne peut pas relayer pour les autres. Mettez-le à jour pour utiliser le mode TRAX.';

  @override
  String get trax_stepTelling => 'Message au groupe…';

  @override
  String get trax_stepSwitching => 'Bascule…';

  @override
  String get trax_stepChecking => 'Envoi de la vérification du groupe…';

  @override
  String get trax_stepLeaving => 'Sortie…';

  @override
  String get trax_errorBusy =>
      'La radio est encore occupée. Réessayez dans un instant.';

  @override
  String get trax_errorRefused =>
      'La radio n\'a pas accepté les paramètres. Rien n\'a changé.';

  @override
  String trax_errorNotAllowed(String mhz) {
    return 'Cette radio ne peut pas relayer sur $mhz MHz.';
  }

  @override
  String get trax_unconfirmed =>
      'Message TRAX non confirmé. Prévenez le groupe autrement.';

  @override
  String get trax_preset => 'Préréglage';

  @override
  String get trax_presetMesh => 'Celui du maillage';

  @override
  String get trax_presetLongRange => 'Longue portée';

  @override
  String get trax_presetLongRangeHint =>
      'Porte un peu plus loin ; les messages mettent ~3× plus de temps.';

  @override
  String get trax_tripChannel => 'Canal de la sortie';

  @override
  String get trax_tripChannelHint => 'Canaux privés uniquement';

  @override
  String get trax_none => 'Aucun';

  @override
  String get trax_tripEnds => 'Fin de la sortie';

  @override
  String get trax_notSet => 'Non défini';

  @override
  String get trax_tellGroup => 'Prévenir le groupe';

  @override
  String get trax_tellGroupHint =>
      'Publie sur le canal de la sortie ; les autres suivent d\'un toucher.';

  @override
  String get trax_keepTrack => 'Conserver ma trace';

  @override
  String get trax_keepTrackHint =>
      'Jusqu\'où remonte votre ligne, pour vous et pour le groupe. Les parties plus anciennes sont supprimées sur tous les téléphones.';

  @override
  String trax_keepTrackHours(int hours) {
    return '$hours heures';
  }

  @override
  String get trax_keepTrackWeek => '1 semaine';

  @override
  String get trax_icon => 'Votre icône';

  @override
  String get trax_iconHint => 'Comment le groupe vous voit sur la carte.';

  @override
  String get trax_iconHike => 'Randonnée';

  @override
  String get trax_iconVehicle => 'Véhicule';

  @override
  String get trax_iconBoat => 'Bateau';

  @override
  String get trax_iconMotorcycle => 'Moto';

  @override
  String get trax_iconBicycle => 'Vélo';

  @override
  String get trax_iconAircraft => 'Avion';

  @override
  String get trax_iconCamp => 'Campement';

  @override
  String trax_followBody(String name, String time) {
    return '$name est passé en mode TRAX jusqu\'à $time. Basculer aussi ?';
  }

  @override
  String trax_followDetail(String settings) {
    return 'Passe votre radio sur $settings. Le maillage habituel ne vous entend pas jusqu\'à votre sortie.';
  }

  @override
  String get trax_switchToo => 'Basculer aussi';

  @override
  String get trax_notNow => 'Pas maintenant';

  @override
  String trax_leaveBody(String name) {
    return '$name quitte le mode TRAX. Quitter aussi ?';
  }

  @override
  String get trax_leaveToo => 'Quitter aussi';

  @override
  String get trax_stillOn => 'Toujours en mode TRAX. Quitter ?';

  @override
  String get trax_pickPreset => 'Revenir à quel préréglage ?';

  @override
  String get trax_pickPresetHint =>
      'Ce téléphone n\'a aucun paramètre enregistré pour cette radio : un autre téléphone l\'a basculée.';

  @override
  String trax_cardOn(String name) {
    return '$name est passé en mode TRAX';
  }

  @override
  String trax_cardOff(String name) {
    return '$name quitte le mode TRAX';
  }

  @override
  String get trax_cardYouOn => 'Vous êtes passé en mode TRAX';

  @override
  String get trax_cardYouOff => 'Vous avez quitté le mode TRAX';

  @override
  String get trax_youreOn => 'Vous êtes sur TRAX';

  @override
  String get trax_ended => 'Terminé';

  @override
  String get trax_notificationText =>
      'Le maillage habituel ne vous entend pas. Ouvrez MeshTrax pour en sortir.';

  @override
  String get trax_endedTitle => 'Votre sortie est terminée';

  @override
  String get trax_endedText =>
      'Toujours en mode TRAX : le maillage habituel ne vous entend pas.';

  @override
  String get trip_members => 'Membres de la sortie';

  @override
  String get trip_pickChannel =>
      'Choisissez un canal de la sortie : quiconque y écrit en est membre.';

  @override
  String get trip_noPosts =>
      'Personne n\'a encore écrit sur le canal de la sortie.';

  @override
  String get trip_notContact => 'Pas un contact sur cette radio';

  @override
  String get trip_canAsk => 'Peut interroger votre radio';

  @override
  String get trip_addMember => 'Ajouter un membre';

  @override
  String get trip_askMyRadio => 'Les membres peuvent interroger ma radio';

  @override
  String get trip_askMyRadioHint =>
      'Où elle est, et sa batterie. Active le GPS. Prend fin quand vous quittez TRAX après la sortie.';

  @override
  String trip_shareOff(String setting) {
    return '$setting est désactivé : les membres ne peuvent pas interroger.';
  }

  @override
  String get trip_advertsHint =>
      'En mode TRAX. Quiconque à portée peut la lire.';

  @override
  String get trip_sosTitle =>
      'Faire sonner un SOS même en mode Ne pas déranger ?';

  @override
  String trip_onTrax(int on, int total) {
    return '$on sur $total sur TRAX';
  }

  @override
  String trip_notHeardYet(String name) {
    return '$name : pas encore entendu';
  }

  @override
  String trip_asking(String name) {
    return '$name : interrogation de sa radio…';
  }

  @override
  String trip_noAnswer(String name) {
    return '$name : pas de réponse';
  }

  @override
  String trax_sendingEvery(String minutes) {
    return 'Votre position est envoyée à la sortie toutes les $minutes min.';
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
      'Le micrologiciel de cette radio ne peut pas envoyer votre position à la sortie. Mettez-le à jour.';

  @override
  String get trax_locationsNoChannel =>
      'Choisissez un canal de la sortie dans les paramètres TRAX pour partager les positions.';

  @override
  String trax_memberNoLocation(String name) {
    return '$name : pas encore de position';
  }

  @override
  String trax_updateToSee(String name) {
    return 'Mettez à jour MeshTrax pour voir $name';
  }

  @override
  String get trax_updateToSeeSomeone =>
      'Mettez à jour MeshTrax pour voir quelqu\'un de cette sortie';

  @override
  String get trax_mayBeOld => 'peut-être ancienne';

  @override
  String get trax_askTrack => 'Demander la trace';

  @override
  String trax_trackAsked(String time) {
    return 'Trace demandée à $time';
  }

  @override
  String get trax_group => 'Groupe TRAX';

  @override
  String get trax_tripChannelLocation =>
      'En mode TRAX, votre position est envoyée sur ce canal.';

  @override
  String get map_lastHeard => 'Dernière écoute';

  @override
  String get map_fromYou => 'Par rapport à vous';

  @override
  String get map_heading => 'Cap';

  @override
  String get map_speed => 'Vitesse';

  @override
  String get map_notMoving => 'Immobile';

  @override
  String map_notMovingSince(String time, int minutes) {
    return 'depuis $time ($minutes min)';
  }

  @override
  String map_stoppedFor(int minutes) {
    return 'Immobile depuis $minutes min';
  }

  @override
  String get map_elevation => 'Altitude';

  @override
  String get map_radioBattery => 'Batterie de la radio';

  @override
  String get settings_deviceInfo => 'Informations du périphérique';

  @override
  String get settings_appSettings => 'Paramètres de l\'application';

  @override
  String get settings_appSettingsSubtitle =>
      'Notifications, messagerie et préférences de carte';

  @override
  String get settings_nodeSettings => 'Paramètres du nœud';

  @override
  String get settings_nodeName => 'Nom du nœud';

  @override
  String get settings_nodeNameNotSet => 'Non défini';

  @override
  String get settings_nodeNameHint => 'Entrer le nom du nœud';

  @override
  String get settings_nodeNameUpdated => 'Nom mis à jour';

  @override
  String get blePin_title => 'Code PIN Bluetooth';

  @override
  String get blePin_default => 'Par défaut de la radio';

  @override
  String get blePin_defaultSubtitle =>
      'Aléatoire, affiché sur son écran, ou 123456 si elle n\'en a pas';

  @override
  String get blePin_fixed => 'Code PIN fixe';

  @override
  String get blePin_hint => '6 chiffres';

  @override
  String get blePin_noLeadingZero => 'Ne peut pas commencer par 0';

  @override
  String get blePin_rebootNote => 'La radio l\'utilise après un redémarrage.';

  @override
  String get blePin_saved =>
      'Code PIN enregistré. La radio l\'utilise après un redémarrage.';

  @override
  String get blePin_failed => 'Impossible d\'enregistrer le code PIN';

  @override
  String get bleName_title => 'Nom Bluetooth';

  @override
  String get bleName_label => 'Nom';

  @override
  String get bleName_help =>
      'Le nom que cette radio affiche quand vous la cherchez en Bluetooth. Laissez vide pour garder le nom d\'origine de la radio. La radio l\'utilise après un redémarrage. Une radio avec un nom personnalisé n\'apparaît dans la recherche qu\'avec le bouton de filtre activé.';

  @override
  String get bleName_badChars =>
      'Un nom ne peut pas contenir [ ] \\ : , ? ou *';

  @override
  String get bleName_tooLong => 'Ce nom est trop long';

  @override
  String get bleName_saved =>
      'Nom enregistré. La radio l\'utilise après un redémarrage.';

  @override
  String get bleName_failed => 'La radio n\'a pas accepté le nom';

  @override
  String get buzzer_title => 'Buzzer';

  @override
  String get buzzer_subtitle =>
      'La radio bipe à chaque message tant qu\'aucune app n\'y est connectée';

  @override
  String get buzzer_failed => 'La radio n\'a pas changé son buzzer';

  @override
  String get settings_radioSettings => 'Paramètres Radio';

  @override
  String get settings_radioSettingsSubtitle =>
      'Fréquence, puissance, facteur d\'espacement';

  @override
  String get settings_traxSettingsSubtitle =>
      'Préréglage hors réseau, canal et fin de la sortie';

  @override
  String get settings_radioSettingsUpdated => 'Paramètres radio mis à jour';

  @override
  String get settings_location => 'Emplacement';

  @override
  String get settings_locationSubtitle => 'Coordonnées GPS';

  @override
  String get settings_locationUpdated => 'Emplacement mis à jour';

  @override
  String get settings_locationBothRequired =>
      'Entrez la latitude et la longitude.';

  @override
  String get settings_locationInvalid => 'Latitude ou longitude invalide.';

  @override
  String get settings_locationGPSEnable => 'Activer le GPS';

  @override
  String get settings_locationGPSEnableSubtitle =>
      'Activer la mise à jour automatique de la position via GPS';

  @override
  String get settings_latitude => 'Latitude';

  @override
  String get settings_longitude => 'Longitude';

  @override
  String get settings_contactSettings => 'Paramètres de contact';

  @override
  String get settings_contactSettingsSubtitle =>
      'Paramètres pour l\'ajout de contacts';

  @override
  String get settings_privacyMode => 'Mode de confidentialité';

  @override
  String get settings_privacyModeSubtitle =>
      'Cacher le nom/l\'emplacement dans les annonces';

  @override
  String get settings_privacyModeToggle =>
      'Activer le mode confidentialité pour masquer votre nom et votre localisation dans les annonces.';

  @override
  String get settings_privacyModeEnabled => 'Mode de confidentialité activé';

  @override
  String get settings_privacyModeDisabled =>
      'Mode de confidentialité désactivé';

  @override
  String get settings_privacy => 'Paramètres de confidentialité';

  @override
  String get settings_privacySubtitle => 'Contrôlez les informations partagées';

  @override
  String get settings_privacySettingsDescription =>
      'Choisissez les informations que votre appareil partage avec les autres.';

  @override
  String get settings_denyAll => 'Refuser tout';

  @override
  String get settings_allowByContact => 'Autoriser par drapeaux de contact';

  @override
  String get settings_allowAll => 'Autoriser tout';

  @override
  String get settings_telemetryBaseMode => 'Mode de base Télémétrie';

  @override
  String get settings_telemetryLocationMode =>
      'Mode d\'emplacement de télémétrie';

  @override
  String get settings_telemetryEnvironmentMode =>
      'Mode d\'environnement de télémétrie';

  @override
  String get settings_advertLocation => 'Emplacement de l\'annonce';

  @override
  String get settings_advertLocationSubtitle =>
      'Inclure l\'emplacement dans l\'annonce';

  @override
  String get settings_telemetryModeUpdated =>
      'Le mode télémétrie a été mis à jour';

  @override
  String get settings_actions => 'Actions';

  @override
  String get settings_sendAdvertisement => 'S\'annoncer';

  @override
  String get settings_sendAdvertisementSubtitle =>
      'Présence diffusée maintenant';

  @override
  String get settings_advertisementSent => 'Annonce envoyée';

  @override
  String get settings_syncTime => 'Temps de synchronisation';

  @override
  String get settings_syncTimeSubtitle =>
      'Définir l\'heure de l\'appareil sur l\'heure du téléphone.';

  @override
  String get settings_timeSynchronized => 'Synchronisation temporelle';

  @override
  String get settings_refreshContacts => 'Rafraîchir les Contacts';

  @override
  String get settings_refreshContactsSubtitle =>
      'Recharger la liste des contacts depuis l\'appareil';

  @override
  String get settings_rebootDevice => 'Redémarrer l\'appareil';

  @override
  String get settings_rebootDeviceSubtitle => 'Redémarrer l\'appareil MeshCore';

  @override
  String get settings_rebootDeviceConfirm =>
      'Êtes-vous sûr de vouloir redémarrer l\'appareil ? Vous serez déconnecté.';

  @override
  String get settings_debug => 'Déboguer';

  @override
  String get settings_bleDebugLog => 'Journal de débogage BLE';

  @override
  String get settings_bleDebugLogSubtitle =>
      'Commandes BLE, réponses et données brutes';

  @override
  String get settings_appDebugLog => 'Journal de débogage de l\'application';

  @override
  String get settings_appDebugLogSubtitle =>
      'Messages de débogage de l\'application';

  @override
  String get settings_exportDatabase => 'Exporter la base de messages';

  @override
  String get settings_exportDatabaseSubtitle =>
      'Une copie de toutes les discussions et de tous les contacts, pour le débogage. Gardez-la privée.';

  @override
  String settings_exportDatabaseSaved(String path) {
    return 'Base enregistrée dans : $path';
  }

  @override
  String settings_exportDatabaseFailed(String error) {
    return 'Échec de l\'export : $error';
  }

  @override
  String get settings_about => 'À propos';

  @override
  String get remoteBench_pill => 'Remote bench';

  @override
  String settings_aboutVersion(String version) {
    return 'MeshTrax v$version';
  }

  @override
  String get settings_aboutLegalese => 'Projet MeshTrax Source 2026';

  @override
  String get settings_aboutDescription =>
      'Un client Flutter open source pour les appareils de réseau mesh MeshCore LoRa.';

  @override
  String get settings_reportBug => 'Signaler un bug';

  @override
  String get settings_reportBugSubtitle => 'Ouvre un rapport de bug sur GitHub';

  @override
  String get settings_infoName => 'Nom';

  @override
  String get settings_infoId => 'ID';

  @override
  String get settings_infoStatus => 'État';

  @override
  String get settings_infoBattery => 'Batterie';

  @override
  String get settings_infoPublicKey => 'Clé Publique';

  @override
  String get settings_infoContactsCount => 'Nombre de contacts';

  @override
  String get settings_infoChannelCount => 'Nombre de canaux';

  @override
  String get settings_presets => 'Préréglages';

  @override
  String get settings_presetSaveAs => 'Enregistrer comme préréglage';

  @override
  String get settings_presetName => 'Nom';

  @override
  String get settings_presetNameTaken => 'Un préréglage porte déjà ce nom';

  @override
  String get settings_presetDelete => 'Supprimer le préréglage';

  @override
  String get settings_frequency => 'Fréquence (MHz)';

  @override
  String get settings_frequencyHelper => '300,0 - 2 500,0';

  @override
  String get settings_frequencyInvalid => 'Fréquence invalide (300-2500 MHz)';

  @override
  String get settings_bandwidth => 'Bande passante';

  @override
  String get settings_spreadingFactor => 'Facteur de répartition (SF)';

  @override
  String get settings_codingRate => 'Taux de codage (CR)';

  @override
  String get settings_txPower => 'TX Puissance (dBm)';

  @override
  String get settings_txPowerInvalid => 'Puissance TX invalide';

  @override
  String get settings_clientRepeat => 'Répétition hors réseau';

  @override
  String get settings_clientRepeatSubtitle =>
      'Permettez à cet appareil de répéter les paquets de données pour les autres.';

  @override
  String get settings_clientRepeatFreqWarning =>
      'Pour les transmissions hors réseau, il est nécessaire d\'utiliser les fréquences de 433, 869 ou 918 MHz.';

  @override
  String settings_error(String message) {
    return 'Erreur : $message';
  }

  @override
  String get appSettings_title => 'Paramètres de l\'application';

  @override
  String get appSettings_appearance => 'Apparence';

  @override
  String get appSettings_theme => 'Thème';

  @override
  String get appSettings_themeSystem => 'Défaut système';

  @override
  String get appSettings_themeLight => 'Lumière';

  @override
  String get appSettings_themeDark => 'Sombre';

  @override
  String get appSettings_language => 'Langue';

  @override
  String get appSettings_languageSystem => 'Par défaut du système';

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
  String get appSettings_languageRu => 'Russe';

  @override
  String get appSettings_languageUk => 'Ukrainien';

  @override
  String get appSettings_enableMessageTracing =>
      'Activer le traçage des messages';

  @override
  String get appSettings_enableMessageTracingSubtitle =>
      'Afficher les métadonnées détaillées de routage et de synchronisation des messages';

  @override
  String get appSettings_senderNameColors => 'Noms d\'expéditeurs en couleur';

  @override
  String get appSettings_senderNameColorsSubtitle =>
      'Donne à chaque expéditeur d\'un canal sa propre couleur de nom. Désactivé, tout le monde a la couleur du thème.';

  @override
  String get appSettings_mutedCount =>
      'Compteur de non-lus des discussions en sourdine';

  @override
  String get colorName_red => 'Rouge';

  @override
  String get colorName_grey => 'Gris';

  @override
  String get colorName_blue => 'Bleu';

  @override
  String get colorName_teal => 'Bleu canard';

  @override
  String get colorName_green => 'Vert';

  @override
  String get colorName_amber => 'Ambre';

  @override
  String get colorName_orange => 'Orange';

  @override
  String get colorName_pink => 'Rose';

  @override
  String get colorName_purple => 'Violet';

  @override
  String get colorName_indigo => 'Indigo';

  @override
  String get colorName_brown => 'Marron';

  @override
  String get appSettings_showTextFormatting =>
      'Afficher la mise en forme du texte';

  @override
  String get appSettings_showTextFormattingSubtitle =>
      'Markdown dans les messages : **gras**, *italique*, ||texte caché||, titres, listes et liens. Les autres applications MeshCore affichent les caractères bruts.';

  @override
  String get appSettings_notifications => 'Notifications';

  @override
  String get appSettings_enableNotifications => 'Activer les Notifications';

  @override
  String get appSettings_enableNotificationsSubtitle =>
      'Recevoir des notifications pour les messages et les annonces';

  @override
  String get appSettings_notificationPermissionDenied =>
      'Permission de notification refusée';

  @override
  String get appSettings_notificationsEnabled => 'Notifications activées';

  @override
  String get appSettings_notificationsDisabled => 'Notifications désactivées';

  @override
  String get appSettings_messageNotifications => 'Notifications de Messages';

  @override
  String get appSettings_messageNotificationsSubtitle =>
      'Afficher une notification lors de la réception de nouveaux messages';

  @override
  String get appSettings_channelMessageNotifications =>
      'Notifications des Messages de Canal';

  @override
  String get appSettings_channelMessageNotificationsSubtitle =>
      'Afficher une notification lors de la réception des messages de canal';

  @override
  String get appSettings_advertisementNotifications =>
      'Notifications d\'annonces';

  @override
  String get appSettings_advertisementNotificationsSubtitle =>
      'Afficher une notification lors de la découverte de nouveaux nœuds';

  @override
  String get appSettings_messaging => 'Messagerie';

  @override
  String get appSettings_maxDirectMessageTries => 'Essais max. (message privé)';

  @override
  String get appSettings_maxDirectMessageTriesSubtitle =>
      'Tentatives d\'envoi avant qu\'un message privé ou un message de room soit marqué comme échoué. Les itinéraires connus ont les premiers essais ; les suivants partent vers tout le réseau.';

  @override
  String get appSettings_messageWaitLimit => 'Attendre un répéteur';

  @override
  String get appSettings_messageWaitLimitSubtitle =>
      'Combien de temps un message privé attend un répéteur qui entend votre radio avant d\'échouer.';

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
      'Nouveaux essais max. (canal)';

  @override
  String get appSettings_maxChannelMessageRetriesSubtitle =>
      'Renvoie jusqu\'à ce nombre de fois tant qu\'aucune répétition n\'est entendue';

  @override
  String get appSettings_heardCheck =>
      'Vérifier les envois auprès d\'observateurs';

  @override
  String get appSettings_heardCheckSubtitle =>
      'Avant de renvoyer un message de canal, demander à un serveur d\'observateurs s\'il a été entendu';

  @override
  String get appSettings_heardServer => 'Serveur d\'observateurs';

  @override
  String get appSettings_heardServerNotSet => 'Non défini';

  @override
  String get appSettings_heardServerAbout =>
      'Les observateurs sont des radios qui signalent à un serveur ce qu\'elles entendent. MeshTrax envoie à ce serveur une empreinte de chaque message de canal que vous envoyez, jamais son texte. Le serveur voit votre adresse internet et l\'heure de l\'envoi.';

  @override
  String get appSettings_heardServerOther => 'Autre adresse';

  @override
  String get appSettings_heardServerAddress => 'Adresse du serveur';

  @override
  String get appSettings_heardServerChecking => 'Vérification du serveur…';

  @override
  String get appSettings_heardServerNoAnswer =>
      'Aucune réponse de cette adresse';

  @override
  String get appSettings_heardServerSaveAnyway => 'Enregistrer quand même';

  @override
  String get appSettings_heardServerAnswered => 'Le serveur a répondu';

  @override
  String get appSettings_heardServerMovedTitle =>
      'Serveur d\'observateurs changé';

  @override
  String appSettings_heardServerMoved(String server) {
    return 'Le serveur d\'observateurs du nord de la Californie a déménagé vers $server. MeshTrax y vérifie désormais vos envois. Rien d\'autre ne change.';
  }

  @override
  String chat_heardBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Entendu par $count observateurs',
      one: 'Entendu par 1 observateur',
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
      other: 'via $count répéteurs',
      one: 'via 1 répéteur',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_battery => 'Batterie';

  @override
  String get appSettings_batteryChemistry => 'Chimie de la batterie';

  @override
  String appSettings_batteryChemistryPerDevice(String deviceName) {
    return 'Définir par appareil ($deviceName)';
  }

  @override
  String get appSettings_batteryChemistryConnectFirst =>
      'Connectez un appareil pour choisir';

  @override
  String get appSettings_batteryNmc => '18650 NMC (3,0-4,2V)';

  @override
  String get appSettings_batteryLifepo4 => 'LiFePO4 (2,6-3,65V)';

  @override
  String get appSettings_batteryLipo => 'LiPo (3,0-4,2V)';

  @override
  String get appSettings_mapDisplay => 'Affichage de la carte';

  @override
  String get appSettings_showRepeaters => 'Afficher les répéteurs';

  @override
  String get appSettings_showRepeatersSubtitle =>
      'Afficher les nœuds répéteurs sur la carte';

  @override
  String get appSettings_showChatNodes => 'Afficher les nœuds de discussion';

  @override
  String get appSettings_showChatNodesSubtitle =>
      'Afficher les nœuds de chat sur la carte';

  @override
  String get appSettings_showOtherNodes => 'Afficher d\'autres nœuds';

  @override
  String get appSettings_showOtherNodesSubtitle =>
      'Afficher d\'autres types de nœuds sur la carte';

  @override
  String get appSettings_timeFilter => 'Filtre du temps';

  @override
  String get appSettings_timeFilterShowAll => 'Afficher tous les nœuds';

  @override
  String appSettings_timeFilterShowLast(int hours) {
    return 'Afficher les nœuds des $hours dernières heures';
  }

  @override
  String get appSettings_mapTimeFilter => 'Filtre du Temps de la Carte';

  @override
  String get appSettings_showNodesDiscoveredWithin =>
      'Afficher les nœuds découverts dans :';

  @override
  String get appSettings_allTime => 'Tout le temps';

  @override
  String get appSettings_lastHour => 'Dernière heure';

  @override
  String get appSettings_last6Hours => 'Dernières 6 heures';

  @override
  String get appSettings_last24Hours => 'Dernières 24 heures';

  @override
  String get appSettings_lastWeek => 'La semaine dernière';

  @override
  String get appSettings_unitsTitle => 'Unités';

  @override
  String get appSettings_unitsMetric => 'Métrique (m/km)';

  @override
  String get appSettings_unitsImperial => 'Impérial (ft / mi)';

  @override
  String get appSettings_debugCard => 'Déboguer';

  @override
  String get appSettings_appDebugLogging =>
      'Journalisation de débogage de l\'application';

  @override
  String get appSettings_appDebugLoggingSubtitle =>
      'Enregistrez les messages de débogage de l\'application Log pour le dépannage.';

  @override
  String get appSettings_appDebugLoggingEnabled =>
      'Journalisation de débogage de l\'application activée';

  @override
  String get appSettings_appDebugLoggingDisabled =>
      'Le débogage de l\'application est désactivé.';

  @override
  String get appSettings_incrementalContactSync =>
      'Synchronisation incrémentale des contacts';

  @override
  String get appSettings_incrementalContactSyncSubtitle =>
      'À la reconnexion, ne demander à la radio que les contacts modifiés depuis la dernière fois';

  @override
  String get contacts_title => 'Contacts';

  @override
  String get contacts_noContacts => 'Aucun contact trouvé.';

  @override
  String get contacts_shareMyQrCode => 'Partager mon QR code';

  @override
  String get contacts_shareQrCodeDesc =>
      'Permettre aux autres de scanner pour vous ajouter comme contact';

  @override
  String get contacts_contactsWillAppear =>
      'Les contacts apparaîtront lorsque les appareils font leur annonce.';

  @override
  String get contacts_unread => 'Non lu';

  @override
  String get contacts_searchContactsNoNumber => 'Rechercher des contacts...';

  @override
  String contacts_searchContacts(int number, String str) {
    return 'Rechercher des contacts...';
  }

  @override
  String contacts_searchFavorites(int number, String str) {
    return 'Rechercher $number$str Favoris...';
  }

  @override
  String contacts_searchUsers(int number, String str) {
    return 'Rechercher $number$str utilisateurs...';
  }

  @override
  String contacts_searchRepeaters(int number, String str) {
    return 'Rechercher $number$str Répéteurs...';
  }

  @override
  String contacts_searchRoomServers(int number, String str) {
    return 'Rechercher $number$str room server...';
  }

  @override
  String get contacts_noUnreadContacts => 'Aucun contact non lu';

  @override
  String get contacts_noContactsFound => 'Aucun contact ou groupe trouvé.';

  @override
  String get contacts_deleteContact => 'Supprimer le contact';

  @override
  String contacts_deleteContactConfirm(String contactName) {
    return 'Voulez-vous vraiment supprimer $contactName ?';
  }

  @override
  String contacts_contactDeleted(String contactName) {
    return 'Contact $contactName supprimé.';
  }

  @override
  String contacts_contactDeleteFailed(String contactName) {
    return 'Échec de la suppression de $contactName.';
  }

  @override
  String get contacts_noMatchingContacts =>
      'Aucun contact ne correspond au filtre.';

  @override
  String contacts_removeConfirm(String contactName) {
    return 'Supprimer $contactName des contacts ?';
  }

  @override
  String get contacts_manageRepeater => 'Gérer le répéteur';

  @override
  String get contacts_manageRoom => 'Gérer le Room Server';

  @override
  String get contacts_roomLogin => 'Connexion Room Server';

  @override
  String get contacts_openChat => 'Ouverture du Chat';

  @override
  String get contacts_editGroup => 'Modifier le groupe';

  @override
  String get contacts_deleteGroup => 'Supprimer le groupe';

  @override
  String contacts_deleteGroupConfirm(String groupName) {
    return 'Supprimer $groupName?';
  }

  @override
  String get contacts_newGroup => 'Nouveau Groupe';

  @override
  String get contacts_groupName => 'Nom du groupe';

  @override
  String get contacts_groupNameRequired => 'Le nom du groupe est obligatoire.';

  @override
  String get contacts_groupNameReserved => 'Ce nom de groupe est réservé';

  @override
  String contacts_groupAlreadyExists(String name) {
    return 'Le groupe \"$name\" existe déjà.';
  }

  @override
  String get contacts_filterContacts => 'Filtrer les contacts...';

  @override
  String get contacts_noContactsMatchFilter =>
      'Aucun contact ne correspond à votre filtre.';

  @override
  String get contacts_noMembers => 'Aucun membre';

  @override
  String get contacts_lastSeenNow => 'Vu maintenant';

  @override
  String contacts_lastSeenMinsAgo(int minutes) {
    return '~ $minutes min.';
  }

  @override
  String get contacts_lastSeenHourAgo => '~ 1 heure';

  @override
  String contacts_lastSeenHoursAgo(int hours) {
    return '~ $hours heures';
  }

  @override
  String get contacts_lastSeenDayAgo => '~ 1 jour';

  @override
  String contacts_lastSeenDaysAgo(int days) {
    return '~ $days jours';
  }

  @override
  String get contact_info => 'Informations de contact';

  @override
  String get contact_settings => 'Paramètres de contact';

  @override
  String get contact_telemetry => 'Télémétrie';

  @override
  String radioAsk_title(String name) {
    return 'Interroger la radio de $name';
  }

  @override
  String get radioAsk_menuSubtitle => 'Fonctionne téléphone éteint';

  @override
  String get radioAsk_waiting => 'En attente d\'une autre demande';

  @override
  String radioAsk_asking(int attempt, int count) {
    return 'Demande… $attempt/$count';
  }

  @override
  String radioAsk_checkingAgain(int attempt, int count) {
    return 'Nouvelle vérification… $attempt/$count';
  }

  @override
  String radioAsk_checkAgainAt(String time) {
    return 'Nouvelle vérification à $time';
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
  String get radioAsk_noPosition => 'Pas de position GPS';

  @override
  String get radioAsk_noFix => 'Peut-être ancienne : pas de signal GPS';

  @override
  String get radioAsk_unchanged =>
      'Peut-être ancienne : aucun changement en 1 min';

  @override
  String get radioAsk_notChecked => 'Échec de la seconde demande';

  @override
  String get radioAsk_noAnswer => 'Pas de réponse';

  @override
  String get radioAsk_showOnMap => 'Voir sur la carte';

  @override
  String get radioAsk_askAgain => 'Redemander';

  @override
  String get radioAsk_trackAsked =>
      'Sa trace a aussi été demandée à son téléphone ; elle s\'affiche sur la carte.';

  @override
  String radioAsk_mapLabel(String name, String time) {
    return 'Radio de $name · $time';
  }

  @override
  String get contact_nickname => 'Surnom';

  @override
  String get contact_fullName => 'Nom complet';

  @override
  String get contact_note => 'Note';

  @override
  String get contact_nameAndNoteHint =>
      'Conservé sur cet appareil et dans les sauvegardes de la radio. Jamais envoyé.';

  @override
  String get contact_lastSeen => 'Dernière fois vu';

  @override
  String get contact_clearChat => 'Effacer la conversation';

  @override
  String get contact_teleBase => 'Base de télémétrie';

  @override
  String get contact_teleBaseSubtitle =>
      'Autoriser le partage du niveau de batterie et de la télémétrie de base';

  @override
  String get contact_teleLoc => 'Emplacement de télémétrie';

  @override
  String get contact_teleLocSubtitle =>
      'Autoriser le partage des données de localisation';

  @override
  String get contact_teleEnv => 'Environnement Télémétrie';

  @override
  String get contact_teleEnvSubtitle =>
      'Autoriser le partage des données des capteurs d\'environnement';

  @override
  String get contacts_publicKey => 'Clé publique';

  @override
  String get channels_title => 'Canaux';

  @override
  String get channels_noChannelsConfigured => 'Aucun canal configuré';

  @override
  String get channels_addPublicChannel => 'Ajouter un canal public';

  @override
  String get channels_searchChannels => 'Rechercher des canaux...';

  @override
  String get channels_noChannelsFound => 'Aucun canal trouvé';

  @override
  String channels_channelIndex(int index) {
    return 'Canal $index';
  }

  @override
  String get channels_hashtagChannel => 'Canal avec hashtag';

  @override
  String get channels_public => 'Public';

  @override
  String get channels_private => 'Privé';

  @override
  String get channels_publicChannel => 'Canal public';

  @override
  String get channels_privateChannel => 'Canal privé';

  @override
  String get channels_editChannel => 'Modifier le canal';

  @override
  String get channels_shareChannel => 'Partager le canal';

  @override
  String get channels_shareChannelInstructions =>
      'Scannez le QR code pour ajouter le canal.';

  @override
  String get channels_secretKey => 'Clé secrète';

  @override
  String get channels_meshcoreUri => 'URI MeshCore';

  @override
  String get channels_shareChannelWarning =>
      'Attention : toute personne qui scanne ce QR code aura accès à ce canal.';

  @override
  String get channels_muteChannel => 'Désactiver les notifications du canal';

  @override
  String get channels_unmuteChannel => 'Réactiver les notifications du canal';

  @override
  String get channels_deleteChannel => 'Supprimer le canal';

  @override
  String channels_deleteChannelConfirm(String name) {
    return 'Supprimer $name et tous ses messages ? Cela ne peut pas être annulé.';
  }

  @override
  String channels_channelDeleteFailed(String name) {
    return 'Échec de la suppression de la chaîne \"$name\"';
  }

  @override
  String channels_channelDeleted(String name) {
    return 'Le canal \"$name\" a été supprimé';
  }

  @override
  String get channels_addChannel => 'Ajouter un Canal';

  @override
  String get channels_channelIndexLabel => 'Index de canal';

  @override
  String get channels_channelName => 'Nom du canal';

  @override
  String get channels_usePublicChannel => 'Utiliser le canal public';

  @override
  String get channels_standardPublicPsk => 'PSK public standard';

  @override
  String get channels_generateRandomPsk =>
      'Générer une clé de modulation PSK aléatoire';

  @override
  String get channels_addChannelConfirmation =>
      'Voulez-vous ajouter le canal suivant ?';

  @override
  String get channels_noAvailableChannelSlots =>
      'Aucun emplacement de canal disponible.';

  @override
  String get appSettings_mentionNotifications => 'Notifications de mention';

  @override
  String get appSettings_mentionNotificationsSubtitle =>
      'Quand quelqu\'un vous mentionne ou vous répond — même dans les canaux en sourdine';

  @override
  String notification_mentionIn(String channelName) {
    return 'Mention dans $channelName';
  }

  @override
  String channels_channelAdded(String name) {
    return 'Le canal \"$name\" a été ajouté';
  }

  @override
  String channels_editChannelTitle(int index) {
    return 'Modifier le Canal $index';
  }

  @override
  String get channels_smazCompression => 'Compression SMAZ';

  @override
  String channels_channelUpdated(String name) {
    return 'Le canal \"$name\" a été mis à jour';
  }

  @override
  String get channels_sortBy => 'Trier par';

  @override
  String get channels_sortManual => 'Manuel';

  @override
  String get channels_sortAZ => 'A à Z';

  @override
  String get channels_sortLatestMessages => 'Derniers messages';

  @override
  String get channels_sortUnread => 'Non lu';

  @override
  String get channels_createPrivateChannel => 'Créer un Canal Privé';

  @override
  String get channels_createPrivateChannelDesc =>
      'Sécurisé avec une clé secrète.';

  @override
  String get channels_joinPublicChannel => 'Rejoindre le canal public';

  @override
  String get channels_joinPublicChannelDesc =>
      'Tout le monde peut rejoindre ce canal.';

  @override
  String get channels_scanQrCode => 'Scanner un QR code';

  @override
  String get channels_scanQrCodeComingSoon => 'Bientôt disponible';

  @override
  String get channels_keepCapitals => 'Garder les majuscules';

  @override
  String get chat_noMessages => 'Aucun message pour le moment.';

  @override
  String get chat_sendMessage => 'Envoyer un message';

  @override
  String chat_sendMessageTo(String contactName) {
    return 'Envoyer un message à $contactName';
  }

  @override
  String get chat_sendMessageToStart => 'Envoyer un message pour commencer';

  @override
  String get chat_originalMessageNotFound => 'Message d\'origine non trouvé';

  @override
  String chat_replyingTo(String name) {
    return 'Répondre à $name';
  }

  @override
  String chat_replyTo(String name) {
    return 'Répondre à $name';
  }

  @override
  String get chat_location => 'Emplacement';

  @override
  String get common_copiedToClipboard => 'Copié dans le presse-papiers';

  @override
  String get common_copyToClipboard => 'Copier dans le presse-papiers';

  @override
  String get chat_typeMessage => 'Saisir un message...';

  @override
  String get chat_searchMessages => 'Rechercher des messages';

  @override
  String get chat_searchNoMatches => 'Aucun résultat';

  @override
  String chat_messageTooLong(int maxBytes) {
    return 'Message trop long (max $maxBytes octets).';
  }

  @override
  String get chat_messageCopied => 'Message copié';

  @override
  String get chat_copyPath => 'Copier le chemin';

  @override
  String chat_pathCopyLine(String sender, int count, String path) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sauts',
      one: '1 saut',
    );
    return '$sender → moi, $_temp0 : $path';
  }

  @override
  String chat_pathCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Chemin copié ($count sauts)',
      one: 'Chemin copié (1 saut)',
    );
    return '$_temp0';
  }

  @override
  String get chat_selectText => 'Sélectionner le texte';

  @override
  String get chat_messageDeleted => 'Message supprimé';

  @override
  String get chat_sendGif => 'Envoyer GIF';

  @override
  String get chat_reply => 'Répondre';

  @override
  String get chat_newMessages => 'NOUVEAUX MESSAGES';

  @override
  String get chat_addReaction => 'Ajouter une Réaction';

  @override
  String get chat_mention => 'Mentionner';

  @override
  String get dmChannel_menuLabel => 'Message privé';

  @override
  String dmChannel_pickerTitle(String name) {
    return 'Message privé à $name';
  }

  @override
  String get dmChannel_pickerHint =>
      'Vérifiez la clé et la dernière activité — les noms ne sont pas uniques.';

  @override
  String get dmChannel_warningTitle => 'Est-ce vraiment cette personne ?';

  @override
  String get dmChannel_warningBody =>
      'Les noms dans les canaux sont choisis librement et n\'importe qui peut les imiter. Pour tout sujet sensible, vérifiez d\'abord la clé publique de ce contact par un autre moyen.';

  @override
  String get dmChannel_dontShowAgain => 'Ne plus afficher';

  @override
  String get batterySleep_title => 'Garder MeshTrax actif';

  @override
  String get batterySleep_bodySamsung =>
      'Les téléphones Samsung mettent les applications en veille pour économiser la batterie, ce qui coupe votre radio. Ouvrez Paramètres → Applications → MeshTrax → Batterie et choisissez Sans restriction. Vérifiez aussi Batterie → Limites d\'utilisation en arrière-plan et assurez-vous que MeshTrax n\'est ni dans Applications en veille ni dans Applications en veille prolongée.';

  @override
  String get batterySleep_bodyGeneric =>
      'Votre téléphone peut arrêter MeshTrax en arrière-plan pour économiser la batterie, ce qui coupe votre radio. Ouvrez les paramètres de batterie et réglez MeshTrax sur Sans restriction (ou Aucune restriction). Sur certains téléphones, il faut aussi activer le Démarrage automatique pour MeshTrax.';

  @override
  String get batterySleep_openSettings => 'Ouvrir les paramètres';

  @override
  String get batterySleep_notNow => 'Plus tard';

  @override
  String get batterySleep_settingsTile =>
      'Garder MeshTrax actif en arrière-plan';

  @override
  String get batterySleep_settingsTileSubtitle =>
      'Empêcher l\'économiseur de batterie de mettre MeshTrax en veille';

  @override
  String dmChannel_noMatchTitle(String name) {
    return 'Impossible d\'écrire en privé à $name pour l\'instant';
  }

  @override
  String get dmChannel_noMatchBody =>
      'Vous n\'avez pas encore sa clé, et il lui faudra la vôtre pour répondre — les clés ne circulent que dans les annonces. « Envoyer mon annonce » diffuse la vôtre d\'ici même. « Demander dans le canal » écrit une demande dans la zone de message, que vous n\'aurez plus qu\'à envoyer.';

  @override
  String get dmChannel_askInChannel => 'Demander dans le canal';

  @override
  String get dmChannel_sendMyAdvert => 'Envoyer mon annonce';

  @override
  String get dmChannel_askText =>
      'merci d\'envoyer une annonce pour que je puisse vous écrire en privé';

  @override
  String get dmChannel_watching =>
      'En attente de son annonce — vous serez prévenu ici dès son arrivée.';

  @override
  String dmChannel_advertHeard(String name) {
    return '$name est maintenant joignable';
  }

  @override
  String get dmChannel_openDm => 'MP';

  @override
  String get appSettings_zoomLevel => 'Niveau de zoom';

  @override
  String get common_reset => 'Réinitialiser';

  @override
  String get chat_reactionsTitle => 'Réactions';

  @override
  String get chat_reactionUnknownSender => 'Inconnu';

  @override
  String chat_reactionTargetMissing(String sender) {
    return '$sender a réagi à un message absent de cette discussion';
  }

  @override
  String get chat_me => 'Moi';

  @override
  String get emojiCategorySmileys => 'Émojis';

  @override
  String get emojiCategoryGestures => 'Gestes';

  @override
  String get emojiCategoryHearts => 'Cœurs';

  @override
  String get emojiCategoryObjects => 'Objets';

  @override
  String get gifPicker_title => 'Choisir un GIF';

  @override
  String get gifPicker_searchHint => 'Rechercher des GIF...';

  @override
  String get gifPicker_poweredBy => 'Propulsé par GIPHY';

  @override
  String get gifPicker_noGifsFound => 'Aucun GIF trouvé';

  @override
  String get gifPicker_failedLoad => 'Impossible de charger les GIFs';

  @override
  String get gifPicker_failedSearch => 'Recherche de GIFs échouée';

  @override
  String get gifPicker_noInternet => 'Aucune connexion internet';

  @override
  String get debugLog_appTitle => 'Journal de débogage de l\'application';

  @override
  String get debugLog_bleTitle => 'Journal de débogage BLE';

  @override
  String get debugLog_copyLog => 'Copier le journal';

  @override
  String get debugLog_saveLog => 'Enregistrer le journal dans un fichier';

  @override
  String get debugLog_saved => 'Journal enregistré';

  @override
  String get debugLog_saveCancelled => 'Enregistrement annulé';

  @override
  String get debugLog_filterAll => 'Tout';

  @override
  String get debugLog_filterWarnings => 'Avertissements';

  @override
  String get debugLog_filterErrors => 'Erreurs';

  @override
  String get debugLog_clearLog => 'Effacer le journal';

  @override
  String get debugLog_copied => 'Journal de débogage copié';

  @override
  String get debugLog_bleCopied => 'Journal BLE copié';

  @override
  String get debugLog_noEntries => 'Aucun journal de débogage pour le moment.';

  @override
  String get debugLog_enableInSettings =>
      'Activer le débogage de l\'application dans les paramètres';

  @override
  String get debugLog_frames => 'Cadres';

  @override
  String get debugLog_rawLogRx => 'Enregistrement brut - RX';

  @override
  String get debugLog_noBleActivity =>
      'Pas d\'activité BLE enregistrée pour le moment.';

  @override
  String debugFrame_length(int count) {
    return 'Longueur du cadre : $count octets';
  }

  @override
  String debugFrame_command(String value) {
    return 'Commande : 0x$value';
  }

  @override
  String get debugFrame_textMessageHeader => 'Message :';

  @override
  String debugFrame_destinationPubKey(String pubKey) {
    return '- Destination PubKey: $pubKey';
  }

  @override
  String debugFrame_timestamp(int timestamp) {
    return '- Timestamp : $timestamp';
  }

  @override
  String debugFrame_flags(String value) {
    return '- Indicateurs : 0x$value';
  }

  @override
  String debugFrame_textType(int type, String label) {
    return '- Type de texte : $type ($label)';
  }

  @override
  String get debugFrame_textTypeCli => 'CLI';

  @override
  String get debugFrame_textTypeCliCommand => 'Commande CLI';

  @override
  String get debugFrame_textTypePlain => 'Simple';

  @override
  String debugFrame_text(String text) {
    return '- Texte : \"$text\"';
  }

  @override
  String get debugFrame_hexDump => 'Vidéo de Dump Hexadécimal :';

  @override
  String get chat_hopSingular => 'saut';

  @override
  String get chat_hopPlural => 'sauts';

  @override
  String chat_hopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sauts',
      one: 'saut',
    );
    return '$count $_temp0';
  }

  @override
  String get chat_setCustomPath => 'Définir un chemin personnalisé';

  @override
  String get chat_fullPath => 'Chemin complet';

  @override
  String get chat_pathDetailsNotAvailable =>
      'Les détails du chemin ne sont pas encore disponibles. Essayez d\'envoyer un message pour rafraîchir.';

  @override
  String get chat_type => 'Saisir';

  @override
  String get chat_path => 'Chemin';

  @override
  String get chat_publicKey => 'Clé Publique';

  @override
  String get chat_compressOutgoingMessages =>
      'Compresser les messages sortants';

  @override
  String get chat_floodForced => 'Tout le réseau  (forcée)';

  @override
  String get chat_directForced => 'Direct (forcé)';

  @override
  String chat_hopsForced(int count) {
    return '$count sauts (forcés)';
  }

  @override
  String get chat_floodAuto => 'Tout le réseau (auto)';

  @override
  String get chat_direct => 'Afficher';

  @override
  String get chat_poiShared => 'Point d\'intérêt Partagé';

  @override
  String chat_unread(int count) {
    return 'Non lu : $count';
  }

  @override
  String get chat_openLink => 'Ouvrir le lien ?';

  @override
  String get chat_openLinkConfirmation =>
      'Voulez-vous ouvrir ce lien dans votre navigateur ?';

  @override
  String get chat_open => 'Ouvrir';

  @override
  String chat_couldNotOpenLink(String url) {
    return 'Impossible d\'ouvrir le lien : $url';
  }

  @override
  String get chat_invalidLink => 'Format de lien invalide';

  @override
  String get map_noNodesWithLocation =>
      'Aucun nœud avec des données de localisation';

  @override
  String get map_nodesNeedGps =>
      'Seuls les nœuds qui partagent leur GPS apparaissent sur la carte';

  @override
  String map_nodesCount(int count) {
    return 'Nœuds : $count';
  }

  @override
  String map_pinsCount(int count) {
    return 'Epingles: $count';
  }

  @override
  String get map_chat => 'Chat';

  @override
  String get map_repeater => 'Répéteur';

  @override
  String get map_room => 'Room Server';

  @override
  String get map_sensor => 'Capteur';

  @override
  String get map_pinDm => 'Clé (DM)';

  @override
  String get map_pinPrivate => 'Verrouiller (Privé)';

  @override
  String get map_pinPublic => 'Clé (Public)';

  @override
  String get map_lastSeen => 'Dernière fois vu';

  @override
  String get map_disconnectConfirm =>
      'Êtes-vous sûr de vouloir vous déconnecter de cet appareil ?';

  @override
  String get map_from => 'À partir de';

  @override
  String get map_source => 'Source';

  @override
  String get map_flags => 'Drapeaux';

  @override
  String get map_shareMarkerHere => 'Partager le marqueur ici';

  @override
  String get map_lastKnown => 'Dernière position';

  @override
  String map_lastKnownAt(String time) {
    return 'Dernière position · $time';
  }

  @override
  String get route_fromLastKnown =>
      'Depuis votre dernière position connue, peut-être ancienne';

  @override
  String route_fromLastKnownAt(String time) {
    return 'Depuis votre dernière position connue ($time), peut-être ancienne';
  }

  @override
  String route_fromWhereYouWere(String time) {
    return 'Depuis là où vous étiez à $time';
  }

  @override
  String route_startsOffPath(String distance) {
    return 'Commence à $distance de votre point de départ, hors de tout chemin cartographié';
  }

  @override
  String get route_conditionsCaveat =>
      'MeshTrax ne connaît ni les fermetures, ni les ravinements, ni les routes qui demandent un 4x4. Vérifiez l\'état actuel avant de partir.';

  @override
  String route_dataDate(String date) {
    return 'Données cartographiques du $date';
  }

  @override
  String get gps_lastKnown =>
      'Votre dernière position connue, peut-être ancienne';

  @override
  String gps_lastKnownAt(String time) {
    return 'Votre dernière position connue ($time), peut-être ancienne';
  }

  @override
  String get map_setAsMyLocation => 'Définir comme ma localisation';

  @override
  String get map_pinLabel => 'Étiquete de repin';

  @override
  String get map_label => 'Étiquette';

  @override
  String get map_pointOfInterest => 'Point d\'intérêt';

  @override
  String get map_sendToContact => 'Envoyer au contact';

  @override
  String get map_sendToChannel => 'Envoyer sur le canal';

  @override
  String get map_noChannelsAvailable => 'Aucun canal disponible';

  @override
  String get map_publicLocationShare => 'Partager dans un lieu public';

  @override
  String map_publicLocationShareConfirm(String channelLabel) {
    return 'Partager un emplacement dans $channelLabel ? C\'est public : tout le monde peut le voir.';
  }

  @override
  String get map_connectToShareMarkers =>
      'Connectez-vous à un appareil pour partager des marqueurs';

  @override
  String get map_filterNodes => 'Filtrer les nœuds';

  @override
  String get map_chatNodes => 'Nœuds de Chat';

  @override
  String get map_repeaters => 'Répéteurs';

  @override
  String get map_otherNodes => 'Autres nœuds';

  @override
  String get map_showOverlaps => 'Chevauchement de la touche répétitive';

  @override
  String get map_keyPrefix => 'Préfixe clé';

  @override
  String get map_filterByKeyPrefix => 'Filtrer par préfixe de clé';

  @override
  String get map_publicKeyPrefix => 'Préfixe de clé publique';

  @override
  String get map_showDiscoveryContacts => 'Afficher les contacts de découverte';

  @override
  String get map_guessedLocation => 'Lieu deviné';

  @override
  String get map_whichOne => 'Lequel ?';

  @override
  String get map_lastSeenTime => 'Dernière fois vu';

  @override
  String get map_timeFilterPins =>
      'Masquer les épingles plus anciennes que « Dernière fois vu »';

  @override
  String get map_sharedPin => 'Clé partagée';

  @override
  String get map_joinRoom => 'Rejoindre le room server';

  @override
  String get map_manageRepeater => 'Gérer le répéteur';

  @override
  String get map_tapToAdd =>
      'Appuyez sur les nœuds pour les ajouter au chemin.';

  @override
  String get map_runTrace => 'Exécuter la traçage de chemin';

  @override
  String get map_runTraceWithReturnPath => 'Revenir sur le même chemin.';

  @override
  String get map_removeLast => 'Supprimer le dernier';

  @override
  String get map_pathTraceCancelled => 'Traçage de chemin annulé';

  @override
  String get time_justNow => 'Maintenant';

  @override
  String time_minutesAgo(int minutes) {
    return '$minutes minutes auparavant';
  }

  @override
  String time_hoursAgo(int hours) {
    return '${hours}h auparavant';
  }

  @override
  String time_daysAgo(int days) {
    return '$days jours avant';
  }

  @override
  String get time_hour => 'heure';

  @override
  String get time_hours => 'heures';

  @override
  String get time_day => 'jour';

  @override
  String get time_days => 'jours';

  @override
  String get time_week => 'semaine';

  @override
  String get time_weeks => 'semaines';

  @override
  String get time_month => 'mois';

  @override
  String get time_months => 'mois';

  @override
  String get time_minutes => 'minutes';

  @override
  String get time_allTime => 'Tout le temps';

  @override
  String get dialog_disconnect => 'Déconnecter';

  @override
  String get dialog_disconnectConfirm =>
      'Êtes-vous sûr de vouloir vous déconnecter de cet appareil ?';

  @override
  String get login_repeaterLogin => 'Connexion au répéteur';

  @override
  String get login_roomLogin => 'Connexion Room Server';

  @override
  String get login_password => 'Mot de passe';

  @override
  String get login_enterPassword => 'Entrez votre mot de passe';

  @override
  String get login_savePassword => 'Sauvegarder le mot de passe';

  @override
  String get login_autoLogin => 'Connexion automatique';

  @override
  String get login_autoLoggingIn =>
      'Connexion avec le mot de passe enregistré…';

  @override
  String get login_cancelAutoLogin => 'Annuler la connexion automatique';

  @override
  String get login_savePasswordSubtitle =>
      'Le mot de passe sera stocké en toute sécurité sur cet appareil.';

  @override
  String get login_repeaterDescription =>
      'Entrez le mot de passe du répéteur pour accéder aux paramètres et à l\'état.';

  @override
  String get login_roomDescription =>
      'Entrez le mot de passe de la pièce pour accéder aux paramètres et à l\'état.';

  @override
  String get login_login => 'Connexion';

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
    return 'Essayer $current/$max';
  }

  @override
  String repeater_loggingIn(int current, int max) {
    return 'Connexion… $current/$max';
  }

  @override
  String get repeater_loggedIn => 'Connecté';

  @override
  String get repeater_noAnswer => 'Pas de réponse';

  @override
  String login_failed(String error) {
    return 'Connexion échouée : $error';
  }

  @override
  String get login_failedMessage =>
      'Connexion échouée. Soit le mot de passe est incorrect, soit le relais est injoignable.';

  @override
  String get common_reload => 'Recharger';

  @override
  String get common_clear => 'Effacer';

  @override
  String get path_hexPrefixInstructions =>
      'Entrez les préfixes hexadécimaux de 2 caractères pour chaque saut, séparés par des virgules.';

  @override
  String get path_hexPrefixExample =>
      'Exemple : A1,F2,3C (chaque nœud utilise le premier octet de sa clé publique).';

  @override
  String get path_helperMaxHops =>
      'Max 64 sauts. Chaque préfixe fait 2 caractères hexadécimaux (1 octet)';

  @override
  String get repeater_management => 'Gestion des répéteurs';

  @override
  String get room_management => 'Administrattion Room Server';

  @override
  String get repeater_guest => 'Informations sur les répéteurs';

  @override
  String get repeater_readOnly => 'Informations sur le répéteur, lecture seule';

  @override
  String get room_guest => 'Informations sur le serveur';

  @override
  String get repeater_managementTools => 'Outils de Gestion';

  @override
  String get repeater_guestTools => 'Outils pour les invités';

  @override
  String get repeater_status => 'État';

  @override
  String get repeater_statusSubtitle =>
      'Afficher l\'état, les statistiques et les voisins du répéteur';

  @override
  String get repeater_telemetry => 'Télémetrie';

  @override
  String get repeater_telemetrySubtitle =>
      'Afficher la télémétrie des capteurs et les statistiques du système';

  @override
  String get repeater_cli => 'CLI';

  @override
  String get repeater_cliSubtitle => 'Envoyer des commandes au répéteur';

  @override
  String get repeater_neighbors => 'Voisins';

  @override
  String get repeater_neighborsSubtitle => 'Afficher les voisins de saut nuls.';

  @override
  String get repeater_settings => 'Paramètres';

  @override
  String get repeater_settingsSubtitle =>
      'Configurer les paramètres du répéteur';

  @override
  String get repeater_clockSyncAfterLogin =>
      'Synchronisation de l\'horloge après la connexion';

  @override
  String get repeater_clockSyncAfterLoginSubtitle =>
      'Envoyer automatiquement une notification \"synchronisation de l\'heure\" après une connexion réussie.';

  @override
  String get repeater_statusTitle => 'État du répéteur';

  @override
  String get repeater_refresh => 'Rafraîchir';

  @override
  String get repeater_statusRequestTimeout =>
      'Demande de statut délai dépassé.';

  @override
  String repeater_errorLoadingStatus(String error) {
    return 'Erreur lors du chargement du statut : $error';
  }

  @override
  String get repeater_systemInformation => 'Informations Système';

  @override
  String get repeater_battery => 'Batterie';

  @override
  String get repeater_clockAtLogin => 'Horloge (au démarrage)';

  @override
  String get repeater_uptime => 'Disponibilité';

  @override
  String get repeater_queueLength => 'Longueur de la file d\'attente';

  @override
  String get repeater_debugFlags => 'Marqueurs de débogage';

  @override
  String get repeater_radioStatistics => 'Statistiques Radio';

  @override
  String get repeater_lastRssi => 'Dernier RSSI';

  @override
  String get repeater_lastSnr => 'Dernier SNR';

  @override
  String get repeater_noiseFloor => 'Niveau de Bruit';

  @override
  String get repeater_txAirtime => 'TX Airtime';

  @override
  String get repeater_rxAirtime => 'RX Airtime';

  @override
  String get repeater_packetStatistics => 'Statistiques des paquets';

  @override
  String get repeater_sent => 'Envoyé';

  @override
  String get repeater_received => 'Reçu';

  @override
  String get repeater_duplicates => 'Doublons';

  @override
  String repeater_daysHoursMinsSecs(
    int days,
    int hours,
    int minutes,
    int seconds,
  ) {
    return '$days jours ${hours}h ${minutes}m ${seconds}s';
  }

  @override
  String repeater_packetTxTotal(int total, String flood, String direct) {
    return 'Total : $total, Tout le réseau : $flood, Direct : $direct';
  }

  @override
  String repeater_packetRxTotal(int total, String flood, String direct) {
    return 'Total : $total, Tout le réseau : $flood, Direct : $direct';
  }

  @override
  String repeater_duplicatesFloodDirect(String flood, String direct) {
    return 'Tout le réseau : $flood, Direct : $direct';
  }

  @override
  String repeater_duplicatesTotal(int total) {
    return 'Total : $total';
  }

  @override
  String get repeater_settingsTitle => 'Paramètres du répéteur';

  @override
  String get repeater_basicSettings => 'Paramètres de base';

  @override
  String get repeater_repeaterName => 'Nom du répéteur';

  @override
  String get repeater_repeaterNameHelper => 'Afficher le nom de ce répéteur';

  @override
  String get repeater_ownerInfo => 'Infos du propriétaire';

  @override
  String get repeater_ownerInfoHelper => 'Qui le gère et comment le joindre';

  @override
  String get repeater_ownerInfoUnsupported =>
      'Nécessite le firmware 1.12 ou plus récent';

  @override
  String get repeater_adminPassword => 'Mot de passe Administrateur';

  @override
  String get repeater_adminPasswordHelper => 'Mot de passe d\'accès complet';

  @override
  String get repeater_guestPassword => 'Mot de passe invité';

  @override
  String get repeater_guestPasswordHelper =>
      'Accès en lecture seule avec mot de passe';

  @override
  String get repeater_guestPasswordHelperRoom =>
      'Les membres se connectent et publient avec ce mot de passe';

  @override
  String get repeater_radioSettings => 'Paramètres Radio';

  @override
  String get repeater_frequencyMhz => 'Fréquence (MHz)';

  @override
  String get repeater_frequencyHelper => '300-2500 MHz';

  @override
  String get repeater_txPower => 'TX Puissance';

  @override
  String get repeater_txPowerHelper => '-9 – 30 dBm';

  @override
  String get repeater_bandwidth => 'Bande passante';

  @override
  String get repeater_spreadingFactor => 'Facteur de répartition (SF)';

  @override
  String get repeater_codingRate => 'Taux de codage (CR)';

  @override
  String get repeater_locationSettings => 'Paramètres de localisation';

  @override
  String get repeater_latitude => 'Latitude';

  @override
  String get repeater_latitudeHelper =>
      'Degrés décimaux (par exemple, 37.7749)';

  @override
  String get repeater_longitude => 'Longitude';

  @override
  String get repeater_longitudeHelper =>
      'Degrés décimaux (par exemple, -122,4194)';

  @override
  String get repeater_setOnMap => 'Set on map';

  @override
  String get repeater_setOnMapHint => 'Tap the map where the repeater is.';

  @override
  String get repeater_features => 'Fonctionnalités';

  @override
  String get repeater_packetForwarding => 'Mode répéteur';

  @override
  String get repeater_packetForwardingSubtitle =>
      'Activer le répéteur pour transmettre des paquets';

  @override
  String get repeater_guestAccess => 'Accès Invité';

  @override
  String get repeater_guestAccessSubtitle =>
      'Autoriser l\'accès invité en lecture seule';

  @override
  String get repeater_privacyMode => 'Mode de confidentialité';

  @override
  String get repeater_privacyModeSubtitle =>
      'Cacher le nom/l\'emplacement dans les annonces';

  @override
  String get repeater_advertisementSettings => 'Paramètres d\'annonces';

  @override
  String get repeater_localAdvertInterval =>
      'Intervalle des annonces Locale (0 saut)';

  @override
  String repeater_localAdvertIntervalMinutes(int minutes) {
    return '$minutes minutes';
  }

  @override
  String get repeater_floodAdvertInterval =>
      'Intervalle des annonces à tout le réseau (flood)';

  @override
  String repeater_floodAdvertIntervalHours(int hours) {
    return '$hours heures';
  }

  @override
  String get repeater_encryptedAdvertInterval =>
      'Intervalle d\'annonces cryptées';

  @override
  String get repeater_dangerZone => 'Zone dangereuse';

  @override
  String get repeater_rebootRepeater => 'Redémarrer Répéteur';

  @override
  String get repeater_rebootRepeaterSubtitle =>
      'Réinitialiser l\'appareil répéteur';

  @override
  String get repeater_rebootRepeaterConfirm =>
      'Êtes-vous sûr de vouloir redémarrer ce répéteur ?';

  @override
  String get repeater_radioChangeTitle => 'Modifier les réglages radio ?';

  @override
  String get repeater_radioChangeBody =>
      'Ils s\'appliquent au redémarrage du répéteur. Ensuite, cette radio ne le joint qu\'avec les mêmes réglages.';

  @override
  String get repeater_regenerateIdentityKey => 'Ré générer la clé d\'identité';

  @override
  String get repeater_regenerateIdentityKeySubtitle =>
      'Générer une nouvelle paire de clés publique/privée';

  @override
  String get repeater_regenerateIdentityKeyConfirm =>
      'Cela générera une nouvelle identité pour le répéteur. Continuer ?';

  @override
  String get repeater_eraseFileSystem => 'Supprimer le système de fichiers';

  @override
  String get repeater_eraseFileSystemSubtitle =>
      'Formater le système de fichiers du répéteur';

  @override
  String get repeater_eraseFileSystemConfirm =>
      'AVERTISSEMENT : Cela effacera toutes les données du répéteur. Cela ne peut pas être annulé !';

  @override
  String get repeater_eraseSerialOnly =>
      'Erase n\'est disponible que via la console série.';

  @override
  String repeater_commandSent(String command) {
    return 'Commande envoyée : $command';
  }

  @override
  String repeater_errorSendingCommand(String error) {
    return 'Erreur lors de l\'envoi de la commande : $error';
  }

  @override
  String get repeater_confirm => 'Confirmer';

  @override
  String get repeater_settingsSaved =>
      'Les paramètres ont été enregistrés avec succès.';

  @override
  String repeater_errorSavingSettings(String error) {
    return 'Erreur lors de la sauvegarde des paramètres : $error';
  }

  @override
  String get repeater_refreshBasicSettings =>
      'Rafraîchir les paramètres de base';

  @override
  String get repeater_refreshRadioSettings => 'Rafraîchir les paramètres Radio';

  @override
  String get repeater_refreshTxPower => 'Rafraîchir la tension TX';

  @override
  String get repeater_refreshLocationSettings =>
      'Rafraîchir les paramètres de localisation';

  @override
  String get repeater_refreshPacketForwarding =>
      'Rafraîchir le routage des paquets';

  @override
  String get repeater_refreshGuestAccess => 'Rafraîchir l\'accès invité';

  @override
  String get repeater_refreshPrivacyMode =>
      'Rafraîchir le Mode Confidentialité';

  @override
  String get repeater_refreshAdvertisementSettings =>
      'Rafraîchir les Paramètres des annonces';

  @override
  String repeater_refreshed(String label) {
    return '$label rafraîchi';
  }

  @override
  String repeater_errorRefreshing(String label) {
    return 'Erreur lors du rafraîchissement de $label';
  }

  @override
  String get repeater_cliTitle => 'Répéteur CLI';

  @override
  String get repeater_debugNextCommand => 'Déboguer Prochaine Commande';

  @override
  String get repeater_commandHelp => 'Aide';

  @override
  String get repeater_clearHistory => 'Effacer l\'historique';

  @override
  String get repeater_noCommandsSent =>
      'Aucune commande n\'a encore été envoyée.';

  @override
  String get repeater_typeCommandOrUseQuick =>
      'Saisissez une commande ci-dessous ou utilisez les commandes rapides';

  @override
  String get repeater_enterCommandHint => 'Entrer la commande...';

  @override
  String get repeater_previousCommand => 'Commande précédente';

  @override
  String get repeater_nextCommand => 'Prochaine commande';

  @override
  String get repeater_enterCommandFirst => 'Entrez d\'abord une commande';

  @override
  String get repeater_cliCommandFrameTitle => 'Frame de commande CLI';

  @override
  String repeater_cliCommandError(String error) {
    return 'Erreur : $error';
  }

  @override
  String get repeater_cliQuickGetName => 'Obtenir le nom';

  @override
  String get repeater_cliQuickGetRadio => 'Obtenir la Radio';

  @override
  String get repeater_cliQuickGetTx => 'Obtenir TX';

  @override
  String get repeater_cliQuickNeighbors => 'Voisins';

  @override
  String get repeater_cliQuickVersion => 'Version';

  @override
  String get repeater_cliQuickAdvertise => 'Publier';

  @override
  String get repeater_cliQuickClock => 'Horloge';

  @override
  String get repeater_cliQuickClockSync => 'Synchronisation de l\'horloge';

  @override
  String get repeater_cliQuickDiscovery => 'Découvrir les voisins';

  @override
  String get repeater_cliQuickRepeatOn => 'Activer le relais';

  @override
  String get repeater_cliQuickRepeatOff => 'Désactiver le relais';

  @override
  String get repeater_cliHelpAdvert => 'Envoie un paquet d\'annonce';

  @override
  String get repeater_cliHelpReboot =>
      'Redémarre l\'appareil. (Note, vous risquez d\'obtenir \'Timeout\' ce qui est normal)';

  @override
  String get repeater_cliHelpClock =>
      'Affiche l\'heure actuelle par l\'horloge de chaque appareil.';

  @override
  String get repeater_cliHelpPassword =>
      'Définit un nouveau mot de passe administrateur pour l\'appareil.';

  @override
  String get repeater_cliHelpVersion =>
      'Affiche la version du périphérique et la date de construction du micrologiciel.';

  @override
  String get repeater_cliHelpClearStats =>
      'Réinitialise divers compteurs de statistiques à zéro.';

  @override
  String get repeater_cliHelpSetAf => 'Définit le facteur de temps d\'air.';

  @override
  String get repeater_cliHelpSetRepeat =>
      'Active ou désactive le rôle du répéteur pour ce nœud.';

  @override
  String get repeater_cliHelpSetAllowReadOnly =>
      '(Room server) Si \"activé\", alors un mot de passe vide permettra la connexion, mais ne permettra pas de publier dans la pièce. (lecture seule uniquement)';

  @override
  String get repeater_cliHelpSetFloodMax =>
      'Définit le nombre maximal de sauts pour les paquets de balayage entrants (si >= max, le paquet n\'est pas acheminé).';

  @override
  String get repeater_cliHelpSetIntThresh =>
      'Définit le seuil d\'interférence (en dB). La valeur par défaut est de 14. Définir sur 0 désactive la détection des interférences de canal.';

  @override
  String get repeater_cliHelpSetAgcResetInterval =>
      'Définit l\'intervalle pour réinitialiser le contrôleur de gain automatique. Mettez à 0 pour désactiver.';

  @override
  String get repeater_cliHelpSetMultiAcks =>
      'Active ou désactive la fonctionnalité « double ACKs ».';

  @override
  String get repeater_cliHelpSetAdvertInterval =>
      'Définit l\'intervalle entre chaque émission d\'une annonce locale (sans relais). Définir sur 0 pour désactiver.';

  @override
  String get repeater_cliHelpSetFloodAdvertInterval =>
      'Définit l\'intervalle du minuteur en heures pour envoyer un paquet d\'annonce massive. Définir sur 0 pour désactiver.';

  @override
  String get repeater_cliHelpSetGuestPassword =>
      'Définit/met à jour le mot de passe de l\'invité. (pour les répéteurs, les connexions d\'invités peuvent envoyer la requête \"Get Stats\")';

  @override
  String get repeater_cliHelpSetName => 'Définit le nom de l\'annonce.';

  @override
  String get repeater_cliHelpSetLat =>
      'Définit la latitude de la carte des annonces. (degrés décimaux)';

  @override
  String get repeater_cliHelpSetLon =>
      'Définit la longitude de la carte de l\'annonce. (degrés décimaux)';

  @override
  String get repeater_cliHelpSetRadio =>
      'Définit complètement de nouveaux paramètres de radio et les enregistre dans les préférences. Nécessite une commande \"redémarrage\" pour les appliquer.';

  @override
  String get repeater_cliHelpSetRxDelay =>
      'Paramètres (expérimental) de base pour appliquer un léger délai aux paquets reçus, en fonction de la force du signal/score. Définir sur 0 pour désactiver.';

  @override
  String get repeater_cliHelpSetTxDelay =>
      'Définit un facteur multiplié par le temps de fonctionnement en mode vers tout le réseau (flood) pour un paquet et avec un système de slot aléatoire, afin de retarder son envoi (pour diminuer la probabilité de collisions).';

  @override
  String get repeater_cliHelpSetDirectTxDelay =>
      'Identique à txdelay, mais pour appliquer un délai aléatoire au transfert des paquets en mode direct.';

  @override
  String get repeater_cliHelpSetBridgeEnabled => 'Activer/Désactiver le pont.';

  @override
  String get repeater_cliHelpSetBridgeDelay =>
      'Définir le délai avant de renvoyer les paquets.';

  @override
  String get repeater_cliHelpSetBridgeSource =>
      'Choisissez si le pont retransmettra les paquets reçus ou les paquets transmis.';

  @override
  String get repeater_cliHelpSetBridgeBaud =>
      'Définir la vitesse de communication série pour les ponts Rs232.';

  @override
  String get repeater_cliHelpSetBridgeSecret =>
      'Définir le secret du pont pour les ponts espnow.';

  @override
  String get repeater_cliHelpSetAdcMultiplier =>
      'Définit un facteur personnalisé pour ajuster la tension de la batterie signalée (uniquement pris en charge sur certains cartes).';

  @override
  String get repeater_cliHelpTempRadio =>
      'Définit des paramètres radio temporaires pour le nombre de minutes donné, puis revient aux paramètres radio d\'origine. (ne sauvegarde pas dans les préférences).';

  @override
  String get repeater_cliHelpSetPerm =>
      'Modifie l’ACL. Supprime l’entrée correspondante (par préfixe de clé publique) si \"permissions\" est égal à zéro. Ajoute une nouvelle entrée si la clé publique hexadécimale a une longueur complète et n’est pas actuellement dans l’ACL. Met à jour l’entrée en fonction du préfixe de clé publique. Les bits de permission varient en fonction du rôle du firmware, mais les 2 bits inférieurs sont : 0 (Invité), 1 (Lecture seule), 2 (Lecture/écriture), 3 (Administrateur).';

  @override
  String get repeater_cliHelpGetBridgeType =>
      'Obtenir le type de pont : aucun, rs232, espnow';

  @override
  String get repeater_cliHelpLogStart =>
      'Démarre l\'enregistrement des paquets dans le système de fichiers.';

  @override
  String get repeater_cliHelpLogStop =>
      'Arrêter de journaliser les paquets vers le système de fichiers.';

  @override
  String get repeater_cliHelpLogErase =>
      'Supprime les journaux de paquets du système de fichiers.';

  @override
  String get repeater_cliHelpNeighbors =>
      'Affiche une liste d\'autres nœuds répéteurs entendus via des annonces sans relais. Chaque ligne est id-préfixe-hexadécimal:timestamp:snr-fois-4';

  @override
  String get repeater_cliHelpNeighborRemove =>
      'Supprime la première entrée correspondante (par préfixe de clé publique (hexadécimal)) de la liste des voisins.';

  @override
  String get repeater_cliHelpRegionLoad =>
      'REMARQUE : il s\'agit d\'une invocation multi-commande spéciale. Chaque commande subséquente est un nom de région (indenté avec des espaces pour indiquer la hiérarchie parent, avec un minimum d\'un espace). Terminé par l\'envoi d\'une ligne vide/commande.';

  @override
  String get repeater_cliHelpRegionGet =>
      'Recherche la région avec le préfixe de nom donné (ou \"\" pour l\'étendue globale). Répond avec \"-> nom-de-région (nom-parent) \'F\'\"';

  @override
  String get repeater_cliHelpRegionPut =>
      'Ajoute ou met à jour une définition de région avec le nom donné.';

  @override
  String get repeater_cliHelpRegionRemove =>
      'Supprime une définition de région avec le nom donné.';

  @override
  String get repeater_cliHelpRegionAllowf =>
      'Définit les autorisations de \"Flot\" pour la région donnée. (\'\' pour la portée globale/héritée)';

  @override
  String get repeater_cliHelpRegionDenyf =>
      'Supprime l\'autorisation \'F\'lood\' pour la région donnée. (NOTE : à ce stade, il n\'est pas conseillé de l\'utiliser sur l\'étendue globale/héritée !! )';

  @override
  String get repeater_cliHelpRegionHome =>
      'Répond avec la région \'maison\' actuelle. (Note appliquée nulle part pour l\'instant, réservée à une utilisation future)';

  @override
  String get repeater_cliHelpRegionHomeSet => 'Définit la région \'maison\'.';

  @override
  String get repeater_cliHelpRegionSave =>
      'Conserve la liste/la carte des régions dans le stockage.';

  @override
  String get repeater_cliHelpGps =>
      'Affiche l’état du GPS. Lorsque le GPS est éteint, il répond uniquement « éteint », si allumé, il répond avec « allumé », l’état, la correction, le nombre de satellites.';

  @override
  String get repeater_cliHelpGpsOnOff => 'Activer/désactiver le GPS.';

  @override
  String get repeater_cliHelpGpsSync =>
      'Synchronise l\'heure du nœud avec l\'horloge GPS.';

  @override
  String get repeater_cliHelpGpsSetLoc =>
      'Définit la position du nœud aux coordonnées GPS et enregistre les préférences.';

  @override
  String get repeater_cliHelpGpsAdvert =>
      'Donne la configuration de l\'annonce de la localisation du nœud :\n- none : ne pas inclure la localisation dans les annonces\n- share : partager la localisation GPS (du SensorManager)\n- prefs : annoncer la localisation stockée dans les préférences';

  @override
  String get repeater_cliHelpGpsAdvertSet =>
      'Définit la configuration de l\'annonce de localisation.';

  @override
  String get repeater_cliHelpIntro =>
      'Appuyez sur une commande pour la mettre dans la zone de saisie, puis remplacez les parties entre accolades. Appuyez sur un bouton get pour lire ce paramètre. Voici les commandes du firmware 1.18 ; un firmware plus ancien ne les a pas forcément toutes.';

  @override
  String get repeater_cliSectionRadio => 'Radio';

  @override
  String get repeater_cliSectionPower => 'Alimentation';

  @override
  String get repeater_cliSectionRegions => 'Régions';

  @override
  String get repeater_cliSectionSensors => 'Capteurs';

  @override
  String get repeater_cliSectionRoom => 'Room Server';

  @override
  String get repeater_cliHelpAdvertZeroHop =>
      'Envoie une annonce que seules les radios à portée directe entendent. Les répéteurs ne la relaient pas.';

  @override
  String get repeater_cliHelpClockSync =>
      'Règle l\'horloge de l\'appareil sur l\'heure de votre téléphone. L\'horloge ne peut qu\'avancer.';

  @override
  String get repeater_cliHelpTime =>
      'Règle l\'horloge sur une heure Unix en secondes. L\'horloge ne peut qu\'avancer.';

  @override
  String get repeater_cliHelpBoard =>
      'Affiche le fabricant et le modèle de la carte.';

  @override
  String get repeater_cliHelpGetRole =>
      'Affiche le rôle du firmware, par exemple répéteur ou Room Server.';

  @override
  String get repeater_cliHelpGetPublicKey =>
      'Affiche la clé publique de l\'appareil.';

  @override
  String get repeater_cliHelpClkReboot =>
      'Ramène l\'horloge à mai 2024 et redémarre. À utiliser quand l\'horloge est en avance, puis lancez clock sync.';

  @override
  String get repeater_cliHelpPowerOff =>
      'Éteint l\'appareil jusqu\'à ce qu\'on appuie sur son bouton ou qu\'on coupe puis rétablisse son alimentation. shutdown fait de même.';

  @override
  String get repeater_cliHelpStartOta =>
      'Lance une mise à jour du firmware sans fil, sur les cartes qui la prennent en charge. La réponse indique comment se connecter.';

  @override
  String get repeater_cliHelpRoomPost =>
      'Publie un message dans la room au nom du Room Server lui-même.';

  @override
  String get repeater_cliHelpGetFreq => 'Affiche la fréquence radio en MHz.';

  @override
  String get repeater_cliHelpSetTxPower =>
      'Définit la puissance d\'émission LoRa en dBm. Appliqué immédiatement.';

  @override
  String get repeater_cliHelpSetDutyCycle =>
      'Définit la part du temps pendant laquelle la radio peut émettre, en pourcentage. C\'est le facteur de temps d\'air dans une autre unité.';

  @override
  String get repeater_cliHelpSetCad =>
      'Active ou désactive la détection d\'activité sur le canal : la radio écoute les autres signaux LoRa avant d\'émettre.';

  @override
  String get repeater_cliHelpSetRxGain =>
      'Active ou désactive le gain de réception renforcé, sur les radios qui l\'ont.';

  @override
  String get repeater_cliHelpSetExtraSf =>
      'Radios LR2021 uniquement : écoute aussi jusqu\'à trois facteurs de répartition (SF) de plus.';

  @override
  String get repeater_cliHelpSetOwnerInfo =>
      'Définit les informations sur le propriétaire que l\'appareil donne avec son nom et sa version quand on les lui demande. Utilisez | pour un retour à la ligne.';

  @override
  String get repeater_cliHelpSetFloodMaxUnscoped =>
      'Comme flood.max, mais pour les paquets envoyés à tout le réseau sans région.';

  @override
  String get repeater_cliHelpSetFloodMaxAdvert =>
      'Comme flood.max, mais pour les annonces. La valeur par défaut est 8.';

  @override
  String get repeater_cliHelpSetLoopDetect =>
      'Définit avec quelle rigueur le répéteur rejette les paquets envoyés à tout le réseau qui tournent en boucle. La valeur par défaut est minimal.';

  @override
  String get repeater_cliHelpSetPathHashMode =>
      'Définit combien d\'octets chaque saut ajoute au chemin d\'un paquet : 0 pour 1 octet, 1 pour 2 octets, 2 pour 3 octets.';

  @override
  String get repeater_cliHelpSetPrvKey =>
      'Remplace l\'identité de l\'appareil par cette clé privée. Redémarrez pour l\'appliquer. L\'ancienne identité est perdue, sauf si vous avez enregistré sa clé.';

  @override
  String get repeater_cliHelpPower =>
      'Affiche la tension de la batterie, et si une alimentation externe (USB, solaire ou autre) est branchée.';

  @override
  String get repeater_cliHelpPowerSaving =>
      'Indique si l\'économie d\'énergie est activée.';

  @override
  String get repeater_cliHelpPowerSavingSet =>
      'Active ou désactive l\'économie d\'énergie. Les cartes nRF52 commencent à économiser tout de suite, les cartes ESP32 après 2 minutes.';

  @override
  String get repeater_cliHelpGetPwrmgtSupport =>
      'Indique si la carte a une gestion de l\'alimentation.';

  @override
  String get repeater_cliHelpGetPwrmgtSource =>
      'Indique si l\'appareil fonctionne sur une alimentation externe ou sur sa batterie.';

  @override
  String get repeater_cliHelpGetPwrmgtBootReason =>
      'Indique pourquoi l\'appareil a démarré et pourquoi il s\'est éteint, la dernière fois.';

  @override
  String get repeater_cliHelpGetPwrmgtBootMv =>
      'Affiche la tension de la batterie au dernier démarrage de l\'appareil.';

  @override
  String get repeater_cliHelpGetBootloaderVer =>
      'Affiche la version du bootloader, sur les cartes nRF52.';

  @override
  String get repeater_cliHelpDiscoverNeighbors =>
      'Demande aux répéteurs proches de répondre, pour remplir la liste des voisins.';

  @override
  String get repeater_cliHelpRegions =>
      'Liste les régions et celles qui sont répétées (F).';

  @override
  String get repeater_cliHelpRegionDef =>
      'Ajoute des régions en une seule commande : chaque nom se place sous le précédent. Écrivez name|parent pour placer plutôt le nom suivant sous ce parent.';

  @override
  String get repeater_cliHelpRegionList =>
      'Liste les régions qui sont répétées (allowed) ou non (denied).';

  @override
  String get repeater_cliHelpRegionDefault =>
      'Affiche la région par défaut : celle dans laquelle partent les paquets que cet appareil envoie lui-même à tout le réseau.';

  @override
  String get repeater_cliHelpRegionDefaultSet =>
      'Définit la région par défaut, ou <null> pour aucune. Un nouveau nom est ajouté comme région. Enregistré immédiatement.';

  @override
  String get repeater_cliHelpGpsDiag =>
      'Affiche des détails sur le GPS pour trouver les problèmes.';

  @override
  String get repeater_cliHelpSensorList =>
      'Liste les paramètres des capteurs de la carte. Ajoutez un nombre pour commencer plus bas dans la liste.';

  @override
  String get repeater_cliHelpSensorGet => 'Affiche un paramètre de capteur.';

  @override
  String get repeater_cliHelpSensorSet => 'Modifie un paramètre de capteur.';

  @override
  String get repeater_cliHelpSetBridgeChannel =>
      'Définit le canal Wi-Fi des ponts ESP-NOW.';

  @override
  String get repeater_commandsListTitle => 'Liste des commandes';

  @override
  String get repeater_commandsListNote =>
      'NOTE : pour les diverses commandes « set »..., il existe également une commande « get »...';

  @override
  String get repeater_general => 'Général';

  @override
  String get repeater_settingsCategory => 'Paramètres';

  @override
  String get repeater_bridge => 'Pont';

  @override
  String get repeater_logging => 'Journalisation';

  @override
  String get repeater_neighborsRepeaterOnly => 'Voisins (Uniquement répéteur)';

  @override
  String get repeater_regionNote =>
      'Les commandes de région ont été introduites pour gérer les définitions et les autorisations des régions.';

  @override
  String get repeater_gpsManagement => 'Gestion GPS';

  @override
  String get repeater_gpsNote =>
      'La commande GPS a été introduite pour gérer les sujets liés à la localisation.';

  @override
  String get telemetry_requestTimeout => 'Demande de télémétrie expirée.';

  @override
  String telemetry_errorLoading(String error) {
    return 'Erreur lors du chargement de la télémétrie : $error';
  }

  @override
  String get telemetry_noData => 'Aucune donnée de télémétrie disponible.';

  @override
  String telemetry_updated(String time) {
    return 'Mis à jour $time';
  }

  @override
  String get telemetry_thisRepeater => 'Ce répéteur';

  @override
  String telemetry_sensor(int channel) {
    return 'Capteur $channel';
  }

  @override
  String get telemetry_humidityLabel => 'Humidité';

  @override
  String get telemetry_pressureLabel => 'Pression';

  @override
  String get telemetry_lightLabel => 'Luminosité';

  @override
  String get telemetry_batteryLabel => 'Batterie';

  @override
  String get telemetry_voltageLabel => 'Tension';

  @override
  String get telemetry_mcuTemperatureLabel => 'Température du MCU';

  @override
  String get telemetry_temperatureLabel => 'Température';

  @override
  String get telemetry_currentLabel => 'Actuellement';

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
  String get neighbors_receivedData => 'Données des voisins reçues';

  @override
  String get neighbors_requestTimedOut => 'Les voisins demandent un délai.';

  @override
  String neighbors_errorLoading(String error) {
    return 'Erreur lors du chargement des voisins : $error';
  }

  @override
  String get neighbors_repeatersNeighbors => 'Répéteurs Voisins';

  @override
  String get neighbors_noData =>
      'Aucune donnée concernant les voisins disponible.';

  @override
  String neighbors_unknownContact(String pubkey) {
    return 'Clé publique inconnue $pubkey';
  }

  @override
  String neighbors_heardAgo(String time) {
    return 'Écouté : $time auparavant';
  }

  @override
  String get channelPath_title => 'Chemin de paquet';

  @override
  String get channelPath_viewMap => 'Afficher la carte';

  @override
  String get channelPath_otherObservedPaths => 'Autres chemins observés';

  @override
  String get channelPath_repeaterHops => 'Sauts du répéteur';

  @override
  String get channelPath_noHopDetails =>
      'Les détails de l\'envoi ne sont pas fournis pour ce paquet.';

  @override
  String get channelPath_messageDetails => 'Détails du message';

  @override
  String get channelPath_senderLabel => 'Expéditeur';

  @override
  String get channelPath_timeLabel => 'Temps';

  @override
  String get channelPath_repeatsLabel => 'Répétitions';

  @override
  String channelPath_pathLabel(int index) {
    return 'Chemin $index';
  }

  @override
  String get channelPath_observedLabel => 'Observé';

  @override
  String channelPath_observedPathTitle(int index, String hops) {
    return 'Chemin observé $index • $hops';
  }

  @override
  String get channelPath_noLocationData => 'Aucune donnée de localisation';

  @override
  String get channelPath_unknownPath => 'Inconnu';

  @override
  String get channelPath_floodPath => 'Tout le réseau';

  @override
  String get channelPath_directPath => 'Afficher';

  @override
  String chat_meshTraxBytesLeft(int count) {
    return '$count restants';
  }

  @override
  String get chat_meshTraxTooLong =>
      'Trop long pour MeshTrax : part en message standard';

  @override
  String get chat_standardMode => 'Standard';

  @override
  String get chat_switchToStandard =>
      'Envoyer des messages standard à ce contact';

  @override
  String get chat_switchToMeshTrax =>
      'Envoyer des messages MeshTrax à ce contact';

  @override
  String get chat_sentStandard => 'Message standard';

  @override
  String channelPath_pickedUpOnItsWay(String hops) {
    return 'Capté en chemin, il restait : $hops';
  }

  @override
  String channelPath_observedZeroOf(int total) {
    return '0 de $total sauts';
  }

  @override
  String channelPath_observedSomeOf(int observed, int total) {
    return '$observed sur $total sauts';
  }

  @override
  String get channelPath_mapTitle => 'Carte du chemin';

  @override
  String get channelPath_noRepeaterLocations =>
      'Aucune position de répéteur disponible pour ce chemin.';

  @override
  String channelPath_primaryPath(int index) {
    return 'Chemin $index (Principal)';
  }

  @override
  String get channelPath_pathLabelTitle => 'Chemin';

  @override
  String get channelPath_observedPathHeader => 'Chemin observé';

  @override
  String channelPath_selectedPathLabel(String label, String prefixes) {
    return '$label • $prefixes';
  }

  @override
  String get channelPath_noHopDetailsAvailable =>
      'Aucun détail de saut disponible pour ce paquet.';

  @override
  String get channelPath_unknownRepeater => 'Répéteur Inconnu';

  @override
  String get community_title => 'Communauté';

  @override
  String get community_create => 'Créer une Communauté';

  @override
  String get community_createDesc =>
      'Créer une nouvelle communauté et la partager via QR code.';

  @override
  String get community_join => 'Rejoindre';

  @override
  String get community_joinTitle => 'Rejoindre la communauté';

  @override
  String community_joinConfirmation(String name) {
    return 'Souhaitez-vous rejoindre la communauté \"$name\" ?';
  }

  @override
  String get community_scanQr => 'Scanner un QR code de communauté';

  @override
  String get community_scanInstructions =>
      'Pointez l\'appareil photo vers un QR code de communauté.';

  @override
  String get community_showQr => 'Afficher le QR Code';

  @override
  String get community_publicChannel => 'Communauté Publique';

  @override
  String get community_hashtagChannel => 'Hashtag Communauté';

  @override
  String get community_name => 'Nom de la communauté';

  @override
  String get community_enterName => 'Entrez le nom de la communauté';

  @override
  String community_created(String name) {
    return 'Communauté \"$name\" créée';
  }

  @override
  String community_joined(String name) {
    return 'Rejoint la communauté \"$name\"';
  }

  @override
  String get community_qrTitle => 'Partager Communauté';

  @override
  String community_qrInstructions(String name) {
    return 'Scanner ce QR code pour rejoindre $name';
  }

  @override
  String get community_hashtagPrivacyHint =>
      'Les canaux hashtag de la communauté ne sont accessibles qu\'aux membres de la communauté';

  @override
  String get community_invalidQrCode => 'QR code de communauté non valide';

  @override
  String get community_alreadyMember => 'Déjà membre';

  @override
  String community_alreadyMemberMessage(String name) {
    return 'Vous êtes déjà membre de \"$name\".';
  }

  @override
  String get community_addPublicChannel =>
      'Ajouter un Canal Public de la Communauté';

  @override
  String get community_addPublicChannelHint =>
      'Ajouter automatiquement le canal public pour cette communauté';

  @override
  String get community_noCommunities =>
      'Aucun groupe n\'a été rejoint pour le moment.';

  @override
  String get community_scanOrCreate =>
      'Scanner un QR code ou créer une communauté pour commencer';

  @override
  String get community_manageCommunities => 'Gérer les Communautés';

  @override
  String get community_delete => 'Quitter la communauté';

  @override
  String community_deleteConfirm(String name) {
    return 'Quitter \"$name\" ?';
  }

  @override
  String community_deleteChannelsWarning(int count) {
    return 'Cela supprimera également $count canal/canaux et leurs messages.';
  }

  @override
  String community_deleted(String name) {
    return 'Communauté \"$name\" quittée';
  }

  @override
  String get community_regenerateSecret => 'Régénérer le secret';

  @override
  String community_regenerateSecretConfirm(String name) {
    return 'Régénérer la clé secrète pour \"$name\" ? Tous les membres devront scanner le nouveau QR code pour continuer à communiquer.';
  }

  @override
  String get community_regenerate => 'Régénérer';

  @override
  String community_secretRegenerated(String name) {
    return 'Mot de passe secret régénéré pour \"$name\"';
  }

  @override
  String get community_updateSecret => 'Mettre à jour le secret';

  @override
  String community_secretUpdated(String name) {
    return 'Modification secrète mise à jour pour \"$name\"';
  }

  @override
  String community_scanToUpdateSecret(String name) {
    return 'Scanner le nouveau QR code pour mettre à jour le mot de passe pour \"$name\"';
  }

  @override
  String get community_addHashtagChannel => 'Ajouter un Hashtag Communauté';

  @override
  String get community_addHashtagChannelDesc =>
      'Ajouter un canal hashtag pour cette communauté';

  @override
  String get community_selectCommunity => 'Sélectionner Communauté';

  @override
  String get community_regularHashtag => 'Hashtag régulier';

  @override
  String get community_regularHashtagDesc =>
      'Hashtag public (tout le monde peut rejoindre)';

  @override
  String get community_communityHashtag => 'Hashtag de la communauté';

  @override
  String get community_communityHashtagDesc =>
      'Exclusif aux membres de la communauté';

  @override
  String community_forCommunity(String name) {
    return 'Pour $name';
  }

  @override
  String get listFilter_tooltip => 'Filtrer et trier';

  @override
  String get listFilter_sortBy => 'Trier par';

  @override
  String get listFilter_latestMessages => 'Derniers messages';

  @override
  String get listFilter_heardRecently => 'Écoute récemment';

  @override
  String get listFilter_az => 'A à Z';

  @override
  String get listFilter_filters => 'Filtres';

  @override
  String get listFilter_source => 'Source';

  @override
  String get listFilter_saved => 'Enregistrés';

  @override
  String get listFilter_discovered => 'Découverts';

  @override
  String get listFilter_all => 'Tout';

  @override
  String get listFilter_favorites => 'Préférences';

  @override
  String get listFilter_addToFavorites => 'Ajouter à mes favoris';

  @override
  String get listFilter_removeFromFavorites => 'Supprimer des favoris';

  @override
  String get listFilter_users => 'Utilisateurs';

  @override
  String get listFilter_repeaters => 'Répéteurs';

  @override
  String get listFilter_roomServers => 'Room servers';

  @override
  String get listFilter_unreadOnly => 'Messages non lus seulement';

  @override
  String get listFilter_newGroup => 'Nouveau groupe';

  @override
  String get pathTrace_you => 'Vous';

  @override
  String get pathTrace_failed => 'Traçage du chemin échoué.';

  @override
  String get pathTrace_notAvailable => 'Tracé de chemin non disponible.';

  @override
  String get pathTrace_refreshTooltip => 'Actualiser Path Trace';

  @override
  String get pathTrace_someHopsNoLocation =>
      'Un ou plusieurs des sauts manquent d\'une localisation !';

  @override
  String get pathTrace_clearTooltip => 'Effacer le chemin';

  @override
  String get pathTrace_tapDestination => 'Appuyez sur le répéteur à atteindre.';

  @override
  String get pathTrace_pathfinderPicked =>
      'Pathfinder a choisi le chemin. Appuyez sur Tracer pour le tester.';

  @override
  String get pathTrace_pickWay =>
      'Appuyez sur les répéteurs ou saisissez-les, dans l\'ordre.';

  @override
  String get pathTrace_pickNext =>
      'Appuyez sur le répéteur suivant ou saisissez-le, ou appuyez sur Tracer.';

  @override
  String pathTrace_noWayToPick(String name) {
    return 'Pathfinder ne connaît encore aucun chemin vers $name. Appuyez sur les répéteurs ou saisissez-les, dans l\'ordre.';
  }

  @override
  String get pathTrace_to => 'Vers';

  @override
  String get pathTrace_out => 'Aller';

  @override
  String get pathTrace_back => 'Retour';

  @override
  String get pathTrace_backIsGuess =>
      'Le même chemin au retour : aucun chemin de retour n\'est encore connu.';

  @override
  String pathTrace_pathfinderWay(int n) {
    return 'Chemin $n de Pathfinder';
  }

  @override
  String pathTrace_likely(int percent) {
    return '$percent % de chances';
  }

  @override
  String pathTrace_outByWay(int n, int count) {
    return 'Aller par le chemin $n sur $count';
  }

  @override
  String pathTrace_backByWay(int n, int count) {
    return 'Retour par le chemin $n sur $count';
  }

  @override
  String get pathTrace_otherWays => 'Autres chemins';

  @override
  String get pathTrace_trace => 'Tracer';

  @override
  String get pathTrace_chooseMyself => 'Choisir le chemin moi-même';

  @override
  String get pathTrace_letPathfinder => 'Laisser Pathfinder choisir';

  @override
  String pathTrace_noWayShort(String name) {
    return 'Pathfinder ne connaît encore aucun chemin vers $name.';
  }

  @override
  String customPath_to(String name) {
    return 'Vers $name';
  }

  @override
  String customPath_full(int n) {
    return 'Un chemin contient au plus $n répéteurs.';
  }

  @override
  String get repeaterBox_label => 'Ajouter par code ou nom';

  @override
  String repeaterBox_codeLength(int chars) {
    return 'Chaque code fait $chars caractères.';
  }

  @override
  String get repeaterBox_noSuchName => 'Aucun répéteur ne porte ce nom.';

  @override
  String repeaterBox_codeUnknown(String code) {
    return 'Aucun contact n\'a $code. + l\'ajoute quand même.';
  }

  @override
  String get pathTrace_backSameWay => 'Revenir par le même chemin';

  @override
  String get pathTrace_levelStrong => 'Fort';

  @override
  String get pathTrace_levelGood => 'Bon';

  @override
  String get pathTrace_levelFair => 'Moyen';

  @override
  String get pathTrace_levelWeak => 'Faible';

  @override
  String get pathTrace_levelVeryWeak => 'Mauvais';

  @override
  String get pathTrace_waiting => 'Envoyé. En attente de son retour.';

  @override
  String get pathTrace_notSent => 'Non envoyé';

  @override
  String get pathTrace_showOnMap => 'Voir sur la carte';

  @override
  String get repeaterPing_pinging => 'Ping en cours…';

  @override
  String get repeaterPing_again => 'Relancer le ping';

  @override
  String pathTrace_notSentWidth(int width) {
    return 'Un traçage nécessite des codes de répéteur de 1 ou 2 octets. Ce chemin est écrit en codes de $width octets.';
  }

  @override
  String get pathTrace_notSentRefused =>
      'La radio n\'a pas accepté le traçage.';

  @override
  String get pathTrace_notSentOffline => 'Pas connecté à la radio.';

  @override
  String get pathTrace_tracing => 'Traçage…';

  @override
  String pathTrace_tryOf(int n, int total) {
    return 'Essai $n sur $total';
  }

  @override
  String get pathTrace_tryingAgain => 'Nouvel essai';

  @override
  String get pathTrace_noAnswerSoFar =>
      'Pas encore de réponse. Chaque répéteur n\'envoie un traçage qu\'une fois, donc un seul moment chargé suffit à le perdre.';

  @override
  String get pathTrace_reached => 'Atteint';

  @override
  String get pathTrace_noAnswer => 'Pas de réponse';

  @override
  String pathTrace_tookFirstTry(String seconds) {
    return '$seconds s · premier essai';
  }

  @override
  String pathTrace_tookTry(String seconds, int n) {
    return '$seconds s · essai $n';
  }

  @override
  String get pathTrace_cameLate => 'Il est revenu après l\'abandon des essais.';

  @override
  String pathTrace_triesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n essais',
      one: '$n essai',
    );
    return '$_temp0';
  }

  @override
  String get pathTrace_thereAndBack => 'Aller-retour.';

  @override
  String pathTrace_weakestLink(String from, String to) {
    return 'Le lien le plus faible va de $from à $to.';
  }

  @override
  String get pathTrace_didNotComeBack => 'Le traçage n\'est pas revenu.';

  @override
  String get pathTrace_didNotComeBackEither =>
      'Le traçage n\'est pas revenu, même par le deuxième meilleur chemin de Pathfinder.';

  @override
  String get pathTrace_again => 'Tracer à nouveau';

  @override
  String get pathTrace_changeWay => 'Changer de chemin';

  @override
  String get contacts_pathTrace => 'Traçage de chemin';

  @override
  String get contacts_ping => 'Ping';

  @override
  String get contacts_showOnMap => 'Voir sur la carte';

  @override
  String get contacts_repeaterPathTrace => 'Tracer le chemin vers le répéteur';

  @override
  String get contacts_repeaterPing => 'Pinguer le répéteur';

  @override
  String get contacts_roomPathTrace => 'Traçage du chemin vers le room server';

  @override
  String get contacts_roomPing => 'Pinguer le room server';

  @override
  String get contacts_chatTraceRoute => 'Tracer le chemin';

  @override
  String contacts_pathTraceTo(String name) {
    return 'Tracer l\'itinéraire vers $name';
  }

  @override
  String get contacts_clipboardEmpty => 'Le presse-papiers est vide.';

  @override
  String get contacts_invalidAdvertFormat => 'Données de contact non valides';

  @override
  String get contacts_contactImported => 'Le contact a été importé.';

  @override
  String get contacts_contactImportFailed =>
      'Échec de l\'importation du contact.';

  @override
  String contacts_alreadyInContacts(String name) {
    return '$name est déjà dans vos contacts.';
  }

  @override
  String get contacts_zeroHopAdvert => 'Annonce Zero saut';

  @override
  String get contacts_floodAdvert => 'Annonce à tout le réseau';

  @override
  String get contacts_copyAdvertToClipboard =>
      'Copier l\'annonce dans le presse-papiers';

  @override
  String get contacts_addContactFromClipboard =>
      'Ajouter un contact depuis le presse-papiers';

  @override
  String get contacts_ShareContactZeroHop => 'Partager un contact par annonce';

  @override
  String get contacts_shareByAdvertFailed =>
      'La radio n\'a pas pu partager ce contact. Elle doit d\'abord entendre son annonce.';

  @override
  String get contacts_zeroHopContactAdvertSent =>
      'Envoyer un contact par annonce.';

  @override
  String get contacts_zeroHopContactAdvertFailed =>
      'Échec de l\'envoi du contact.';

  @override
  String get contacts_contactAdvertCopyFailed =>
      'La copie de l\'annonce vers le presse-papiers a échoué.';

  @override
  String get contacts_addContact => 'Ajouter un contact';

  @override
  String get notification_activityTitle => 'Activité MeshCore';

  @override
  String notification_messagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'messages',
      one: 'message',
    );
    return '$count $_temp0';
  }

  @override
  String notification_channelMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'messages de canal',
      one: 'message de canal',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newNodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nouveaux nœuds',
      one: 'nouveau nœud',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newTypeDiscovered(String contactType) {
    return 'Nouveau $contactType découvert';
  }

  @override
  String get notification_receivedNewMessage => 'Nouveau message reçu';

  @override
  String get settings_gpxExportRepeaters =>
      'Exporter les répéteurs / room servers au format GPX';

  @override
  String get settings_gpxExportRepeatersSubtitle =>
      'Exporte les répéteurs / roomserver avec une localisation vers un fichier GPX.';

  @override
  String get settings_gpxExportContacts =>
      'Exporter les compagnons au format GPX';

  @override
  String get settings_gpxExportContactsSubtitle =>
      'Exporte les compagnons avec un emplacement vers un fichier GPX.';

  @override
  String get settings_gpxExportAll =>
      'Exporter tous les contacts au format GPX';

  @override
  String get settings_gpxExportAllSubtitle =>
      'Exporte tous les contacts avec une localisation vers un fichier GPX.';

  @override
  String get settings_gpxExportSuccess => 'Fichier GPX exporté avec succès.';

  @override
  String get settings_gpxExportNoContacts => 'Aucun contact à exporter.';

  @override
  String get settings_gpxExportNotAvailable =>
      'Non pris en charge sur votre appareil/Système d\'exploitation';

  @override
  String get settings_gpxExportError =>
      'Une erreur s\'est produite lors de l\'exportation.';

  @override
  String get settings_gpxExportRepeatersRoom =>
      'Emplacements des répéteurs et room servers';

  @override
  String get settings_gpxExportChat => 'Emplacements des compagnons';

  @override
  String get settings_gpxExportAllContacts =>
      'Tous les emplacements des contacts';

  @override
  String get settings_gpxExportShareText =>
      'Données de carte exportées à partir de MeshTrax';

  @override
  String get settings_gpxExportShareSubject =>
      'MeshTrax exporter les données de carte GPX';

  @override
  String get snrIndicator_nearByRepeaters => 'Répéteurs à proximité';

  @override
  String get channelLoad_title => 'Charge du canal sur cette radio';

  @override
  String get channelLoad_measuring => 'Mesure en cours, environ 2 minutes...';

  @override
  String channelLoad_figure(int busy, int errors) {
    return '$busy% occupé · $errors% d\'erreurs';
  }

  @override
  String channelLoad_minutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get nearbyHelp_tooltip => 'À propos de cette liste';

  @override
  String get nearbyHelp_intro =>
      'Les répéteurs que votre radio entend directement, et ceux d\'entre eux qui peuvent vous entendre. Vos messages entrent dans le réseau par l\'un d\'eux.';

  @override
  String get nearbyHelp_discoverHead => 'Discover';

  @override
  String get nearbyHelp_discover =>
      'Demande à chaque répéteur à portée de répondre. Ceux qui répondent vous entendent en ce moment. Un répéteur répond au plus 4 fois toutes les 2 minutes.';

  @override
  String get nearbyHelp_listHead => 'La liste';

  @override
  String get nearbyHelp_answered =>
      'A répondu à la dernière requête Discover : il vous entend.';

  @override
  String get nearbyHelp_answeredBefore =>
      'A répondu à une requête Discover précédente, pas à la dernière.';

  @override
  String get nearbyHelp_heardOnly =>
      'Seulement entendu : votre radio l\'entend, mais il n\'a pas répondu.';

  @override
  String get nearbyHelp_shared =>
      'Entendu par un code court que partagent plusieurs contacts. Le nom en italique est le plus proche d\'entre eux. Appuyez sur la ligne pour les voir tous.';

  @override
  String get nearbyHelp_location => 'Sa position est connue.';

  @override
  String get nearbyHelp_regions =>
      'Les régions qu\'il répète, demandées après une requête Discover que vous lancez.';

  @override
  String get nearbyHelp_up =>
      'Montant : comment il vous a entendu. SNR en dB, plus c\'est élevé, mieux c\'est.';

  @override
  String get nearbyHelp_down =>
      'Descendant : comment vous l\'entendez. SNR en dB, plus c\'est élevé, mieux c\'est.';

  @override
  String get nearbyHelp_tap => 'Appuyez sur un répéteur pour vous y connecter.';

  @override
  String get channelLoad_helpTitle => 'Charge du canal';

  @override
  String get channelLoad_helpBusy =>
      '« Occupé », c\'est la part du temps où cette radio entend le canal utilisé.';

  @override
  String get channelLoad_helpTick =>
      'La barre montre les 5 dernières minutes. Le trait qui la traverse montre la dernière heure.';

  @override
  String get channelLoad_helpLimit =>
      'Les radios d\'un réseau maillé ne parlent pas chacune à leur tour, donc les paquets entrent en collision bien avant que le canal soit plein. Au-delà de 25% le réseau ralentit. Au-delà de 40% beaucoup de messages sont perdus.';

  @override
  String get channelLoad_helpErrors =>
      'Les erreurs sont des paquets que cette radio a entendus sans pouvoir les lire, surtout à cause de collisions ou de signaux faibles.';

  @override
  String get channelLoad_helpHere =>
      'Tout ceci est vu depuis votre propre radio, là où elle se trouve. L\'emplacement compte : déplacez-la et la liste comme la charge changent. Un répéteur sur une colline entend une plus grande partie du réseau et peut être bien plus occupé.';

  @override
  String get snrIndicator_lastSeen => 'Dernière fois vu';

  @override
  String get contactsSettings_title => 'Paramètres des contacts';

  @override
  String get contactsSettings_autoAddTitle => 'Découverte automatique';

  @override
  String get contactsSettings_otherTitle =>
      'Autres paramètres liés aux contacts';

  @override
  String get contactsSettings_autoAddUsersTitle =>
      'Ajouter automatiquement les utilisateurs';

  @override
  String get contactsSettings_autoAddUsersSubtitle =>
      'Autoriser le compagnon à ajouter automatiquement les utilisateurs découverts';

  @override
  String get contactsSettings_autoAddRepeatersTitle =>
      'Ajouter automatiquement les répéteurs';

  @override
  String get contactsSettings_autoAddRepeatersSubtitle =>
      'Autoriser le compagnon à ajouter automatiquement les répéteurs découverts';

  @override
  String get contactsSettings_autoAddRoomServersTitle =>
      'Ajouter automatiquement les room servers';

  @override
  String get contactsSettings_autoAddRoomServersSubtitle =>
      'Autoriser le compagnon à ajouter automatiquement les room servers découverts';

  @override
  String get contactsSettings_autoAddSensorsTitle =>
      'Ajouter automatiquement les capteurs';

  @override
  String get contactsSettings_autoAddSensorsSubtitle =>
      'Autoriser le compagnon à ajouter automatiquement les capteurs découverts.';

  @override
  String get contactsSettings_overwriteOldestTitle => 'Écraser le plus ancien';

  @override
  String get contactsSettings_overwriteOldestSubtitle =>
      'Lorsque la liste de contacts est pleine, le contact le plus ancien non favori sera remplacé.';

  @override
  String get discoveredContacts_Title => 'Contacts découverts';

  @override
  String get discoveredContacts_noMatching => 'Aucun contact correspondant';

  @override
  String get listFilter_searchHint => 'Rechercher...';

  @override
  String get discoveredContacts_searchHint =>
      'Rechercher des contacts découverts';

  @override
  String get discoveredContacts_contactAdded => 'Contact ajouté';

  @override
  String get discoveredContacts_addContact => 'Ajouter un contact';

  @override
  String get discoveredContacts_deleteContact => 'Supprimer le contact';

  @override
  String get discoveredContacts_deleteContactAll =>
      'Supprimer des contacts découverts';

  @override
  String get discoveredContacts_deleteContactAllContent =>
      'Êtes-vous sûr de vouloir supprimer tous les contacts découverts ?';

  @override
  String get chat_sendCooldown =>
      'Veuillez patienter un instant avant de réessayer.';

  @override
  String get chat_notConnected =>
      'Non connecté à une radio. Message non envoyé.';

  @override
  String get appSettings_jumpToOldestUnread =>
      'Accéder au message le plus ancien non lu';

  @override
  String get appSettings_jumpToOldestUnreadSubtitle =>
      'Lorsque vous ouvrez une conversation contenant des messages non lus, faites défiler la page jusqu\'au premier message non lu, plutôt que jusqu\'au dernier.';

  @override
  String get appSettings_languageHu => 'Hongrois';

  @override
  String get appSettings_languageJa => 'Japonais';

  @override
  String get appSettings_languageKo => 'Coréen';

  @override
  String get radioStats_screenTitle => 'Statistiques de radio';

  @override
  String get radioStats_notConnected =>
      'Connectez-vous à un appareil pour visualiser les statistiques de la radio.';

  @override
  String get radioStats_firmwareTooOld =>
      'Les statistiques radio nécessitent un firmware compatible v8 ou une version ultérieure.';

  @override
  String get radioStats_waiting => 'En attente des données…';

  @override
  String radioStats_noiseFloor(int noiseDbm) {
    return 'Niveau de bruit : $noiseDbm dBm';
  }

  @override
  String radioStats_lastRssi(int rssiDbm) {
    return 'Dernier RSSI : $rssiDbm dBm';
  }

  @override
  String radioStats_lastSnr(String snr) {
    return 'Dernier SNR : $snr dB';
  }

  @override
  String radioStats_txAir(int seconds) {
    return 'Temps d\'antenne à la télévision du Texas (total) : $seconds s';
  }

  @override
  String radioStats_rxAir(int seconds) {
    return 'Temps d\'utilisation de l\'appareil RX (total) : $seconds s';
  }

  @override
  String get radioStats_chartCaption =>
      'Niveau de bruit (dBm) sur les échantillons récents.';

  @override
  String radioStats_stripNoise(int noiseDbm) {
    return 'Niveau de bruit : $noiseDbm dBm';
  }

  @override
  String get radioStats_stripWaiting =>
      'Récupération des statistiques de la radio…';

  @override
  String get radioStats_settingsTile => 'Statistiques de radio';

  @override
  String get radioStats_settingsSubtitle =>
      'Niveau de bruit, RSSI, rapport signal/bruit (SNR) et temps d\'antenne';

  @override
  String get translation_title => 'Traduction';

  @override
  String get translation_enableTitle => 'Activer la traduction';

  @override
  String get translation_enableSubtitle =>
      'Traduire les messages entrants et permettre la traduction avant l\'envoi.';

  @override
  String get translation_composerTitle => 'Traduire avant d\'envoyer';

  @override
  String get translation_composerSubtitle =>
      'Contrôle l\'état par défaut de l\'icône de traduction du composant.';

  @override
  String get translation_targetLanguage => 'Langue cible';

  @override
  String get translation_useAppLanguage =>
      'Utiliser la langue de l\'application';

  @override
  String get translation_downloadedModelLabel => 'Modèle téléchargé';

  @override
  String get translation_presetModelLabel => 'Modèle Hugging Face préconfiguré';

  @override
  String get translation_manualUrlLabel => 'URL du modèle manuel';

  @override
  String get translation_downloadModel => 'Télécharger le modèle';

  @override
  String get translation_downloading => 'Téléchargement...';

  @override
  String get translation_working => 'Au travail...';

  @override
  String get translation_stop => 'Arrêtez';

  @override
  String get translation_mergingChunks =>
      'Fusion des fragments téléchargés dans le fichier final...';

  @override
  String get translation_downloadedModels => 'Modèles téléchargés';

  @override
  String get translation_deleteModel => 'Supprimer le modèle';

  @override
  String get translation_modelDownloaded => 'Modèle de traduction téléchargé.';

  @override
  String get translation_downloadStopped =>
      'Le téléchargement a été interrompu.';

  @override
  String translation_downloadFailed(String error) {
    return 'Échec du téléchargement : $error';
  }

  @override
  String get translation_enterUrlFirst => 'Entrez d\'abord l\'URL du modèle.';

  @override
  String get scanner_linuxPairingShowPin => 'Afficher le code PIN';

  @override
  String get scanner_linuxPairingHidePin => 'Masquer le code PIN';

  @override
  String get scanner_linuxPairingPinTitle =>
      'Code PIN pour la connexion Bluetooth';

  @override
  String scanner_linuxPairingPinPrompt(String deviceName) {
    return 'Entrez le code PIN pour $deviceName (laissez vide si nécessaire).';
  }

  @override
  String get translation_messageTranslation => 'Traduction du message';

  @override
  String get translation_translateBeforeSending => 'Traduire avant d\'envoyer';

  @override
  String get translation_composerEnabledHint =>
      'Les messages seront traduits avant d\'être envoyés.';

  @override
  String get translation_composerDisabledHint =>
      'Envoyez des messages dans la langue originale, telle que vous l\'avez tapée.';

  @override
  String translation_translateTo(String language) {
    return 'Traduire en $language';
  }

  @override
  String get translation_translationOptions => 'Options de traduction';

  @override
  String get translation_systemLanguage => 'Langue du système';

  @override
  String get routing_title => 'Routage';

  @override
  String routing_route(String route) {
    return 'Chemin enregistré : $route';
  }

  @override
  String get routing_noRoute =>
      'aucun pour l\'instant — le prochain message part vers tout le réseau et en apprend un';

  @override
  String get routing_noRoutePathfinder => 'aucun pour l\'instant';

  @override
  String get routing_auto => 'Automatique';

  @override
  String get routing_autoSubtitle =>
      'Utiliser le chemin enregistré dans la radio. Recommandé.';

  @override
  String get routing_pathfinderOn =>
      'Pathfinder activé : essaie d\'abord les itinéraires appris';

  @override
  String get routing_flood => 'Toujours vers tout le réseau';

  @override
  String get routing_floodSubtitle =>
      'Chaque message est envoyé à tout le réseau';

  @override
  String get routing_custom => 'Chemin personnalisé';

  @override
  String get routing_customSubtitle => 'Choisissez vous-même les répéteurs';

  @override
  String get routing_forget => 'Réinitialiser le chemin';

  @override
  String get routing_forgetDone =>
      'Chemin réinitialisé. Le prochain message part vers tout le réseau et en apprend un nouveau.';

  @override
  String get routing_forgetDonePathfinder => 'Chemin réinitialisé.';

  @override
  String get routing_pathfinder => 'Ce que sait Pathfinder';

  @override
  String get routing_pathfinderSubtitle =>
      'Répéteurs qui vous entendent et qui entendent ce contact, et itinéraires appris à l\'aller et au retour';

  @override
  String get path_direct => 'Direct — sans répéteur';

  @override
  String get path_directSubtitle =>
      'Seulement si le contact entend directement cette radio';

  @override
  String get chat_kindFlood => 'tout le réseau';

  @override
  String get chat_kindDirect => 'direct';

  @override
  String chat_kindRoute(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sauts',
      one: 'saut',
    );
    return 'itinéraire ($count $_temp0)';
  }

  @override
  String get chat_statusQueued => 'En file d\'attente';

  @override
  String get chat_channelNoSign => 'Envoyé · aucun signe de qui l\'a reçu';

  @override
  String chat_sentByItsClock(String time) {
    return 'envoyé $time selon l\'horloge de l\'expéditeur';
  }

  @override
  String chat_narrowHashNotice(String name) {
    return 'La radio de $name envoie des codes de répéteur courts (1 octet). Pathfinder ne peut pas apprendre d\'itinéraires vers ce contact tant que sa radio n\'utilise pas des codes de 2 octets.';
  }

  @override
  String chat_statusSending(String kind) {
    return 'Envoi · $kind';
  }

  @override
  String chat_statusRetrying(int attempt, int max, String kind) {
    return 'Nouvel essai · $kind · tentative $attempt sur $max';
  }

  @override
  String chat_statusDelivered(String kind, String secs) {
    return 'Reçu · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredAttempt(int attempt, String kind, String secs) {
    return 'Reçu à la tentative $attempt · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredLate(String kind, String secs) {
    return 'Reçu en retard · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredShort(String secs) {
    return 'Reçu · $secs s';
  }

  @override
  String chat_statusFailed(int attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: 'tentatives',
      one: 'tentative',
    );
    return 'Échec après $attempts $_temp0 · appuyez pour renvoyer';
  }

  @override
  String get chat_statusFailedShort => 'Échec · appuyez pour renvoyer';

  @override
  String get chat_resending => 'Renvoi en cours';

  @override
  String get pathfinderHelp_title => 'Ce que fait Pathfinder';

  @override
  String get pathfinderHelp_what =>
      'Votre radio mémorise un seul itinéraire vers chaque contact. Quand un message échoue sur cet itinéraire, MeshTrax l\'envoie à tout le réseau à la place. Pathfinder écoute tout ce que la radio entend : les annonces des répéteurs, les conversations des canaux, les messages des autres. Il en tire une carte des répéteurs qui s\'entendent entre eux, de ceux qui vous entendent et de ceux qui entendent chacun de vos contacts.';

  @override
  String get pathfinderHelp_how =>
      'Quand vous envoyez un message, Pathfinder essaie d\'abord son meilleur itinéraire, puis le suivant, et n\'envoie à tout le réseau qu\'en dernier recours. Une icône de chemin ambre signale un message envoyé par un itinéraire Pathfinder.';

  @override
  String get pathfinderHelp_learning =>
      'Il lui faut du temps. Une carte toute neuve ne sait rien : au début, vos messages sont donc envoyés à tout le réseau, jusqu\'à ce qu\'il apprenne un itinéraire. Après quelques heures d\'écoute au même endroit, il commence à proposer des itinéraires, et chaque remise ou échec lui en apprend davantage. N\'en attendez pas grand-chose le premier jour, ni à chaque fois que vous changez d\'endroit.';

  @override
  String get pathfinderHelp_discover =>
      'Quand il ne sait pas bien quels répéteurs vous entendent ici, Pathfinder envoie une courte requête Discover (au plus une toutes les 10 minutes, et seulement après l\'échec d\'un envoi) et, si la radio a un GPS, retient sur ce téléphone quels répéteurs vous ont entendu dans chaque zone d\'environ 500 m, jamais votre position exacte.';

  @override
  String get pathfinderHelp_off =>
      'Si vous désactivez Pathfinder, la radio achemine les messages exactement comme avant.';

  @override
  String get pathfinderHelp_dontShowAgain => 'Ne plus afficher';

  @override
  String get pathfinderHelp_ok => 'OK';

  @override
  String get settings_pathGraph => 'Pathfinder';

  @override
  String get settings_pathGraphSubtitle =>
      'Apprend des itinéraires à partir de tout ce que la radio entend et essaie d\'abord les meilleurs quand vous envoyez un message privé. Une icône de chemin ambre signale un message envoyé par un itinéraire Pathfinder.';

  @override
  String get map_routeAndTrace => 'Itinéraire et traçage';

  @override
  String get map_pathfinderTrace => 'Traçage aller-retour';

  @override
  String get map_pathfinderTraceSubtitle =>
      'Aller par le meilleur itinéraire de Pathfinder, retour par son meilleur itinéraire retour';

  @override
  String get map_routeBackMirrored =>
      'Aucun itinéraire retour connu pour l\'instant — retour par le même chemin';

  @override
  String get map_traceHelpTitle => 'Boutons du traçage de chemin';

  @override
  String get map_traceHelpCustom =>
      'Saisissez ou choisissez vous-même les répéteurs.';

  @override
  String get map_traceHelpRun =>
      'Envoie un traçage le long des répéteurs sélectionnés, en aller simple.';

  @override
  String get map_traceHelpThereAndBack => 'Aller-retour';

  @override
  String get map_traceHelpThereAndBackSubtitle =>
      'Envoie le traçage à l\'aller, puis au retour par les mêmes répéteurs en sens inverse.';

  @override
  String get map_traceHelpPathfinder =>
      'Pathfinder choisit le meilleur itinéraire passant par les deux derniers répéteurs sélectionnés, et le meilleur itinéraire de retour vers vous. Le résultat apprend à Pathfinder quels liens fonctionnent vraiment. Il faut deux répéteurs sélectionnés.';

  @override
  String get map_traceHelpRemoveLast => 'Retire le dernier répéteur du chemin.';

  @override
  String get map_traceHelpCancel =>
      'Arrête la construction du traçage. Affiché avant toute sélection de répéteur.';

  @override
  String get chat_resendingByRoute => 'Renvoi via l\'itinéraire défini';

  @override
  String get room_mute => 'Désactiver les notifications de la room';

  @override
  String get room_unmute => 'Réactiver les notifications de la room';

  @override
  String get room_roleAdmin => 'admin';

  @override
  String get room_roleMember => 'membre';

  @override
  String get room_roleReadOnly => 'lecture seule';

  @override
  String room_clockOff(int minutes) {
    return 'L\'horloge de la room décale d\'environ $minutes min — les heures des messages peuvent être fausses';
  }

  @override
  String get room_fixClock => 'Régler l\'horloge';

  @override
  String get room_clockSyncSent =>
      'Synchronisation de l\'horloge envoyée à la room';

  @override
  String get room_readOnlyNotice =>
      'Lecture seule : la room n\'a pas accepté votre mot de passe, vos messages n\'atteindront pas les autres membres.';

  @override
  String get room_postAnnouncement => 'Publier une annonce';

  @override
  String get room_postAnnouncementSubtitle =>
      'Envoyer un message au nom de la room à tous les membres';

  @override
  String get room_announcementSent => 'Annonce publiée';

  @override
  String get room_announcementFailed => 'Échec de la publication de l\'annonce';

  @override
  String get room_users => 'Utilisateurs de la room';

  @override
  String get room_usersSubtitle => 'Voir les admins et définir les rôles';

  @override
  String get room_usersAdminsNote =>
      'La room ne liste que ses admins. Les membres utilisant le mot de passe de la room n\'apparaissent pas.';

  @override
  String get room_usersLoadFailed =>
      'Impossible de charger la liste des admins';

  @override
  String get room_setUserRole => 'Définir le rôle';

  @override
  String get room_removeAccess => 'Retirer l\'accès';

  @override
  String get room_removeOnlyUnknown =>
      'Cet utilisateur n\'est pas dans vos contacts : il peut seulement être retiré, pas modifié.';

  @override
  String get room_roleUpdated => 'Rôle mis à jour';

  @override
  String get room_roleUpdateFailed => 'Échec du changement de rôle';

  @override
  String get room_postsStored => 'Messages stockés';

  @override
  String get room_postsDelivered => 'Messages distribués';

  @override
  String get room_reloadPosts => 'Recharger les messages récents';

  @override
  String get room_reloadPostsExplain =>
      'Demande à la room de renvoyer ses messages récents (elle en garde jusqu\'à 32). Le mot de passe de la room sera demandé. Vos messages existants sont conservés.';

  @override
  String get room_reloadFailed =>
      'Impossible de réinitialiser la room sur la radio';

  @override
  String get companionCli_title => 'Ligne de commande';

  @override
  String get companionCli_settingsSubtitle =>
      'Saisir des commandes texte pour cette radio';

  @override
  String get companionCli_rebooting => 'Redémarrage de la radio…';

  @override
  String get companionCli_cancelled => 'Annulé';

  @override
  String get companionCli_poweringOff => 'Extinction de la radio…';

  @override
  String get companionCli_noReply => 'Pas de réponse de la radio. Réessayez.';

  @override
  String get companionCli_powerOffTitle => 'Éteindre la radio ?';

  @override
  String get companionCli_powerOffBody =>
      'Elle reste éteinte jusqu\'à ce que vous appuyiez sur son bouton ou la branchiez.';

  @override
  String get companionCli_powerOff => 'Éteindre';

  @override
  String get companionCli_quickBoard => 'Carte';

  @override
  String get companionCli_quickWifiStatus => 'État WiFi';

  @override
  String get companionCli_quickWifiAddress => 'Adresse WiFi';

  @override
  String get companionCli_helpBoard =>
      'Affiche le fabricant et le modèle de la carte.';

  @override
  String get companionCli_helpReboot => 'Redémarre la radio.';

  @override
  String get companionCli_helpPowerOff => 'Éteint la radio.';

  @override
  String get companionCli_helpSetPin =>
      'Définit le code PIN d\'appairage Bluetooth. Appliqué après un redémarrage.';

  @override
  String get companionCli_helpSetTzOffset =>
      'Définit le nombre d\'heures ajoutées à l\'UTC pour l\'horloge de l\'écran de la radio (-12 à +14).';

  @override
  String get companionCli_helpSetTx =>
      'Définit la puissance d\'émission en dBm. Appliqué immédiatement.';

  @override
  String get companionCli_helpSetIntThresh =>
      'Définit le seuil d\'interférence en dB. 0 désactive la détection d\'interférences.';

  @override
  String get companionCli_helpSetCad =>
      'Écoute les autres radios avant d\'émettre (détection d\'activité sur le canal).';

  @override
  String get companionCli_helpSetRxGain =>
      'Gain de réception renforcé, sur les radios SX126x.';

  @override
  String get companionCli_helpSetPathHashMode =>
      'Octets par répéteur dans un itinéraire : 0 = 1 octet, 1 = 2 octets, 2 = 3 octets.';

  @override
  String get companionCli_helpWifiStatus =>
      'Indique si la radio est connectée au réseau WiFi.';

  @override
  String get companionCli_helpWifiIp =>
      'Affiche l\'adresse de la radio sur le réseau WiFi.';

  @override
  String get companionCli_helpWifiSsid =>
      'Définit le nom du réseau WiFi. Appliqué après un redémarrage.';

  @override
  String get companionCli_helpWifiPwd =>
      'Définit le mot de passe WiFi. Appliqué après un redémarrage.';

  @override
  String get companionCli_helpWifiEnabled =>
      'Active (1) ou désactive (0) le WiFi. Appliqué après un redémarrage.';

  @override
  String get companionCli_helpWifiClear =>
      'Oublie le réseau WiFi. Appliqué après un redémarrage.';

  @override
  String get companionCli_remoteNoReply =>
      'Pas de réponse. L\'autre radio doit avoir le firmware 1.18 ou plus récent, et vous autoriser à utiliser sa ligne de commande.';

  @override
  String get companionCli_remoteSentNoAnswer =>
      'Envoyé. Une radio ne répond pas à un redémarrage ni à une extinction.';

  @override
  String companionCli_blocked(String name, String command) {
    return '$name a tenté d\'utiliser la ligne de commande de votre radio : « $command ». Ce n\'était pas autorisé.';
  }

  @override
  String companionCli_blockedBody(String command) {
    return 'A tenté d\'utiliser la ligne de commande de votre radio : « $command ». Ce n\'était pas autorisé.';
  }

  @override
  String get contact_remoteCli => 'Autoriser la ligne de commande à distance';

  @override
  String get contact_remoteCliSubtitle =>
      'Permet à ce contact d\'exécuter des commandes sur votre radio';

  @override
  String contact_remoteCliWarningTitle(String name) {
    return 'Laisser $name contrôler votre radio ?';
  }

  @override
  String contact_remoteCliWarning(String name) {
    return '$name pourra modifier les paramètres de votre radio, lire votre mot de passe WiFi, renommer votre radio, la redémarrer ou l\'éteindre. N\'autorisez qu\'une personne en qui vous avez entièrement confiance.';
  }

  @override
  String get contact_remoteCliAllow => 'Autoriser';

  @override
  String get connection_secondApp =>
      'Une autre application est connectée à cette radio. Les messages et les paramètres risquent de se mélanger. Fermez l\'autre application.';

  @override
  String get wifi_title => 'WiFi';

  @override
  String get wifi_settingsSubtitle => 'Réseau, mot de passe et connexion';

  @override
  String get wifi_use => 'Utiliser le WiFi';

  @override
  String get wifi_networkName => 'Nom du réseau';

  @override
  String get wifi_password => 'Mot de passe';

  @override
  String get wifi_passwordUnchanged => 'Inchangé';

  @override
  String get wifi_showPassword => 'Afficher le mot de passe';

  @override
  String get wifi_nameMissing => 'Saisissez le nom du réseau';

  @override
  String get wifi_nameTooLong =>
      'Le nom du réseau est trop long (32 octets au maximum)';

  @override
  String get wifi_passwordTooLong =>
      'Le mot de passe est trop long (63 octets au maximum)';

  @override
  String get wifi_savedRestart =>
      'Enregistré. Les changements WiFi s\'appliquent après le redémarrage de la radio.';

  @override
  String get wifi_forget => 'Oublier le réseau';

  @override
  String get wifi_forgetConfirm =>
      'Oublier ce réseau WiFi ? La radio cessera d\'utiliser le WiFi après son redémarrage.';

  @override
  String wifi_notAccepted(String reply) {
    return 'La radio n\'a pas accepté : $reply';
  }

  @override
  String get wifi_noReply => 'Pas de réponse de la radio. Réessayez.';

  @override
  String get wifi_restartTitle => 'Redémarrer la radio ?';

  @override
  String get wifi_later => 'Plus tard';

  @override
  String get wifi_loadFailed =>
      'Impossible de lire les paramètres WiFi de la radio.';

  @override
  String wifi_connectedTo(String address) {
    return 'Connecté · $address';
  }

  @override
  String get wifi_notConnected => 'Non connecté au WiFi';

  @override
  String wifi_portNote(int port) {
    return 'Les applications du même réseau peuvent se connecter sur le port $port';
  }

  @override
  String get wifi_connectOverWifi => 'Se connecter via WiFi';

  @override
  String wifi_connectOverWifiBody(String address, int port) {
    return 'MeshTrax va se déconnecter de cette radio et ouvrir l\'écran TCP avec $address, port $port pré-remplis. Appuyez alors sur Connecter.';
  }

  @override
  String get wifi_noteRestart =>
      'Les changements s\'appliquent après le redémarrage de la radio.';

  @override
  String get wifi_noteSecurity =>
      'Toute personne sur votre réseau WiFi peut se connecter à la radio sur le port 5000. Aucun mot de passe n\'est demandé.';

  @override
  String get wifi_noteBattery =>
      'Le WiFi garde la radio éveillée : la batterie se vide plus vite.';

  @override
  String get wifi_noteWrongPassword =>
      'Si le mot de passe est faux, la radio réessaie toutes les quelques secondes. Le Bluetooth continue de fonctionner.';

  @override
  String get room_selfDemoteWarning =>
      'Vous modifiez votre propre accès. Si vous abandonnez votre rôle d\'admin, seule la console de la room peut le rétablir.';

  @override
  String get scanner_offlineMaps => 'Cartes hors ligne';

  @override
  String get appSettings_offlineMaps => 'Cartes hors ligne';

  @override
  String get appSettings_offlineMapsNone => 'Aucune téléchargée';

  @override
  String appSettings_offlineMapsRegions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count régions',
      one: '$count région',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsChartAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zones de cartes marines',
      one: '$count zone de cartes marines',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mises à jour disponibles',
      one: '$count mise à jour disponible',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_mapDownloadsWifiOnly =>
      'Télécharger en Wi‑Fi uniquement';

  @override
  String get appSettings_mapDownloadsWifiOnlySubtitle =>
      'Les téléchargements attendent le Wi‑Fi';

  @override
  String get offlineMaps_title => 'Cartes hors ligne';

  @override
  String get offlineMaps_tabMaps => 'Cartes';

  @override
  String get offlineMaps_tabCharts => 'Cartes marines';

  @override
  String get offlineMaps_chartsNotice => 'Pas pour la navigation · Pourquoi ?';

  @override
  String offlineMaps_chartsSuggested(String coast) {
    return 'Suggestion · $coast';
  }

  @override
  String get offlineMaps_chartsByCoast => 'Zones de cartes marines par côte';

  @override
  String offlineMaps_chartsCoastSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zones',
      one: '$count zone',
    );
    return '$_temp0 · $size';
  }

  @override
  String offlineMaps_chartsDownloadedCount(int count) {
    return 'Téléchargées : $count';
  }

  @override
  String offlineMaps_chartsSelectedCount(int count) {
    return 'Sélectionnées : $count';
  }

  @override
  String get offlineMaps_selectAll => 'Tout sélectionner';

  @override
  String get offlineMaps_clearSelection => 'Effacer';

  @override
  String offlineMaps_chartsAlsoIn(String coasts) {
    return 'Également dans $coasts';
  }

  @override
  String get offlineMaps_chartsNotAvailable => 'Pas encore disponible';

  @override
  String get offlineMaps_chartsHint =>
      'Les cartes marines NOAA se choisissent par côte, dans l\'onglet Cartes marines.';

  @override
  String offlineMaps_chartsName(String area) {
    return 'Cartes marines NOAA $area';
  }

  @override
  String offlineMaps_chartsAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zones',
      one: '$count zone',
    );
    return '$_temp0';
  }

  @override
  String get offlineMaps_tabDownloaded => 'Téléchargées';

  @override
  String get offlineMaps_refresh => 'Rechercher de nouvelles cartes';

  @override
  String get offlineMaps_loading => 'Chargement des cartes disponibles…';

  @override
  String get offlineMaps_serverError =>
      'Impossible de joindre le serveur de cartes';

  @override
  String get offlineMaps_unavailable =>
      'Aucune carte disponible pour l\'instant';

  @override
  String get offlineMaps_unavailableHint => 'Revenez plus tard.';

  @override
  String get offlineMaps_chartsUnavailable =>
      'Aucune carte marine NOAA disponible pour l\'instant';

  @override
  String offlineMaps_cachedFrom(String date) {
    return 'Affichage de la liste du $date';
  }

  @override
  String get offlineMaps_needsNewerApp =>
      'Mettez à jour MeshTrax pour obtenir les cartes les plus récentes.';

  @override
  String get offlineMaps_world => 'Monde';

  @override
  String get offlineMaps_suggested => 'Suggestions';

  @override
  String get offlineMaps_regions => 'Régions';

  @override
  String offlineMaps_regionsIn(String name) {
    return 'Régions de $name';
  }

  @override
  String offlineMaps_inside(int count) {
    return '$count à l\'intérieur';
  }

  @override
  String offlineMaps_storageUsed(String size) {
    return '$size de cartes hors ligne sur cet appareil';
  }

  @override
  String offlineMaps_storageUsedCard(String size) {
    return '$size de cartes hors ligne sur la carte SD';
  }

  @override
  String get offlineMaps_storeOn => 'Stocker les cartes sur';

  @override
  String get offlineMaps_storeOnCard => 'Carte SD';

  @override
  String get offlineMaps_storeOnPhone => 'Ce téléphone';

  @override
  String offlineMaps_spaceFree(String size) {
    return '$size libres';
  }

  @override
  String get offlineMaps_cardNotIn => 'Pas dans le téléphone';

  @override
  String offlineMaps_moveToCardProgress(String done, String total) {
    return 'Déplacement des cartes vers la carte SD : $done sur $total';
  }

  @override
  String offlineMaps_moveToPhoneProgress(String done, String total) {
    return 'Déplacement des cartes vers ce téléphone : $done sur $total';
  }

  @override
  String get offlineMaps_moveCopied =>
      'Les cartes sont copiées. Fermez MeshTrax et rouvrez-le pour terminer leur déplacement.';

  @override
  String get offlineMaps_moveWaiting =>
      'Les cartes sont copiées. Pour terminer leur déplacement, laissez les téléchargements de cartes se terminer ou annulez-les, puis fermez MeshTrax et rouvrez-le.';

  @override
  String get offlineMaps_moveReopen =>
      'Fermez MeshTrax et rouvrez-le pour stocker les cartes sur ce téléphone.';

  @override
  String offlineMaps_moveNoRoom(String needed, String free) {
    return 'Pas assez de place pour déplacer les cartes : $needed nécessaires, $free libres.';
  }

  @override
  String offlineMaps_downloadNoRoom(String needed, String free) {
    return 'Pas assez de place pour télécharger : $needed nécessaires, $free libres.';
  }

  @override
  String offlineMaps_moveFailed(String error) {
    return 'Le déplacement des cartes s\'est arrêté : $error';
  }

  @override
  String get offlineMaps_cardOut =>
      'La carte SD avec vos cartes n\'est pas dans le téléphone. Remettez-la et rouvrez MeshTrax, ou stockez les cartes sur ce téléphone.';

  @override
  String get offlineMaps_cardTakenOut =>
      'La carte SD avec vos cartes a été retirée. Remettez-la, puis fermez MeshTrax et rouvrez-le.';

  @override
  String get offlineMaps_cardBack =>
      'La carte SD est de retour. Fermez MeshTrax et rouvrez-le pour utiliser ses cartes.';

  @override
  String get offlineMaps_downloadsWaitCard =>
      'Les téléchargements attendent : la carte SD avec vos cartes est retirée.';

  @override
  String offlineMaps_updates(int count) {
    return 'Mises à jour ($count)';
  }

  @override
  String offlineMaps_updateAll(String size) {
    return 'Tout mettre à jour ($size)';
  }

  @override
  String get offlineMaps_downloading => 'Téléchargement';

  @override
  String get offlineMaps_update => 'Mettre à jour';

  @override
  String offlineMaps_downloadedOn(String date) {
    return 'Téléchargé le $date';
  }

  @override
  String get offlineMaps_updateAvailable => 'Mise à jour disponible';

  @override
  String get offlineMaps_otherFiles => 'Autres fichiers de carte';

  @override
  String get offlineMaps_emptyTitle => 'Pas encore de carte hors ligne';

  @override
  String get offlineMaps_emptyBody =>
      'Téléchargez une région pour utiliser la carte sans connexion.';

  @override
  String get offlineMaps_findMaps => 'Trouver des cartes';

  @override
  String offlineMaps_deleteTitle(String name) {
    return 'Supprimer $name ?';
  }

  @override
  String offlineMaps_deleteBody(String size) {
    return 'Cela libère $size. Vous pourrez la télécharger à nouveau plus tard.';
  }

  @override
  String offlineMaps_deleteOtherBody(String size) {
    return 'Cela libère $size. Ce fichier ne figure pas dans le catalogue des cartes et ne peut donc pas être retéléchargé.';
  }

  @override
  String offlineMaps_deleted(String name) {
    return 'Supprimé : $name';
  }

  @override
  String offlineMaps_bytesProgress(String done, String total) {
    return '$done sur $total';
  }

  @override
  String get offlineMaps_kindMap => 'Carte';

  @override
  String get offlineMaps_kindMapDetail =>
      'Rues, sentiers et lieux OpenStreetMap';

  @override
  String get offlineMaps_kindContours => 'Courbes de niveau';

  @override
  String get offlineMaps_kindContoursDetail =>
      'Lignes d\'altitude, aussi utilisées pour la ligne de vue';

  @override
  String get offlineMaps_kindUsgs => 'Carte topo USGS';

  @override
  String get offlineMaps_kindUsgsDetail => 'Sentiers, cours d\'eau, réserves';

  @override
  String get offlineMaps_kindTerrain => 'Ombrage du relief';

  @override
  String get offlineMaps_kindTerrainDetail =>
      'Collines et montagnes, ombrées sous la carte';

  @override
  String get offlineMaps_kindCharts => 'Cartes marines NOAA';

  @override
  String get offlineMaps_usOnly => 'États-Unis uniquement';

  @override
  String offlineMaps_download(String size) {
    return 'Télécharger ($size)';
  }

  @override
  String get offlineMaps_downloadTotal => 'Télécharger';

  @override
  String offlineMaps_largeDownload(String size) {
    return 'Téléchargement volumineux ($size). Utilisez le Wi‑Fi et laissez votre appareil en charge.';
  }

  @override
  String get offlineMaps_waiting => 'En attente…';

  @override
  String get offlineMaps_checking => 'Vérification du téléchargement…';

  @override
  String get offlineMaps_retrying => 'Nouvel essai…';

  @override
  String offlineMaps_failed(String error) {
    return 'Échec du téléchargement : $error';
  }

  @override
  String get offlineMaps_pause => 'Pause';

  @override
  String get offlineMaps_resume => 'Reprendre';

  @override
  String get offlineMaps_deleteRegion => 'Supprimer la région';

  @override
  String get offlineMaps_notInCatalogue => 'Non disponible pour cette région';

  @override
  String get offlineMaps_notificationRunning => 'Téléchargement en cours';

  @override
  String get offlineMaps_notificationPaused => 'Téléchargement en pause';

  @override
  String get offlineMaps_notificationFailed => 'Échec du téléchargement';

  @override
  String get map_notForNavigation => 'Pas pour la navigation';

  @override
  String get map_chartsNoticeIntro =>
      'MeshTrax dessine ces cartes à partir des données de la NOAA pour vous aider à voir l\'eau autour de vos radios et à planifier. Ce ne sont pas des cartes officielles. Ne naviguez pas avec.';

  @override
  String get map_chartsNoticeWhy => 'Pourquoi :';

  @override
  String get map_chartsNoticeOutOfDate =>
      'Elles se périment. La NOAA corrige ses cartes en permanence ; une carte téléchargée reste telle quelle jusqu\'à ce que vous la mettiez à jour dans Cartes hors ligne.';

  @override
  String get map_chartsNoticeLeftOut =>
      'Elles omettent des éléments. Beaucoup de symboles, de secteurs de feux et de notes ne sont pas dessinés, et certaines étiquettes n\'apparaissent qu\'en zoomant.';

  @override
  String get map_chartsNoticePositions =>
      'Les positions peuvent être fausses ou anciennes. Le GPS peut se tromper de 10 m (30 ft) ou plus, et un nœud n\'est qu\'à l\'endroit où il s\'est signalé pour la dernière fois.';

  @override
  String get map_chartsNoticeNotPlotter =>
      'MeshTrax n\'est pas un traceur de cartes certifié.';

  @override
  String get map_chartsNoticeUse =>
      'Pour naviguer, utilisez des cartes NOAA officielles et à jour (papier, ou ENC NOAA dans un traceur certifié) avec les derniers Avis aux navigateurs.';

  @override
  String get map_downloadForDetail =>
      'Téléchargez une région pour plus de détails';

  @override
  String get map_noCharts => 'Aucune carte marine ici';

  @override
  String get map_myLocation => 'Ma position';

  @override
  String get map_zoomIn => 'Zoom avant';

  @override
  String get map_zoomOut => 'Zoom arrière';

  @override
  String get gps_on => 'GPS activé';

  @override
  String get gps_off => 'GPS désactivé';

  @override
  String get gps_noPosition =>
      'Pas encore de position. En extérieur, la première peut prendre quelques minutes.';

  @override
  String get gps_position => 'Position';

  @override
  String get gps_altitude => 'Altitude';

  @override
  String get gps_turnOnTitle => 'Activer le GPS ?';

  @override
  String get gps_turnOnBody =>
      'Le GPS de la radio est désactivé. Un fix peut prendre quelques minutes.';

  @override
  String get gps_turnOn => 'Activer';

  @override
  String get gps_notNow => 'Plus tard';

  @override
  String get map_zoomInForCharts => 'Zoomez pour voir vos cartes marines';

  @override
  String map_downloadRegion(String region, String size) {
    return 'Télécharger $region · $size';
  }

  @override
  String get mapLayers_title => 'Couches de la carte';

  @override
  String get mapLayers_mapType => 'Type de carte';

  @override
  String get mapLayers_standard => 'Standard';

  @override
  String get mapLayers_usgs => 'Topo USGS';

  @override
  String get mapLayers_charts => 'Cartes marines';

  @override
  String get mapLayers_notDownloaded => 'Non téléchargé';

  @override
  String get mapLayers_details => 'Détails de la carte';

  @override
  String get mapLayers_contours => 'Courbes de niveau';

  @override
  String get mapLayers_hillShading => 'Ombrage du relief';

  @override
  String get mapLayers_places => 'Lieux';

  @override
  String get mapLayers_parks => 'Parcs';

  @override
  String get mapLayers_dark => 'Carte sombre';

  @override
  String get mapLayers_downloadedAreas => 'Zones téléchargées';

  @override
  String get mapLayers_nodes => 'Nœuds';

  @override
  String get mapLayers_pins => 'Épingles';

  @override
  String get mapLayers_guessed => 'Positions estimées';

  @override
  String get mapLayers_moreFilters => 'Plus de filtres';

  @override
  String get mapLayers_moreFiltersDetail =>
      'Dernière activité, préfixe de clé, chevauchements';

  @override
  String get map_legend => 'Légende';

  @override
  String get scanner_map => 'Carte';

  @override
  String get structured_openMap => 'Ouvrir la carte';

  @override
  String get structured_addToCalendar => 'Ajouter au calendrier';

  @override
  String get structured_details => 'Détails';

  @override
  String get structured_sos => 'SOS';

  @override
  String get structured_event => 'Événement';

  @override
  String get structured_notice => 'Avis';

  @override
  String get structured_repeaterStatus => 'État des répéteurs';

  @override
  String get repeaterStatus_stateCritical => 'critique';

  @override
  String get repeaterStatus_stateVeryLow => 'très bas';

  @override
  String get repeaterStatus_stateLow => 'bas';

  @override
  String get repeaterStatus_stateOk => 'OK';

  @override
  String get repeaterStatus_waiting => 'en attente de son annonce';

  @override
  String get repeaterStatus_unreachable => 'injoignable';

  @override
  String get repeaterStatus_noReading => 'aucune mesure';

  @override
  String repeaterStatus_tx(String value) {
    return 'TX $value';
  }

  @override
  String get repeaterStatus_repeatOn => 'relais activé';

  @override
  String get repeaterStatus_repeatOff => 'relais désactivé';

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
    return '$count j';
  }

  @override
  String repeaterStatus_ago(String time) {
    return 'il y a $time';
  }

  @override
  String repeaterStatus_nextPoll(String time) {
    return 'prochaine interrogation dans $time';
  }

  @override
  String repeaterStatus_missed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count interrogations manquées',
      one: '$count interrogation manquée',
    );
    return '$_temp0';
  }

  @override
  String repeaterStatus_was(String state) {
    return 'était $state';
  }

  @override
  String repeaterStatus_lastStage(String state) {
    return 'dernier niveau $state';
  }

  @override
  String repeaterStatus_for(String name) {
    return 'pour $name';
  }

  @override
  String repeaterStatus_readingIgnored(String value) {
    return 'mesure $value ignorée';
  }

  @override
  String repeaterStatus_page(int page, int pages) {
    return 'Page $page sur $pages';
  }

  @override
  String get repeaterStatus_dryRun => 'Simulation uniquement';

  @override
  String get structured_allDay => 'Toute la journée';

  @override
  String get structured_calendarFailed => 'Impossible d\'ouvrir le calendrier';

  @override
  String get structured_today => 'Aujourd\'hui';

  @override
  String get structured_tomorrow => 'Demain';

  @override
  String structured_inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dans $count jours',
      one: 'Dans $count jour',
    );
    return '$_temp0';
  }

  @override
  String get structured_past => 'Passé';

  @override
  String structured_dayOfDays(int day, int total) {
    return 'Jour $day sur $total';
  }

  @override
  String structured_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String get dialog_eventEndDate => 'Date de fin';

  @override
  String get dialog_eventSameDay => 'Même jour';

  @override
  String get structured_map => 'Carte';

  @override
  String get structured_navigate => 'Y aller';

  @override
  String get route_otherApp => 'Ouvrir dans une autre app';

  @override
  String get navigate_otherApp => 'Autre app';

  @override
  String get navigate_showDownload => 'Voir le téléchargement';

  @override
  String get navigate_pickStart => 'Choisir un départ';

  @override
  String navigate_routingMissing(String region) {
    return 'Les itinéraires hors ligne pour $region ne sont pas sur ce téléphone.';
  }

  @override
  String navigate_routingSize(String size) {
    return 'Le téléchargement fait $size.';
  }

  @override
  String get navigate_noRoutingHere =>
      'Il n’y a pas encore d’itinéraires hors ligne pour cette zone.';

  @override
  String get navigate_noPosition =>
      'Pas de position GPS. Choisissez un départ sur la carte ou utilisez une autre app.';

  @override
  String get structured_channel => 'Canal';

  @override
  String get structured_contact => 'Contact';

  @override
  String get structured_room => 'Room';

  @override
  String get structured_repeater => 'Répéteur';

  @override
  String get structured_sensor => 'Capteur';

  @override
  String get structured_joinChannel => 'Rejoindre le canal';

  @override
  String get structured_addContact => 'Ajouter le contact';

  @override
  String get structured_addRoom => 'Ajouter la room';

  @override
  String get structured_addRepeater => 'Ajouter le répéteur';

  @override
  String get structured_addSensor => 'Ajouter le capteur';

  @override
  String get structured_open => 'Ouvrir le chat';

  @override
  String get structured_added => 'Ajouté';

  @override
  String get tray_add => 'Ajouter';

  @override
  String get tray_myLocation => 'Ma position';

  @override
  String get tray_pointOnMap => 'Point sur la carte';

  @override
  String get tray_sos => 'SOS';

  @override
  String get tray_event => 'Événement';

  @override
  String get tray_notice => 'Avis';

  @override
  String get tray_noRadioPosition =>
      'Votre radio n\'a pas encore de position. Choisissez-en une sur la carte.';

  @override
  String get location_sendPositionOnly => 'Seulement la position';

  @override
  String get location_sendWithMotion => 'Position, cap, vitesse et altitude';

  @override
  String get location_time => 'Date et heure';

  @override
  String get location_timeNow => 'Maintenant';

  @override
  String get location_motionNotKnown =>
      'Le cap et la vitesse ne sont pas encore connus';

  @override
  String get add_title => 'Nouveau canal ou contact';

  @override
  String get add_or => 'Ou';

  @override
  String get add_hashtagRow => 'Rejoindre un canal hashtag';

  @override
  String get add_hashtagRowHelp => 'Saisissez son nom après le #';

  @override
  String get add_keyRow => 'Saisir un nom et une clé';

  @override
  String get add_keyRowHelp =>
      'La clé secrète d\'un canal, ou la clé publique d\'un contact';

  @override
  String get add_name => 'Nom';

  @override
  String get add_key => 'Clé';

  @override
  String get add_keyInvalid =>
      'La clé d\'un canal fait 32 caractères, celle d\'un contact 64.';

  @override
  String get add_typePerson => 'Personne';

  @override
  String get add_box => 'Collez ou saisissez';

  @override
  String get add_boxHint =>
      'Un lien meshcore://, <key:type:name>, un #hashtag ou une clé';

  @override
  String get add_paste => 'Coller';

  @override
  String get add_clipboardEmpty => 'Il n\'y a rien à coller.';

  @override
  String get add_unreadableTitle => 'Rien à ajouter pour l\'instant';

  @override
  String get add_unreadable =>
      'Pour un contact : un lien meshcore://, <key:type:name>, une fiche de contact ou une clé de 64 caractères. Pour un canal : un lien meshcore://, un #hashtag, ou une clé secrète de 32 caractères avec son nom.';

  @override
  String get add_contactName => 'Nom (facultatif)';

  @override
  String get add_scanInstructions =>
      'Scannez le QR code d\'un contact ou d\'un canal';

  @override
  String get add_scanUnreadable =>
      'Ce QR code n\'est ni un contact ni un canal.';

  @override
  String get copy_link => 'Copier le lien';

  @override
  String get copy_asText => 'Copier en texte';

  @override
  String get share_asText => 'En texte';

  @override
  String get dialog_insert => 'Insérer';

  @override
  String get dialog_eventTitle => 'Titre';

  @override
  String get dialog_eventDate => 'Date';

  @override
  String get dialog_eventStart => 'Début';

  @override
  String get dialog_eventEnd => 'Fin';

  @override
  String get dialog_eventNoEnd => 'Pas d\'heure de fin';

  @override
  String get dialog_eventPlace => 'Lieu (facultatif)';

  @override
  String get dialog_pickOnMap => 'Choisir sur la carte';

  @override
  String get dialog_sosTitle => 'Envoyer un SOS';

  @override
  String get dialog_sosText => 'Que s\'est-il passé ?';

  @override
  String get sos_alsoPublic => 'Envoyer aussi sur Public';

  @override
  String get sos_alsoPublicHint =>
      'Toute personne à portée peut le lire, avec votre position. Envoyé une fois.';

  @override
  String get sos_askingRadio => 'Demande de sa position à la radio…';

  @override
  String sos_positionFrom(String time, String age) {
    return 'Position de la radio de $time ($age)';
  }

  @override
  String sos_positionNotNew(String time, String age) {
    return 'Pas de nouvelle position. Dernière connue : $time ($age).';
  }

  @override
  String get sos_positionAgeUnknown =>
      'Dernière position connue, date inconnue.';

  @override
  String get sos_positionTyped =>
      'Votre propre position : chaque répétition l’envoie.';

  @override
  String get sos_repeats =>
      'Renvoyé toutes les 2 min avec votre position jusqu’à annulation ; toutes les 5 min après un « Reçu ».';

  @override
  String get sos_publicOnce => 'Dans Public, il part une fois.';

  @override
  String get sos_traxOnly => 'Mode TRAX : seules les radios TRAX l’entendent.';

  @override
  String sos_replacesOther(String chat) {
    return 'Cela annule votre SOS dans $chat.';
  }

  @override
  String get sos_active => 'Votre SOS est actif';

  @override
  String sos_lastSent(String time) {
    return 'Dernier envoi $time';
  }

  @override
  String get sos_waitingForRadio => 'En attente de la radio pour l’envoyer';

  @override
  String sos_gotItBy(int count, String names) {
    return 'Reçu ($count) : $names';
  }

  @override
  String get sos_noGotIt => 'Pas encore de « Reçu »';

  @override
  String get sos_cancel => 'Annuler le SOS';

  @override
  String sos_cancelBody(String chat) {
    return 'Tout le monde dans $chat reçoit « SOS cancelled ».';
  }

  @override
  String get sos_keep => 'Garder le SOS';

  @override
  String get sos_cancelPending =>
      'SOS annulé. Envoi dès que la radio se connecte.';

  @override
  String sos_stopped(String time) {
    return 'SOS arrêté à la fermeture de MeshTrax. Dernier envoi $time.';
  }

  @override
  String get sos_sendAgain => 'Renvoyer';

  @override
  String get sos_gotIt => 'Reçu';

  @override
  String sos_updated(String time) {
    return 'Mis à jour $time';
  }

  @override
  String sos_cancelledAt(String time) {
    return 'Annulé $time';
  }

  @override
  String sos_sentAt(String time) {
    return 'Envoyé $time';
  }

  @override
  String sos_activeLastSent(String time) {
    return 'Votre SOS est actif · dernier envoi $time';
  }

  @override
  String get sos_activeWaiting =>
      'Votre SOS est actif · en attente de la radio';

  @override
  String get sos_stoppedSendAgain => 'Votre SOS s’est arrêté · Renvoyer';

  @override
  String get sos_cancelledWaiting => 'SOS annulé · en attente de la radio';

  @override
  String get sos_dndStepsSamsung =>
      'Les paramètres s\'ouvrent sur « Ne pas déranger ». Appuyez sur « Notifications d\'applications », puis sur « Ajouter des applications », choisissez MeshTrax et activez uniquement « Alertes SOS ».';

  @override
  String get sos_dndStepsOther =>
      'Les paramètres s\'ouvrent sur « Alertes SOS » : activez « Ignorer le mode Ne pas déranger ». Si votre téléphone n\'a pas cet interrupteur ici, ouvrez « Ne pas déranger », trouvez les applications autorisées à interrompre, ajoutez MeshTrax et activez « Alertes SOS ».';

  @override
  String get notification_sosChannel => 'Alertes SOS';

  @override
  String get notification_sosChannelDescription =>
      'Un SOS envoyé à vous ou dans une de vos discussions';

  @override
  String notification_sosFrom(String name) {
    return 'SOS de $name';
  }

  @override
  String notification_sosCancelledBy(String name) {
    return 'SOS annulé par $name';
  }

  @override
  String get notification_mySosChannel => 'Votre SOS';

  @override
  String get notification_mySosChannelDescription =>
      'Votre propre SOS, tant qu’il est actif';

  @override
  String get appSettings_sosAlerts => 'Alertes SOS';

  @override
  String get appSettings_sosAlways =>
      'Un SOS alerte toujours, même dans une discussion en sourdine ou avec les notifications de messages désactivées.';

  @override
  String get appSettings_sosThroughDnd =>
      'Il sonne même en mode Ne pas déranger.';

  @override
  String get appSettings_sosLetThroughDnd =>
      'Le mode Ne pas déranger le rend muet. Appuyez pour le laisser passer.';

  @override
  String get appSettings_sosBlocked =>
      'Le téléphone a désactivé les alertes SOS. Touchez pour les activer.';

  @override
  String get appSettings_sosApple =>
      'Les modes de concentration et le mode silencieux peuvent encore le rendre muet sur cet appareil.';

  @override
  String get appSettings_sosOff =>
      'Les notifications sont désactivées, les alertes SOS aussi.';

  @override
  String get dialog_noticeTitle => 'Avis';

  @override
  String get dialog_noticeText => 'Que doit savoir tout le monde ?';

  @override
  String get dialog_labelTitle => 'Point sur la carte';

  @override
  String get dialog_note => 'Note (facultatif)';

  @override
  String get paste_convertLocation =>
      'On dirait un lien de carte. Le convertir en Position ?';

  @override
  String get paste_convertEvent =>
      'On dirait un partage de calendrier. Le convertir en Événement ?';

  @override
  String get paste_convert => 'Convertir';

  @override
  String get paste_resolveFailed => 'Impossible de résoudre le lien';

  @override
  String get paste_shortLinkNoPosition =>
      'Ce lien court ne contient aucune position. Ouvrez-le dans votre application de cartes et copiez les coordonnées.';

  @override
  String get pinned_dismiss => 'Ignorer';

  @override
  String get tray_gif => 'GIF';

  @override
  String link_joinChannelBody(String name) {
    return 'Rejoindre le canal $name ?';
  }

  @override
  String link_addContactBody(String name) {
    return 'Ajouter $name à vos contacts ?';
  }

  @override
  String link_alreadyJoined(String name) {
    return 'Vous êtes déjà dans $name';
  }

  @override
  String link_channelJoined(String name) {
    return 'Vous avez rejoint $name';
  }

  @override
  String get map_pickPositionHint =>
      'Appuyez sur la carte pour choisir une position';

  @override
  String get map_legendMesh => 'Réseau mesh';

  @override
  String get chartLegend_title => 'Symboles des cartes marines';

  @override
  String get chartLegend_sectionBuoys => 'Bouées et balises';

  @override
  String get chartLegend_sectionLights => 'Feux';

  @override
  String get chartLegend_sectionHazards => 'Dangers';

  @override
  String get chartLegend_sectionTides => 'Marées et courants';

  @override
  String get chartLegend_sectionDepths => 'Profondeurs et fonds';

  @override
  String get chartLegend_sectionAreas => 'Zones, voies et lignes';

  @override
  String get chartLegend_sectionLandmarks => 'Amers';

  @override
  String get chartLegend_sectionAbbreviations => 'Abréviations';

  @override
  String get chartLegend_chartNo1 => 'Tous les symboles : U.S. Chart No. 1';

  @override
  String get chartLegend_portBuoy => 'Bouée cylindrique verte';

  @override
  String get chartLegend_portBuoyHint =>
      'À laisser sur votre gauche en rentrant du large';

  @override
  String get chartLegend_starboardBuoy => 'Bouée conique rouge';

  @override
  String get chartLegend_starboardBuoyHint =>
      'À laisser sur votre droite en rentrant : rouge à droite au retour';

  @override
  String get chartLegend_junctionBuoy => 'Bouée à bandes';

  @override
  String get chartLegend_junctionBuoyHint =>
      'Bifurcation de chenal : à traiter comme la couleur de sa bande supérieure';

  @override
  String get chartLegend_safeWaterBuoy => 'Rayures rouges et blanches';

  @override
  String get chartLegend_safeWaterBuoyHint =>
      'Eaux saines tout autour, souvent à l\'entrée d\'un chenal';

  @override
  String get chartLegend_isolatedDangerBuoy => 'Bandes noires et rouges';

  @override
  String get chartLegend_isolatedDangerBuoyHint =>
      'Petit danger entouré d\'eaux saines : à éviter';

  @override
  String get chartLegend_specialBuoy => 'Bouée jaune';

  @override
  String get chartLegend_specialBuoyHint =>
      'Usage spécial, pas pour se guider : mouillage, câble, recherche';

  @override
  String get chartLegend_cardinalBuoy => 'Noire et jaune';

  @override
  String get chartLegend_cardinalBuoyHint =>
      'Marque cardinale : passez du côté dont elle porte le nom (rare aux États-Unis)';

  @override
  String get chartLegend_mooringBuoy => 'Coffre d\'amarrage';

  @override
  String get chartLegend_portBeacon => 'Balise carrée verte';

  @override
  String get chartLegend_portBeaconHint =>
      'Comme une bouée verte : à laisser sur votre gauche en rentrant';

  @override
  String get chartLegend_starboardBeacon => 'Balise triangulaire rouge';

  @override
  String get chartLegend_starboardBeaconHint =>
      'Comme une bouée rouge : à laisser sur votre droite en rentrant';

  @override
  String get chartLegend_otherBeacon => 'Balise en losange';

  @override
  String get chartLegend_otherBeaconHint =>
      'Information ou avertissement, pas un côté du chenal';

  @override
  String get chartLegend_beaconTower => 'Tour à feu ou tourelle';

  @override
  String get chartLegend_topmark => 'Voyant';

  @override
  String get chartLegend_topmarkHint =>
      'La forme au sommet d\'une marque précise sa signification';

  @override
  String get chartLegend_light => 'Feu';

  @override
  String get chartLegend_lightHint =>
      'La flamme magenta signale un feu ; son étiquette indique son rythme';

  @override
  String get chartLegend_lightExample => 'Éclats verts, toutes les 4 secondes';

  @override
  String get chartLegend_lightExampleHint =>
      'Étiquette d\'un feu : rythme, couleur, puis période';

  @override
  String get chartLegend_lightFixed => 'Fixe';

  @override
  String get chartLegend_lightFixedHint => 'Un feu continu';

  @override
  String get chartLegend_lightFlashing => 'À éclats';

  @override
  String get chartLegend_lightFlashingHint =>
      'Éclats brefs, obscurité plus longue entre eux';

  @override
  String get chartLegend_lightGroup => 'À éclats groupés';

  @override
  String get chartLegend_lightGroupHint =>
      'Éclats par groupes, ici 2, puis obscurité';

  @override
  String get chartLegend_lightComposite => 'Groupes composés';

  @override
  String get chartLegend_lightCompositeHint =>
      '2 éclats, puis 1 : marque une bifurcation de chenal';

  @override
  String get chartLegend_lightQuick => 'Scintillant';

  @override
  String get chartLegend_lightQuickHint => 'Environ un éclat par seconde';

  @override
  String get chartLegend_lightIsophase => 'Isophase';

  @override
  String get chartLegend_lightIsophaseHint => 'Lumière et obscurité égales';

  @override
  String get chartLegend_lightOcculting => 'À occultations';

  @override
  String get chartLegend_lightOccultingHint =>
      'Allumé plus longtemps qu\'éteint';

  @override
  String get chartLegend_lightMorse => 'Code morse A';

  @override
  String get chartLegend_lightMorseHint => 'Court, long : eaux saines';

  @override
  String get chartLegend_lightAlternating => 'Alternatif';

  @override
  String get chartLegend_lightAlternatingHint => 'Change de couleur';

  @override
  String get chartLegend_lightColours => 'Blanc, rouge, vert, jaune';

  @override
  String get chartLegend_lightPeriod => 'Période';

  @override
  String get chartLegend_lightPeriodHint => 'Secondes pour un cycle complet';

  @override
  String get chartLegend_rock => 'Roche submergée';

  @override
  String get chartLegend_rockHint =>
      'Toujours couverte, mais parfois à faible profondeur';

  @override
  String get chartLegend_rockAwash => 'Roche à fleur d\'eau';

  @override
  String get chartLegend_rockAwashHint => 'Près de la surface à marée basse';

  @override
  String get chartLegend_rockCovers => 'Roche découvrante';

  @override
  String get chartLegend_rockCoversHint =>
      'Visible à marée basse, couverte à marée haute';

  @override
  String get chartLegend_wreckDangerous => 'Épave dangereuse';

  @override
  String get chartLegend_wreckDangerousHint =>
      'Assez peu profonde pour être heurtée';

  @override
  String get chartLegend_wreck => 'Épave';

  @override
  String get chartLegend_wreckHint =>
      'Assez profonde pour les bateaux en surface ; ne mouillez pas';

  @override
  String get chartLegend_wreckShowing => 'Épave émergente';

  @override
  String get chartLegend_wreckShowingHint => 'Une partie dépasse de l\'eau';

  @override
  String get chartLegend_obstruction => 'Obstruction';

  @override
  String get chartLegend_obstructionHint =>
      'Un objet sur le fond ; sa profondeur si elle est connue';

  @override
  String get chartLegend_foulGround => 'Fonds malsains';

  @override
  String get chartLegend_foulGroundHint =>
      'Passage sans danger, mais ne mouillez pas et ne chalutez pas';

  @override
  String get chartLegend_hazardArea => 'Limite d\'une zone dangereuse';

  @override
  String get chartLegend_hazardAreaHint =>
      'Roches, épaves ou obstructions à l\'intérieur';

  @override
  String get chartLegend_pile => 'Pieu ou poteau';

  @override
  String get chartLegend_floodStream => 'Courant de flot';

  @override
  String get chartLegend_floodStreamHint =>
      'Courant de marée pendant la montée';

  @override
  String get chartLegend_ebbStream => 'Courant de jusant';

  @override
  String get chartLegend_ebbStreamHint =>
      'Courant de marée pendant la descente';

  @override
  String get chartLegend_current => 'Courant';

  @override
  String get chartLegend_currentHint =>
      'Porte dans le même sens quelle que soit la marée';

  @override
  String get chartLegend_rips => 'Remous de marée ou tourbillons';

  @override
  String get chartLegend_ripsHint => 'Eau agitée et tourbillonnante';

  @override
  String get chartLegend_breakers => 'Brisants';

  @override
  String get chartLegend_breakersHint =>
      'Vagues qui déferlent sur des hauts-fonds';

  @override
  String get chartLegend_sounding => 'Sonde';

  @override
  String get chartLegend_soundingHint => 'Profondeur à une basse mer moyenne';

  @override
  String get chartLegend_depthContour => 'Isobathe';

  @override
  String get chartLegend_depthContourHint =>
      'Son étiquette donne la profondeur';

  @override
  String get chartLegend_drying => 'Découvre à marée basse';

  @override
  String get chartLegend_dredged => 'Chenal dragué';

  @override
  String get chartLegend_dredgedHint => 'Entretenu à la profondeur indiquée';

  @override
  String get chartLegend_swept => 'Zone balayée';

  @override
  String get chartLegend_sweptHint =>
      'Vérifiée libre jusqu\'à la profondeur indiquée';

  @override
  String get chartLegend_unsurveyed => 'Non hydrographié';

  @override
  String get chartLegend_unsurveyedHint => 'Aucune profondeur mesurée';

  @override
  String get chartLegend_weed => 'Varech ou algues';

  @override
  String get chartLegend_restricted => 'Zone d\'accès restreint';

  @override
  String get chartLegend_restrictedHint =>
      'Accès limité ; les petits traits pointent vers l\'intérieur';

  @override
  String get chartLegend_regulatedLimit => 'Limite d\'une zone réglementée';

  @override
  String get chartLegend_regulatedLimitHint =>
      'Mouillage, zone de câbles, zone de tir, etc. : voir son étiquette';

  @override
  String get chartLegend_greyLimit =>
      'Zone de dépôt, de pêche ou d\'aquaculture';

  @override
  String get chartLegend_anchorage => 'Mouillage';

  @override
  String get chartLegend_anchorBerth => 'Poste de mouillage';

  @override
  String get chartLegend_noAnchoring => 'Mouillage interdit';

  @override
  String get chartLegend_caution => 'Zone de vigilance';

  @override
  String get chartLegend_cautionHint => 'Redoublez de prudence ici';

  @override
  String get chartLegend_trafficLane => 'Voie de circulation';

  @override
  String get chartLegend_trafficLaneHint =>
      'Grands navires, sens unique : traversez à angle droit';

  @override
  String get chartLegend_separationZone => 'Zone de séparation';

  @override
  String get chartLegend_separationZoneHint =>
      'Entre les voies de circulation : n\'y entrez pas';

  @override
  String get chartLegend_precautionary => 'Zone de prudence';

  @override
  String get chartLegend_precautionaryHint =>
      'Les navires convergent : prudence';

  @override
  String get chartLegend_fairway => 'Chenal';

  @override
  String get chartLegend_fairwayHint => 'Un chenal principal';

  @override
  String get chartLegend_track => 'Route recommandée';

  @override
  String get chartLegend_ferry => 'Ligne de ferry';

  @override
  String get chartLegend_leadingLine => 'Alignement';

  @override
  String get chartLegend_leadingLineHint =>
      'Alignez ses deux marques pour rester dans le chenal';

  @override
  String get chartLegend_cable => 'Câble sous-marin';

  @override
  String get chartLegend_cableHint => 'Ne mouillez pas';

  @override
  String get chartLegend_pipeline => 'Conduite sous-marine';

  @override
  String get chartLegend_pipelineHint => 'Ne mouillez pas';

  @override
  String get chartLegend_overhead => 'Câble aérien';

  @override
  String get chartLegend_overheadHint => 'Sa hauteur libre est notée VC';

  @override
  String get chartLegend_tower => 'Tour';

  @override
  String get chartLegend_windTurbine => 'Éolienne';

  @override
  String get chartLegend_chimney => 'Cheminée';

  @override
  String get chartLegend_mast => 'Mât ou antenne';

  @override
  String get chartLegend_church => 'Église ou clocher';

  @override
  String get chartLegend_flagstaff => 'Mât de pavillon';

  @override
  String get chartLegend_dome => 'Dôme';

  @override
  String get chartLegend_landmark => 'Autre amer';

  @override
  String get chartLegend_abbrAnch => 'Mouillage';

  @override
  String get chartLegend_abbrWk => 'Épave';

  @override
  String get chartLegend_abbrBr => 'Brisants';

  @override
  String get chartLegend_abbrWd => 'Algues';

  @override
  String get chartLegend_abbrVar => 'Déclinaison magnétique';

  @override
  String get chartLegend_abbrVc => 'Hauteur libre sous un pont ou un câble';

  @override
  String get chartLegend_abbrTr => 'Tour';

  @override
  String get chartLegend_abbrCh => 'Église';

  @override
  String get chartLegend_abbrChy => 'Cheminée';

  @override
  String get chartLegend_abbrFs => 'Mât de pavillon';

  @override
  String get chartLegend_abbrTk => 'Réservoir';

  @override
  String get chartLegend_abbrRBn => 'Radiophare';

  @override
  String get chartLegend_abbrCg => 'Station des garde-côtes';

  @override
  String get chartLegend_abbrRacon => 'Balise radar : visible au radar';

  @override
  String get chartLegend_abbrFog =>
      'Signal de brume : corne, cloche, gong, sifflet ou sirène';

  @override
  String get chartLegend_abbrVAis =>
      'Aide virtuelle : visible uniquement sur l\'AIS';

  @override
  String chartLegend_depthRange(String from, String to) {
    return 'De $from à $to';
  }

  @override
  String chartLegend_depthOver(String depth) {
    return 'Plus de $depth';
  }

  @override
  String get parkLegend_title => 'Symboles des parcs et sentiers';

  @override
  String get parkLegend_campsite => 'Camping';

  @override
  String get parkLegend_picnicSite => 'Aire de pique-nique';

  @override
  String get parkLegend_shelter => 'Abri';

  @override
  String get parkLegend_toilets => 'Toilettes';

  @override
  String get parkLegend_drinkingWater => 'Eau potable';

  @override
  String get parkLegend_parking => 'Parking';

  @override
  String get parkLegend_viewpoint => 'Point de vue';

  @override
  String get parkLegend_attraction => 'Site touristique';

  @override
  String get parkLegend_gate => 'Barrière';

  @override
  String get parkLegend_telephone => 'Téléphone';

  @override
  String get parkLegend_information => 'Panneau d\'information';

  @override
  String get parkLegend_guidepost => 'Poteau indicateur';

  @override
  String get roadLegend_title => 'Routes, sentiers et lignes';

  @override
  String get roadLegend_freeway => 'Autoroute';

  @override
  String get roadLegend_majorRoad => 'Route principale';

  @override
  String get roadLegend_road => 'Route';

  @override
  String get roadLegend_track => 'Piste ou chemin de terre';

  @override
  String get roadLegend_trail => 'Sentier';

  @override
  String get roadLegend_walkway => 'Voie piétonne ou piste cyclable';

  @override
  String get roadLegend_interstate => 'Autoroute inter-États';

  @override
  String get roadLegend_usRoute => 'U.S. Route';

  @override
  String get roadLegend_stateRoute => 'Route d\'État';

  @override
  String get roadLegend_autobahn => 'Autobahn (Germany)';

  @override
  String get roadLegend_bundesstrasse => 'Bundesstraße (Germany)';

  @override
  String get roadLegend_railway => 'Voie ferrée';

  @override
  String get roadLegend_stream => 'Cours d\'eau';

  @override
  String get roadLegend_contour => 'Courbe de niveau';

  @override
  String get roadLegend_park => 'Limite de parc';

  @override
  String get roadLegend_wilderness =>
      'Zone de nature sauvage ou forêt nationale';

  @override
  String get roadLegend_boundary => 'Limite d\'État ou de comté';

  @override
  String get dialog_noticeExpires => 'Expiration';

  @override
  String get dialog_noticeNoExpiry => 'Jamais';

  @override
  String get dialog_noticeExpiryRequired =>
      'Choisissez une date (obligatoire dans une room)';

  @override
  String get dialog_noticeExpiryTime => 'Heure';

  @override
  String get dialog_noticeEndOfDay => 'Fin de journée';

  @override
  String structured_until(String when) {
    return 'Jusqu\'au $when';
  }

  @override
  String get structured_expired => 'Expiré';

  @override
  String get structured_announcement => 'Annonce';

  @override
  String structured_locationOf(String name) {
    return 'Position de $name';
  }

  @override
  String get reaction_searchHint => 'Rechercher un émoji';

  @override
  String get reaction_noResults => 'Aucun émoji trouvé';

  @override
  String get share_qrAndLink => 'Partager le QR code et le lien';

  @override
  String get share_roomTitle => 'Partager la room';

  @override
  String get share_contactTitle => 'Partager le contact';

  @override
  String get share_roomInstructions =>
      'Scannez pour ajouter cette room. Il vous faudra son mot de passe pour vous connecter.';

  @override
  String get share_contactInstructions => 'Scannez pour ajouter ce contact.';

  @override
  String get clearChat_body =>
      'Supprimer les messages de cette conversation sur cet appareil. Les nouveaux messages continueront d\'arriver ici.';

  @override
  String get clearChat_olderThanDay => 'Datant de plus d\'un jour';

  @override
  String get clearChat_olderThanWeek => 'Datant de plus d\'une semaine';

  @override
  String get clearChat_olderThanMonth => 'Datant de plus d\'un mois';

  @override
  String get clearChat_everything => 'Tous les messages';

  @override
  String get chats_markAllRead => 'Tout marquer comme lu';

  @override
  String chats_markAllReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Marquer $count discussions comme lues ?',
      one: 'Marquer $count discussion comme lue ?',
    );
    return '$_temp0';
  }

  @override
  String get chats_markRead => 'Marquer comme lu';

  @override
  String get chats_nothingUnread => 'Aucun message non lu';

  @override
  String chats_markShownReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Marquer les $count discussions affichées comme lues ?',
      one: 'Marquer la discussion affichée comme lue ?',
    );
    return '$_temp0';
  }

  @override
  String get chats_filterAll => 'Toutes';

  @override
  String get chats_filterUnread => 'Non lues';

  @override
  String get chats_filterChannels => 'Canaux';

  @override
  String get chats_filterPeople => 'Personnes';

  @override
  String get chats_filterRooms => 'Rooms';

  @override
  String chats_filterEmpty(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Aucun canal',
      'people': 'Aucune discussion avec des personnes',
      'rooms': 'Aucune room',
      'other': 'Aucune discussion',
    });
    return '$_temp0';
  }

  @override
  String chats_filterEmptyUnread(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Aucun canal non lu',
      'people': 'Aucune discussion non lue avec des personnes',
      'rooms': 'Aucune room non lue',
      'other': 'Aucune discussion non lue',
    });
    return '$_temp0';
  }

  @override
  String get chats_filterShowAll => 'Tout afficher';

  @override
  String get chats_draft => 'Brouillon';

  @override
  String get chats_traxLabel => 'TRAX';

  @override
  String get chats_muted => 'En sourdine';

  @override
  String get chats_pin => 'Épingler';

  @override
  String get chats_unpin => 'Désépingler';

  @override
  String get chats_pinned => 'Épinglée';

  @override
  String chats_pinLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous pouvez épingler jusqu\'à $count discussions',
      one: 'Vous pouvez épingler 1 discussion',
    );
    return '$_temp0';
  }

  @override
  String get chatIcon_change => 'Changer l\'icône';

  @override
  String get chatIcon_onlyHere => 'Uniquement sur ce téléphone';

  @override
  String get chatIcon_emoji => 'Émoji';

  @override
  String get chatIcon_icons => 'Icônes';

  @override
  String get chatIcon_photo => 'Photo';

  @override
  String get chatIcon_moreEmoji => 'Plus d\'émojis';

  @override
  String get chatIcon_pickEmoji => 'Choisir un émoji';

  @override
  String get chatIcon_choosePhoto => 'Choisir une photo';

  @override
  String get chatIcon_takePhoto => 'Prendre une photo';

  @override
  String get chatIcon_remove => 'Retirer l\'icône';

  @override
  String get chatIcon_cropTitle => 'Déplacer et redimensionner';

  @override
  String get chatIcon_usePhoto => 'Utiliser la photo';

  @override
  String get chatIconName_trax => 'MeshTrax';

  @override
  String get chatIconName_tower => 'Tour';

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
  String get chatIconName_alert => 'Alerte';

  @override
  String get chatIconName_medical => 'Médical';

  @override
  String get chatIconName_fire => 'Feu';

  @override
  String get chatIconName_quake => 'Séisme';

  @override
  String get chatIconName_power => 'Énergie';

  @override
  String get chatIconName_weather => 'Météo';

  @override
  String get chatIconName_sun => 'Soleil';

  @override
  String get chatIconName_snow => 'Neige';

  @override
  String get chatIconName_mountain => 'Montagne';

  @override
  String get chatIconName_forest => 'Forêt';

  @override
  String get chatIconName_water => 'Eau';

  @override
  String get chatIconName_map => 'Carte';

  @override
  String get chatIconName_flag => 'Drapeau';

  @override
  String get chatIconName_camp => 'Campement';

  @override
  String get chatIconName_waves => 'Vagues';

  @override
  String get chatIconName_sailing => 'Voile';

  @override
  String get chatIconName_anchor => 'Ancre';

  @override
  String get chatIconName_hike => 'Randonnée';

  @override
  String get chatIconName_vehicle => 'Véhicule';

  @override
  String get chatIconName_motorcycle => 'Moto';

  @override
  String get chatIconName_bicycle => 'Vélo';

  @override
  String get chatIconName_boat => 'Bateau';

  @override
  String get chatIconName_aircraft => 'Avion';

  @override
  String get chatIconName_city => 'Ville';

  @override
  String get chatIconName_home => 'Maison';

  @override
  String get chatIconName_group => 'Groupe';

  @override
  String get chatIconName_family => 'Famille';

  @override
  String get chatIconName_heart => 'Cœur';

  @override
  String get chatIconName_star => 'Étoile';

  @override
  String get chatIconName_chat => 'Discussion';

  @override
  String get chatIconName_news => 'Actualités';

  @override
  String get chatIconName_event => 'Événement';

  @override
  String get chatIconName_fun => 'Divertissement';

  @override
  String get chatIconName_book => 'Livre';

  @override
  String get chatIconName_code => 'Code';

  @override
  String get contact_teleBlockedTitle => 'Bloqué par votre radio';

  @override
  String contact_teleBlockedBody(String name) {
    return 'Les paramètres de confidentialité de votre radio ne le partagent avec personne, donc $name ne le recevra pas. Les modifier pour que les contacts que vous autorisez le reçoivent ?';
  }

  @override
  String get contact_teleNotNow => 'Pas maintenant';

  @override
  String contact_teleRadioDenies(String mode) {
    return 'Votre radio ne le partage avec personne ($mode)';
  }

  @override
  String contact_teleRadioAllowsAll(String mode) {
    return 'Votre radio le partage avec tout le monde ($mode)';
  }

  @override
  String get contact_sharesPosition => 'Peut obtenir votre position';

  @override
  String get pathfinder_meshTitle => 'Un autre réseau ?';

  @override
  String pathfinder_meshSwitchBody(String other, String graph) {
    return 'La plupart des répéteurs entendus depuis la connexion figurent sur la carte Pathfinder « $other », pas sur « $graph ». Passer à celle-ci ?';
  }

  @override
  String get pathfinder_meshSwitch => 'Changer';

  @override
  String get pathfinder_meshKeep => 'Garder celle-ci';

  @override
  String get pathfinder_graphNameTitle => 'Nom de la nouvelle carte';

  @override
  String get pathfinder_graphNameHint => 'Par exemple, Washington';

  @override
  String get pathfinder_graphCreate => 'Créer';

  @override
  String get route_pathPaved => 'Route';

  @override
  String get route_pathDirt => 'Piste';

  @override
  String get route_pathHiking => 'Rando';

  @override
  String route_minutes(int minutes) {
    return '$minutes min';
  }

  @override
  String route_hoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String route_to(String destination) {
    return 'Vers $destination';
  }

  @override
  String get route_clear => 'Effacer le trajet';

  @override
  String get route_finding => 'Recherche d\'un trajet…';

  @override
  String get route_none => 'Aucun trajet trouvé';

  @override
  String route_endsShortPaved(String distance, String destination) {
    return 'Le trajet s\'arrête à $distance de $destination, là où finit la route goudronnée.';
  }

  @override
  String route_endsShortDirt(String distance, String destination) {
    return 'Le trajet s\'arrête à $distance de $destination, là où finit la route.';
  }

  @override
  String route_endsShortHiking(String distance, String destination) {
    return 'Le trajet s\'arrête à $distance de $destination, là où finissent les sentiers.';
  }

  @override
  String get route_directions => 'Étapes';

  @override
  String get route_here => 'Trajet vers ce lieu';

  @override
  String route_destinationNow(String destination) {
    return 'Destination actuelle : $destination';
  }

  @override
  String route_startNow(String start) {
    return 'Départ actuel : $start';
  }

  @override
  String get route_startNowYou => 'Départ actuel : votre position';

  @override
  String route_from(String start) {
    return 'Depuis $start';
  }

  @override
  String get route_fromYou => 'Depuis votre position';

  @override
  String get route_useMyPosition => 'Utiliser ma position';

  @override
  String get route_noHeights => 'Pas de données d\'altitude pour cette zone.';

  @override
  String get route_noHeightsHiking =>
      'Pas de données d\'altitude pour cette zone : la durée ne tient pas compte du dénivelé.';

  @override
  String get route_options => 'Options de trajet';

  @override
  String get route_optionsReset => 'Réinitialiser';

  @override
  String get route_prefer => 'Privilégier';

  @override
  String get route_dirtFastest => 'Plus rapide';

  @override
  String get route_dirtBalanced => 'Équilibré';

  @override
  String get route_dirtDirect => 'Plus direct';

  @override
  String get route_dirtFastestHelp =>
      'Des pistes seulement si elles font gagner du temps.';

  @override
  String get route_dirtBalancedHelp =>
      'Une piste quand elle raccourcit vraiment le trajet.';

  @override
  String get route_dirtDirectHelp =>
      'Le trajet le plus court, même par des pistes lentes.';

  @override
  String get route_avoid => 'Éviter';

  @override
  String get route_avoidHighways => 'Autoroutes';

  @override
  String get route_avoidTolls => 'Péages';

  @override
  String get route_avoidFerries => 'Ferrys';

  @override
  String get route_hardestTrail => 'Difficulté maximale';

  @override
  String get route_trailT1 => 'T1 Randonnée';

  @override
  String get route_trailT2 => 'T2 Randonnée en montagne';

  @override
  String get route_trailT3 => 'T3 Randonnée en montagne exigeante';

  @override
  String get route_trailT4 => 'T4 Randonnée alpine';

  @override
  String get route_trailT5 => 'T5 Randonnée alpine exigeante';

  @override
  String get route_trailT6 => 'T6 Randonnée alpine difficile';

  @override
  String get route_climbs => 'Dénivelé';

  @override
  String get route_climbsAvoid => 'Éviter';

  @override
  String get route_climbsSome => 'Modéré';

  @override
  String get route_climbsAny => 'Peu importe';

  @override
  String get route_pace => 'Allure';

  @override
  String get route_paceSlow => 'Lente';

  @override
  String get route_paceNormal => 'Normale';

  @override
  String get route_paceFast => 'Rapide';

  @override
  String get place_nrhp => 'Registre national des lieux historiques';

  @override
  String get place_textCredit => 'Texte : Wikipedia, CC BY-SA 4.0';

  @override
  String get place_readOnWikipedia => 'Lire sur Wikipedia';

  @override
  String place_photoCredit(String author, String licence) {
    return 'Photo : $author, $licence';
  }

  @override
  String get search_hint => 'Lieux, adresses ou coordonnées';

  @override
  String get search_noPlaces =>
      'Téléchargez « Points d\'intérêt » pour rechercher des lieux. Les coordonnées fonctionnent sans.';

  @override
  String get search_noResults => 'Aucun résultat';

  @override
  String search_near(String name) {
    return 'près de $name';
  }

  @override
  String get coordFormat_decimalDegrees => 'Degrés décimaux';

  @override
  String get coordFormat_degreesMinutes => 'Degrés et minutes';

  @override
  String get coordFormat_dms => 'Degrés, minutes, secondes';

  @override
  String get coordFormat_utm => 'UTM';

  @override
  String get coordFormat_mgrs => 'MGRS / USNG';

  @override
  String get coordFormat_maidenhead => 'Locator Maidenhead';

  @override
  String get coordFormat_geohash => 'Geohash';

  @override
  String get poiKind_peak => 'Sommet';

  @override
  String get poiKind_volcano => 'Volcan';

  @override
  String get poiKind_saddle => 'Col';

  @override
  String get poiKind_pass => 'Col de montagne';

  @override
  String get poiKind_spring => 'Source';

  @override
  String get poiKind_hotSpring => 'Source chaude';

  @override
  String get poiKind_waterfall => 'Cascade';

  @override
  String get poiKind_cave => 'Grotte';

  @override
  String get poiKind_arch => 'Arche';

  @override
  String get poiKind_glacier => 'Glacier';

  @override
  String get poiKind_rock => 'Rocher';

  @override
  String get poiKind_cliff => 'Falaise';

  @override
  String get poiKind_beach => 'Plage';

  @override
  String get poiKind_trailhead => 'Départ de sentier';

  @override
  String get poiKind_campground => 'Camping';

  @override
  String get poiKind_picnicSite => 'Aire de pique-nique';

  @override
  String get poiKind_hut => 'Refuge';

  @override
  String get poiKind_shelter => 'Abri';

  @override
  String get poiKind_drinkingWater => 'Eau potable';

  @override
  String get poiCaveat_spring => 'Peut être à sec ou insalubre';

  @override
  String get poiCaveat_drinkingWater => 'Peut être coupée';

  @override
  String get poiKind_toilets => 'Toilettes';

  @override
  String get poiKind_viewpoint => 'Point de vue';

  @override
  String get poiKind_attraction => 'Site touristique';

  @override
  String get poiKind_observatory => 'Observatoire';

  @override
  String get poiKind_zoo => 'Parc zoologique';

  @override
  String get poiKind_themePark => 'Parc d\'attractions';

  @override
  String get poiKind_placeOfWorship => 'Place of worship';

  @override
  String get poiKind_mine => 'Ancienne mine';

  @override
  String get poiKind_mineShaft => 'Puits de mine';

  @override
  String get poiKind_adit => 'Galerie de mine';

  @override
  String get poiKind_ghostTown => 'Ville fantôme';

  @override
  String get poiKind_ruins => 'Ruines';

  @override
  String get poiKind_monument => 'Monument';

  @override
  String get poiKind_memorial => 'Mémorial';

  @override
  String get poiKind_fort => 'Fort';

  @override
  String get poiKind_historic => 'Site historique';

  @override
  String get poiKind_rangerStation => 'Poste de rangers';

  @override
  String get poiKind_visitorCenter => 'Centre d\'accueil des visiteurs';

  @override
  String get poiKind_hospital => 'Hôpital';

  @override
  String get poiKind_police => 'Poste de police';

  @override
  String get poiKind_fireStation => 'Caserne de pompiers';

  @override
  String get poiKind_emergencyPhone => 'Téléphone d\'urgence';

  @override
  String get poiKind_fuel => 'Station-service';

  @override
  String get poiKind_restArea => 'Aire de repos';

  @override
  String get poiKind_travelCenter => 'Aire de services';

  @override
  String get poiKind_museum => 'Musée';

  @override
  String get poiKind_city => 'Ville';

  @override
  String get poiKind_town => 'Localité';

  @override
  String get poiKind_locality => 'Lieu-dit';

  @override
  String get poiKind_lake => 'Lac';

  @override
  String get poiKind_river => 'Cours d\'eau';

  @override
  String get poiKind_valley => 'Vallée';

  @override
  String get poiKind_range => 'Chaîne de montagnes';

  @override
  String get poiKind_trail => 'Sentier';

  @override
  String get poiKind_dirtRoad => 'Piste';

  @override
  String get poiKind_road => 'Route';

  @override
  String get poiKind_address => 'Adresse';

  @override
  String get poiKind_place => 'Lieu';

  @override
  String get offlineMaps_kindRouting => 'Calcul de trajet';

  @override
  String get offlineMaps_kindRoutingDetail =>
      'Trajets sur sentiers, pistes et routes goudronnées';

  @override
  String get offlineMaps_kindPoi => 'Points d\'intérêt';

  @override
  String get offlineMaps_kindPoiDetail => 'Lieux à rechercher, avec Wikipedia';

  @override
  String get offlineMaps_kindAddresses => 'Adresses';

  @override
  String get offlineMaps_kindAddressesDetail =>
      'Adresses postales à rechercher';

  @override
  String get offlineMaps_useDrive => 'Utiliser un lecteur';

  @override
  String offlineMaps_onDrive(String name, String date) {
    return 'Cartes du lecteur $name, du $date';
  }

  @override
  String get offlineMaps_backToInternet => 'Revenir à internet';

  @override
  String get offlineMaps_keepOpen =>
      'Installation depuis le lecteur. Gardez MeshTrax ouvert.';

  @override
  String get offlineMaps_driveRemoved =>
      'Le lecteur a été retiré. Les cartes d’internet sont de nouveau affichées.';

  @override
  String get offlineMaps_readingDrive => 'Lecture des cartes du lecteur…';

  @override
  String get offlineMaps_noMapsOnDrive =>
      'Aucune carte MeshTrax ici. Choisissez le dossier MeshTrax-maps du lecteur.';

  @override
  String offlineMaps_driveError(String error) {
    return 'Impossible de lire le lecteur : $error';
  }

  @override
  String get offlineMaps_stopDriveTitle =>
      'Arrêter l’installation depuis le lecteur ?';

  @override
  String get offlineMaps_stopDriveBody =>
      'Ce qui est déjà installé reste sur cet appareil.';

  @override
  String get offlineMaps_stopDrive => 'Arrêter';

  @override
  String get offlineMaps_keepInstalling => 'Continuer l’installation';

  @override
  String offlineMaps_install(String size) {
    return 'Installer $size';
  }

  @override
  String get offlineMaps_installTotal => 'Installer';

  @override
  String get offlineMaps_routingDriveOlder =>
      'Cet appareil a des données de trajet plus récentes que le lecteur.';

  @override
  String get offlineMaps_routingDriveIncomplete =>
      'Les données de trajet du lecteur ne couvrent pas toutes les régions de cet appareil.';

  @override
  String get offlineMaps_kindWaterRouting => 'Calcul de trajet sur l\'eau';

  @override
  String get offlineMaps_kindWaterRoutingDetail => 'Trajets sur l\'eau';

  @override
  String get offlineMaps_waterRoutingWithChart =>
      'Trajets sur l\'eau. Sa carte marine est téléchargée aussi.';

  @override
  String get offlineMaps_waterRoutingUpdatesChart =>
      'Trajets sur l\'eau. Sa carte marine est mise à jour aussi.';

  @override
  String get offlineMaps_waterRoutingRebuilding =>
      'En reconstruction pour les nouvelles cartes marines';

  @override
  String get map_search => 'Rechercher';

  @override
  String get map_fullScreen => 'Plein écran';

  @override
  String get map_leaveFullScreen => 'Quitter le plein écran';

  @override
  String get map_fullScreenHintBack =>
      'Pour quitter le plein écran, appuyez sur Retour ou touchez le même bouton.';

  @override
  String get map_fullScreenHintTap =>
      'Pour quitter le plein écran, touchez le même bouton.';

  @override
  String get map_fullScreenHintKey =>
      'Pour quitter le plein écran, appuyez sur Échap ou cliquez sur le même bouton.';

  @override
  String get route_fromHere => 'Trajet depuis ce lieu';

  @override
  String get route_startSet =>
      'Point de départ défini. Choisissez maintenant où aller.';

  @override
  String get route_noStart =>
      'Aucune position de départ. Appuyez longuement sur la carte et choisissez « Trajet depuis ce lieu ».';

  @override
  String get route_noData =>
      'Téléchargez « Calcul de trajet » pour cette région dans Cartes hors ligne.';

  @override
  String get route_pin => 'Repère placé';

  @override
  String get water_yourBoat => 'Votre bateau';

  @override
  String get water_yourBoatIntro =>
      'Chaque trajet sur l\'eau respecte ces réglages. Modifiez-les plus tard dans Options de trajet.';

  @override
  String water_boatDraft(String draft, String keel) {
    return 'tirant d\'eau $draft + $keel';
  }

  @override
  String water_boatOffLand(String distance) {
    return 'à $distance de la terre';
  }

  @override
  String water_boatMast(String height) {
    return 'mât de $height';
  }

  @override
  String get water_classRestricted => 'Zone d\'accès restreint';

  @override
  String get water_classCaution => 'Zone de vigilance';

  @override
  String get water_classMilitary => 'Zone militaire';

  @override
  String get water_classAnchorage => 'Mouillage';

  @override
  String get water_classDumping => 'Zone de dépôt';

  @override
  String get water_classTrafficLane => 'Voie de circulation';

  @override
  String get water_classSeparation => 'Zone de séparation';

  @override
  String get water_classPrecautionary => 'Zone de prudence';

  @override
  String get water_classInshoreTraffic => 'Zone de navigation côtière';

  @override
  String get water_classMarineFarm => 'Ferme aquacole';

  @override
  String get water_classBridge => 'Pont';

  @override
  String get water_classCable => 'Câble aérien';

  @override
  String get water_classPipe => 'Conduite aérienne';

  @override
  String get water_classConveyor => 'Convoyeur';

  @override
  String get water_classGate => 'Porte';

  @override
  String get water_movedLand => 'ce point est à terre ou hors des cartes';

  @override
  String get water_movedShallow => 'c\'est trop peu profond à cet endroit';

  @override
  String get water_movedHazard =>
      'c\'est près d\'un danger à trop faible profondeur pour le bateau';

  @override
  String get water_movedNoEntry => 'l\'accès y est interdit';

  @override
  String get water_movedMast => 'quelque chose y est plus bas que le mât';

  @override
  String water_startMoved(String distance, String why) {
    return 'Le trajet commence à $distance du point choisi : $why.';
  }

  @override
  String water_endMoved(String distance, String why) {
    return 'Le trajet s\'arrête à $distance du point choisi : $why.';
  }

  @override
  String water_endsShortDepth(
    String distance,
    String destination,
    String band,
    String draft,
  ) {
    return 'Le trajet s\'arrête à $distance de $destination : $band selon la carte. Les tirants d\'eau jusqu\'à $draft passent.';
  }

  @override
  String water_endsShortTooShallow(
    String distance,
    String destination,
    String band,
  ) {
    return 'Le trajet s\'arrête à $distance de $destination : $band selon la carte, trop peu profond pour passer.';
  }

  @override
  String water_endsShortMast(
    String distance,
    String destination,
    String objects,
  ) {
    return 'Le trajet s\'arrête à $distance de $destination : le mât ne passe pas sous $objects.';
  }

  @override
  String water_endsShortNoWater(String distance, String destination) {
    return 'Le trajet s\'arrête à $distance de $destination : les cartes ne montrent aucune eau qui les relie.';
  }

  @override
  String water_endsShortTooLong(String distance, String destination) {
    return 'Le trajet s\'arrête à $distance de $destination : trop long pour un seul trajet. Planifiez-le en plusieurs étapes.';
  }

  @override
  String water_leastDepth(String depth) {
    return 'Profondeur minimale : $depth selon la carte';
  }

  @override
  String water_lowestClearance(String height) {
    return 'Hauteur libre minimale $height';
  }

  @override
  String water_lowestClearanceUnder(String height, String name) {
    return 'Hauteur libre minimale $height, $name';
  }

  @override
  String water_shallower(String depth) {
    return 'Moins de $depth de profondeur';
  }

  @override
  String get water_poorSurvey => 'Peu hydrographié';

  @override
  String get water_needsOpening => 'doit s\'ouvrir';

  @override
  String get water_magneticModelOld =>
      'Caps issus d\'un modèle magnétique valable jusqu\'en 2030';

  @override
  String water_couldntKeep(String distance) {
    return 'À moins de $distance de la terre';
  }

  @override
  String get water_onTheWay => 'Sur le trajet';

  @override
  String water_stretch(String length, String from) {
    return '$length, à $from du départ';
  }

  @override
  String get water_speed => 'Vitesse';

  @override
  String get water_draft => 'Tirant d\'eau';

  @override
  String get water_underKeel => 'Marge sous la quille';

  @override
  String get water_preferDepth => 'Profondeur souhaitée';

  @override
  String get water_none => 'Aucune';

  @override
  String get water_mastHeight => 'Hauteur du mât';

  @override
  String get water_offLand => 'Distance de la terre';

  @override
  String get water_avoidLanes => 'Voies de circulation';

  @override
  String get water_avoidSecurity => 'Zones de sécurité';

  @override
  String get water_avoidOpening => 'Ponts mobiles';

  @override
  String get water_notForNavigation => 'Pas pour la navigation';

  @override
  String get water_noData =>
      'Téléchargez « Calcul de trajet sur l\'eau » pour cette zone de cartes marines dans Cartes hors ligne.';

  @override
  String water_routingMissing(String area) {
    return 'Le calcul de trajet sur l\'eau pour $area n\'est pas sur ce téléphone.';
  }

  @override
  String get route_onLand => 'Trajet sur terre';

  @override
  String get route_onWater => 'Trajet sur l\'eau';

  @override
  String get water_noTiles => 'Pas de calcul de trajet sur l\'eau ici';

  @override
  String get water_mixedBuilds =>
      'Mettez à jour le calcul de trajet sur l\'eau dans Cartes hors ligne : ses zones sont de versions différentes.';

  @override
  String get water_noWater => 'Pas d\'eau utilisable par le bateau ici';

  @override
  String water_unchartedSpans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sous $count travées sans hauteur libre indiquée sur la carte',
      one: 'Sous 1 travée sans hauteur libre indiquée sur la carte',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_coordinateFormat => 'Format des coordonnées';

  @override
  String get map_copyPosition => 'Copier la position';

  @override
  String get sheet_copyKey => 'Copier la clé';

  @override
  String get poiKind_park => 'Parc';

  @override
  String get poiKind_protectedArea => 'Aire protégée';

  @override
  String get common_more => 'Voir plus';

  @override
  String get common_less => 'Voir moins';

  @override
  String get locationSharing_noPosition =>
      'Votre radio n\'a pas encore de position, donc personne ne peut la voir';

  @override
  String get locationSharing_adverts => 'Position dans les annonces';

  @override
  String get dialog_positionHint =>
      'Collez des coordonnées ou un lien de carte';

  @override
  String get dialog_positionUnreadable => 'Impossible de lire une position ici';

  @override
  String get locationSharing_share => 'Partager ma position';

  @override
  String get chats_advertise => 'Annoncer';

  @override
  String get tray_drawing => 'Dessin';

  @override
  String get drawing_tabDraw => 'Dessiner';

  @override
  String get drawing_tabPaste => 'Coller';

  @override
  String get drawing_toolPen => 'Stylo';

  @override
  String get drawing_toolLine => 'Ligne';

  @override
  String get drawing_toolRect => 'Rectangle';

  @override
  String get drawing_toolCircle => 'Cercle';

  @override
  String get drawing_toolEllipse => 'Ellipse';

  @override
  String get drawing_toolArrow => 'Flèche';

  @override
  String get drawing_undo => 'Annuler';

  @override
  String get drawing_caption => 'Légende';

  @override
  String get drawing_captionHint => 'Facultative, affichée sous le dessin';

  @override
  String drawing_bytes(int used, int max) {
    return '$used / $max octets';
  }

  @override
  String drawing_points(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count points',
      one: '$count point',
    );
    return '$_temp0';
  }

  @override
  String get drawing_keptAll =>
      'Tous les points que vous avez tracés sont conservés.';

  @override
  String drawing_simplified(String percent) {
    return 'Simplifié : les traits s\'écartent d\'au plus $percent % de la taille du dessin.';
  }

  @override
  String get drawing_tooDetailed =>
      'Trop détaillé pour un seul message, même simplifié. Annulez un trait ou utilisez des formes, qui prennent bien moins de place.';

  @override
  String get drawing_empty => 'Dessinez avec le doigt ou choisissez une forme.';

  @override
  String get drawing_pasteHint =>
      'Collez un fichier SVG ou des données de chemin comme M10 10h80v80H10z';

  @override
  String get drawing_pasteUse => 'Utiliser ce SVG';

  @override
  String get drawing_pasteNote =>
      'Les couleurs et remplissages ne sont pas transmis : le SVG est envoyé sous forme de traits, dans la couleur de stylo du destinataire.';

  @override
  String get drawing_pasteEmpty =>
      'Collez d\'abord du SVG ou des données de chemin.';

  @override
  String get drawing_pasteTooBig =>
      'C\'est trop volumineux ou trop détaillé pour être lu. Collez un SVG plus petit.';

  @override
  String get drawing_pasteUnreadable =>
      'Ce n\'est pas du SVG que l\'application sait lire.';

  @override
  String get drawing_pasteNothing => 'Rien de visible à dessiner dans ce SVG.';

  @override
  String get drawing_copySvg => 'Copier le SVG';

  @override
  String get appSettings_drawings => 'Dessins';

  @override
  String get appSettings_drawingsSubtitle =>
      'Images envoyées en SVG et leur affichage ici';

  @override
  String get drawingSettings_show => 'Afficher les dessins';

  @override
  String get drawingSettings_showSubtitle =>
      'Désactivé, le code SVG s\'affiche à la place';

  @override
  String get drawingSettings_penColor => 'Couleur du stylo';

  @override
  String get drawingSettings_colorCode => 'Code couleur';

  @override
  String get drawingSettings_lineWidth => 'Épaisseur du trait';

  @override
  String get drawingSettings_glow => 'Lueur';

  @override
  String get drawingSettings_scanlines => 'Lignes de balayage';

  @override
  String get drawing_toolRoute => 'Trajet';

  @override
  String get drawing_toolX => 'Croix';

  @override
  String get drawing_routeHint =>
      'Appuyez pour ajouter des points. Appuyez à nouveau sur le dernier pour terminer.';

  @override
  String get drawing_mapNone => 'Aucune';

  @override
  String get drawing_mapUsgs => 'USGS';

  @override
  String get drawing_drawHere => 'Dessiner ici';

  @override
  String get drawing_moveMap => 'Déplacer la carte';

  @override
  String get drawing_mapHint =>
      'Déplacez la carte et zoomez sur le lieu, puis appuyez sur « Dessiner ici ».';

  @override
  String drawing_mapAcross(String map, String distance) {
    return '$map, $distance de large';
  }

  @override
  String get drawing_mapNotDownloaded => 'Cette zone n\'est pas téléchargée';

  @override
  String get listFilter_hopsAway => 'Nombre de sauts';

  @override
  String get listFilter_lastHeard => 'Dernière écoute';

  @override
  String get listFilter_heardAnyTime => 'N’importe quand';

  @override
  String get listFilter_heardHour => 'Dernière heure';

  @override
  String get listFilter_heardTwoDays => '48 dernières heures';

  @override
  String get listFilter_heardWeek => '7 derniers jours';

  @override
  String settings_radioFirmware(String version) {
    return 'Micrologiciel de la radio $version';
  }

  @override
  String get settings_locationTapMap =>
      'Touchez la carte pour définir la position, ou saisissez les nombres.';

  @override
  String get settings_locationGpsNote =>
      'Avec le GPS activé, la radio remplace cette position dès que son GPS a un fix.';

  @override
  String get settings_gpsSleep => 'Veille du GPS';

  @override
  String get settings_gpsSleepAlwaysOn => 'Toujours allumé';

  @override
  String settings_gpsSleepMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se réveille toutes les $count minutes',
      one: 'Se réveille chaque minute',
    );
    return '$_temp0';
  }

  @override
  String settings_gpsSleepHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se réveille toutes les $count heures',
      one: 'Se réveille chaque heure',
    );
    return '$_temp0';
  }

  @override
  String get settings_gpsSleepNote =>
      'Économise l\'énergie. La position peut dater d\'autant.';

  @override
  String get settings_gpsSleepFailed =>
      'La radio n\'a pas changé la veille du GPS';

  @override
  String get settings_gpsSleepTrax =>
      'TRAX le garde allumé jusqu\'à ce que vous en sortiez';

  @override
  String contacts_hopsAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sauts',
      one: '1 saut',
      zero: 'Direct',
    );
    return '$_temp0';
  }

  @override
  String get los_lineOfSight => 'Ligne de vue';

  @override
  String get los_reachFromMe => 'Portée radio depuis ma position';

  @override
  String get los_lineFromMe => 'Ligne de vue depuis ma position';

  @override
  String get los_reachFromHere => 'Portée radio depuis ici';

  @override
  String los_reachFrom(String name) {
    return 'Portée radio depuis $name';
  }

  @override
  String get los_reach => 'Portée radio';

  @override
  String get los_clear => 'Dégagé';

  @override
  String get los_marginal => 'Limite';

  @override
  String get los_blocked => 'Bloqué';

  @override
  String get los_cantTell => 'Indéterminé';

  @override
  String get los_checking => 'Vérification…';

  @override
  String get los_failed => 'Impossible de calculer la ligne de vue ici.';

  @override
  String get los_pickTarget =>
      'Appuyez sur une personne ou un lieu sur la carte.';

  @override
  String get los_noPosition =>
      'Votre position n\'est pas encore connue. Appuyez sur la carte pour partir de là.';

  @override
  String get los_nothingInWay => 'Aucun obstacle.';

  @override
  String los_groundAbove(String distance, String height) {
    return 'À $distance de vous, le terrain dépasse la ligne de $height.';
  }

  @override
  String los_groundAboveStart(String distance, String height) {
    return 'À $distance du départ, le terrain dépasse la ligne de $height.';
  }

  @override
  String los_groundWithin(String distance, String height) {
    return 'À $distance de vous, le terrain arrive à $height de la ligne.';
  }

  @override
  String los_groundWithinStart(String distance, String height) {
    return 'À $distance du départ, le terrain arrive à $height de la ligne.';
  }

  @override
  String get los_higherHelps =>
      'Un point plus élevé ou une antenne plus haute aide.';

  @override
  String los_noContours(String length) {
    return 'Pas de courbes de niveau sur $length de cette ligne.';
  }

  @override
  String los_noContoursIn(String length, String regions) {
    return 'Pas de courbes de niveau sur $length de cette ligne ($regions).';
  }

  @override
  String get los_noContoursArea =>
      'Pas de courbes de niveau pour une partie de cette zone.';

  @override
  String los_noContoursAreaIn(String regions) {
    return 'Pas de courbes de niveau pour une partie de cette zone ($regions).';
  }

  @override
  String get los_noHeightData =>
      'Pas encore de données d\'altitude pour cette zone.';

  @override
  String los_downloadContours(String regions, String size) {
    return 'Télécharger les courbes de niveau : $regions ($size)';
  }

  @override
  String get los_downloadBeforeTrip =>
      'Téléchargez ici les courbes de niveau avant de partir (internet requis).';

  @override
  String get los_spotBelowLowest =>
      'Sous le niveau de la mer : altitude inconnue.';

  @override
  String los_nameBelowLowest(String name) {
    return '$name est sous le niveau de la mer : altitude inconnue.';
  }

  @override
  String get los_youBelowLowest =>
      'Vous êtes sous le niveau de la mer : altitude inconnue. Avec le GPS activé, l’altitude de la radio est utilisée.';

  @override
  String get los_noLinesNear =>
      'Pas de courbes de niveau près de cette extrémité : altitude inconnue.';

  @override
  String get los_from => 'Depuis';

  @override
  String get los_to => 'Vers';

  @override
  String get los_thisRadio => 'Cette radio';

  @override
  String get los_me => 'Moi';

  @override
  String los_meAgo(String age) {
    return 'Moi, $age';
  }

  @override
  String get los_meByHand => 'Moi, position saisie à la main';

  @override
  String get los_meNotYetGps =>
      'Moi, position pas encore mise à jour par le GPS';

  @override
  String los_nameAgo(String name, String age) {
    return '$name, $age';
  }

  @override
  String get los_antenna => 'Antenne';

  @override
  String get los_handHeld => 'Portative';

  @override
  String get los_vehicle => 'Véhicule';

  @override
  String get los_raised => 'Surélevée';

  @override
  String get los_raisedTitle => 'Antenne surélevée';

  @override
  String get los_raisedLabel => 'Hauteur au-dessus du sol';

  @override
  String get los_terrainOnly => 'Terrain seul, d\'après vos courbes de niveau.';

  @override
  String los_credits(String credits) {
    return 'Altitudes : $credits';
  }

  @override
  String get los_aboutTitle => 'À propos de la ligne de vue';

  @override
  String get los_helpBody =>
      'La réponse vient uniquement du terrain, lu dans les courbes de niveau que vous avez téléchargées. Elle ignore les arbres, les bâtiments, les personnes, les lignes électriques et les autres antennes, et un sommet peut être plus haut que dessiné, jusqu\'à une courbe de niveau de plus.\n\n« Dégagé » signifie que le terrain ne gêne pas. Cela ne garantit pas qu\'un message passe. « Limite » signifie que le terrain s\'approche de la ligne. « Bloqué » signifie que le terrain est sur le trajet : un message peut encore franchir une crête basse, mais n\'y comptez pas.\n\nTestez avec vos propres radios sur le terrain avant de vous y fier.';

  @override
  String los_reachShaded(String distance) {
    return 'Ombré : le relief ne gêne pas une radio portative, jusqu\'à $distance.';
  }

  @override
  String get los_reachUnknownPart =>
      'Une partie du terrain n’est pas calculable (sous le niveau de la mer), donc pas ombrée.';

  @override
  String get los_reachTapHint =>
      'Appuyez sur la carte ou sur un nom pour voir la ligne de vue jusque-là.';

  @override
  String get los_positionGuessed => 'Position estimée';

  @override
  String los_positionGuessedVia(String names) {
    return 'Position estimée (via $names)';
  }

  @override
  String los_lookFurther(String distance) {
    return 'Voir plus loin ($distance)';
  }

  @override
  String los_nobodyWithin(String distance) {
    return 'Personne avec une position dans un rayon de $distance.';
  }

  @override
  String get offlineMaps_losContours =>
      'Courbes de niveau pour la ligne de vue';

  @override
  String get contacts_deleteComesBack =>
      'Votre radio enregistre ce type de contact d\'elle-même : il reviendra la prochaine fois qu\'il sera entendu.';

  @override
  String get tray_contact => 'Contact';

  @override
  String get shareContact_title => 'Partager un contact';

  @override
  String get shareContact_myContact => 'Mon contact';

  @override
  String get regions_title => 'Régions';

  @override
  String get regions_settingsSubtitle =>
      'Garder les messages d\'un canal dans une zone';

  @override
  String get regions_intro =>
      'Une région garde les messages d\'un canal sur les répéteurs qui desservent une zone. Un répéteur qui ne connaît pas la région ne transmet pas le message : utilisez donc les noms qu\'utilisent les répéteurs de votre zone.';

  @override
  String get regions_yourRegions => 'Vos régions';

  @override
  String get regions_empty =>
      'Aucune région pour l\'instant. Ajoutez le nom qu\'utilisent les répéteurs de votre zone.';

  @override
  String get regions_add => 'Ajouter une région';

  @override
  String get regions_nameLabel => 'Nom de la région';

  @override
  String get regions_nameHelp =>
      'Les majuscules comptent : SF et sf sont deux régions différentes.';

  @override
  String get regions_nameBadCharacter =>
      'Les espaces, points, virgules et la plupart des signes ne sont pas permis.';

  @override
  String get regions_nameTooLong => 'Trop long : 30 octets au maximum.';

  @override
  String get regions_nameExists => 'Déjà dans votre liste.';

  @override
  String regions_usedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Utilisée par $count canaux',
      one: 'Utilisée par 1 canal',
      zero: 'Aucun canal ne l\'utilise',
    );
    return '$_temp0';
  }

  @override
  String regions_deleteTitle(String name) {
    return 'Supprimer $name ?';
  }

  @override
  String regions_deleteInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count canaux utilisent cette région. Ils n\'auront plus de région.',
      one: '1 canal utilise cette région. Il n\'aura plus de région.',
    );
    return '$_temp0';
  }

  @override
  String get regions_radioDefault => 'Région par défaut de la radio';

  @override
  String get regions_radioDefaultHelp =>
      'Enregistrée sur la radio. Les canaux sans région propre, les messages directs et les annonces l\'utilisent, quelle que soit l\'app.';

  @override
  String get regions_none => 'Aucune';

  @override
  String get regions_radioNoAnswer =>
      'La radio n\'a pas pris la modification. Réessayez.';

  @override
  String get regions_inQr => 'Région dans les codes QR de canal';

  @override
  String get regions_inQrSubtitle =>
      'Activé : le code QR d\'un canal porte sa région, et scanner un code règle la région qu\'il porte.';

  @override
  String get regions_unsupported =>
      'Le firmware de cette radio est trop ancien pour les régions.';

  @override
  String get channelRegion_title => 'Région';

  @override
  String channelRegion_noneWithDefault(String name) {
    return 'Aucune (par défaut de la radio : $name)';
  }

  @override
  String get channelRegion_everywhere => 'Partout (sans région)';

  @override
  String get channelRegion_help =>
      'Les messages de ce canal ne passent que par les répéteurs qui connaissent sa région.';

  @override
  String get channelRegion_manage => 'Gérer les régions';

  @override
  String channelRegion_qrLine(String name) {
    return 'Région : $name';
  }

  @override
  String get repeaterRegions_subtitle => 'Les régions que ce répéteur transmet';

  @override
  String get repeaterRegions_reading => 'Lecture des régions du répéteur…';

  @override
  String get repeaterRegions_tooOld =>
      'Le firmware de ce répéteur est trop ancien pour gérer ses régions ici. Il faut la 1.15 ou plus récente.';

  @override
  String get repeaterRegions_noAnswer =>
      'Le répéteur n\'a pas répondu. Réessayez.';

  @override
  String get repeaterRegions_noRegion => 'Répéter les messages sans région';

  @override
  String get repeaterRegions_noRegionHelp =>
      'La plupart des gens envoient sans région. Désactivé, ce répéteur ne transmet plus leurs messages.';

  @override
  String get repeaterRegions_noRegionOffTitle =>
      'Ne plus répéter les messages sans région ?';

  @override
  String get repeaterRegions_noRegionOffBody =>
      'Personne aux alentours qui n\'utilise pas de région ne sera plus répété par ce répéteur.';

  @override
  String get repeaterRegions_turnOff => 'Désactiver';

  @override
  String get repeaterRegions_own => 'Région propre du répéteur';

  @override
  String get repeaterRegions_ownHelp =>
      'Ses annonces l\'utilisent, ainsi que ses réponses quand il ne sait pas dans quelle région une demande est arrivée.';

  @override
  String get repeaterRegions_onRepeater => 'Régions sur ce répéteur';

  @override
  String get repeaterRegions_empty =>
      'Aucune région pour l\'instant. Un message avec une région n\'est répété ici qu\'une fois sa région ajoutée.';

  @override
  String get repeaterRegions_mayBeIncomplete =>
      'La liste du répéteur est longue et sa réponse a été coupée : des régions peuvent manquer ici.';

  @override
  String get repeaterRegions_repeated => 'Répétée';

  @override
  String get repeaterRegions_notRepeated => 'Non répétée';

  @override
  String repeaterRegions_removeTitle(String name) {
    return 'Retirer $name du répéteur ?';
  }

  @override
  String get repeaterRegions_hasChildren =>
      'Le répéteur a encore des régions sous celle-ci. Retirez-les d\'abord.';

  @override
  String repeaterRegions_refused(String reply) {
    return 'Le répéteur a répondu : $reply';
  }

  @override
  String get repeaterRegions_fromYours => 'Parmi vos régions';

  @override
  String get repeaterRegions_alreadyThere => 'Déjà sur ce répéteur.';

  @override
  String channelRegion_qrInclude(String name) {
    return 'Inclure la région $name';
  }

  @override
  String get channelRegion_nearbyOption =>
      'À proximité seulement (sans répéteurs)';

  @override
  String get channelRegion_nearby => 'À proximité seulement';

  @override
  String get channelRegion_nearbyHelp =>
      'Seules les radios à portée l\'entendent. Envoyé une fois, sans nouvel essai.';

  @override
  String get channelRegion_nearbyTrip =>
      'Les rapports TRAX de ce canal ne seront pas relayés par les autres radios.';

  @override
  String nearbyRegions_withPlain(String names) {
    return 'Régions : $names, et les messages sans région';
  }

  @override
  String nearbyRegions_only(String names) {
    return 'Régions : $names seulement, pas les messages sans région';
  }

  @override
  String get nearbyRegions_noneButPlain => 'Aucune région';

  @override
  String get nearbyRegions_nothing =>
      'Ne répète rien : ni régions, ni messages sans région';

  @override
  String nearbyRegions_old(String line, String ago) {
    return '$line · il y a $ago';
  }

  @override
  String channelRegion_carriers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count répéteurs à proximité',
      one: '1 répéteur à proximité',
    );
    return '$_temp0';
  }

  @override
  String get channelRegion_noCarrier =>
      'Aucun répéteur à proximité ne la porte';

  @override
  String get regions_heardNearby => 'Entendues des répéteurs à proximité';

  @override
  String regions_nearbySpelling(String name) {
    return 'Les répéteurs à proximité l\'écrivent $name';
  }

  @override
  String get regions_useSpelling => 'L\'utiliser';

  @override
  String channelPath_regionUnknown(String code) {
    return 'Une que vous ne connaissez pas (code $code)';
  }

  @override
  String chat_channelNoSignRegion(String region) {
    return 'Envoyé dans $region · aucun signe de qui l\'a reçu. Les répéteurs qui ne connaissent pas $region l\'abandonnent.';
  }

  @override
  String get myLocation_title => 'Ma position';

  @override
  String get myLocation_onlyYou => 'Vous uniquement';

  @override
  String get myLocation_people => 'Les personnes choisies peuvent interroger';

  @override
  String get myLocation_everyone =>
      'Tous ceux enregistrés sur votre radio peuvent interroger';

  @override
  String get myLocation_adverts => 'Dans vos annonces';

  @override
  String get myLocation_gpsNoFix => 'GPS activé, pas encore de fix';

  @override
  String get myLocation_radioGps => 'GPS de la radio';

  @override
  String myLocation_fix(String ago, String position) {
    return 'Fix il y a $ago · $position';
  }

  @override
  String get myLocation_noFix => 'Pas encore de fix.';

  @override
  String get myLocation_offSaves => 'Désactivé, il économise la batterie.';

  @override
  String myLocation_lastFix(String time) {
    return 'Dernier fix à $time.';
  }

  @override
  String get myLocation_inAdverts => 'Dans mes annonces';

  @override
  String get myLocation_advertsHint => 'Quiconque capte votre radio';

  @override
  String get myLocation_advertsInfo =>
      'Vos annonces transmettent votre position à quiconque les capte : le fix GPS ou, GPS désactivé, le dernier fix ou une position saisie. Elles ne partent que quand vous en envoyez une, ou que TRAX le fait.';

  @override
  String get myLocation_peopleWho => 'Personnes pouvant interroger';

  @override
  String get myLocation_nobody => 'Personne';

  @override
  String myLocation_allSaved(int count) {
    return 'Tous ceux enregistrés sur votre radio ($count)';
  }

  @override
  String get myLocation_pickPeople => 'Choisir des personnes à la place';

  @override
  String get myLocation_batterySensors => 'Batterie et capteurs';

  @override
  String get myLocation_peopleHint =>
      'Elles peuvent demander à votre radio où elle est, et sa batterie.';

  @override
  String get myLocation_addSomeone => 'Ajouter quelqu\'un';

  @override
  String myLocation_search(int count) {
    return 'Rechercher parmi $count contacts';
  }

  @override
  String get myLocation_recent => 'Messages récents';

  @override
  String get myLocation_canAsk => 'Peut interroger';

  @override
  String get myLocation_gpsFix => 'Fix GPS';

  @override
  String get myLocation_fix3d => 'Fix 3D';

  @override
  String get myLocation_fix2d => 'Fix 2D';

  @override
  String get myLocation_fixNow => 'Fix';

  @override
  String get myLocation_noFixNow => 'Pas de fix';

  @override
  String get myLocation_satellitesLabel => 'Satellites utilisés';

  @override
  String myLocation_satellites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count satellites',
      one: '1 satellite',
    );
    return '$_temp0';
  }

  @override
  String get myLocation_searchingLabel => 'Recherche d\'un fix';

  @override
  String myLocation_searching(String time) {
    return 'Recherche depuis $time';
  }

  @override
  String get myLocation_gpsPeriod => 'Période GPS';

  @override
  String myLocation_every(String time) {
    return 'Toutes les $time';
  }

  @override
  String get myLocation_nextFixLabel => 'Prochain fix';

  @override
  String myLocation_nextFix(String time) {
    return 'Prochain fix dans $time';
  }

  @override
  String get myLocation_gpsSwitch => 'Interrupteur GPS';

  @override
  String get myLocation_switchedOff => 'Éteint sur la radio';

  @override
  String get myLocation_locateNow => 'Localiser maintenant';

  @override
  String get myLocation_locateFailed => 'Le GPS ne s\'est pas réveillé';

  @override
  String get iconHelp_title => 'Signification des icônes';

  @override
  String get iconHelp_tap =>
      'Appuyez sur une icône de la barre pour l\'ouvrir.';

  @override
  String get iconHelp_radio => 'Radio';

  @override
  String get iconHelp_battery => 'Batterie de la radio';

  @override
  String get iconHelp_batteryText => 'Appuyez pour voir les volts.';

  @override
  String get iconHelp_signal => 'Signal';

  @override
  String get iconHelp_signalText =>
      'À quel point votre radio entend bien le meilleur répéteur près de vous. Appuyez pour voir la liste.';

  @override
  String get iconHelp_repeaters => 'Répéteurs entendus';

  @override
  String get iconHelp_repeatersText =>
      'Combien · le code du meilleur · il y a combien de temps';

  @override
  String get iconHelp_traxOff => 'Mode TRAX désactivé';

  @override
  String get iconHelp_traxOn => 'Mode TRAX activé';

  @override
  String get iconHelp_traxOnText =>
      'Votre radio est sur la fréquence du groupe.';

  @override
  String get iconHelp_who => 'Ma position : qui peut la voir';

  @override
  String get iconHelp_people => 'Personnes choisies';

  @override
  String get iconHelp_peopleText =>
      'Elles peuvent demander à votre radio où elle est.';

  @override
  String get iconHelp_advertsText => 'Quiconque capte votre radio.';

  @override
  String get iconHelp_gps => 'Ma position : GPS de la radio';

  @override
  String get iconHelp_filled => 'Plein : GPS activé';

  @override
  String get iconHelp_outline => 'Contour : GPS désactivé';

  @override
  String get iconHelp_dashed => 'Pointillés : pas encore de fix GPS';

  @override
  String get iconHelp_red => 'Rouge : pas de fix, et quelqu\'un peut la voir';

  @override
  String get traxGuide_title => 'Comment fonctionne TRAX';

  @override
  String get traxGuide_lead =>
      'TRAX partage la position de chacun uniquement par vos radios : sans réseau mobile, sans répéteurs. Imaginons que vous soyez en tête, que des amis soient derrière vous et que d\'autres vous rejoignent demain.';

  @override
  String get traxGuide_beforeTitle => 'Avant de partir';

  @override
  String get traxGuide_before =>
      'Créez un canal privé pour la sortie. Chacun le rejoint, ajoute les autres en contacts et y écrit une fois.';

  @override
  String get traxGuide_trailheadTitle => 'Au point de départ';

  @override
  String get traxGuide_trailhead =>
      'Dès que votre radio a une position GPS, appuyez sur l\'empreinte de pas puis sur « Passer en TRAX ». Votre radio passe sur la fréquence du groupe, et les autres reçoivent « Basculer aussi ? ».';

  @override
  String get traxGuide_trailTitle => 'Sur le sentier';

  @override
  String get traxGuide_trail =>
      'Chaque téléphone envoie la position de sa radio sur le canal de la sortie toutes les 1 à 2 minutes, et sa trace de temps en temps. Le bouton à trois personnes sur la carte liste tout le monde : à quelle distance, dans quelle direction, quand on l\'a entendu.';

  @override
  String get traxGuide_behindTitle => 'Des amis derrière vous';

  @override
  String get traxGuide_behind =>
      'Chaque radio relaie les messages des autres, donc les leurs atteignent la tête du groupe grâce à vous. Ils vous voient sous la forme de votre icône sur la carte ; un appui affiche votre trace à suivre.';

  @override
  String get traxGuide_quietTitle => 'Quelqu\'un reste silencieux ?';

  @override
  String get traxGuide_quiet =>
      'Sa fiche indique quand cette personne a été entendue pour la dernière fois. Interrogez sa radio : elle répond d\'elle-même, même si son téléphone est éteint.';

  @override
  String get traxGuide_joinTitle => 'Rejoindre le lendemain';

  @override
  String get traxGuide_join =>
      'Ajoutez le canal de la sortie. Dans les paramètres TRAX, choisissez-le ainsi que la fin de la sortie, et Longue portée si le groupe l\'utilise. Puis basculez. La trace de chacun sur les 2 derniers jours arrive petit à petit.';

  @override
  String get traxGuide_sosTitle => 'SOS';

  @override
  String get traxGuide_sos =>
      'Dans la discussion de la sortie, appuyez sur + puis sur SOS. Le groupe reçoit votre position toutes les 2 minutes jusqu\'à ce que vous annuliez.';

  @override
  String get traxGuide_endTitle => 'À la fin de la sortie';

  @override
  String get traxGuide_end =>
      'MeshTrax vous demande de quitter TRAX. Tant que vous ne l\'avez pas fait, le maillage habituel ne vous entend pas.';

  @override
  String get traxGuide_iconsTitle => 'Les icônes';

  @override
  String get traxGuide_member => 'Un membre, avec l\'icône qu\'il a choisie';

  @override
  String get traxGuide_memberText =>
      'La vôtre se trouve dans les paramètres TRAX.';

  @override
  String get traxGuide_old => 'Gris : sa position GPS peut être ancienne';

  @override
  String get traxGuide_you => 'Vous';

  @override
  String get traxGuide_yourTrack => 'Votre trace';

  @override
  String get traxGuide_theirTrack => 'Sa trace, tant que sa fiche est ouverte';

  @override
  String get traxGuide_tripChannel => 'Le canal de la sortie';

  @override
  String get traxGuide_tripChannelText =>
      'En premier dans Discussions tant que TRAX est activé.';

  @override
  String get traxGuide_dontShowAgain => 'Ne plus afficher';

  @override
  String get trex_title => 'TREX';

  @override
  String get trex_import => 'Importer';

  @override
  String get trex_importing => 'Importation…';

  @override
  String get trex_empty => 'Aucun TREX pour l\'instant';

  @override
  String get trex_emptyHint =>
      'Importez des fichiers GPX, ou un zip de ces fichiers, pour les voir sur la carte et les suivre.';

  @override
  String get trex_search => 'Rechercher un TREX';

  @override
  String get trex_sort => 'Trier';

  @override
  String get trex_sortNearMe => 'Près de moi';

  @override
  String get trex_sortName => 'Nom';

  @override
  String get trex_sortNewest => 'Plus récents';

  @override
  String get trex_sortLength => 'Longueur';

  @override
  String trex_importAdded(int count) {
    return 'TREX importés : $count';
  }

  @override
  String trex_importDuplicates(int count) {
    return 'Déjà dans TREX : $count';
  }

  @override
  String trex_importPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos récupérées',
      one: '1 photo récupérée',
    );
    return '$_temp0';
  }

  @override
  String trex_importPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos illisibles',
      one: '1 photo illisible',
    );
    return '$_temp0';
  }

  @override
  String trex_importEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers sans tracé',
      one: '1 fichier sans tracé',
    );
    return '$_temp0';
  }

  @override
  String trex_importUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers illisibles',
      one: '1 fichier illisible',
    );
    return '$_temp0';
  }

  @override
  String get trex_importNothing => 'Rien à importer';

  @override
  String trex_away(String distance) {
    return 'À $distance d\'ici';
  }

  @override
  String trex_climbFact(String height) {
    return '$height de montée';
  }

  @override
  String get trex_descent => 'Descente';

  @override
  String trex_atLeast(String value) {
    return 'au moins $value';
  }

  @override
  String get trex_noContours =>
      'Pas d\'altitudes : aucune courbe de niveau n\'est téléchargée ici.';

  @override
  String get trex_downloadContours => 'Télécharger les courbes de niveau';

  @override
  String get trex_workingOutHeights => 'Calcul des altitudes…';

  @override
  String get trex_caveat =>
      'MeshTrax ne connaît ni les fermetures, ni les ravinements, ni les pistes qui demandent un 4x4.';

  @override
  String get trex_waypoints => 'Points de passage';

  @override
  String trex_offLine(String distance) {
    return 'À $distance du TREX';
  }

  @override
  String get trex_follow => 'Suivre';

  @override
  String get trex_stopFollowing => 'Arrêter de suivre';

  @override
  String get trex_exportGpx => 'Exporter en GPX';

  @override
  String get trex_showOnMap => 'Voir sur la carte';

  @override
  String get trex_rename => 'Renommer';

  @override
  String get trex_colour => 'Couleur';

  @override
  String get trex_select => 'Sélectionner';

  @override
  String trex_selected(int count) {
    return 'Sélectionnés : $count';
  }

  @override
  String trex_deleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Supprimer $count TREX ?',
      one: 'Supprimer ce TREX ?',
    );
    return '$_temp0';
  }

  @override
  String get trex_deleteBody => 'Cette action est irréversible.';

  @override
  String trex_deleteBodyPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count photos seront aussi supprimées. Cette action est irréversible.',
      one: 'Sa photo sera aussi supprimée. Cette action est irréversible.',
    );
    return '$_temp0';
  }

  @override
  String get trex_exportFailed => 'Non exporté';

  @override
  String get mapLayers_trex => 'TREX';

  @override
  String get trex_followReversed => 'Suivre depuis la fin';

  @override
  String get trex_turnAround => 'Faire demi-tour';

  @override
  String get trex_waitingForPosition =>
      'En attente d\'une position du GPS de votre radio. Il lui faut une vue dégagée du ciel.';

  @override
  String get trex_offWarning => 'Avertir si je quitte le TREX';

  @override
  String trex_offWarningHint(String distance) {
    return 'Un son, une vibration et une notification après 30 s à plus de $distance du TREX';
  }

  @override
  String trex_backOnTrexAlert(String name) {
    return 'De retour sur $name';
  }

  @override
  String trex_noMap(String distance) {
    return 'Pas de carte téléchargée sur $distance de ce TREX';
  }

  @override
  String trex_noContoursFor(String distance) {
    return 'Pas de courbes de niveau sur $distance de ce TREX';
  }

  @override
  String get trex_download => 'Télécharger';

  @override
  String get trex_saveMyTrack => 'Enregistrer ma trace comme TREX';

  @override
  String get trex_saveTrackTitle => 'Enregistrer votre trace comme TREX ?';

  @override
  String get trex_saveTrackText =>
      'Le tracé derrière vous, à suivre à nouveau ou à partager. Ses coupures ne sont pas comblées.';

  @override
  String get trex_sinceTrax => 'Depuis le début du mode TRAX';

  @override
  String trex_lastHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Les $hours dernières heures',
      one: 'La dernière heure',
    );
    return '$_temp0';
  }

  @override
  String trex_allKept(int hours) {
    return 'Tout, les $hours dernières heures';
  }

  @override
  String get trex_noTrackYet => 'Pas encore de trace à enregistrer';

  @override
  String trex_trackName(String when) {
    return 'Trace du $when';
  }

  @override
  String get trex_alreadyKept => 'Déjà dans TREX';

  @override
  String trex_savedAs(String name) {
    return 'Enregistré sous $name';
  }

  @override
  String get trex_open => 'Ouvrir';

  @override
  String get trex_fromTrax => 'Issu de votre trace TRAX';

  @override
  String get trex_edit => 'Modifier';

  @override
  String get trex_editTitle => 'Modifier le TREX';

  @override
  String get trex_undo => 'Annuler';

  @override
  String get trex_redo => 'Rétablir';

  @override
  String get trex_editHint =>
      'Appuyez sur un point pour le modifier, sur le tracé pour en ajouter un, ou appuyez longuement pour ajouter un point de passage.';

  @override
  String get trex_pointHint => 'Appuyez sur la carte pour déplacer ce point.';

  @override
  String get trex_startHere => 'Commencer ici';

  @override
  String get trex_endHere => 'Finir ici';

  @override
  String get trex_splitHere => 'Couper ici';

  @override
  String get trex_deletePoint => 'Supprimer le point';

  @override
  String get trex_keepTwoPoints => 'Un tracé doit avoir deux points';

  @override
  String trex_splitTitle(String name) {
    return 'Couper $name ici ?';
  }

  @override
  String get trex_splitText =>
      'La partie après ce point devient un TREX à part. Vos modifications jusqu\'ici sont enregistrées avec, et ne pourront plus être annulées.';

  @override
  String get trex_split => 'Couper';

  @override
  String trex_splitPartName(String name) {
    return '$name, partie 2';
  }

  @override
  String get trex_splitDone => 'Coupé en deux';

  @override
  String get trex_join => 'Raccorder un autre TREX';

  @override
  String trex_joinTitle(String name) {
    return 'Raccorder $name à la fin ?';
  }

  @override
  String get trex_joinStraight => 'Avec un segment droit entre les deux';

  @override
  String get trex_joinGap => 'Avec une coupure entre les deux';

  @override
  String get trex_joinButton => 'Raccorder';

  @override
  String get trex_waypoint => 'Point de passage';

  @override
  String get trex_waypointName => 'Nom';

  @override
  String get trex_waypointNote => 'Note';

  @override
  String get trex_change => 'Modifier';

  @override
  String get trex_move => 'Déplacer';

  @override
  String get trex_waypointMoveHint =>
      'Appuyez sur la carte là où va le point de passage.';

  @override
  String get trex_leaveTitle => 'Quitter sans enregistrer ?';

  @override
  String trex_leaveText(String name) {
    return 'Vos modifications de $name seront perdues.';
  }

  @override
  String get trex_keepEditing => 'Continuer à modifier';

  @override
  String get trex_leave => 'Quitter';

  @override
  String get trex_new => 'Nouveau TREX';

  @override
  String get trex_newTitle => 'Nouveau TREX';

  @override
  String get trex_newName => 'Nouveau TREX';

  @override
  String get trex_nameTitle => 'Nommer ce TREX';

  @override
  String get trex_noRouteHere => 'Aucun chemin ici : segment en ligne droite';

  @override
  String get trex_findingWay => 'Recherche du chemin…';

  @override
  String get trex_buildFirstHint => 'Appuyez sur la carte au point de départ.';

  @override
  String get trex_buildNextHint =>
      'Appuyez sur la carte pour l\'étape suivante.';

  @override
  String get trex_noRoutingData =>
      'Aucune donnée de calcul de trajet n\'est téléchargée : les segments sont droits.';

  @override
  String trex_offPaths(String distance) {
    return '$distance hors chemins';
  }

  @override
  String get trex_straight => 'Ligne droite';

  @override
  String get trex_backToStart => 'Retour au départ';

  @override
  String get trex_returnSameWay => 'Revenir par le même chemin';

  @override
  String get trex_saveFailed => 'Impossible d\'enregistrer le TREX. Réessayez.';

  @override
  String trex_redoLastAs(String type) {
    return 'Refaire le dernier segment : $type';
  }

  @override
  String get trex_leaveNewText => 'Ce nouveau TREX sera perdu.';

  @override
  String get trex_saveRoute => 'Enregistrer comme TREX';

  @override
  String trex_routeName(String destination) {
    return 'Vers $destination';
  }

  @override
  String get trex_buildModeHint =>
      'Les boutons ci-dessous choisissent comment y aller.';

  @override
  String get trex_share => 'Partager';

  @override
  String get trex_shareOn => 'Partager sur';

  @override
  String trex_shareTitle(String name, String channel) {
    return 'Partager $name sur $channel ?';
  }

  @override
  String trex_shareText(int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets paquets',
      one: '1 paquet',
    );
    return '$_temp0, à peu près comme une photo. Toute personne du canal qui utilise MeshTrax peut l\'enregistrer. Ses notes et photos restent sur ce téléphone.';
  }

  @override
  String trex_shareHashtagChannel(String channel) {
    return '$channel est un canal hashtag : toute personne qui connaît son nom peut lire cet itinéraire, avec son départ, son arrivée et ses points de passage. Seul MeshTrax l\'affiche, donc la plupart des gens là-bas ne le verront pas, mais chaque répéteur le renvoie en entier.';
  }

  @override
  String get trex_noChannel =>
      'Les TREX passent par des canaux privés et des canaux hashtag. Ajoutez-en un pour partager.';

  @override
  String trex_shareWaypointsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Les $count derniers points de passage ne tiennent pas, ils ne sont donc pas envoyés.',
      one: 'Le dernier point de passage ne tient pas, il n\'est donc pas envoyé.',
    );
    return '$_temp0';
  }

  @override
  String get trex_notConnected => 'Connectez une radio pour partager';

  @override
  String get trex_radioTooOld =>
      'Le firmware de cette radio est trop ancien pour partager un TREX. Il faut la version 1.15 ou plus récente.';

  @override
  String trex_sendingPacket(int packet, int packets) {
    return 'Paquet $packet sur $packets';
  }

  @override
  String get trex_notSent => 'Non envoyé';

  @override
  String trex_waypointCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count points de passage',
      one: '1 point de passage',
    );
    return '$_temp0';
  }

  @override
  String trex_fromSender(String name) {
    return 'Envoyé par $name';
  }

  @override
  String get trex_saved => 'Enregistré';

  @override
  String get trex_cantRead => 'Impossible de lire ce TREX';

  @override
  String get trex_waitTitle => 'Patientez avant de partager';

  @override
  String trex_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Attendez $minutes minutes',
      one: 'Attendez une minute',
    );
    return '$_temp0 : sur les fréquences MeshCore, les photos et les TREX envoyés via des répéteurs partagent les ondes.';
  }

  @override
  String trex_incoming(String name, int have, int count) {
    return 'TREX de $name : $have sur $count';
  }

  @override
  String trex_aheadOfYou(String distance) {
    return '$distance devant vous sur le TREX';
  }

  @override
  String trex_behindYou(String distance) {
    return '$distance derrière vous sur le TREX';
  }

  @override
  String get trex_withYou => 'Avec vous sur le TREX';

  @override
  String get trex_gpsOff =>
      'Le GPS de votre radio est éteint, donc pas de progression';

  @override
  String get trex_notConnectedFollow => 'Connectez votre radio pour suivre';

  @override
  String trex_notConnectedLastKnown(String time) {
    return 'Radio non connectée · dernière position $time';
  }

  @override
  String trex_lastKnown(String time) {
    return 'Dernière position $time';
  }

  @override
  String trex_toGo(String distance) {
    return 'Encore $distance';
  }

  @override
  String trex_doneSoFar(String distance) {
    return '$distance parcourus';
  }

  @override
  String trex_nextAt(String distance, String name) {
    return '$distance jusqu\'à $name';
  }

  @override
  String trex_itsTo(String direction) {
    return 'Direction $direction';
  }

  @override
  String trex_offTrexAlertWay(String distance, String name, String direction) {
    return 'Hors du TREX : à $distance de $name. Direction $direction.';
  }

  @override
  String trex_stoppedFollowing(String name) {
    return 'Vous ne suivez plus $name';
  }

  @override
  String trex_followingOtherWay(String name) {
    return 'Vous suivez $name dans l\'autre sens';
  }

  @override
  String trex_followingName(String name) {
    return 'Vous suivez $name';
  }

  @override
  String get trex_whatIs =>
      'TRAX, ce sont les traces derrière vous. TREX, ce sont les itinéraires devant vous.';

  @override
  String get trexGuide_title => 'Comment fonctionne TREX';

  @override
  String get trexGuide_lead =>
      'TRAX, ce sont les traces laissées derrière soi. TREX, ce sont les itinéraires que l\'on suit : un tracé sur la carte, ses points de passage et ses altitudes.';

  @override
  String get trexGuide_getTitle => 'En obtenir un';

  @override
  String get trexGuide_get =>
      'Importez des fichiers GPX ou un zip de ces fichiers, enregistrez votre trace TRAX, créez-en un étape par étape avec Nouveau TREX, ou enregistrez celui qu\'un ami a partagé dans une discussion.';

  @override
  String get trexGuide_followTitle => 'Le suivre';

  @override
  String get trexGuide_follow =>
      'Appuyez sur un TREX, puis sur Suivre. La barre au-dessus de la carte indique la distance restante et le prochain point de passage. Suivre depuis la fin permet d\'aller dans l\'autre sens.';

  @override
  String get trexGuide_offTitle => 'Hors du TREX';

  @override
  String trexGuide_off(String distance) {
    return 'À plus de $distance du TREX pendant 30 s, votre téléphone vous avertit et indique dans quelle direction il se trouve. Il se fie au GPS de votre radio : GPS éteint ou position trop ancienne, la barre l\'indique et n\'avertit pas.';
  }

  @override
  String get trexGuide_straightTitle => 'Segments en pointillés';

  @override
  String get trexGuide_straight =>
      'Un segment en pointillés va tout droit, hors des chemins : à travers un lit de rivière à sec, des dunes ou un terrain dégagé. Rien ne garantit qu\'on puisse y passer.';

  @override
  String get trexGuide_heightsTitle => 'Altitudes';

  @override
  String get trexGuide_shareOn =>
      'Partager envoie un TREX par radio sur un canal privé ou un canal hashtag, en quelques paquets, au rythme d\'une photo. Sur un canal hashtag, toute personne qui connaît son nom peut lire l\'itinéraire.';

  @override
  String get trexGuide_heights =>
      'La montée et le profil d\'altitude viennent de vos courbes de niveau téléchargées, pas du fichier : chaque TREX est ainsi mesuré de la même façon.';

  @override
  String get trexGuide_shareTitle => 'Le partager';

  @override
  String get trexGuide_photosTitle => 'Photos';

  @override
  String get trexGuide_photos =>
      'Ajoutez des photos à un TREX depuis sa fiche, placées là où elles ont été prises. Une photo prise dans MeshTrax est aussi conservée dans les photos de votre téléphone. Les photos ne sont pas incluses dans les sauvegardes : Exporter en GPX avec photos les garde avec le TREX.';

  @override
  String get trex_sendAgain => 'Renvoyer';

  @override
  String trex_incomingLost(String name, int have, int count) {
    return 'Le TREX de $name n\'est pas arrivé en entier ($have sur $count)';
  }

  @override
  String get tray_trex => 'TREX';

  @override
  String get trex_pickToShare => 'Partager un TREX';

  @override
  String get trex_openTrex => 'Ouvrir le TREX';

  @override
  String trex_waypointAlong(String distance, String name) {
    return 'À $distance sur $name';
  }

  @override
  String get trex_selectAll => 'Tout sélectionner';

  @override
  String trex_importCouldntRead(String names) {
    return 'Impossible de lire $names';
  }

  @override
  String get trex_symbolPlace => 'Lieu';

  @override
  String get trex_symbolFlag => 'Drapeau';

  @override
  String get trex_symbolCamp => 'Campement';

  @override
  String get trex_symbolWater => 'Eau';

  @override
  String get trex_symbolLodge => 'Gîte ou refuge';

  @override
  String get trex_symbolMine => 'Mine';

  @override
  String get trex_symbolInfo => 'Information';

  @override
  String get trex_colourPurple => 'Violet';

  @override
  String get trex_colourPink => 'Rose';

  @override
  String get trex_colourTeal => 'Bleu canard';

  @override
  String get trex_colourBrown => 'Marron';

  @override
  String get trex_colourOlive => 'Vert olive';

  @override
  String get trex_colourIndigo => 'Indigo';

  @override
  String get trex_photos => 'Photos';

  @override
  String get trex_addPhoto => 'Ajouter une photo';

  @override
  String get trex_photoUntitled => 'Photo';

  @override
  String get trex_openPhoto => 'Ouvrir la photo';

  @override
  String get trex_takePhoto => 'Prendre une photo';

  @override
  String get trex_fromPhotos => 'Depuis vos photos';

  @override
  String get trex_placePhotoTitle => 'Où a-t-elle été prise ?';

  @override
  String get trex_placeTaken => 'D\'après la photo';

  @override
  String get trex_placeHere => 'Là où je suis';

  @override
  String get trex_placeOnMap => 'Choisir sur la carte';

  @override
  String trex_alongTrex(String distance) {
    return 'À $distance sur le TREX';
  }

  @override
  String get trex_photoCaption => 'Légende';

  @override
  String get trex_add => 'Ajouter';

  @override
  String get trex_next => 'Suivant';

  @override
  String get trex_photoBackupHint =>
      'Les photos ne sont pas incluses dans les sauvegardes : Exporter en GPX avec photos les conserve.';

  @override
  String trex_photoAddedOn(String date) {
    return 'Ajoutée le $date';
  }

  @override
  String trex_photoLabel(String name, String distance) {
    return '$name, à $distance sur le TREX';
  }

  @override
  String get trex_photoAdded => 'Photo ajoutée';

  @override
  String get trex_photoAddedSaved =>
      'Photo ajoutée, et conservée dans les photos de votre téléphone';

  @override
  String get trex_photoNotKept => 'Impossible de conserver la photo';

  @override
  String get trex_photoMissing => 'Photo absente de ce téléphone';

  @override
  String get trex_photoMissingHint =>
      'Les photos ne sont pas incluses dans les sauvegardes. Exporter en GPX avec photos les conserve.';

  @override
  String get trex_photoBringBack =>
      'Importez le zip créé par Exporter en GPX avec photos pour la récupérer.';

  @override
  String get trex_coverSet => 'Utiliser comme couverture';

  @override
  String get trex_coverIs => 'Photo de couverture';

  @override
  String get trex_movePhoto => 'Déplacer';

  @override
  String get trex_deletePhotoTitle => 'Supprimer cette photo ?';

  @override
  String get trex_deletePhotoBody =>
      'Elle est retirée du TREX et de ce téléphone.';

  @override
  String get trex_placePickHint =>
      'Appuyez sur la carte là où la photo a été prise.';

  @override
  String get trex_placeHereButton => 'Placer ici';

  @override
  String get trex_exportGpxOnly => 'GPX seul';

  @override
  String get trex_exportWithPhotos => 'GPX avec photos';

  @override
  String trex_photoAt(String distance, String name, String time) {
    return 'À $distance sur $name · ajoutée le $time';
  }

  @override
  String channelRegion_observers(String region) {
    return 'Vérifier auprès des observateurs dans $region';
  }

  @override
  String get channelRegion_observersOn =>
      'Demande aux observateurs si chaque envoi ici a été entendu';

  @override
  String get channelRegion_observersOff =>
      'Aucune vérification par les observateurs ici, et pas de renvoi après un seul répéteur';

  @override
  String channelRegion_observersQuiet(int count, String when) {
    return 'Aucun observateur n\'a entendu les $count derniers envois ici. Nouvel essai $when';
  }

  @override
  String get appSettings_youTubeThumbnails => 'Miniatures YouTube';

  @override
  String get appSettings_youTubeThumbnailsSubtitle =>
      'Affiche une image pour les liens YouTube dans les discussions, chargée depuis YouTube';

  @override
  String get appSettings_autoPlayGifs => 'Lecture automatique des GIF';

  @override
  String get appSettings_autoPlayGifsSubtitle =>
      'Désactivé : un GIF affiche sa première image jusqu\'à ce que vous appuyiez dessus';

  @override
  String get alert_warning => 'Avertissement météo';

  @override
  String get alert_watch => 'Veille météo';

  @override
  String get alert_advisory => 'Avis météo';

  @override
  String get alert_statement => 'Communiqué météo';

  @override
  String get alert_general => 'Alerte';

  @override
  String alert_updated(String time) {
    return 'Mis à jour $time';
  }

  @override
  String alert_cancelledAt(String time) {
    return 'Annulé $time';
  }

  @override
  String alert_cancelNotVerified(String name) {
    return 'Annulation de $name, non vérifiée';
  }

  @override
  String alert_updateNotVerified(String name) {
    return 'Mise à jour de $name, non vérifiée';
  }

  @override
  String get alert_test => 'Test';

  @override
  String alert_relayedFrom(String source) {
    return 'Émis par $source · relayé';
  }

  @override
  String get alert_relayed => 'Alerte relayée';

  @override
  String get weather_report => 'Météo';

  @override
  String weather_forecast(String period) {
    return 'Prévisions · $period';
  }

  @override
  String weather_sky(String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': 'dégagé',
      'sunny': 'ensoleillé',
      'fair': 'peu nuageux',
      'partly': 'partiellement nuageux',
      'cloudy': 'nuageux',
      'overcast': 'couvert',
      'fog': 'brouillard',
      'frz_fog': 'brouillard givrant',
      'mist': 'brume',
      'haze': 'brume sèche',
      'smoke': 'fumée',
      'dust': 'poussière',
      'sand': 'sable',
      'ash': 'cendres',
      'drizzle': 'bruine',
      'rain': 'pluie',
      'showers': 'averse',
      'tstorm': 'orage',
      'snow': 'neige',
      'blsnow': 'neige soufflée',
      'sleet': 'grésil',
      'frz_rain': 'pluie verglaçante',
      'hail': 'grêle',
      'wind': 'vent',
      'funnel': 'nuage en entonnoir',
      'other': '$sky',
    });
    return '$_temp0';
  }

  @override
  String weather_light(String sky) {
    return '$sky faible';
  }

  @override
  String weather_heavy(String sky) {
    return '$sky intense';
  }

  @override
  String get weather_skyLabel => 'Ciel';

  @override
  String get weather_temperature => 'Température';

  @override
  String weather_feelsLike(String value) {
    return 'Ressenti $value';
  }

  @override
  String weather_dewPoint(String value) {
    return 'Point de rosée $value';
  }

  @override
  String weather_high(String value) {
    return 'Maximale $value';
  }

  @override
  String weather_low(String value) {
    return 'Minimale $value';
  }

  @override
  String weather_sea(String value) {
    return 'Mer $value';
  }

  @override
  String get weather_humidity => 'Humidité';

  @override
  String get weather_wind => 'Vent';

  @override
  String weather_gusts(String speed) {
    return 'rafales à $speed';
  }

  @override
  String get weather_pressure => 'Pression';

  @override
  String get weather_visibility => 'Visibilité';

  @override
  String get weather_cloud => 'Nébulosité';

  @override
  String get weather_rain => 'Pluie';

  @override
  String get weather_snow => 'Neige';

  @override
  String get weather_rainChance => 'Probabilité de pluie ou de neige';

  @override
  String get weather_uv => 'Indice UV';

  @override
  String get weather_airQuality => 'Qualité de l\'air';

  @override
  String get weather_lightning =>
      'Foudre la plus proche ces 15 dernières minutes';

  @override
  String get weather_waves => 'Vagues';

  @override
  String get weather_tide => 'Marée';

  @override
  String get weather_river => 'Niveau du cours d\'eau / seuil de crue';

  @override
  String get weather_space => 'Météo de l\'espace';

  @override
  String get weather_sun => 'Lever et coucher du soleil';

  @override
  String get weather_station => 'Station';

  @override
  String get weather_alertInForce => 'Alerte en vigueur';

  @override
  String get tray_voice => 'Message vocal';

  @override
  String get voice_settingsTitle => 'Messages vocaux';

  @override
  String voice_enableHint(String size) {
    return 'Enregistrez, envoyez et écoutez des messages vocaux par la radio. Nécessite le modèle vocal ($size) sur ce téléphone.';
  }

  @override
  String get voice_modelTitle => 'Modèle vocal';

  @override
  String voice_modelNeeded(String size) {
    return 'Nécessaire pour enregistrer et écouter des messages vocaux : $size';
  }

  @override
  String get voice_downloadModel => 'Télécharger le modèle vocal';

  @override
  String get voice_deleteModel => 'Supprimer le modèle vocal';

  @override
  String get voice_deleteModelTitle => 'Supprimer le modèle vocal ?';

  @override
  String voice_deleteModelBody(String size) {
    return 'Les messages vocaux ne pourront plus être enregistrés ni écoutés tant qu\'il n\'aura pas été téléchargé à nouveau ($size).';
  }

  @override
  String voice_downloadName(int index, int count) {
    return 'Modèle vocal ($index sur $count)';
  }

  @override
  String voice_downloadLicenceName(int index, int count) {
    return 'Licence du modèle vocal ($index sur $count)';
  }

  @override
  String voice_licencesLink(String credit) {
    return '$credit · Licences';
  }

  @override
  String get voice_licencesTitle => 'Licences du modèle vocal';

  @override
  String get voice_licencesIntro =>
      'Les messages vocaux sont encodés avec Mimi de Kyutai (CC BY 4.0) et débarrassés du bruit de fond avec RNNoise de Xiph (BSD-3-Clause). Voici les avis et les licences qui les accompagnent.';

  @override
  String get voice_licencesMissing =>
      'Les textes des licences se téléchargent avec le modèle vocal.';

  @override
  String get voice_noiseFilter => 'Filtre antibruit';

  @override
  String get voice_noiseFilterHint =>
      'Supprime le bruit de fond avant l\'envoi d\'un message';

  @override
  String get voice_quality => 'Qualité du son';

  @override
  String get voice_qualityLow => 'Basse';

  @override
  String get voice_qualityMedium => 'Moyenne';

  @override
  String get voice_qualityHigh => 'Haute';

  @override
  String get voice_qualityDrops =>
      'Un message plus long passe en qualité inférieure pour tenir';

  @override
  String voice_qualityPerPacket(String seconds) {
    return 'Environ $seconds s de parole par paquet';
  }

  @override
  String get voice_title => 'Message vocal';

  @override
  String get voice_cantRead => 'Impossible de lire ce message vocal';

  @override
  String get voice_newer =>
      'Ce message vocal nécessite un MeshTrax plus récent';

  @override
  String get voice_playOnPhone => 'Écoutez-le sur votre téléphone';

  @override
  String get voice_getVoice => 'Activer les messages vocaux';

  @override
  String voice_getVoiceHint(String size) {
    return 'Pour l\'écouter, ce téléphone a besoin du modèle vocal : $size.';
  }

  @override
  String get voice_offHint =>
      'Les messages vocaux sont désactivés sur ce téléphone.';

  @override
  String get voice_getVoiceTitle => 'Activer les messages vocaux ?';

  @override
  String voice_getVoiceBody(String size) {
    return 'MeshTrax télécharge le modèle vocal, $size, pour pouvoir enregistrer et écouter des messages vocaux. Gardez MeshTrax ouvert jusqu\'à la fin ; la progression s\'affiche aussi dans Paramètres de l\'application, Messagerie, Messages vocaux.';
  }

  @override
  String get voice_play => 'Lire';

  @override
  String get voice_stop => 'Arrêter';

  @override
  String get voice_preparing => 'Préparation…';

  @override
  String voice_partial(int have, int count) {
    return '$have paquets sur $count';
  }

  @override
  String get voice_noMemory =>
      'Pas assez de mémoire libre. Fermez d\'autres applications, puis réessayez.';

  @override
  String get voice_playFailed => 'La lecture a échoué';

  @override
  String voice_incoming(String name, int have, int count) {
    return 'Message vocal de $name : $have sur $count';
  }

  @override
  String voice_incomingLost(String name, int have, int count) {
    return 'Le message vocal de $name n\'est pas arrivé en entier ($have sur $count)';
  }

  @override
  String get voice_playWhatCame => 'Écouter ce qui est arrivé';

  @override
  String get voice_notConnected =>
      'Connectez une radio pour envoyer un message vocal';

  @override
  String get voice_radioTooOld =>
      'Le firmware de cette radio est trop ancien pour envoyer des messages vocaux. Il faut la version 1.15 ou plus récente.';

  @override
  String get voice_waitTitle => 'Patientez avant d\'envoyer';

  @override
  String voice_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Attendez $minutes minutes',
      one: 'Attendez une minute',
    );
    return '$_temp0 : sur les fréquences MeshCore, les photos, les TREX et les messages vocaux envoyés via des répéteurs partagent les ondes.';
  }

  @override
  String get voice_starting => 'Démarrage…';

  @override
  String get voice_recording => 'Enregistrement';

  @override
  String voice_recorded(String speech, String left) {
    return '$speech · il reste environ $left';
  }

  @override
  String get voice_recordHint =>
      'Les pauses sont raccourcies. L\'enregistrement s\'arrête tout seul quand le message est plein.';

  @override
  String get voice_finishing => 'Finalisation…';

  @override
  String get voice_full => 'Le message est plein';

  @override
  String voice_droppedTo(String quality) {
    return 'Qualité : $quality, pour que le message tienne';
  }

  @override
  String voice_ready(String length, int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets paquets',
      one: '1 paquet',
    );
    return '$length en $_temp0 + paquet de réparation';
  }

  @override
  String voice_waitAfter(int minutes) {
    return 'Ensuite, les photos, les TREX et les messages vocaux via des répéteurs attendent $minutes min';
  }

  @override
  String voice_openChannel(String channel) {
    return '$channel est ouvert : toute personne qui le rejoint peut entendre ceci.';
  }

  @override
  String get voice_send => 'Envoyer';

  @override
  String get voice_listen => 'Écouter';

  @override
  String get voice_again => 'Réenregistrer';

  @override
  String get voice_nothingHeard => 'Aucune parole entendue';

  @override
  String get voice_noMicrophone =>
      'MeshTrax n\'est pas autorisé à utiliser le micro. Autorisez l\'accès dans les paramètres du téléphone.';

  @override
  String get voice_failed => 'L\'enregistrement s\'est arrêté';

  @override
  String get repair_settingsTitle => 'Aider les autres à recevoir le reste';

  @override
  String get repair_settingsHint =>
      'Quand il manque à quelqu\'un une partie d\'une photo, d\'un message vocal ou d\'un TREX que vous avez reçu, votre téléphone peut la lui envoyer. Le téléphone le plus proche de cette personne envoie en premier.';

  @override
  String get repair_offerTitle => 'Aider les autres à recevoir le reste ?';

  @override
  String repair_offerBody(String channel) {
    return 'Les photos, les messages vocaux et les TREX voyagent sur le réseau maillé en petits morceaux. Parfois un morceau se perd, et la personne à qui il manque touche Demander le reste.\n\nQuelqu\'un sur $channel vient de le demander, et votre téléphone a les morceaux qui lui manquent.\n\nActivez cette option et votre téléphone pourra lui envoyer ces morceaux. Le téléphone le plus proche de cette personne envoie en premier, donc en général un seul envoie.\n\nCela utilise de temps en temps un peu du temps d\'antenne de votre radio. Vous pouvez changer cela à tout moment dans les Paramètres.';
  }

  @override
  String get repair_notNow => 'Plus tard';

  @override
  String get repair_turnOn => 'Activer';

  @override
  String keyClash_strip(int count) {
    return '$count contacts de la radio ont le même début de clé';
  }

  @override
  String get keyClash_title => 'Conflit de clés sur la radio';

  @override
  String get keyClash_risk =>
      'Les messages privés standard peuvent arriver au mauvais contact ou s\'afficher dans la mauvaise discussion';

  @override
  String keyClash_messaged(String when) {
    return 'Dernier envoi : $when';
  }

  @override
  String get keyClash_neverMessaged => 'Aucun message envoyé';

  @override
  String get keyClash_removeOthers => 'Supprimer les autres de la radio';

  @override
  String keyClash_removeConfirm(String names) {
    return 'Supprimer $names de la radio ? Vos discussions avec eux sont aussi supprimées.';
  }

  @override
  String keyClash_with(String names) {
    return 'Conflit de clé avec $names';
  }

  @override
  String get gif_cantLoad =>
      'Impossible de charger le GIF\nAppuyez pour réessayer';

  @override
  String get gif_tapToLoad => 'Appuyez pour charger le GIF';

  @override
  String get contacts_clockCorrected =>
      'L\'horloge de l\'expéditeur est fausse — heure de réception affichée';

  @override
  String get appSettings_privacy => 'Confidentialité';

  @override
  String get appSettings_termsOfUse => 'Conditions d\'utilisation';

  @override
  String get appSettings_noBlocked =>
      'Aucun utilisateur bloqué. Appuyez longuement sur un message pour bloquer ou signaler son expéditeur.';

  @override
  String get appSettings_blockedContact => 'Contact bloqué';

  @override
  String get appSettings_blockedChannelSender => 'Expéditeur de canal bloqué';

  @override
  String get appSettings_unblock => 'Débloquer';

  @override
  String get appSettings_connection => 'Connexion';

  @override
  String get appSettings_autoConnect => 'Connexion automatique au démarrage';

  @override
  String get appSettings_autoConnectSubtitle =>
      'Se connecte automatiquement au dernier appareil Bluetooth à l\'ouverture de l\'app. Déconnectez-vous depuis le menu pour choisir un autre appareil.';

  @override
  String get appSettings_autoFavorite =>
      'Mettre en favori en ouvrant une discussion';

  @override
  String get appSettings_autoFavoriteSubtitle =>
      'Marque automatiquement un contact comme favori quand vous commencez une discussion. La radio peut écraser un contact qui n\'est pas favori ; il est donc conseillé de laisser cette option activée.';

  @override
  String get appSettings_autoFavoriteOn => 'Favori automatique activé';

  @override
  String get appSettings_autoFavoriteOff => 'Favori automatique désactivé';

  @override
  String get appSettings_inlineGifs => 'GIF dans les discussions';

  @override
  String get appSettings_inlineGifsSubtitle =>
      'Affiche les liens Giphy comme des GIF animés dans les discussions';

  @override
  String get appSettings_gifsAsLinks => 'Envoyer les GIF sous forme de liens';

  @override
  String get appSettings_gifsAsLinksSubtitle =>
      'Envoie un lien https Giphy au lieu d\'un code g:. Les personnes dont l\'app ne lit pas les codes g: peuvent appuyer sur le lien pour voir le GIF.';

  @override
  String get signal_wait => 'Attente';

  @override
  String notification_reacted(String emoji) {
    return 'A réagi avec $emoji';
  }

  @override
  String get notification_sentGif => 'A envoyé un GIF';

  @override
  String get notification_sentDrawing => 'A envoyé un dessin';

  @override
  String get background_title => 'MeshTrax en cours d\'exécution';

  @override
  String get background_text => 'Maintient la radio connectée';

  @override
  String get background_channelName => 'MeshTrax en arrière-plan';

  @override
  String get background_channelDescription =>
      'Maintient MeshTrax en marche en arrière-plan.';

  @override
  String get discoveredContacts_deleteSubtitle =>
      'Retire les contacts découverts de cet appareil.';

  @override
  String get discoveredContacts_includeRepeaters => 'Inclure les répéteurs';

  @override
  String discoveredContacts_olderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'De plus de $days jours',
      one: 'De plus de 1 jour',
    );
    return '$_temp0';
  }

  @override
  String discoveredContacts_deletedOlderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Contacts découverts de plus de $days jours supprimés.',
      one: 'Contacts découverts de plus de 1 jour supprimés.',
    );
    return '$_temp0';
  }

  @override
  String get discoveredContacts_all => 'Tous les contacts découverts';

  @override
  String get discoveredContacts_deletedAll =>
      'Tous les contacts découverts ont été supprimés.';

  @override
  String repeater_settingsFailedCount(int failed, int total, String first) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed sur $total ont échoué : $first',
      one: '1 sur $total a échoué : $first',
    );
    return '$_temp0';
  }

  @override
  String chat_retryingCount(int attempt, int max) {
    return 'Nouvel essai ($attempt/$max)';
  }

  @override
  String chat_via(String path) {
    return 'via $path';
  }

  @override
  String chat_unknownAuthor(String id) {
    return 'Inconnu [$id]';
  }

  @override
  String get map_publicKeyPrefixHint => 'p. ex. ab12';

  @override
  String get common_unknown => 'Inconnu';

  @override
  String get backup_abortedNotConnected =>
      'Sauvegarde interrompue : la radio n\'est pas connectée';

  @override
  String backup_abortedTimeout(String step) {
    return 'Sauvegarde interrompue : $step ne s\'est pas terminée à temps';
  }

  @override
  String get backup_stepChannelSync => 'la synchronisation des canaux';

  @override
  String get backup_stepContactSync => 'la synchronisation des contacts';

  @override
  String get backup_stepFullContactSync =>
      'la synchronisation complète des contacts';

  @override
  String get restore_identityNotAccepted =>
      'La clé d\'identité de la radio n\'a pas été acceptée';

  @override
  String restore_notAccepted(String what) {
    return 'Non accepté : $what';
  }

  @override
  String restore_commandNotAccepted(String command) {
    return 'La commande « $command » n\'a pas été acceptée';
  }

  @override
  String restore_commandNoReply(String command) {
    return 'La commande « $command » n\'a reçu aucune réponse';
  }

  @override
  String restore_channelNotAccepted(String name) {
    return 'Le canal « $name » n\'a pas été accepté';
  }

  @override
  String restore_channelSlotNotAccepted(int slot) {
    return 'L\'emplacement de canal $slot n\'a pas été accepté';
  }

  @override
  String restore_channelSlotNotCleared(int slot) {
    return 'L\'emplacement de canal $slot n\'a pas été vidé';
  }

  @override
  String restore_contactNotAccepted(String name) {
    return 'Le contact « $name » n\'a pas été accepté';
  }

  @override
  String get restore_identityNotConfirmed =>
      'La radio n\'a pas confirmé à temps l\'identité restaurée';

  @override
  String get restore_contactsStillSyncing =>
      'La liste des contacts était encore en cours de synchronisation à la fin de la restauration';

  @override
  String channelHealth_noName(int slot) {
    return 'L\'emplacement $slot a une clé mais pas de nom.';
  }

  @override
  String channelHealth_duplicate(String slots, String name) {
    return 'Canal en double : les emplacements $slots partagent la même clé ($name). Supprimez l\'emplacement en trop.';
  }

  @override
  String channelHealth_sharedHash(String names) {
    return 'Les canaux $names partagent le même hash radio : la remise fonctionne toujours, mais le décodage est plus lent et le trafic paraît identique à qui écoute.';
  }

  @override
  String get restore_whyNotInBackup => 'absent de la sauvegarde';

  @override
  String get restore_whyUnsupported =>
      'non pris en charge par le firmware de cette radio';

  @override
  String get restore_whyOnOffOnly =>
      'cette radio ne peut que l\'activer ou le désactiver, et la sauvegarde autorise certains types mais pas d\'autres';

  @override
  String get restore_whyNoWifi => 'cette radio n\'a pas de WiFi';

  @override
  String restore_settingNote(String what, String why) {
    return '$what ($why)';
  }

  @override
  String get restore_repeatTurnedOff =>
      'La répétition par le client a été désactivée : la fréquence sauvegardée n\'autorise pas la répétition';

  @override
  String get restore_wifiPasswordNote =>
      'Mot de passe WiFi (les sauvegardes ne le gardent jamais : saisissez-le dans les réglages WiFi, puis redémarrez la radio)';

  @override
  String get restore_labelRadioSettings => 'Réglages radio';

  @override
  String get restore_labelTxPower => 'Puissance d\'émission';

  @override
  String get restore_labelPathHashSize => 'Taille du hash de chemin';

  @override
  String get restore_labelTelemetryAdvert =>
      'Réglages de télémétrie et des annonces';

  @override
  String get restore_labelAutoAddSettings =>
      'Réglages d\'ajout automatique des contacts';

  @override
  String get restore_labelFloodScope => 'Région de diffusion par défaut';

  @override
  String get restore_labelTuning => 'Réglages d\'ajustement';

  @override
  String restore_labelSetting(String key) {
    return 'Réglage $key';
  }

  @override
  String get restore_labelClientRepeat => 'Répétition par le client';

  @override
  String get restore_labelTelemetrySharing => 'Partage de la télémétrie';

  @override
  String get restore_labelAutoAdd => 'Ajout automatique des contacts';

  @override
  String get restore_labelAutoAddHops =>
      'Limite de sauts pour l\'ajout automatique';

  @override
  String restore_labelRadioSettingsNamed(String names) {
    return 'Réglages radio $names';
  }

  @override
  String get restore_labelCliSettings => 'Réglages en ligne de commande';

  @override
  String get restore_labelWifi => 'WiFi';

  @override
  String get backup_notSavedTelemetry => 'partage de la télémétrie';

  @override
  String get backup_notSavedAdvertLocation => 'position dans les annonces';

  @override
  String get backup_notSavedMultiAcks => 'accusés de réception multiples';

  @override
  String get backup_notSavedAutoAdd => 'ajout automatique des contacts';

  @override
  String get backup_notSavedAutoAddHops =>
      'limite de sauts pour l\'ajout automatique';

  @override
  String get backup_notSavedClientRepeat => 'répétition par le client';

  @override
  String get backup_notSavedPathHash => 'taille du hash de chemin';

  @override
  String get backup_notSavedFloodScope => 'région de diffusion par défaut';

  @override
  String get backup_notSavedTuning => 'ajustement';

  @override
  String get backup_notSavedCli => 'réglages en ligne de commande';

  @override
  String get settings_infoFirmwareVersion => 'Version du firmware';

  @override
  String get settings_infoProtocolVersion => 'Version du protocole';

  @override
  String get settings_infoTransportType => 'Type de connexion';

  @override
  String get settings_infoCurrentTxPower => 'Puissance d\'émission actuelle';

  @override
  String get settings_infoMaxTxPower => 'Puissance d\'émission maximale';

  @override
  String get settings_infoFrequency => 'Fréquence';

  @override
  String get settings_infoSpreadingFactor => 'Facteur d\'étalement (SF)';

  @override
  String get settings_infoCodingRate => 'Taux de codage (CR)';

  @override
  String get settings_pathHashSize => 'Taille du hash de chemin';

  @override
  String get settings_pathHashSizeSubtitle =>
      'Régler la taille du hash de chemin (1 à 2 octets)';

  @override
  String get settings_forgetRoutes => 'Oublier toutes les routes';

  @override
  String get settings_forgetRoutesSubtitle =>
      'Réapprend chaque route avec la taille de hash actuelle. Le prochain message à chaque contact part une fois à tout le réseau.';

  @override
  String get settings_purgeContacts => 'Purger les contacts';

  @override
  String get settings_purgeContactsSubtitle =>
      'Retirer de l\'appareil les contacts non favoris';

  @override
  String get settings_backUp => 'Sauvegarder cette radio';

  @override
  String get settings_backUpSubtitle =>
      'Enregistrer dans un fichier l\'identité, les réglages, les canaux et les contacts de la radio, ainsi que les réglages de l\'appli';

  @override
  String get settings_restore => 'Restaurer cette radio';

  @override
  String get settings_restoreSubtitle =>
      'Configurer la radio à partir d\'un fichier de sauvegarde';

  @override
  String get settings_noLearnedRoutes => 'La radio n\'a aucune route apprise.';

  @override
  String settings_forgetRoutesConfirm(int routes, int bytes) {
    String _temp0 = intl.Intl.pluralLogic(
      routes,
      locale: localeName,
      other: 'La radio garde $routes routes apprises',
      one: 'La radio garde 1 route apprise',
    );
    String _temp1 = intl.Intl.pluralLogic(
      bytes,
      locale: localeName,
      other: '$bytes octets',
      one: '1 octet',
    );
    return '$_temp0, chacune avec la taille de hash avec laquelle elle a été apprise. Les oublier fait partir le prochain message à chaque contact une fois à tout le réseau, puis réapprendre la route sur $_temp1.';
  }

  @override
  String get settings_forget => 'Oublier';

  @override
  String get settings_forgettingRoutes => 'Oubli des routes…';

  @override
  String settings_forgotRoutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routes oubliées.',
      one: '1 route oubliée.',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeHelp =>
      'Choisissez le nombre d\'octets par saut. Un hash plus grand réduit les collisions mais diminue le nombre maximal de sauts (1 octet ≈ 64 sauts, 2 octets ≈ 32 sauts).';

  @override
  String settings_pathHashBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count octets',
      one: '1 octet',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeUpdated =>
      'Taille du hash de chemin mise à jour.';

  @override
  String get settings_purgeContactsConfirm =>
      'Cela retire des contacts de la mémoire de l\'appareil. Impossible d\'annuler sans sauvegarde.';

  @override
  String get settings_purgeIncludeFavorites => 'Inclure les favoris';

  @override
  String get settings_purgeIncludeFavoritesSubtitle =>
      'Si coché, même les contacts marqués d\'une étoile seront retirés.';

  @override
  String get settings_purge => 'Purger';

  @override
  String get settings_backUpConfirmTitle => 'Sauvegarder cette radio ?';

  @override
  String get settings_backUpConfirm =>
      'La sauvegarde enregistre l\'identité, le nom, les réglages radio, les canaux et les contacts de la radio, ainsi que les réglages de cette appli.\n\nLe fichier contient la clé privée de la radio, les clés des canaux et les mots de passe enregistrés des relais. Toute personne qui a le fichier peut lire vos messages et envoyer en tant que cette radio : rangez-le en lieu sûr.\n\nSeuls les réglages que le firmware de cette radio indique sont enregistrés. Ceux qui n\'existent que sur l\'écran de la radio elle-même (comme le buzzer) ne sont pas inclus.';

  @override
  String get settings_backUpAction => 'Sauvegarder';

  @override
  String get settings_backupReadingSettings => 'Lecture des réglages radio...';

  @override
  String get settings_backingUp => 'Sauvegarde en cours';

  @override
  String settings_backupReadingContact(int done, int total) {
    return 'Lecture du contact $done sur $total...';
  }

  @override
  String settings_backupFailed(String error) {
    return 'Échec de la sauvegarde : $error';
  }

  @override
  String settings_backupSavedTo(String path) {
    return 'Sauvegarde enregistrée dans : $path';
  }

  @override
  String get settings_backupUnknownFirmware => 'version inconnue';

  @override
  String get settings_backupSavedNoKey =>
      'Sauvegarde enregistrée sans clé d\'identité';

  @override
  String get settings_backupSaved => 'Sauvegarde enregistrée';

  @override
  String get settings_backupNoKeyExplained =>
      'Le firmware de cette radio ne permet pas d\'exporter sa clé d\'identité. Restaurer cette sauvegarde donnera à la radio une nouvelle identité, et vos contacts devront d\'abord la recevoir avant de pouvoir lui écrire.';

  @override
  String settings_backupNotSaved(String firmware, String settings) {
    return 'Le firmware de cette radio ($firmware) n\'indique pas ces réglages, ils n\'ont donc pas été enregistrés : $settings. Restaurer cette sauvegarde les laisse tels qu\'ils sont sur la radio.';
  }

  @override
  String get settings_backupParseFailed =>
      'Impossible de lire les données de la sauvegarde. Vérifiez que c\'est un fichier de sauvegarde MeshTrax valide.';

  @override
  String settings_restoringContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restauration de $count contacts...',
      one: 'Restauration de 1 contact...',
    );
    return '$_temp0';
  }

  @override
  String get settings_contactsRestored => 'Contacts restaurés.';

  @override
  String get settings_restoreConfirmTitle => 'Restaurer cette radio ?';

  @override
  String settings_restoreBackupOf(String name, int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts contacts',
      one: '1 contact',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels canaux',
      one: '1 canal',
    );
    return 'Sauvegarde de « $name », avec $_temp0 et $_temp1.';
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
      other: '$contacts contacts',
      one: '1 contact',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels canaux',
      one: '1 canal',
    );
    return 'Sauvegarde de « $name », faite le $made, avec $_temp0 et $_temp1.';
  }

  @override
  String get settings_restoreReplaces =>
      'Cela remplace tout sur la radio connectée : son identité, son nom, ses réglages radio, ses canaux et ses contacts. C\'est irréversible.';

  @override
  String get settings_restoreReplacesOrApp =>
      'Cela remplace tout sur la radio connectée : son identité, son nom, ses réglages radio, ses canaux et ses contacts. Vous pouvez aussi remplacer les réglages de cette appli par ceux de la sauvegarde. C\'est irréversible.';

  @override
  String get settings_restoreNoIdentity =>
      'Cette sauvegarde n\'a pas de clé d\'identité : la radio garde son identité actuelle.';

  @override
  String settings_restoreNewerFirmware(String backup, String radio) {
    return 'La sauvegarde vient d\'une radio au firmware plus récent ($backup) que celle-ci ($radio). Les réglages que cette radio n\'a pas restent tels quels.';
  }

  @override
  String get settings_restoreRadioOnly => 'Radio seulement';

  @override
  String get settings_restoreRadioAndApp => 'Radio + réglages de l\'appli';

  @override
  String get settings_restoreAction => 'Restaurer';

  @override
  String get settings_restoreStarting => 'Démarrage...';

  @override
  String get settings_restoring => 'Restauration en cours';

  @override
  String get settings_restoreStepIdentity => 'Restauration de l\'identité...';

  @override
  String settings_restoreStepSettings(int done, int total) {
    return 'Écriture des réglages ($done sur $total)...';
  }

  @override
  String settings_restoreStepChannels(int done, int total) {
    return 'Écriture des canaux ($done sur $total)...';
  }

  @override
  String settings_restoreStepRemoveContacts(int done, int total) {
    return 'Retrait des contacts absents de la sauvegarde ($done sur $total)...';
  }

  @override
  String settings_restoreStepContacts(int done, int total) {
    return 'Écriture des contacts ($done sur $total)...';
  }

  @override
  String get settings_restoreStepResync => 'Relecture de la radio...';

  @override
  String settings_restoreFailed(String error) {
    return 'Échec de la restauration : $error';
  }

  @override
  String settings_restoreSummaryCounts(int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts contacts',
      one: '1 contact',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels canaux',
      one: '1 canal',
    );
    return '$_temp0 et $_temp1 restaurés.';
  }

  @override
  String get settings_restoreIdentityRestored =>
      'La radio utilise maintenant l\'identité sauvegardée. Si la radio d\'origine est toujours configurée, n\'en laissez qu\'une allumée.';

  @override
  String get settings_restoreIdentityUnsupported =>
      'Le firmware de cette radio ne permet pas d\'importer une clé d\'identité : elle garde la sienne.';

  @override
  String get settings_restoreIdentityMissing =>
      'La sauvegarde n\'a pas de clé d\'identité : la radio garde la sienne.';

  @override
  String settings_restoreContactsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count contacts absents de la sauvegarde ont été retirés de la radio.',
      one: '1 contact absent de la sauvegarde a été retiré de la radio.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreChannelsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count canaux ne tenaient pas sur cette radio et ont été ignorés.',
      one: '1 canal ne tenait pas sur cette radio et a été ignoré.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreProblems(String list) {
    return 'Problèmes :\n$list';
  }

  @override
  String settings_restoreLeftUnchanged(String list) {
    return 'Inchangé :\n$list';
  }

  @override
  String get settings_restoreRestartApp =>
      'Redémarrez l\'appli pour appliquer tous les réglages restaurés.';

  @override
  String get settings_restoreFinishedWithProblems =>
      'Restauration terminée avec des problèmes';

  @override
  String get settings_restoreComplete => 'Restauration terminée';

  @override
  String get settings_restoreRestartRadio => 'Redémarrer la radio';

  @override
  String get settings_restoreDone => 'Terminé';

  @override
  String get nearby_listening => 'Écoute...';

  @override
  String get nearby_repeater => 'Relais';

  @override
  String get nearby_up => '↑ Mont.';

  @override
  String get nearby_down => '↓ Desc.';

  @override
  String get nearby_waiting => 'En attente de réponses...';

  @override
  String get nearby_noneHeard => 'Aucun relais entendu pour l\'instant.';

  @override
  String get nearby_asking => 'Interrogation des relais qui vous entendent...';

  @override
  String nearby_answeredSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count relais ont répondu jusqu\'ici...',
      one: '1 relais a répondu jusqu\'ici...',
    );
    return '$_temp0';
  }

  @override
  String get nearby_tapDiscover =>
      'Touchez Discover pour demander quels relais vous entendent en ce moment.';

  @override
  String nearby_noAnswer(String ago) {
    return 'Aucun relais n\'a répondu (il y a $ago). Les relais répondent au plus 4 fois toutes les 2 minutes : réessayez dans un instant.';
  }

  @override
  String nearby_answeredAgo(int count, String ago) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count relais ont répondu (il y a $ago)',
      one: '1 relais a répondu (il y a $ago)',
    );
    return '$_temp0';
  }

  @override
  String nearby_rowAnswered(String ago) {
    return 'a répondu il y a $ago';
  }

  @override
  String nearby_rowHeard(String ago) {
    return 'entendu il y a $ago';
  }

  @override
  String nearby_shareCode(int count, String code) {
    return '$count partagent $code';
  }

  @override
  String nearby_nearest(String distance) {
    return 'le plus proche à $distance';
  }

  @override
  String get nearby_noPosition => 'sans position';

  @override
  String get nearby_notInContacts => 'Pas dans les contacts';

  @override
  String nearby_ambiguous(int count) {
    return '$count contacts partagent ce code : impossible de savoir lequel';
  }

  @override
  String get nearby_codeOnly =>
      'Seul son code est connu : Discover pour se connecter';

  @override
  String contacts_autoAdded(String name) {
    return '$name a été ajouté automatiquement aux contacts.';
  }

  @override
  String contacts_couldNotSave(String name) {
    return 'Impossible d\'enregistrer $name dans les contacts.';
  }

  @override
  String get qr_cameraNotSupported =>
      'Caméra non prise en charge.\nUtilisez le bouton de la galerie.';

  @override
  String get qr_cameraPermissionDenied =>
      'Accès à la caméra refusé.\nAutorisez l\'accès à la caméra dans les réglages.';

  @override
  String get qr_cameraUnsupportedDevice =>
      'Caméra non prise en charge sur cet appareil.';

  @override
  String qr_cameraFailed(String details) {
    return 'Impossible de démarrer la caméra.\n$details';
  }

  @override
  String get map_failedToLoad => 'La carte n\'a pas pu être chargée.';

  @override
  String get offlineMaps_startFailed =>
      'Impossible de démarrer le téléchargement';

  @override
  String get offlineMaps_restartFailed =>
      'Impossible de reprendre le téléchargement';

  @override
  String get offlineMaps_installFailed => 'Impossible d\'installer la carte';

  @override
  String get offlineMaps_copyDriveRemoved => 'Le lecteur a été retiré';

  @override
  String get terms_title => 'Règles de la communauté';

  @override
  String get terms_body =>
      'MeshTrax vous permet d\'échanger des messages sur un réseau maillé LoRa décentralisé. En continuant, vous acceptez nos Conditions d\'utilisation :\n\n• Aucun contenu choquant, injurieux, harcelant ou illégal.\n• Tolérance zéro pour ce type de contenu et de comportement.\n• Vous pouvez signaler un contenu et bloquer un utilisateur depuis n\'importe quel message.\n\nLe contenu circule de pair à pair ; le développeur ne l\'héberge ni ne le contrôle, mais il donne suite aux signalements. Les Conditions complètes sont dans Paramètres → Confidentialité.';

  @override
  String get terms_decline => 'Refuser';

  @override
  String get terms_agree => 'J\'accepte';

  @override
  String get report_noEmailApp =>
      'Aucune appli de messagerie pour envoyer le signalement.';

  @override
  String get offlineMaps_fileMissing => 'Le fichier téléchargé est introuvable';

  @override
  String get offlineMaps_checkFailed =>
      'Le fichier n\'a pas passé la vérification';

  @override
  String get offlineMaps_notOnDrive => 'Le fichier n\'est pas sur le lecteur';

  @override
  String get offlineMaps_copyFailed => 'Impossible de copier depuis le lecteur';

  @override
  String get offlineMaps_couldNotCheck =>
      'Impossible de vérifier le fichier téléchargé';

  @override
  String get offlineMaps_noConnection => 'Pas de connexion au serveur';

  @override
  String get offlineMaps_storageOrNetworkError =>
      'Erreur de stockage ou de réseau';

  @override
  String get offlineMaps_badAddress => 'Adresse de téléchargement non valide';

  @override
  String get offlineMaps_resumeFailed =>
      'Impossible de poursuivre le téléchargement là où il s\'est arrêté';

  @override
  String get offlineMaps_unknownError => 'Erreur inconnue';

  @override
  String get offlineMaps_fileInstallFailed =>
      'Impossible d\'installer le fichier téléchargé';

  @override
  String get healthRule_radioNameTitle =>
      'La radio porte encore son nom par défaut';

  @override
  String get healthRule_radioNameWhy =>
      'Votre radio utilise encore son nom par défaut, une suite de lettres et de chiffres, si bien que personne ne sait qui vous êtes.';

  @override
  String get healthRule_radioFrequencyTitle =>
      'La radio n\'utilise pas de préréglage régional';

  @override
  String get healthRule_radioFrequencyWhy =>
      'Les réglages de la radio ne correspondent à aucun préréglage régional de l\'application. Si votre réseau local utilise un préréglage, vous risquez de ne pas l\'entendre ou de ne pas être entendu.';

  @override
  String get healthRule_radioFactorySettingsTitle =>
      'La radio est encore sur sa fréquence d\'usine';

  @override
  String get healthRule_radioFactorySettingsWhy =>
      'En dehors de l\'UE, du Royaume-Uni et de la Suisse, choisissez le préréglage de votre région pour entendre votre réseau local et être entendu. Si ces réglages correspondent déjà à votre réseau local, touchez « Ne plus afficher ».';

  @override
  String get healthRule_radioPositionTitle => 'La radio n\'a pas de position';

  @override
  String get healthRule_radioGpsTitle => 'Le GPS est désactivé';

  @override
  String get healthRule_radioGpsFix => 'Activer le GPS.';

  @override
  String get healthRule_radioAutoAddUsersTitle =>
      'L\'ajout automatique des utilisateurs est désactivé';

  @override
  String get healthRule_radioAutoAddUsersWhy =>
      'Les personnes que vous entendez ne sont pas enregistrées sur votre radio, et elle ne peut lire les messages privés que des contacts enregistrés. Une nouvelle personne ne peut pas vous joindre tant que vous ne l\'avez pas ajoutée.';

  @override
  String get healthRule_radioAutoAddUsersFix =>
      'Activer l\'ajout automatique des utilisateurs.';

  @override
  String get healthRule_radioAutoAddRepeatersTitle =>
      'L\'ajout automatique des répéteurs est activé';

  @override
  String get healthRule_radioAutoAddRepeatersWhy =>
      'Chaque répéteur entendu prend une place dans la liste de contacts limitée de la radio, et il en reste moins pour les personnes. L\'application liste quand même ceux qu\'elle entend : vous pouvez en ajouter un quand vous en avez besoin.';

  @override
  String get healthRule_radioAutoAddRepeatersFix =>
      'Désactiver l\'ajout automatique des répéteurs.';

  @override
  String get healthRule_radioAutoAddRoomsTitle =>
      'L\'ajout automatique des room servers est activé';

  @override
  String get healthRule_radioAutoAddRoomsWhy =>
      'Chaque room server entendu prend une place dans la liste de contacts limitée de la radio, et il en reste moins pour les personnes. L\'application liste quand même ceux qu\'elle entend : vous pouvez ajouter ceux que vous utilisez.';

  @override
  String get healthRule_radioAutoAddRoomsFix =>
      'Désactiver l\'ajout automatique des room servers.';

  @override
  String get healthRule_radioAutoAddSensorsTitle =>
      'L\'ajout automatique des capteurs est activé';

  @override
  String get healthRule_radioAutoAddSensorsWhy =>
      'Chaque capteur entendu prend une place dans la liste de contacts limitée de la radio, et il en reste moins pour les personnes. L\'application liste quand même ceux qu\'elle entend : vous pouvez ajouter ceux que vous utilisez.';

  @override
  String get healthRule_radioAutoAddSensorsFix =>
      'Désactiver l\'ajout automatique des capteurs.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestTitle =>
      'L\'écrasement du contact le plus ancien est désactivé';

  @override
  String get healthRule_radioAutoAddOverwriteOldestWhy =>
      'Quand la liste de contacts est pleine, les nouveaux contacts ne sont pas enregistrés. Ce réglage fait de la place en remplaçant le contact le plus ancien qui n\'est pas un favori. Un contact remplacé quitte vos discussions une fois ses messages lus, et ceux-ci sont conservés. Lui répondre le rajoute.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestFix =>
      'Activer l\'écrasement du contact le plus ancien.';

  @override
  String get healthRule_radioClientRepeatTitle =>
      'Cette radio répète le trafic des autres';

  @override
  String get healthRule_radioClientRepeatWhy =>
      'La répétition client est activée. Une radio reliée à un téléphone qui répète ajoute du bruit au réseau et vide sa batterie plus vite.';

  @override
  String get healthRule_radioPathHashWidthTitle =>
      'La radio utilise des codes de répéteur de 1 octet';

  @override
  String get healthRule_radioPathHashWidthWhy =>
      'Pathfinder ne peut pas apprendre à partir de codes de 1 octet, car trop de répéteurs partagent le même ; il ne fonctionnera donc pas correctement. Passez aux codes de 2 octets. Les répéteurs dont le firmware est antérieur à 1.14 ne les relaient pas.';

  @override
  String get healthRule_radioPathHashWidthFix =>
      'Passer cette radio aux codes de répéteur de 2 octets.';

  @override
  String healthRule_radioFirmwareTitle(String version) {
    return 'Le firmware de la radio est antérieur à $version';
  }

  @override
  String get healthRule_radioFirmwareWhy =>
      'Un firmware plus récent corrige des bugs et ajoute des fonctions que cette application sait utiliser. La mise à jour demande un ordinateur avec Chrome ou Edge.';

  @override
  String get healthRule_firmwareFlasher =>
      'Ouvrir l\'outil de flashage du firmware';

  @override
  String get healthRule_radioTraxFirmwareTitle =>
      'Cette radio ne peut pas relayer, le mode TRAX ne fonctionnera donc pas';

  @override
  String get healthRule_radioTraxFirmwareWhy =>
      'Le mode TRAX a besoin que la radio relaie pour le groupe, ce qui demande le firmware 1.13 ou plus récent. Il n\'y a pas d\'internet sur le terrain pour la mettre à jour : faites-le avant le départ.';

  @override
  String get healthRule_radioClockTitle =>
      'L\'horloge de la radio est très décalée';

  @override
  String get healthRule_radioClockWhy =>
      'La radio inscrit sa propre heure sur ses annonces et sur le moment où elle a entendu chaque contact pour la dernière fois. Quand l\'horloge est très décalée, les autres radios peuvent afficher une heure fausse pour vous et risquent d\'ignorer vos annonces.';

  @override
  String get healthRule_radioClockFix =>
      'Régler l\'horloge de la radio sur celle de cet appareil.';

  @override
  String get healthRule_radioClockAhead =>
      'L\'horloge de la radio est en avance sur cet appareil. Le firmware ne recule pas une horloge, l\'application ne peut donc pas corriger cela.';

  @override
  String get healthRule_radioContactsFullTitle =>
      'La table des contacts est presque pleine';

  @override
  String get healthRule_radioContactsFullWhy =>
      'Quand la liste de contacts de la radio est pleine, elle ne peut ajouter personne de nouveau, sauf en écrasant le contact le plus ancien qui n\'est pas un favori.';

  @override
  String get healthRule_radioStorageFullTitle =>
      'La mémoire de la radio est presque pleine';

  @override
  String get healthRule_radioStorageFullWhy =>
      'La radio garde les contacts et les réglages dans une petite mémoire flash. Quand elle est pleine, les enregistrements peuvent échouer.';

  @override
  String get healthRule_radioBatteryLowTitle =>
      'La batterie de la radio est faible';

  @override
  String get healthRule_radioChannelsTitle =>
      'Des emplacements de canal demandent votre attention';

  @override
  String get healthRule_radioChannelsWhy =>
      'Deux emplacements partagent une clé, un emplacement avec une clé n\'a pas de nom, ou deux canaux se ressemblent sur les ondes. Le détail figure ci-dessous.';

  @override
  String get healthRule_radioSecondAppTitle =>
      'Une autre application semble utiliser cette radio';

  @override
  String get healthRule_radioSecondAppWhy =>
      'Les messages et les réglages peuvent se mélanger. Fermez l\'autre application. Cet avertissement reste affiché jusqu\'à votre prochaine connexion.';

  @override
  String get healthRule_regionsNoPlainNearbyTitle =>
      'Les répéteurs proches ne répètent que les messages avec une région';

  @override
  String get healthRule_regionsNoPlainNearbyWhy =>
      'Les répéteurs qui ont répondu récemment à votre Discover ne relaient pas les messages sans région, comme Public. Placez vos canaux dans une région qu\'ils relaient : Paramètres → Régions les liste.';

  @override
  String get healthRule_regionsChannelNotCarriedTitle =>
      'La région d\'un canal n\'est pas relayée à proximité';

  @override
  String get healthRule_regionsChannelNotCarriedWhy =>
      'Aucun répéteur ayant répondu récemment à votre Discover ne relaie ces régions : les messages de ces canaux ne vont donc pas plus loin que les radios à portée.';

  @override
  String get healthRule_appMapWifiOnlyTitle =>
      'Téléchargements autorisés sur les données mobiles';

  @override
  String get healthRule_appMapWifiOnlyFix => 'Télécharger uniquement en Wi-Fi.';

  @override
  String get healthRule_appMapThemeTitle => 'Thème de la carte';

  @override
  String get healthRule_appMapThemeFix =>
      'Utiliser le thème clair de la carte.';

  @override
  String get healthRule_appNotificationsOffTitle =>
      'Les notifications sont désactivées';

  @override
  String get healthRule_appNotificationsOffWhy =>
      'Vous ne serez pas averti des nouveaux messages tant que l\'application n\'est pas ouverte.';

  @override
  String get healthRule_appNotificationsOffFix => 'Activer les notifications.';

  @override
  String get healthRule_appNotificationsBlockedTitle =>
      'Cet appareil bloque les notifications';

  @override
  String get healthRule_appNotificationsBlockedWhy =>
      'Les notifications sont activées dans MeshTrax, mais cet appareil ne les autorise pas toutes : certaines, voire toutes, n\'apparaîtront pas.';

  @override
  String get healthRule_appSosDndTitle =>
      'Les alertes SOS ne passent pas le mode Ne pas déranger';

  @override
  String get healthRule_appSosDndWhy =>
      'Si quelqu\'un de votre groupe envoie un SOS la nuit alors que ce téléphone est en mode Ne pas déranger, le téléphone le garde silencieux, voire ne l\'affiche pas du tout, et il ne vous réveillera pas. Autorisez les alertes SOS à passer outre le mode Ne pas déranger.';

  @override
  String get healthRule_appSosAlarmVolumeTitle =>
      'Le volume de l\'alarme est coupé ou faible';

  @override
  String get healthRule_appSosAlarmVolumeWhy =>
      'Une alerte SOS sonne au volume d\'alarme de ce téléphone, celui de son réveil, et non au volume de la sonnerie ou des médias. S\'il est coupé ou faible, un SOS la nuit risque de ne pas vous réveiller.';

  @override
  String get healthRule_appNotifyDmTitle =>
      'Les notifications des messages privés sont désactivées';

  @override
  String get healthRule_appNotifyDmWhy =>
      'Vous ne saurez pas que quelqu\'un vous a envoyé un message privé tant que l\'application n\'est pas ouverte.';

  @override
  String get healthRule_appNotifyDmFix =>
      'Activer les notifications des messages privés.';

  @override
  String get healthRule_appNotifyChannelTitle =>
      'Les notifications des messages de canal sont désactivées';

  @override
  String get healthRule_appNotifyChannelWhy =>
      'Vous ne serez pas averti des nouveaux messages dans vos canaux tant que l\'application n\'est pas ouverte. Si un canal est trop actif, mettez plutôt ce canal en sourdine.';

  @override
  String get healthRule_appNotifyChannelFix =>
      'Activer les notifications des messages de canal.';

  @override
  String get healthRule_appNotifyMentionTitle =>
      'Les notifications de mention sont désactivées';

  @override
  String get healthRule_appNotifyMentionWhy =>
      'Vous ne saurez pas quand quelqu\'un vous mentionne ou vous répond. Avec ces notifications, vous êtes averti même dans les canaux que vous avez mis en sourdine.';

  @override
  String get healthRule_appNotifyMentionFix =>
      'Activer les notifications de mention.';

  @override
  String get healthRule_appNotifyAdvertTitle =>
      'Les notifications d\'annonce sont activées';

  @override
  String get healthRule_appNotifyAdvertWhy =>
      'Vous recevez une notification chaque fois qu\'une nouvelle radio ou un nouveau répéteur est entendu, ce qui s\'accumule vite sur un réseau chargé.';

  @override
  String get healthRule_appNotifyAdvertFix =>
      'Désactiver les notifications d\'annonce.';

  @override
  String get healthRule_appNotifyPublicChannelTitle =>
      'Le canal Public vous envoie des notifications';

  @override
  String get healthRule_appNotifyPublicChannelWhy =>
      'Tout le monde sur le réseau peut écrire dans Public, il peut donc vous notifier souvent. Mettez-le en sourdine et laissez les notifications de mention activées : vous saurez toujours quand quelqu\'un vous parle ou parle de vous.';

  @override
  String get healthRule_appNotifyPublicChannelFix =>
      'Mettre le canal Public en sourdine.';

  @override
  String get healthRule_appMessageTracingTitle =>
      'Le traçage des messages est désactivé';

  @override
  String get healthRule_appMessageTracingFix =>
      'Activer le traçage des messages.';

  @override
  String get healthRule_appDmRetriesTitle =>
      'Les messages privés ont trop peu d\'essais';

  @override
  String get healthRule_appDmRetriesWhy =>
      'Avec moins de 4 essais, un message privé a un essai sur un itinéraire avant que l\'application ne l\'envoie vers tout le réseau. Avec 4 ou 5, il peut d\'abord avoir un deuxième essai sur un itinéraire, si l\'application en a un à essayer, et plus de messages arrivent sans partir vers tout le réseau. Sinon, l\'essai supplémentaire part vers tout le réseau.';

  @override
  String get healthRule_appDmRetriesFix =>
      'Régler les essais des messages privés sur 4.';

  @override
  String get healthRule_appChannelRetriesTitle =>
      'Nouveaux essais des messages de canal';

  @override
  String get healthRule_appChannelRetriesFix =>
      'Régler les nouveaux essais des messages de canal sur 1.';

  @override
  String get healthRule_appChannelRetriesObserversTitle =>
      'Donner plus d\'essais aux messages de canal non entendus';

  @override
  String get healthRule_appChannelRetriesObserversWhy =>
      'Quand votre radio n\'entend aucun répéteur relayer un message de canal, MeshTrax le renvoie au plus une fois. Avec « Vérifier les envois auprès d\'observateurs » activé, l\'application interroge d\'abord le serveur d\'observateurs et ne renvoie jamais un message qu\'un observateur a entendu : les essais supplémentaires ne vont donc qu\'aux messages vraiment pas partis. « Corriger » règle les nouveaux essais de canal sur 2.';

  @override
  String get healthRule_appChannelRetriesObserversFix =>
      'Régler les nouveaux essais des messages de canal sur 2.';

  @override
  String get healthRule_appAutoFavoriteTitle =>
      'Les nouvelles discussions ne sont pas mises en favori';

  @override
  String get healthRule_appAutoFavoriteWhy =>
      'Quand la liste de contacts est pleine, la radio peut écraser un contact qui n\'est pas un favori. Mettre les personnes en favori quand vous démarrez une discussion les garde sur la radio.';

  @override
  String get healthRule_appAutoFavoriteFix =>
      'Mettre automatiquement les nouvelles discussions en favori.';

  @override
  String get healthRule_appJumpToOldestUnreadTitle =>
      'Les discussions s\'ouvrent au dernier message';

  @override
  String get healthRule_appJumpToOldestUnreadWhy =>
      'Une discussion avec des messages non lus s\'ouvre au plus récent, et vous risquez de manquer ceux d\'avant. L\'accès au plus ancien non lu vous place au premier message que vous n\'avez pas lu.';

  @override
  String get healthRule_appJumpToOldestUnreadFix =>
      'Activer l\'accès au plus ancien message non lu.';

  @override
  String get healthRule_appSenderNameColorsTitle =>
      'Les expéditeurs d\'un canal ont tous la même couleur de nom';

  @override
  String get healthRule_appSenderNameColorsWhy =>
      'Donner à chaque expéditeur sa propre couleur permet de voir plus facilement qui a dit quoi dans un canal animé.';

  @override
  String get healthRule_appSenderNameColorsFix =>
      'Activer les noms d\'expéditeurs en couleur.';

  @override
  String get healthRule_appTextFormattingTitle =>
      'La mise en forme du texte est désactivée';

  @override
  String get healthRule_appTextFormattingWhy =>
      'Les messages montrent les caractères bruts, comme **gras**, au lieu de la mise en forme qu\'ils représentent.';

  @override
  String get healthRule_appTextFormattingFix =>
      'Activer la mise en forme du texte.';

  @override
  String get healthRule_appAutoConnectTitle =>
      'La connexion automatique à la dernière radio est désactivée';

  @override
  String get healthRule_appAutoConnectFix =>
      'Activer la connexion automatique à la dernière radio.';

  @override
  String get healthRule_appIncrementalSyncTitle =>
      'Les contacts sont téléchargés en entier à chaque connexion';

  @override
  String get healthRule_appIncrementalSyncWhy =>
      'À chaque connexion, l\'application télécharge toute votre liste de contacts, ce qui peut prendre 25 secondes avec quelques centaines de contacts. La synchronisation incrémentale ne demande que ce qui a changé, et la reconnexion est bien plus rapide.';

  @override
  String get healthRule_appIncrementalSyncFix =>
      'Activer la synchronisation incrémentale des contacts.';

  @override
  String get healthRule_appPathfinderTitle => 'Pathfinder est désactivé';

  @override
  String get healthRule_appPathfinderWhy =>
      'Votre radio retient un itinéraire vers chaque contact et envoie vers tout le réseau quand cet itinéraire échoue. Pathfinder apprend des itinéraires à partir de tout ce que la radio entend, essaie d\'abord les meilleurs et n\'envoie vers tout le réseau qu\'en dernier recours. Il lui faut quelques heures d\'écoute avant d\'aider, et tant qu\'il n\'a pas appris d\'itinéraire, les messages vers ce contact partent vers tout le réseau.';

  @override
  String get healthRule_appPathfinderFix => 'Activer Pathfinder.';

  @override
  String get healthRule_appDebugLogTitle =>
      'Le journal de débogage de l\'application est activé';

  @override
  String get healthRule_appDebugLogWhy =>
      'Le journal de débogage garde jusqu\'à 20 000 lignes, en mémoire et dans un fichier. Désactivez-le, sauf si vous cherchez la cause d\'un problème.';

  @override
  String get healthRule_appDebugLogFix => 'Désactiver le journal de débogage.';

  @override
  String get healthRule_appBatterySleepTitle =>
      'Votre téléphone risque de mettre MeshTrax en veille';

  @override
  String get healthRule_appBatterySleepWhy =>
      'Ce téléphone peut arrêter les applications en arrière-plan pour économiser la batterie, ce qui coupe votre radio. Les messages peuvent cesser d\'arriver quand l\'écran est éteint.';
}
