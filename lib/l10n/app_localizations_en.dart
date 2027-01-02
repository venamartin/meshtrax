// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tray_photo => 'Photo';

  @override
  String get photo_settingsTitle => 'Photos';

  @override
  String photo_enableHint(String size) {
    return 'Send and see photos over the radio. Needs the $size photo model on this phone.';
  }

  @override
  String photo_sendTitle(String channel) {
    return 'Photo to $channel';
  }

  @override
  String get photo_squareIntro =>
      'Pick a photo, then choose the square to send.';

  @override
  String get photo_takePhoto => 'Take a photo';

  @override
  String get photo_choosePhoto => 'Choose a photo';

  @override
  String get photo_chooseAnother => 'Choose another photo';

  @override
  String get photo_cropHint =>
      'Move and zoom until what matters fills the square. Close up, it comes through much clearer.';

  @override
  String get photo_preview => 'Preview';

  @override
  String get photo_changeCrop => 'Change crop';

  @override
  String get photo_checkingAndCoding => 'Checking and coding the photo…';

  @override
  String get photo_modelMissing =>
      'The photo model isn\'t on this device. Turn on Photos in App settings, Messaging, to download it.';

  @override
  String get photo_previewNoMemory =>
      'Not enough memory here to show what they will see. You can still send it.';

  @override
  String get photo_rebuildingPreview =>
      'Rebuilding what they will see… about 20 seconds';

  @override
  String photo_prepareFailed(String error) {
    return 'Couldn\'t prepare the photo: $error';
  }

  @override
  String get photo_flaggedNotSent =>
      'This photo can\'t be sent: the safety check flagged it.';

  @override
  String get photo_tagTitle => 'Tag (optional)';

  @override
  String get photo_blurFaces => 'Blur faces';

  @override
  String photo_facesBlurred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count faces blurred',
      one: '1 face blurred',
    );
    return '$_temp0';
  }

  @override
  String photo_facesDarkened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count faces covered in grey: blurred, the photo didn\'t pass the safety check',
      one: '1 face covered in grey: blurred, the photo didn\'t pass the safety check',
    );
    return '$_temp0';
  }

  @override
  String get photo_includePosition => 'Include location';

  @override
  String get photo_noPosition => 'Your radio has no location';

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
    return '$position, to about $distance';
  }

  @override
  String get photo_zeroHop => 'Zero hop';

  @override
  String get photo_subjectOnly => 'Subject only';

  @override
  String get photo_autoCrop => 'Auto crop';

  @override
  String get photo_tapWhatMatters =>
      'Tap what matters. Tap more things to add them.';

  @override
  String get photo_outlining => 'Outlining…';

  @override
  String get photo_clearTaps => 'Clear';

  @override
  String get photo_nothingThere =>
      'Nothing to outline there. Tap the middle of it.';

  @override
  String get photo_zeroHopNearbyOnly => 'This channel is Nearby only';

  @override
  String get photo_repairPacket => 'Repair packet';

  @override
  String photo_sendFigures(int packets, String sendTime) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets packets',
      one: '1 packet',
    );
    return '$_temp0 · about $sendTime to send';
  }

  @override
  String photo_seconds(String seconds) {
    return '$seconds s';
  }

  @override
  String photo_blockedWaitRepeaters(int packets, int gap, int minutes) {
    return 'On MeshCore frequencies, a photo of $packets packets goes through repeaters $gap minutes after your last one. Send it in $minutes min, or zero hop now.';
  }

  @override
  String get photo_send => 'Send';

  @override
  String get photo_sending => 'Sending…';

  @override
  String photo_sendingPacket(int sent, int total) {
    return 'Packet $sent of $total';
  }

  @override
  String photo_sendingRepairPacket(int sent, int total) {
    return 'Packet $sent of $total (repair)';
  }

  @override
  String photo_sendingPacketAgain(int sent, int total) {
    return 'Packet $sent of $total again';
  }

  @override
  String photo_askingObservers(int sent, int total) {
    return 'Packet $sent of $total: asking observers';
  }

  @override
  String photo_waitingForHearer(int sent, int total) {
    return 'Packet $sent of $total: waiting for a repeater that hears this radio';
  }

  @override
  String photo_waitTitle(int minutes) {
    return 'Next photo through repeaters in $minutes min';
  }

  @override
  String photo_waitBody(int packets, int gap) {
    return 'On MeshCore frequencies, photos share the air with everyone: after a photo of $packets packets through repeaters, the next waits $gap minutes. A zero hop photo reaches only the radios near you, and can go now.';
  }

  @override
  String get photo_zeroHopWaiting =>
      'Photos through repeaters wait after your last one';

  @override
  String photo_getPhotosHint(String size) {
    return 'To see it, this phone needs the photo model: $size.';
  }

  @override
  String get photo_photosOffHint => 'Photos are off on this phone.';

  @override
  String get photo_getPhotos => 'Turn on photos';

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
  String get photo_getPhotosTitle => 'Turn on photos?';

  @override
  String photo_getPhotosBody(String size) {
    return 'MeshTrax downloads the photo model, $size, so it can show the photos you receive. Keep MeshTrax open until it finishes; it also shows in App settings, Messaging, Photos.';
  }

  @override
  String get photo_getPhotosWifi => 'It waits for Wi‑Fi.';

  @override
  String photo_receivingFacts(String id, int got, int total) {
    return '$id · $got of $total packets';
  }

  @override
  String photo_receivingLost(int lost) {
    return '$lost lost';
  }

  @override
  String get photo_askForRest => 'Ask for the rest';

  @override
  String photo_askIn(String time) {
    return 'Ask in $time';
  }

  @override
  String photo_askedFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Asked for $count packets',
      one: 'Asked for 1 packet',
    );
    return '$_temp0';
  }

  @override
  String get photo_asking => 'Asking…';

  @override
  String get photo_othersAsked => 'Someone asked; waiting';

  @override
  String get photo_askFailed => 'Couldn\'t ask for the rest';

  @override
  String get photo_waitingToSend => 'Waiting to send';

  @override
  String photo_passedOnSome(int heard, int total) {
    return 'Sent · repeaters passed on $heard of its $total packets';
  }

  @override
  String get photo_stopSending => 'Stop sending';

  @override
  String get photo_sendStopped => 'Stopped';

  @override
  String photo_notSent(String error) {
    return 'Not sent: $error';
  }

  @override
  String get photo_errorNotConnected => 'not connected to a radio';

  @override
  String get photo_errorNoAnswer => 'the radio didn\'t answer';

  @override
  String get photo_errorUnheard => 'no repeater heard this radio';

  @override
  String photo_errorRefused(int code) {
    return 'the radio refused a packet (error $code)';
  }

  @override
  String get photo_confirmTitle => 'Send photo';

  @override
  String photo_openChannelTitle(String channel) {
    return 'Photos on $channel';
  }

  @override
  String get photo_openChannelNotEveryone =>
      'Most people here won\'t see it: only MeshTrax shows photos.';

  @override
  String photo_openChannelAirtime(String airtime, int messages) {
    return 'This photo takes $airtime on air, as much as $messages text messages.';
  }

  @override
  String get photo_openChannelRepeaters =>
      'Each repeater that passes it on sends all of it again, on a frequency everyone around you shares.';

  @override
  String get photo_openChannelBetter =>
      'Better: zero hop when the people are close, or a private channel with the people who want photos. Crop tight: a simpler picture is fewer packets.';

  @override
  String get photo_dontShowAgain => 'Don\'t show this again';

  @override
  String photo_confirmAirtime(int packets, String airtime, int messages) {
    return '$packets packets, $airtime on air: as much as $messages text messages.';
  }

  @override
  String photo_confirmOpenChannel(String channel) {
    return 'Anyone on $channel using MeshTrax can see it. Other apps don\'t show photos.';
  }

  @override
  String get photo_confirmFlood =>
      'Each repeater that hears it sends it again.';

  @override
  String get photo_confirmZeroHop =>
      'Zero hop: only radios in direct range get it.';

  @override
  String get photo_label => 'AI reconstructed';

  @override
  String get photo_tapToView => 'Tap to view';

  @override
  String get photo_enhance => 'Enhance 4×';

  @override
  String get photo_enhancing => 'Enhancing…';

  @override
  String get photo_save => 'Save';

  @override
  String get photo_saved => 'Saved to your photos';

  @override
  String get photo_saveFailed => 'Couldn\'t save the photo.';

  @override
  String get photo_details => 'About this photo';

  @override
  String photo_caption(int bytes) {
    return 'Rebuilt by an AI model from $bytes bytes. Fine detail is generated, not sent: signs and text won\'t come through. Not a record of what was there.';
  }

  @override
  String get photo_enlargedNote =>
      'Enhanced 4× on this phone: fine detail may be made up.';

  @override
  String get photo_enlargeNoMemory =>
      'Not enough free memory to enlarge it now. Close other apps, then try again.';

  @override
  String get photo_enlargeFlagged =>
      'The enlarged picture didn\'t pass the safety check, so it isn\'t shown.';

  @override
  String get photo_enlargeFailed => 'Couldn\'t enlarge the photo.';

  @override
  String get photo_enlargeAutomatically => 'Enlarge photos automatically';

  @override
  String get photo_enlargeAutomaticallyHint =>
      'Off: tap a photo full screen to enlarge it 4×. On: it enlarges as it opens.';

  @override
  String get photo_liftWaits => 'Emergency: no wait between photos';

  @override
  String get photo_liftWaitsHint =>
      'For one hour, your photos go through repeaters without the wait after your last one. Then the wait is back.';

  @override
  String photo_liftWaitsLeft(int minutes) {
    return 'On: $minutes more min, then the wait is back';
  }

  @override
  String get photo_liftWaitsTitle => 'Lift the photo waits?';

  @override
  String get photo_liftWaitsBody =>
      'On MeshCore frequencies, photos share the air with everyone, and the wait between them keeps it clear for messages. Lift it only in an emergency: for the next hour, your photos go through repeaters without waiting. Then the wait is back.';

  @override
  String get photo_liftWaitsOn => 'Turn on';

  @override
  String get photo_rebuilding => 'Rebuilding… about 20 s';

  @override
  String get photo_hiddenFlagged => 'Image hidden: flagged as inappropriate';

  @override
  String get photo_hiddenReported => 'Photo hidden: you reported it';

  @override
  String get photo_noMemory =>
      'Not enough memory to rebuild this photo right now. Close other apps or restart MeshTrax, then try again.';

  @override
  String get photo_rebuildFailed => 'This photo couldn\'t be rebuilt.';

  @override
  String get photo_report => 'Report';

  @override
  String photo_block(String name) {
    return 'Block $name';
  }

  @override
  String photo_blockedSender(String name) {
    return 'Blocked $name';
  }

  @override
  String get photo_reportTitle => 'Report this photo';

  @override
  String get photo_reportBody =>
      'The photo is hidden on this phone straight away, for good, and a report goes to the MeshTrax developer from the app, now or when there\'s internet. Nothing else from your phone is sent.';

  @override
  String get photo_reportInclude => 'Include the photo';

  @override
  String get photo_reportIncludeHint =>
      'Its code, a few hundred bytes, from which it can be rebuilt. Not the picture itself.';

  @override
  String get photo_reportReason => 'What\'s wrong? (optional)';

  @override
  String get photo_reportedSent =>
      'Photo hidden, and the report is sent. Thank you.';

  @override
  String get photo_reportedQueued =>
      'Photo hidden. The report will be sent when there\'s internet.';

  @override
  String photo_reportPending(String name) {
    return 'Photo report: $name';
  }

  @override
  String get photo_reportPendingHint => 'Waiting for internet to send';

  @override
  String get photo_reportStillWaiting =>
      'Still no internet. It will be sent later.';

  @override
  String get photo_autoRebuild => 'Rebuild received photos automatically';

  @override
  String get photo_autoRebuildHint =>
      'Off: tap a photo to rebuild it. On: each photo rebuilds as it arrives, while MeshTrax is open and the phone has the memory.';

  @override
  String get photo_modelTitle => 'Photo model';

  @override
  String photo_modelProgress(String done, String total) {
    return '$done of $total';
  }

  @override
  String get photo_modelChecking => 'Checking the download…';

  @override
  String get photo_modelRetrying => 'Retrying…';

  @override
  String get photo_modelPaused => 'Paused';

  @override
  String get photo_modelWaitingWifi => 'Waiting: downloads wait for Wi‑Fi';

  @override
  String get photo_modelWaiting => 'Waiting…';

  @override
  String photo_modelInstalled(String size) {
    return 'On this device ($size)';
  }

  @override
  String photo_modelFailed(String error) {
    return 'Download failed: $error';
  }

  @override
  String get photo_modelNoReason => 'no reason given';

  @override
  String photo_modelNeeded(String size) {
    return 'Needed to send and rebuild photos: $size';
  }

  @override
  String get photo_keepOpen =>
      'Keep MeshTrax open until the download finishes. Progress also shows in Offline maps.';

  @override
  String photo_licencesLink(String poweredBy) {
    return '$poweredBy · Licences';
  }

  @override
  String get photo_cancelDownload => 'Cancel download';

  @override
  String get photo_downloadModel => 'Download photo model';

  @override
  String get photo_tryAgain => 'Try again';

  @override
  String get photo_deleteModel => 'Delete photo model';

  @override
  String get photo_downloadLicences => 'Download the licence texts';

  @override
  String get photo_deleteModelTitle => 'Delete the photo model?';

  @override
  String photo_deleteModelBody(String size) {
    return 'Photos can\'t be sent or rebuilt until it\'s downloaded again ($size).';
  }

  @override
  String get photo_keep => 'Keep';

  @override
  String photo_downloadName(int index, int count) {
    return 'Photo model ($index of $count)';
  }

  @override
  String photo_downloadLicenceName(int index, int count) {
    return 'Photo model licence ($index of $count)';
  }

  @override
  String get photo_licencesTitle => 'Photo model licences';

  @override
  String get photo_licencesIntro =>
      'The model that rebuilds photos is built on Stability AI\'s SD-Turbo, with the AEIC image codec and AdcSR\'s decoder; the safety check uses an image classifier built on SwiftFormer. These are the notice and licences that come with them.';

  @override
  String get photo_licencesMissing =>
      'The licence texts download with the photo model.';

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
    return '📷 Photo $id incomplete: $got of $total packets';
  }

  @override
  String get photo_incompleteTitle => 'Photo incomplete';

  @override
  String photo_unreadable(String id) {
    return '📷 Photo $id couldn\'t be read';
  }

  @override
  String photo_needsNewer(String id) {
    return '📷 Photo $id needs a newer MeshTrax';
  }

  @override
  String photo_unknownSender(String id) {
    return 'Node $id';
  }

  @override
  String get photo_chatPhoto => '📷 Photo';

  @override
  String get photo_cameraDenied =>
      'MeshTrax can\'t use the camera. You can allow it in the phone\'s settings.';

  @override
  String photo_pickFailed(String error) {
    return 'No photo: $error';
  }

  @override
  String get appTitle => 'MeshTrax';

  @override
  String get nav_chats => 'Chats';

  @override
  String get chats_title => 'Chats';

  @override
  String get newChat_title => 'Select contact';

  @override
  String newChat_contactCount(int count) {
    return '$count contacts';
  }

  @override
  String get newChat_myContacts => 'My Contacts';

  @override
  String get newChat_discovered => 'Discovered';

  @override
  String get repeaters_title => 'Manage Repeaters';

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
    return '$shown of $_temp0';
  }

  @override
  String get repeaters_deleteTitle => 'Delete repeaters';

  @override
  String get repeaters_olderThan => 'Older than';

  @override
  String get repeaters_anyAge => 'Any age';

  @override
  String repeaters_age(int hours, int days) {
    return '$hours h ($days days)';
  }

  @override
  String get repeaters_favoritesKept => 'Favorites are kept.';

  @override
  String repeaters_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deleted $count repeaters',
      one: 'Deleted 1 repeater',
    );
    return '$_temp0';
  }

  @override
  String get nav_contacts => 'Contacts';

  @override
  String get nav_channels => 'Channels';

  @override
  String get nav_map => 'Map';

  @override
  String get common_cancel => 'Cancel';

  @override
  String get common_syncing_device_info => 'Reading device info...';

  @override
  String get common_syncing_contacts => 'Reading contacts...';

  @override
  String get common_syncing_channels => 'Reading channels...';

  @override
  String get common_syncing_messages => 'Reading messages...';

  @override
  String get common_ok => 'OK';

  @override
  String get common_experimental => 'EXPERIMENTAL';

  @override
  String get common_connect => 'Connect';

  @override
  String get common_unknownDevice => 'Unknown Device';

  @override
  String get common_save => 'Save';

  @override
  String get common_delete => 'Delete';

  @override
  String get common_deleteAll => 'Delete All';

  @override
  String get common_close => 'Close';

  @override
  String get common_edit => 'Edit';

  @override
  String get common_add => 'Add';

  @override
  String get common_settings => 'Settings';

  @override
  String get common_disconnect => 'Disconnect';

  @override
  String get common_connected => 'Connected';

  @override
  String get common_disconnected => 'Disconnected';

  @override
  String get common_connectionLost => 'Connection lost. Reconnecting...';

  @override
  String get common_reconnecting => 'Reconnecting...';

  @override
  String get common_create => 'Create';

  @override
  String get common_continue => 'Continue';

  @override
  String get common_share => 'Share';

  @override
  String get common_copy => 'Copy';

  @override
  String get common_retry => 'Retry';

  @override
  String get common_hide => 'Hide';

  @override
  String get common_remove => 'Remove';

  @override
  String get common_enable => 'Enable';

  @override
  String get common_disable => 'Disable';

  @override
  String get common_reboot => 'Reboot';

  @override
  String get common_loading => 'Loading...';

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
  String get tcpScreenTitle => 'Connect over TCP';

  @override
  String get tcpHostLabel => 'IP Address';

  @override
  String get tcpHostHint => '192.168.40.10';

  @override
  String get tcpPortLabel => 'Port';

  @override
  String get tcpPortHint => '5000';

  @override
  String get tcpStatus_notConnected => 'Enter endpoint and connect';

  @override
  String tcpStatus_connectingTo(String endpoint) {
    return 'Connecting to $endpoint...';
  }

  @override
  String get tcpErrorHostRequired => 'IP address is required.';

  @override
  String get tcpErrorPortInvalid => 'Port must be between 1 and 65535.';

  @override
  String get tcpErrorUnsupported =>
      'TCP transport is not supported on this platform.';

  @override
  String get tcpErrorTimedOut => 'TCP connection timed out.';

  @override
  String tcpConnectionFailed(String error) {
    return 'TCP connection failed: $error';
  }

  @override
  String get usbScreenTitle => 'Connect over USB';

  @override
  String get usbScreenSubtitle =>
      'Choose a detected serial device and connect directly to your MeshCore node.';

  @override
  String get usbScreenStatus => 'Select a USB device';

  @override
  String get usbScreenNote =>
      'USB serial is active on supported Android devices and desktop platforms.';

  @override
  String get usbScreenEmptyState =>
      'No USB devices found. Plug one in and refresh.';

  @override
  String get usbErrorPermissionDenied => 'USB permission was denied.';

  @override
  String get usbErrorDeviceMissing =>
      'The selected USB device is no longer available.';

  @override
  String get usbErrorInvalidPort => 'Select a valid USB device.';

  @override
  String get usbErrorBusy =>
      'Another USB connection request is already in progress.';

  @override
  String get usbErrorNotConnected => 'No USB device is connected.';

  @override
  String get usbErrorOpenFailed => 'Failed to open the selected USB device.';

  @override
  String get usbErrorConnectFailed =>
      'Failed to connect to the selected USB device.';

  @override
  String get usbErrorUnsupported =>
      'USB serial is not supported on this platform.';

  @override
  String get usbErrorNativeLibraryMissing =>
      'This build is missing its USB serial library, so USB devices cannot be opened. Please reinstall MeshTrax or report this build as broken.';

  @override
  String get usbErrorBrowserUnsupported =>
      'This browser does not support Web Serial. Use Chrome or Edge over HTTPS (or localhost).';

  @override
  String get usbErrorAlreadyActive => 'A USB connection is already active.';

  @override
  String get usbErrorNoDeviceSelected => 'No USB device was selected.';

  @override
  String get usbErrorPortClosed => 'The USB connection is not open.';

  @override
  String get usbErrorConnectTimedOut =>
      'Connection timed out. Make sure the device has USB Companion firmware.';

  @override
  String get usbFallbackDeviceName => 'USB Serial Device';

  @override
  String get usbStatus_notConnected => 'Select a USB device';

  @override
  String get usbStatus_connecting => 'Connecting to USB device...';

  @override
  String get usbStatus_searching => 'Searching for USB devices...';

  @override
  String usbConnectionFailed(String error) {
    return 'USB connection failed: $error';
  }

  @override
  String get scanner_scanning => 'Scanning for devices...';

  @override
  String get scanner_connecting => 'Connecting...';

  @override
  String get scanner_disconnecting => 'Disconnecting...';

  @override
  String get scanner_notConnected => 'Not connected';

  @override
  String scanner_connectedTo(String deviceName) {
    return 'Connected to $deviceName';
  }

  @override
  String get scanner_showAllDevices => 'Show all Bluetooth devices';

  @override
  String get scanner_showMeshCoreOnly => 'Show MeshCore radios only';

  @override
  String get scanner_radioNotResponding =>
      'The radio isn\'t responding. It may need to be paired: open Bluetooth settings, add the radio and enter its PIN, then try again.';

  @override
  String get scanner_pairingFailed =>
      'Bluetooth pairing was cancelled or failed. Make sure nothing else (like your phone) is connected to the radio, then try again and enter its PIN.';

  @override
  String scanner_connectionFailed(String error) {
    return 'Connection failed: $error';
  }

  @override
  String get scanner_stop => 'Stop';

  @override
  String get scanner_scan => 'Scan';

  @override
  String get scanner_scanFromImage => 'Scan from image';

  @override
  String get scanner_noQrFoundInImage => 'No valid QR code found in image';

  @override
  String get scanner_bluetoothOff => 'Bluetooth is off';

  @override
  String get scanner_bluetoothOffMessage =>
      'Please turn on Bluetooth to scan for devices';

  @override
  String get scanner_chromeRequired => 'Chrome Browser Required';

  @override
  String get scanner_chromeRequiredMessage =>
      'This web application requires Google Chrome or a Chromium-based browser for Bluetooth support.';

  @override
  String get scanner_enableBluetooth => 'Enable Bluetooth';

  @override
  String get device_quickSwitch => 'Quick switch';

  @override
  String get device_meshcore => 'MeshCore';

  @override
  String get healthCheck_title => 'Health check';

  @override
  String get healthCheck_subtitle => 'Check your app and radio settings';

  @override
  String get healthCheck_running => 'Checking your settings…';

  @override
  String get healthCheck_waitingForSync =>
      'The radio is still syncing. The check will start when it finishes.';

  @override
  String get healthCheck_noRadio =>
      'No radio is connected, so the radio\'s settings were not checked.';

  @override
  String get healthCheck_partial =>
      'Some radio settings could not be read, so these results may be out of date. Check again in a moment.';

  @override
  String get healthCheck_allClear => 'Everything looks good.';

  @override
  String get healthCheck_problems => 'Problems';

  @override
  String get healthCheck_suggestions => 'Suggestions';

  @override
  String get healthCheck_tips => 'Tips';

  @override
  String healthCheck_passed(int count) {
    return 'Checks passed: $count';
  }

  @override
  String get healthCheck_runAgain => 'Check again';

  @override
  String get healthCheck_fix => 'Fix';

  @override
  String get healthCheck_fixFailed =>
      'That change did not go through. Check the radio connection and try again.';

  @override
  String get healthCheck_openFailed =>
      'Could not open that settings page. Change it in your device\'s settings.';

  @override
  String get healthCheck_hide => 'Don\'t show again';

  @override
  String healthCheck_showHidden(int count) {
    return 'Show hidden findings: $count';
  }

  @override
  String healthCheck_fixAll(int count) {
    return 'Fix all ($count)';
  }

  @override
  String get healthCheck_fixAllConfirm => 'Make these changes?';

  @override
  String get healthCheck_promptTitle => 'Run a health check?';

  @override
  String get healthCheck_promptBody =>
      'See what could work better in your app and radio settings, including ways to get fewer notifications.';

  @override
  String get healthCheck_promptBodyDesktop =>
      'See what could work better in your app and radio settings.';

  @override
  String get healthCheck_promptRun => 'Run check';

  @override
  String get healthCheck_promptLater => 'Not now';

  @override
  String get settings_title => 'Settings';

  @override
  String get trax_title => 'TRAX';

  @override
  String get trax_isOn => 'TRAX mode is on';

  @override
  String get trax_isOff => 'TRAX mode is off';

  @override
  String get trax_intro =>
      'Moves your radio to the group\'s frequency. The regular mesh can\'t hear you until you leave.';

  @override
  String get trax_now => 'Now';

  @override
  String get trax_inTrax => 'In TRAX mode';

  @override
  String get trax_repeatOn => 'Off-Grid Repeat on';

  @override
  String get trax_savedNote => 'Leave puts your settings back.';

  @override
  String trax_until(String time) {
    return 'Until $time';
  }

  @override
  String get trax_noEnd => 'Set the trip\'s end in TRAX settings.';

  @override
  String get trax_tellsNot => 'Doesn\'t tell the group.';

  @override
  String get trax_noChannel =>
      'Pick a trip channel in TRAX settings, or turn off Tell the group.';

  @override
  String get trax_trailhead =>
      'Switch at the trailhead, once the radio has a GPS fix.';

  @override
  String get trax_settings => 'TRAX settings';

  @override
  String get trax_switch => 'Switch to TRAX';

  @override
  String trax_heard(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count heard on TRAX: $names',
      zero: 'Nobody heard on TRAX yet',
    );
    return '$_temp0';
  }

  @override
  String get trax_checkAgain => 'Check again';

  @override
  String get trax_noSaved =>
      'No saved settings on this phone: Leave asks which preset to return to.';

  @override
  String get trax_leave => 'Leave TRAX';

  @override
  String get trax_unsupported =>
      'This radio\'s firmware can\'t relay for others. Update it to use TRAX mode.';

  @override
  String get trax_stepTelling => 'Telling the group…';

  @override
  String get trax_stepSwitching => 'Switching…';

  @override
  String get trax_stepChecking => 'Sending the group check…';

  @override
  String get trax_stepLeaving => 'Leaving…';

  @override
  String get trax_errorBusy =>
      'The radio is still busy. Try again in a moment.';

  @override
  String get trax_errorRefused =>
      'The radio didn\'t take the settings. Nothing changed.';

  @override
  String trax_errorNotAllowed(String mhz) {
    return 'This radio can\'t relay on $mhz MHz.';
  }

  @override
  String get trax_unconfirmed =>
      'TRAX message not confirmed. Tell the group another way.';

  @override
  String get trax_preset => 'Preset';

  @override
  String get trax_presetMesh => 'The mesh\'s own';

  @override
  String get trax_presetLongRange => 'Long range';

  @override
  String get trax_presetLongRangeHint =>
      'Reaches a bit further; messages take ~3× as long.';

  @override
  String get trax_tripChannel => 'Trip channel';

  @override
  String get trax_tripChannelHint => 'Private channels only';

  @override
  String get trax_none => 'None';

  @override
  String get trax_tripEnds => 'Trip ends';

  @override
  String get trax_notSet => 'Not set';

  @override
  String get trax_tellGroup => 'Tell the group';

  @override
  String get trax_tellGroupHint =>
      'Posts on the trip channel; others follow with one tap.';

  @override
  String get trax_keepTrack => 'Keep my track';

  @override
  String get trax_keepTrackHint =>
      'How far back your line goes, for you and the trip. Older parts are deleted on every phone.';

  @override
  String trax_keepTrackHours(int hours) {
    return '$hours hours';
  }

  @override
  String get trax_keepTrackWeek => '1 week';

  @override
  String get trax_icon => 'Your icon';

  @override
  String get trax_iconHint => 'How the trip sees you on the map.';

  @override
  String get trax_iconHike => 'Hike';

  @override
  String get trax_iconVehicle => 'Vehicle';

  @override
  String get trax_iconBoat => 'Boat';

  @override
  String get trax_iconMotorcycle => 'Motorcycle';

  @override
  String get trax_iconBicycle => 'Bicycle';

  @override
  String get trax_iconAircraft => 'Aircraft';

  @override
  String get trax_iconCamp => 'Camp';

  @override
  String trax_followBody(String name, String time) {
    return '$name switched to TRAX mode until $time. Switch too?';
  }

  @override
  String trax_followDetail(String settings) {
    return 'Moves your radio to $settings. The regular mesh can\'t hear you until you leave.';
  }

  @override
  String get trax_switchToo => 'Switch too';

  @override
  String get trax_notNow => 'Not now';

  @override
  String trax_leaveBody(String name) {
    return '$name is leaving TRAX mode. Leave too?';
  }

  @override
  String get trax_leaveToo => 'Leave too';

  @override
  String get trax_stillOn => 'Still in TRAX mode. Leave?';

  @override
  String get trax_pickPreset => 'Return to which preset?';

  @override
  String get trax_pickPresetHint =>
      'This phone has no saved settings for this radio: another phone switched it.';

  @override
  String trax_cardOn(String name) {
    return '$name switched to TRAX mode';
  }

  @override
  String trax_cardOff(String name) {
    return '$name is leaving TRAX mode';
  }

  @override
  String get trax_cardYouOn => 'You switched to TRAX mode';

  @override
  String get trax_cardYouOff => 'You left TRAX mode';

  @override
  String get trax_youreOn => 'You\'re on TRAX';

  @override
  String get trax_ended => 'Ended';

  @override
  String get trax_notificationText =>
      'The regular mesh can\'t hear you. Open MeshTrax to leave.';

  @override
  String get trax_endedTitle => 'Your trip has ended';

  @override
  String get trax_endedText =>
      'Still in TRAX mode: the regular mesh can\'t hear you.';

  @override
  String get trip_members => 'Trip members';

  @override
  String get trip_pickChannel =>
      'Pick a trip channel: everyone who posts there is a member.';

  @override
  String get trip_noPosts => 'Nobody has posted on the trip channel yet.';

  @override
  String get trip_notContact => 'Not a contact on this radio';

  @override
  String get trip_canAsk => 'Can ask your radio';

  @override
  String get trip_addMember => 'Add a member';

  @override
  String get trip_askMyRadio => 'Members can ask my radio';

  @override
  String get trip_askMyRadioHint =>
      'Where it is, and its battery. Turns GPS on. Ends when you leave TRAX after the trip.';

  @override
  String trip_shareOff(String setting) {
    return '$setting is off: members can\'t ask.';
  }

  @override
  String get trip_advertsHint => 'In TRAX mode. Anyone in range can read it.';

  @override
  String get trip_sosTitle => 'Let an SOS ring through Do Not Disturb?';

  @override
  String trip_onTrax(int on, int total) {
    return '$on of $total on TRAX';
  }

  @override
  String trip_notHeardYet(String name) {
    return '$name: not heard yet';
  }

  @override
  String trip_asking(String name) {
    return '$name: asking their radio…';
  }

  @override
  String trip_noAnswer(String name) {
    return '$name: no answer';
  }

  @override
  String trax_sendingEvery(String minutes) {
    return 'Your location goes to the trip every $minutes min.';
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
      'This radio\'s firmware can\'t send your location to the trip. Update it.';

  @override
  String get trax_locationsNoChannel =>
      'Pick a trip channel in TRAX settings to share locations.';

  @override
  String trax_memberNoLocation(String name) {
    return '$name: no location yet';
  }

  @override
  String trax_updateToSee(String name) {
    return 'Update MeshTrax to see $name';
  }

  @override
  String get trax_updateToSeeSomeone =>
      'Update MeshTrax to see someone on this trip';

  @override
  String get trax_mayBeOld => 'may be old';

  @override
  String get trax_askTrack => 'Ask for track';

  @override
  String trax_trackAsked(String time) {
    return 'Track asked $time';
  }

  @override
  String get trax_group => 'TRAX group';

  @override
  String get trax_tripChannelLocation =>
      'In TRAX mode your location goes to this channel.';

  @override
  String get map_lastHeard => 'Last heard';

  @override
  String get map_fromYou => 'From you';

  @override
  String get map_heading => 'Heading';

  @override
  String get map_speed => 'Speed';

  @override
  String get map_notMoving => 'Not moving';

  @override
  String map_notMovingSince(String time, int minutes) {
    return 'since $time ($minutes min)';
  }

  @override
  String map_stoppedFor(int minutes) {
    return 'Stopped $minutes min';
  }

  @override
  String get map_elevation => 'Elevation';

  @override
  String get map_radioBattery => 'Radio battery';

  @override
  String get settings_deviceInfo => 'Device Info';

  @override
  String get settings_appSettings => 'App Settings';

  @override
  String get settings_appSettingsSubtitle =>
      'Notifications, messaging, and map preferences';

  @override
  String get settings_nodeSettings => 'Node Settings';

  @override
  String get settings_nodeName => 'Node Name';

  @override
  String get settings_nodeNameNotSet => 'Not set';

  @override
  String get settings_nodeNameHint => 'Enter node name';

  @override
  String get settings_nodeNameUpdated => 'Name updated';

  @override
  String get blePin_title => 'Bluetooth PIN';

  @override
  String get blePin_default => 'Radio\'s default';

  @override
  String get blePin_defaultSubtitle =>
      'Random on its screen, or 123456 if it has none';

  @override
  String get blePin_fixed => 'Fixed PIN';

  @override
  String get blePin_hint => '6 digits';

  @override
  String get blePin_noLeadingZero => 'Can\'t start with 0';

  @override
  String get blePin_rebootNote => 'The radio uses it after a reboot.';

  @override
  String get blePin_saved => 'PIN saved. The radio uses it after a reboot.';

  @override
  String get blePin_failed => 'Couldn\'t save the PIN';

  @override
  String get bleName_title => 'Bluetooth name';

  @override
  String get bleName_label => 'Name';

  @override
  String get bleName_help =>
      'The name this radio shows when you look for it over Bluetooth. Leave it empty for the radio\'s own name. The radio uses it after a reboot. A radio with a name of its own shows in the scan only with the filter button on.';

  @override
  String get bleName_badChars => 'A name can\'t have [ ] \\ : , ? or * in it';

  @override
  String get bleName_tooLong => 'That name is too long';

  @override
  String get bleName_saved => 'Name saved. The radio uses it after a reboot.';

  @override
  String get bleName_failed => 'The radio didn\'t take the name';

  @override
  String get buzzer_title => 'Buzzer';

  @override
  String get buzzer_subtitle =>
      'The radio beeps for a message while no app is connected to it';

  @override
  String get buzzer_failed => 'The radio didn\'t change its buzzer';

  @override
  String get settings_radioSettings => 'Radio Settings';

  @override
  String get settings_radioSettingsSubtitle =>
      'Frequency, power, spreading factor';

  @override
  String get settings_traxSettingsSubtitle =>
      'Off-grid preset, trip channel, trip end';

  @override
  String get settings_radioSettingsUpdated => 'Radio settings updated';

  @override
  String get settings_location => 'Location';

  @override
  String get settings_locationSubtitle => 'GPS coordinates';

  @override
  String get settings_locationUpdated => 'Location and GPS settings updated';

  @override
  String get settings_locationBothRequired =>
      'Enter both latitude and longitude.';

  @override
  String get settings_locationInvalid => 'Invalid latitude or longitude.';

  @override
  String get settings_locationGPSEnable => 'GPS Enable';

  @override
  String get settings_locationGPSEnableSubtitle =>
      'Enables GPS to automatically update location.';

  @override
  String get settings_latitude => 'Latitude';

  @override
  String get settings_longitude => 'Longitude';

  @override
  String get settings_contactSettings => 'Contact Settings';

  @override
  String get settings_contactSettingsSubtitle =>
      'Settings for how contacts are added.';

  @override
  String get settings_privacyMode => 'Privacy Mode';

  @override
  String get settings_privacyModeSubtitle =>
      'Hide name/location in advertisements';

  @override
  String get settings_privacyModeToggle =>
      'Toggle privacy mode to hide your name and location in advertisements.';

  @override
  String get settings_privacyModeEnabled => 'Privacy mode enabled';

  @override
  String get settings_privacyModeDisabled => 'Privacy mode disabled';

  @override
  String get settings_privacy => 'Privacy Settings';

  @override
  String get settings_privacySubtitle => 'Control what information is shared.';

  @override
  String get settings_privacySettingsDescription =>
      'Choose what information your device shares with others.';

  @override
  String get settings_denyAll => 'Deny all';

  @override
  String get settings_allowByContact => 'Allow by contact flags';

  @override
  String get settings_allowAll => 'Allow all';

  @override
  String get settings_telemetryBaseMode => 'Telemetry Base Mode';

  @override
  String get settings_telemetryLocationMode => 'Telemetry Location Mode';

  @override
  String get settings_telemetryEnvironmentMode => 'Telemetry Environment Mode';

  @override
  String get settings_advertLocation => 'Advert Location';

  @override
  String get settings_advertLocationSubtitle => 'Include location in advert.';

  @override
  String get settings_telemetryModeUpdated => 'Telemetry mode updated';

  @override
  String get settings_actions => 'Actions';

  @override
  String get settings_sendAdvertisement => 'Send Advertisement';

  @override
  String get settings_sendAdvertisementSubtitle => 'Broadcast presence now';

  @override
  String get settings_advertisementSent => 'Advertisement sent';

  @override
  String get settings_syncTime => 'Sync Time';

  @override
  String get settings_syncTimeSubtitle => 'Set device clock to phone time';

  @override
  String get settings_timeSynchronized => 'Time synchronized';

  @override
  String get settings_refreshContacts => 'Refresh Contacts';

  @override
  String get settings_refreshContactsSubtitle =>
      'Reload contact list from device';

  @override
  String get settings_rebootDevice => 'Reboot Device';

  @override
  String get settings_rebootDeviceSubtitle => 'Restart the MeshCore device';

  @override
  String get settings_rebootDeviceConfirm =>
      'Are you sure you want to reboot the device? You will be disconnected.';

  @override
  String get settings_debug => 'Debug';

  @override
  String get settings_bleDebugLog => 'BLE Debug Log';

  @override
  String get settings_bleDebugLogSubtitle =>
      'BLE commands, responses, and raw data';

  @override
  String get settings_appDebugLog => 'App Debug Log';

  @override
  String get settings_appDebugLogSubtitle => 'Application debug messages';

  @override
  String get settings_exportDatabase => 'Export message database';

  @override
  String get settings_exportDatabaseSubtitle =>
      'A copy of all chats and contacts, for debugging. Keep it private.';

  @override
  String settings_exportDatabaseSaved(String path) {
    return 'Database saved to: $path';
  }

  @override
  String settings_exportDatabaseFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get settings_about => 'About';

  @override
  String get remoteBench_pill => 'Remote bench';

  @override
  String settings_aboutVersion(String version) {
    return 'MeshTrax v$version';
  }

  @override
  String get settings_aboutLegalese => '© 2026 MeshTrax Contributors';

  @override
  String get settings_aboutDescription =>
      'An open-source Flutter client for MeshCore LoRa mesh networking devices, based on meshcore-open.';

  @override
  String get settings_reportBug => 'Report a bug';

  @override
  String get settings_reportBugSubtitle => 'Opens a bug report on GitHub';

  @override
  String get settings_infoName => 'Name';

  @override
  String get settings_infoId => 'ID';

  @override
  String get settings_infoStatus => 'Status';

  @override
  String get settings_infoBattery => 'Battery';

  @override
  String get settings_infoPublicKey => 'Public Key';

  @override
  String get settings_infoContactsCount => 'Contacts Count';

  @override
  String get settings_infoChannelCount => 'Channel Count';

  @override
  String get settings_presets => 'Presets';

  @override
  String get settings_presetSaveAs => 'Save as preset';

  @override
  String get settings_presetName => 'Name';

  @override
  String get settings_presetNameTaken => 'A preset has that name';

  @override
  String get settings_presetDelete => 'Delete preset';

  @override
  String get settings_frequency => 'Frequency (MHz)';

  @override
  String get settings_frequencyHelper => '300.0 - 2500.0';

  @override
  String get settings_frequencyInvalid => 'Invalid frequency (300-2500 MHz)';

  @override
  String get settings_bandwidth => 'Bandwidth';

  @override
  String get settings_spreadingFactor => 'Spreading Factor';

  @override
  String get settings_codingRate => 'Coding Rate';

  @override
  String get settings_txPower => 'TX Power (dBm)';

  @override
  String get settings_txPowerInvalid => 'Invalid TX power';

  @override
  String get settings_clientRepeat => 'Off-Grid Repeat';

  @override
  String get settings_clientRepeatSubtitle =>
      'Allow this device to repeat mesh packets for others';

  @override
  String get settings_clientRepeatFreqWarning =>
      'Off-grid repeat requires 433, 869, or 918 MHz frequency';

  @override
  String settings_error(String message) {
    return 'Error: $message';
  }

  @override
  String get appSettings_title => 'App Settings';

  @override
  String get appSettings_appearance => 'Appearance';

  @override
  String get appSettings_theme => 'Theme';

  @override
  String get appSettings_themeSystem => 'System default';

  @override
  String get appSettings_themeLight => 'Light';

  @override
  String get appSettings_themeDark => 'Dark';

  @override
  String get appSettings_language => 'Language';

  @override
  String get appSettings_languageSystem => 'System default';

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
  String get appSettings_languageRu => 'Русский';

  @override
  String get appSettings_languageUk => 'Українська';

  @override
  String get appSettings_enableMessageTracing => 'Enable Message Tracing';

  @override
  String get appSettings_enableMessageTracingSubtitle =>
      'Show detailed routing and timing metadata for messages';

  @override
  String get appSettings_senderNameColors => 'Colorful sender names';

  @override
  String get appSettings_senderNameColorsSubtitle =>
      'Give each channel sender their own name color. Off uses the theme color for everyone.';

  @override
  String get appSettings_mutedCount => 'Unread count on muted chats';

  @override
  String get colorName_red => 'Red';

  @override
  String get colorName_grey => 'Grey';

  @override
  String get colorName_blue => 'Blue';

  @override
  String get colorName_teal => 'Teal';

  @override
  String get colorName_green => 'Green';

  @override
  String get colorName_amber => 'Amber';

  @override
  String get colorName_orange => 'Orange';

  @override
  String get colorName_pink => 'Pink';

  @override
  String get colorName_purple => 'Purple';

  @override
  String get colorName_indigo => 'Indigo';

  @override
  String get colorName_brown => 'Brown';

  @override
  String get appSettings_showTextFormatting => 'Show text formatting';

  @override
  String get appSettings_showTextFormattingSubtitle =>
      'Markdown in messages: **bold**, *italic*, ||spoilers||, headers, lists and links. Other MeshCore apps show the raw characters.';

  @override
  String get appSettings_notifications => 'Notifications';

  @override
  String get appSettings_enableNotifications => 'Enable Notifications';

  @override
  String get appSettings_enableNotificationsSubtitle =>
      'Receive notifications for messages and adverts';

  @override
  String get appSettings_notificationPermissionDenied =>
      'Notification permission denied';

  @override
  String get appSettings_notificationsEnabled => 'Notifications enabled';

  @override
  String get appSettings_notificationsDisabled => 'Notifications disabled';

  @override
  String get appSettings_messageNotifications => 'Message Notifications';

  @override
  String get appSettings_messageNotificationsSubtitle =>
      'Show notification when receiving new messages';

  @override
  String get appSettings_channelMessageNotifications =>
      'Channel Message Notifications';

  @override
  String get appSettings_channelMessageNotificationsSubtitle =>
      'Show notification when receiving channel messages';

  @override
  String get appSettings_advertisementNotifications =>
      'Advertisement Notifications';

  @override
  String get appSettings_advertisementNotificationsSubtitle =>
      'Show notification when new nodes are discovered';

  @override
  String get appSettings_messaging => 'Messaging';

  @override
  String get appSettings_maxDirectMessageTries => 'Max Direct Message Tries';

  @override
  String get appSettings_maxDirectMessageTriesSubtitle =>
      'Send attempts before a direct message or room post is marked failed. Known routes get the first tries; the rest flood.';

  @override
  String get appSettings_messageWaitLimit => 'Wait for a repeater';

  @override
  String get appSettings_messageWaitLimitSubtitle =>
      'How long a direct message waits for a repeater that hears your radio before it fails.';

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
      'Max Channel Message Retries';

  @override
  String get appSettings_maxChannelMessageRetriesSubtitle =>
      'It will retry this many times until it hears at least one repeat';

  @override
  String get appSettings_heardCheck => 'Check sends with observers';

  @override
  String get appSettings_heardCheckSubtitle =>
      'Before sending a channel message again, ask an observer server whether it was heard';

  @override
  String get appSettings_heardServer => 'Observer server';

  @override
  String get appSettings_heardServerNotSet => 'Not set';

  @override
  String get appSettings_heardServerAbout =>
      'Observers are radios that report what they hear to a server. MeshTrax sends that server a fingerprint of each channel message you send, never its text. The server sees your internet address and when you sent.';

  @override
  String get appSettings_heardServerOther => 'Other address';

  @override
  String get appSettings_heardServerAddress => 'Server address';

  @override
  String get appSettings_heardServerChecking => 'Checking the server…';

  @override
  String get appSettings_heardServerNoAnswer => 'No answer from this address';

  @override
  String get appSettings_heardServerSaveAnyway => 'Save anyway';

  @override
  String get appSettings_heardServerAnswered => 'The server answered';

  @override
  String get appSettings_heardServerMovedTitle => 'Observer server changed';

  @override
  String appSettings_heardServerMoved(String server) {
    return 'Northern California\'s observer server has moved to $server. MeshTrax now checks your sends there. Nothing else changes.';
  }

  @override
  String chat_heardBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Heard by $count observers',
      one: 'Heard by 1 observer',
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
  String get appSettings_battery => 'Battery';

  @override
  String get appSettings_batteryChemistry => 'Battery Chemistry';

  @override
  String appSettings_batteryChemistryPerDevice(String deviceName) {
    return 'Set per device ($deviceName)';
  }

  @override
  String get appSettings_batteryChemistryConnectFirst =>
      'Connect to a device to choose';

  @override
  String get appSettings_batteryNmc => '18650 NMC (3.0-4.2V)';

  @override
  String get appSettings_batteryLifepo4 => 'LiFePO4 (2.6-3.65V)';

  @override
  String get appSettings_batteryLipo => 'LiPo (3.0-4.2V)';

  @override
  String get appSettings_mapDisplay => 'Map Display';

  @override
  String get appSettings_showRepeaters => 'Show Repeaters';

  @override
  String get appSettings_showRepeatersSubtitle =>
      'Display repeater nodes on the map';

  @override
  String get appSettings_showChatNodes => 'Show Chat Nodes';

  @override
  String get appSettings_showChatNodesSubtitle =>
      'Display chat nodes on the map';

  @override
  String get appSettings_showOtherNodes => 'Show Other Nodes';

  @override
  String get appSettings_showOtherNodesSubtitle =>
      'Display other node types on the map';

  @override
  String get appSettings_timeFilter => 'Time Filter';

  @override
  String get appSettings_timeFilterShowAll => 'Show all nodes';

  @override
  String appSettings_timeFilterShowLast(int hours) {
    return 'Show nodes from last $hours hours';
  }

  @override
  String get appSettings_mapTimeFilter => 'Map Time Filter';

  @override
  String get appSettings_showNodesDiscoveredWithin =>
      'Show nodes discovered within:';

  @override
  String get appSettings_allTime => 'All time';

  @override
  String get appSettings_lastHour => 'Last hour';

  @override
  String get appSettings_last6Hours => 'Last 6 hours';

  @override
  String get appSettings_last24Hours => 'Last 24 hours';

  @override
  String get appSettings_lastWeek => 'Last week';

  @override
  String get appSettings_unitsTitle => 'Units';

  @override
  String get appSettings_unitsMetric => 'Metric (m / km)';

  @override
  String get appSettings_unitsImperial => 'Imperial (ft / mi)';

  @override
  String get appSettings_debugCard => 'Debug';

  @override
  String get appSettings_appDebugLogging => 'App Debug Logging';

  @override
  String get appSettings_appDebugLoggingSubtitle =>
      'Log app debug messages for troubleshooting';

  @override
  String get appSettings_appDebugLoggingEnabled => 'App debug logging enabled';

  @override
  String get appSettings_appDebugLoggingDisabled =>
      'App debug logging disabled';

  @override
  String get appSettings_incrementalContactSync => 'Incremental contact sync';

  @override
  String get appSettings_incrementalContactSyncSubtitle =>
      'On reconnect, ask the radio only for contacts that changed since last time';

  @override
  String get contacts_title => 'Contacts';

  @override
  String get contacts_noContacts => 'No contacts yet';

  @override
  String get contacts_shareMyQrCode => 'Share My QR Code';

  @override
  String get contacts_shareQrCodeDesc =>
      'Let others scan to add you as a contact';

  @override
  String get contacts_contactsWillAppear =>
      'Contacts will appear when devices advertise';

  @override
  String get contacts_unread => 'Unread';

  @override
  String get contacts_searchContactsNoNumber => 'Search Contacts...';

  @override
  String contacts_searchContacts(int number, String str) {
    return 'Search $number$str Contacts...';
  }

  @override
  String contacts_searchFavorites(int number, String str) {
    return 'Search $number$str Favorites...';
  }

  @override
  String contacts_searchUsers(int number, String str) {
    return 'Search $number$str Users...';
  }

  @override
  String contacts_searchRepeaters(int number, String str) {
    return 'Search $number$str Repeaters...';
  }

  @override
  String contacts_searchRoomServers(int number, String str) {
    return 'Search $number$str Room servers...';
  }

  @override
  String get contacts_noUnreadContacts => 'No unread contacts';

  @override
  String get contacts_noContactsFound => 'No contacts or groups found';

  @override
  String get contacts_deleteContact => 'Delete Contact';

  @override
  String contacts_deleteContactConfirm(String contactName) {
    return 'Are you sure you want to delete $contactName?';
  }

  @override
  String contacts_contactDeleted(String contactName) {
    return 'Contact $contactName deleted.';
  }

  @override
  String contacts_contactDeleteFailed(String contactName) {
    return 'Failed to delete $contactName.';
  }

  @override
  String get contacts_noMatchingContacts => 'No contacts match the filter.';

  @override
  String contacts_removeConfirm(String contactName) {
    return 'Remove $contactName from contacts?';
  }

  @override
  String get contacts_manageRepeater => 'Manage Repeater';

  @override
  String get contacts_manageRoom => 'Manage Room Server';

  @override
  String get contacts_roomLogin => 'Room Server Login';

  @override
  String get contacts_openChat => 'Open Chat';

  @override
  String get contacts_editGroup => 'Edit Group';

  @override
  String get contacts_deleteGroup => 'Delete Group';

  @override
  String contacts_deleteGroupConfirm(String groupName) {
    return 'Remove \"$groupName\"?';
  }

  @override
  String get contacts_newGroup => 'New Group';

  @override
  String get contacts_groupName => 'Group name';

  @override
  String get contacts_groupNameRequired => 'Group name is required';

  @override
  String get contacts_groupNameReserved => 'This group name is reserved';

  @override
  String contacts_groupAlreadyExists(String name) {
    return 'Group \"$name\" already exists';
  }

  @override
  String get contacts_filterContacts => 'Filter contacts...';

  @override
  String get contacts_noContactsMatchFilter => 'No contacts match your filter';

  @override
  String get contacts_noMembers => 'No members';

  @override
  String get contacts_lastSeenNow => 'recently';

  @override
  String contacts_lastSeenMinsAgo(int minutes) {
    return '~ $minutes min.';
  }

  @override
  String get contacts_lastSeenHourAgo => '~ 1 hour';

  @override
  String contacts_lastSeenHoursAgo(int hours) {
    return '~ $hours hours';
  }

  @override
  String get contacts_lastSeenDayAgo => '~ 1 day';

  @override
  String contacts_lastSeenDaysAgo(int days) {
    return '~ $days days';
  }

  @override
  String get contact_info => 'Contact Info';

  @override
  String get contact_settings => 'Contact Settings';

  @override
  String get contact_telemetry => 'Telemetry';

  @override
  String radioAsk_title(String name) {
    return 'Ask $name\'s radio';
  }

  @override
  String get radioAsk_menuSubtitle => 'Works with their phone off';

  @override
  String get radioAsk_waiting => 'Waiting for another ask';

  @override
  String radioAsk_asking(int attempt, int count) {
    return 'Asking… $attempt/$count';
  }

  @override
  String radioAsk_checkingAgain(int attempt, int count) {
    return 'Checking again… $attempt/$count';
  }

  @override
  String radioAsk_checkAgainAt(String time) {
    return 'Checking again at $time';
  }

  @override
  String radioAsk_where(String name, String time) {
    return '$name\'s radio · $time';
  }

  @override
  String radioAsk_volts(String volts) {
    return '$volts V';
  }

  @override
  String get radioAsk_noPosition => 'No GPS location';

  @override
  String get radioAsk_noFix => 'May be old: no GPS fix';

  @override
  String get radioAsk_unchanged => 'May be old: no change in 1 min';

  @override
  String get radioAsk_notChecked => 'Second ask failed';

  @override
  String get radioAsk_noAnswer => 'No answer';

  @override
  String get radioAsk_showOnMap => 'Show on map';

  @override
  String get radioAsk_askAgain => 'Ask again';

  @override
  String get radioAsk_trackAsked =>
      'Also asked their phone for their track; it shows on the map.';

  @override
  String radioAsk_mapLabel(String name, String time) {
    return '$name\'s radio · $time';
  }

  @override
  String get contact_nickname => 'Nickname';

  @override
  String get contact_fullName => 'Full name';

  @override
  String get contact_note => 'Note';

  @override
  String get contact_nameAndNoteHint =>
      'Kept on this device and in radio backups. Never sent.';

  @override
  String get contact_lastSeen => 'Last seen';

  @override
  String get contact_clearChat => 'Clear Chat';

  @override
  String get contact_teleBase => 'Telemetry Base';

  @override
  String get contact_teleBaseSubtitle =>
      'Allow sharing battery level and basic telemetry';

  @override
  String get contact_teleLoc => 'Telemetry Location';

  @override
  String get contact_teleLocSubtitle => 'Allow sharing location data';

  @override
  String get contact_teleEnv => 'Telemetry Environment';

  @override
  String get contact_teleEnvSubtitle => 'Allow sharing environment sensor data';

  @override
  String get contacts_publicKey => 'Public Key';

  @override
  String get channels_title => 'Channels';

  @override
  String get channels_noChannelsConfigured => 'No channels configured';

  @override
  String get channels_addPublicChannel => 'Add Public Channel';

  @override
  String get channels_searchChannels => 'Search channels...';

  @override
  String get channels_noChannelsFound => 'No channels found';

  @override
  String channels_channelIndex(int index) {
    return 'Channel $index';
  }

  @override
  String get channels_hashtagChannel => 'Hashtag channel';

  @override
  String get channels_public => 'Public';

  @override
  String get channels_private => 'Private';

  @override
  String get channels_publicChannel => 'Public channel';

  @override
  String get channels_privateChannel => 'Private channel';

  @override
  String get channels_editChannel => 'Edit channel';

  @override
  String get channels_shareChannel => 'Share Channel';

  @override
  String get channels_shareChannelInstructions =>
      'Scan QR code to add channel.';

  @override
  String get channels_secretKey => 'Secret Key';

  @override
  String get channels_meshcoreUri => 'MeshCore URI';

  @override
  String get channels_shareChannelWarning =>
      'Warning: Anyone who scans this QR code will have access to this channel.';

  @override
  String get channels_muteChannel => 'Mute channel';

  @override
  String get channels_unmuteChannel => 'Unmute channel';

  @override
  String get channels_deleteChannel => 'Delete channel';

  @override
  String channels_deleteChannelConfirm(String name) {
    return 'Delete \"$name\" and all its messages? This cannot be undone.';
  }

  @override
  String channels_channelDeleteFailed(String name) {
    return 'Failed to delete channel \"$name\"';
  }

  @override
  String channels_channelDeleted(String name) {
    return 'Channel \"$name\" deleted';
  }

  @override
  String get channels_addChannel => 'Add Channel';

  @override
  String get channels_channelIndexLabel => 'Channel Index';

  @override
  String get channels_channelName => 'Channel Name';

  @override
  String get channels_usePublicChannel => 'Use Public Channel';

  @override
  String get channels_standardPublicPsk => 'Standard public PSK';

  @override
  String get channels_generateRandomPsk => 'Generate random PSK';

  @override
  String get channels_addChannelConfirmation =>
      'Do you want to add the following channel?';

  @override
  String get channels_noAvailableChannelSlots => 'No available channel slots.';

  @override
  String get appSettings_mentionNotifications => 'Mention notifications';

  @override
  String get appSettings_mentionNotificationsSubtitle =>
      'When someone mentions or replies to you — even in muted channels';

  @override
  String notification_mentionIn(String channelName) {
    return 'Mention in $channelName';
  }

  @override
  String channels_channelAdded(String name) {
    return 'Channel \"$name\" added';
  }

  @override
  String channels_editChannelTitle(int index) {
    return 'Edit Channel $index';
  }

  @override
  String get channels_smazCompression => 'SMAZ compression';

  @override
  String channels_channelUpdated(String name) {
    return 'Channel \"$name\" updated';
  }

  @override
  String get channels_sortBy => 'Sort by';

  @override
  String get channels_sortManual => 'Manual';

  @override
  String get channels_sortAZ => 'A-Z';

  @override
  String get channels_sortLatestMessages => 'Latest messages';

  @override
  String get channels_sortUnread => 'Unread';

  @override
  String get channels_createPrivateChannel => 'Create a Private Channel';

  @override
  String get channels_createPrivateChannelDesc => 'Secured with a secret key.';

  @override
  String get channels_joinPublicChannel => 'Join the Public Channel';

  @override
  String get channels_joinPublicChannelDesc => 'Anyone can join this channel.';

  @override
  String get channels_scanQrCode => 'Scan a QR Code';

  @override
  String get channels_scanQrCodeComingSoon => 'Coming soon';

  @override
  String get channels_keepCapitals => 'Keep capitals';

  @override
  String get chat_noMessages => 'No messages yet';

  @override
  String get chat_sendMessage => 'Send message';

  @override
  String chat_sendMessageTo(String contactName) {
    return 'Send a message to $contactName';
  }

  @override
  String get chat_sendMessageToStart => 'Send a message to get started';

  @override
  String get chat_originalMessageNotFound => 'Original message not found';

  @override
  String chat_replyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String chat_replyTo(String name) {
    return 'Reply to $name';
  }

  @override
  String get chat_location => 'Location';

  @override
  String get common_copiedToClipboard => 'Copied to clipboard';

  @override
  String get common_copyToClipboard => 'Copy to clipboard';

  @override
  String get chat_typeMessage => 'Type a message...';

  @override
  String get chat_searchMessages => 'Search messages';

  @override
  String get chat_searchNoMatches => 'No matches';

  @override
  String chat_messageTooLong(int maxBytes) {
    return 'Message too long (max $maxBytes bytes).';
  }

  @override
  String get chat_messageCopied => 'Message copied';

  @override
  String get chat_copyPath => 'Copy path';

  @override
  String chat_pathCopyLine(String sender, int count, String path) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hops',
      one: '1 hop',
    );
    return '$sender to me, $_temp0:$path';
  }

  @override
  String chat_pathCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Path copied ($count hops)',
      one: 'Path copied (1 hop)',
    );
    return '$_temp0';
  }

  @override
  String get chat_selectText => 'Select text';

  @override
  String get chat_messageDeleted => 'Message deleted';

  @override
  String get chat_sendGif => 'Send GIF';

  @override
  String get chat_reply => 'Reply';

  @override
  String get chat_newMessages => 'NEW MESSAGES';

  @override
  String get chat_addReaction => 'Add Reaction';

  @override
  String get chat_mention => 'Mention';

  @override
  String get dmChannel_menuLabel => 'Direct Message';

  @override
  String dmChannel_pickerTitle(String name) {
    return 'Send DM to $name';
  }

  @override
  String get dmChannel_pickerHint =>
      'Check the key and last-seen time — names are not unique.';

  @override
  String get dmChannel_warningTitle => 'Is this really them?';

  @override
  String get dmChannel_warningBody =>
      'Channel names are self-chosen and can be imitated by anyone. For anything sensitive, verify this contact\'s public key another way first.';

  @override
  String get dmChannel_dontShowAgain => 'Don\'t show this again';

  @override
  String get batterySleep_title => 'Keep MeshTrax running';

  @override
  String get batterySleep_bodySamsung =>
      'Samsung phones put apps to sleep to save battery, which cuts off your radio. Open Settings → Apps → MeshTrax → Battery and choose Unrestricted. Also check Battery → Background usage limits and make sure MeshTrax is not in Sleeping apps or Deep sleeping apps.';

  @override
  String get batterySleep_bodyGeneric =>
      'Your phone may stop MeshTrax in the background to save battery, which cuts off your radio. Open battery settings and set MeshTrax to Unrestricted (or No restrictions). On some phones you also need to turn on Autostart for MeshTrax.';

  @override
  String get batterySleep_openSettings => 'Open settings';

  @override
  String get batterySleep_notNow => 'Not now';

  @override
  String get batterySleep_settingsTile => 'Keep MeshTrax running in background';

  @override
  String get batterySleep_settingsTileSubtitle =>
      'Stop the phone\'s battery saver from putting MeshTrax to sleep';

  @override
  String dmChannel_noMatchTitle(String name) {
    return 'Can\'t DM $name yet';
  }

  @override
  String get dmChannel_noMatchBody =>
      'You don\'t have their key yet, and they\'ll need yours to reply — keys only travel in adverts. \"Send my advert\" broadcasts yours from right here. \"Ask in channel\" writes a request into the message box for you to send.';

  @override
  String get dmChannel_askInChannel => 'Ask in channel';

  @override
  String get dmChannel_sendMyAdvert => 'Send my advert';

  @override
  String get dmChannel_askText => 'please send an advert so I can DM you';

  @override
  String get dmChannel_watching =>
      'Watching for their advert — you\'ll be asked here when it arrives.';

  @override
  String dmChannel_advertHeard(String name) {
    return '$name is now reachable';
  }

  @override
  String get dmChannel_openDm => 'DM';

  @override
  String get appSettings_zoomLevel => 'Zoom level';

  @override
  String get common_reset => 'Reset';

  @override
  String get chat_reactionsTitle => 'Reactions';

  @override
  String get chat_reactionUnknownSender => 'Unknown';

  @override
  String chat_reactionTargetMissing(String sender) {
    return '$sender reacted to a message that isn\'t in this chat';
  }

  @override
  String get chat_me => 'Me';

  @override
  String get emojiCategorySmileys => 'Smileys';

  @override
  String get emojiCategoryGestures => 'Gestures';

  @override
  String get emojiCategoryHearts => 'Hearts';

  @override
  String get emojiCategoryObjects => 'Objects';

  @override
  String get gifPicker_title => 'Choose a GIF';

  @override
  String get gifPicker_searchHint => 'Search GIFs...';

  @override
  String get gifPicker_poweredBy => 'Powered by GIPHY';

  @override
  String get gifPicker_noGifsFound => 'No GIFs found';

  @override
  String get gifPicker_failedLoad => 'Failed to load GIFs';

  @override
  String get gifPicker_failedSearch => 'Failed to search GIFs';

  @override
  String get gifPicker_noInternet => 'No internet connection';

  @override
  String get debugLog_appTitle => 'App Debug Log';

  @override
  String get debugLog_bleTitle => 'BLE Debug Log';

  @override
  String get debugLog_copyLog => 'Copy log';

  @override
  String get debugLog_saveLog => 'Save log to file';

  @override
  String get debugLog_saved => 'Log saved';

  @override
  String get debugLog_saveCancelled => 'Save cancelled';

  @override
  String get debugLog_filterAll => 'All';

  @override
  String get debugLog_filterWarnings => 'Warnings';

  @override
  String get debugLog_filterErrors => 'Errors';

  @override
  String get debugLog_clearLog => 'Clear log';

  @override
  String get debugLog_copied => 'Debug log copied';

  @override
  String get debugLog_bleCopied => 'BLE log copied';

  @override
  String get debugLog_noEntries => 'No debug logs yet';

  @override
  String get debugLog_enableInSettings =>
      'Enable app debug logging in settings';

  @override
  String get debugLog_frames => 'Frames';

  @override
  String get debugLog_rawLogRx => 'Raw Log-RX';

  @override
  String get debugLog_noBleActivity => 'No BLE activity yet';

  @override
  String debugFrame_length(int count) {
    return 'Frame Length: $count bytes';
  }

  @override
  String debugFrame_command(String value) {
    return 'Command: 0x$value';
  }

  @override
  String get debugFrame_textMessageHeader => 'Text Message Frame:';

  @override
  String debugFrame_destinationPubKey(String pubKey) {
    return '- Destination PubKey: $pubKey';
  }

  @override
  String debugFrame_timestamp(int timestamp) {
    return '- Timestamp: $timestamp';
  }

  @override
  String debugFrame_flags(String value) {
    return '- Flags: 0x$value';
  }

  @override
  String debugFrame_textType(int type, String label) {
    return '- Text Type: $type ($label)';
  }

  @override
  String get debugFrame_textTypeCli => 'CLI';

  @override
  String get debugFrame_textTypeCliCommand => 'CLI command';

  @override
  String get debugFrame_textTypePlain => 'Plain';

  @override
  String debugFrame_text(String text) {
    return '- Text: \"$text\"';
  }

  @override
  String get debugFrame_hexDump => 'Hex Dump:';

  @override
  String get chat_hopSingular => 'hop';

  @override
  String get chat_hopPlural => 'hops';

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
  String get chat_setCustomPath => 'Set Custom Path';

  @override
  String get chat_fullPath => 'Full Path';

  @override
  String get chat_pathDetailsNotAvailable =>
      'Path details not available yet. Try sending a message to refresh.';

  @override
  String get chat_type => 'Type';

  @override
  String get chat_path => 'Path';

  @override
  String get chat_publicKey => 'Public Key';

  @override
  String get chat_compressOutgoingMessages => 'Compress outgoing messages';

  @override
  String get chat_floodForced => 'Flood (forced)';

  @override
  String get chat_directForced => 'Direct (forced)';

  @override
  String chat_hopsForced(int count) {
    return '$count hops (forced)';
  }

  @override
  String get chat_floodAuto => 'Flood (auto)';

  @override
  String get chat_direct => 'Direct';

  @override
  String get chat_poiShared => 'POI Shared';

  @override
  String chat_unread(int count) {
    return 'Unread: $count';
  }

  @override
  String get chat_openLink => 'Open Link?';

  @override
  String get chat_openLinkConfirmation =>
      'Do you want to open this link in your browser?';

  @override
  String get chat_open => 'Open';

  @override
  String chat_couldNotOpenLink(String url) {
    return 'Could not open link: $url';
  }

  @override
  String get chat_invalidLink => 'Invalid link format';

  @override
  String get map_noNodesWithLocation => 'No nodes with location data';

  @override
  String get map_nodesNeedGps => 'Only nodes that share GPS show on the map';

  @override
  String map_nodesCount(int count) {
    return 'Nodes: $count';
  }

  @override
  String map_pinsCount(int count) {
    return 'Pins: $count';
  }

  @override
  String get map_chat => 'Chat';

  @override
  String get map_repeater => 'Repeater';

  @override
  String get map_room => 'Room';

  @override
  String get map_sensor => 'Sensor';

  @override
  String get map_pinDm => 'Pin (DM)';

  @override
  String get map_pinPrivate => 'Pin (Private)';

  @override
  String get map_pinPublic => 'Pin (Public)';

  @override
  String get map_lastSeen => 'Last Seen';

  @override
  String get map_disconnectConfirm =>
      'Are you sure you want to disconnect from this device?';

  @override
  String get map_from => 'From';

  @override
  String get map_source => 'Source';

  @override
  String get map_flags => 'Flags';

  @override
  String get map_shareMarkerHere => 'Share marker here';

  @override
  String get map_lastKnown => 'Last known';

  @override
  String map_lastKnownAt(String time) {
    return 'Last known · $time';
  }

  @override
  String get route_fromLastKnown => 'From your last known location, may be old';

  @override
  String route_fromLastKnownAt(String time) {
    return 'From your last known location ($time), may be old';
  }

  @override
  String route_fromWhereYouWere(String time) {
    return 'From where you were at $time';
  }

  @override
  String route_startsOffPath(String distance) {
    return 'Starts $distance from where you start, off any mapped path';
  }

  @override
  String get route_conditionsCaveat =>
      'MeshTrax doesn\'t know closures, washouts or which roads need 4x4. Check current conditions before you go.';

  @override
  String route_dataDate(String date) {
    return 'Map data from $date';
  }

  @override
  String get gps_lastKnown => 'Your last known location, may be old';

  @override
  String gps_lastKnownAt(String time) {
    return 'Your last known location ($time), may be old';
  }

  @override
  String get map_setAsMyLocation => 'Set as my location';

  @override
  String get map_pinLabel => 'Pin label';

  @override
  String get map_label => 'Label';

  @override
  String get map_pointOfInterest => 'Point of interest';

  @override
  String get map_sendToContact => 'Send to contact';

  @override
  String get map_sendToChannel => 'Send to channel';

  @override
  String get map_noChannelsAvailable => 'No channels available';

  @override
  String get map_publicLocationShare => 'Public location share';

  @override
  String map_publicLocationShareConfirm(String channelLabel) {
    return 'Share a location in $channelLabel? It\'s public: anyone can see it.';
  }

  @override
  String get map_connectToShareMarkers =>
      'Connect to a device to share markers';

  @override
  String get map_filterNodes => 'Filter Nodes';

  @override
  String get map_chatNodes => 'Chat Nodes';

  @override
  String get map_repeaters => 'Repeaters';

  @override
  String get map_otherNodes => 'Other Nodes';

  @override
  String get map_showOverlaps => 'Repeater Key Overlaps';

  @override
  String get map_keyPrefix => 'Key Prefix';

  @override
  String get map_filterByKeyPrefix => 'Filter by key prefix';

  @override
  String get map_publicKeyPrefix => 'Public key prefix';

  @override
  String get map_showDiscoveryContacts => 'Show Discovery Contacts';

  @override
  String get map_guessedLocation => 'Guessed location';

  @override
  String get map_whichOne => 'Which one?';

  @override
  String get map_lastSeenTime => 'Last Seen Time';

  @override
  String get map_timeFilterPins => 'Hide pins older than Last Seen Time';

  @override
  String get map_sharedPin => 'Shared pin';

  @override
  String get map_joinRoom => 'Join Room';

  @override
  String get map_manageRepeater => 'Manage Repeater';

  @override
  String get map_tapToAdd => 'Tap on nodes to add them to the path.';

  @override
  String get map_runTrace => 'Run path trace';

  @override
  String get map_runTraceWithReturnPath => 'Return back on the same path.';

  @override
  String get map_removeLast => 'Remove Last';

  @override
  String get map_pathTraceCancelled => 'Path trace cancelled.';

  @override
  String get time_justNow => 'Just now';

  @override
  String time_minutesAgo(int minutes) {
    return '${minutes}m ago';
  }

  @override
  String time_hoursAgo(int hours) {
    return '${hours}h ago';
  }

  @override
  String time_daysAgo(int days) {
    return '${days}d ago';
  }

  @override
  String get time_hour => 'hour';

  @override
  String get time_hours => 'hours';

  @override
  String get time_day => 'day';

  @override
  String get time_days => 'days';

  @override
  String get time_week => 'week';

  @override
  String get time_weeks => 'weeks';

  @override
  String get time_month => 'month';

  @override
  String get time_months => 'months';

  @override
  String get time_minutes => 'minutes';

  @override
  String get time_allTime => 'All Time';

  @override
  String get dialog_disconnect => 'Disconnect';

  @override
  String get dialog_disconnectConfirm =>
      'Are you sure you want to disconnect from this device?';

  @override
  String get login_repeaterLogin => 'Repeater Login';

  @override
  String get login_roomLogin => 'Room Server Login';

  @override
  String get login_password => 'Password';

  @override
  String get login_enterPassword => 'Enter password';

  @override
  String get login_savePassword => 'Save password';

  @override
  String get login_autoLogin => 'Auto login';

  @override
  String get login_autoLoggingIn => 'Logging in with the saved password…';

  @override
  String get login_cancelAutoLogin => 'Cancel auto login';

  @override
  String get login_savePasswordSubtitle =>
      'Password will be stored securely on this device';

  @override
  String get login_repeaterDescription =>
      'Enter the repeater password for guest or admin access.';

  @override
  String get login_roomDescription =>
      'Enter the room password for guest or admin access.';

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
    return 'Attempt $current/$max';
  }

  @override
  String repeater_loggingIn(int current, int max) {
    return 'Logging in… $current/$max';
  }

  @override
  String get repeater_loggedIn => 'Logged in';

  @override
  String get repeater_noAnswer => 'No answer';

  @override
  String login_failed(String error) {
    return 'Login failed: $error';
  }

  @override
  String get login_failedMessage =>
      'Login failed. Either the password is incorrect or the repeater is unreachable.';

  @override
  String get common_reload => 'Reload';

  @override
  String get common_clear => 'Clear';

  @override
  String get path_hexPrefixInstructions =>
      'Enter 2-character hex prefixes for each hop, separated by commas.';

  @override
  String get path_hexPrefixExample =>
      'Example: A1,F2,3C (each node uses first byte of its public key)';

  @override
  String get path_helperMaxHops =>
      'Max 64 hops. Each prefix is 2 hex characters (1 byte)';

  @override
  String get repeater_management => 'Repeater Management';

  @override
  String get room_management => 'Room Server Management';

  @override
  String get repeater_guest => 'Repeater Information';

  @override
  String get repeater_readOnly => 'Repeater Information, read-only';

  @override
  String get room_guest => 'Room Server Information';

  @override
  String get repeater_managementTools => 'Management Tools';

  @override
  String get repeater_guestTools => 'Guest Tools';

  @override
  String get repeater_status => 'Status';

  @override
  String get repeater_statusSubtitle =>
      'View repeater status, stats, and neighbors';

  @override
  String get repeater_telemetry => 'Telemetry';

  @override
  String get repeater_telemetrySubtitle =>
      'View telemetry of sensors and system stats';

  @override
  String get repeater_cli => 'CLI';

  @override
  String get repeater_cliSubtitle => 'Send commands to the repeater';

  @override
  String get repeater_neighbors => 'Neighbors';

  @override
  String get repeater_neighborsSubtitle => 'View zero hop neighbors.';

  @override
  String get repeater_settings => 'Settings';

  @override
  String get repeater_settingsSubtitle => 'Configure repeater parameters';

  @override
  String get repeater_clockSyncAfterLogin => 'Clock sync after login';

  @override
  String get repeater_clockSyncAfterLoginSubtitle =>
      'Automatically send \"clock sync\" after a successful login';

  @override
  String get repeater_statusTitle => 'Repeater Status';

  @override
  String get repeater_refresh => 'Refresh';

  @override
  String get repeater_statusRequestTimeout => 'Status request timed out.';

  @override
  String repeater_errorLoadingStatus(String error) {
    return 'Error loading status: $error';
  }

  @override
  String get repeater_systemInformation => 'System Information';

  @override
  String get repeater_battery => 'Battery';

  @override
  String get repeater_clockAtLogin => 'Clock (at login)';

  @override
  String get repeater_uptime => 'Uptime';

  @override
  String get repeater_queueLength => 'Queue Length';

  @override
  String get repeater_debugFlags => 'Debug Flags';

  @override
  String get repeater_radioStatistics => 'Radio Statistics';

  @override
  String get repeater_lastRssi => 'Last RSSI';

  @override
  String get repeater_lastSnr => 'Last SNR';

  @override
  String get repeater_noiseFloor => 'Noise Floor';

  @override
  String get repeater_txAirtime => 'TX Airtime';

  @override
  String get repeater_rxAirtime => 'RX Airtime';

  @override
  String get repeater_packetStatistics => 'Packet Statistics';

  @override
  String get repeater_sent => 'Sent';

  @override
  String get repeater_received => 'Received';

  @override
  String get repeater_duplicates => 'Duplicates';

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
    return 'Total: $total, Flood: $flood, Direct: $direct';
  }

  @override
  String repeater_packetRxTotal(int total, String flood, String direct) {
    return 'Total: $total, Flood: $flood, Direct: $direct';
  }

  @override
  String repeater_duplicatesFloodDirect(String flood, String direct) {
    return 'Flood: $flood, Direct: $direct';
  }

  @override
  String repeater_duplicatesTotal(int total) {
    return 'Total: $total';
  }

  @override
  String get repeater_settingsTitle => 'Repeater Settings';

  @override
  String get repeater_basicSettings => 'Basic Settings';

  @override
  String get repeater_repeaterName => 'Repeater Name';

  @override
  String get repeater_repeaterNameHelper => 'Display name for this repeater';

  @override
  String get repeater_ownerInfo => 'Owner info';

  @override
  String get repeater_ownerInfoHelper => 'Who runs it and how to reach them';

  @override
  String get repeater_ownerInfoUnsupported => 'Needs firmware 1.12 or later';

  @override
  String get repeater_adminPassword => 'Admin Password';

  @override
  String get repeater_adminPasswordHelper => 'Full access password';

  @override
  String get repeater_guestPassword => 'Guest Password';

  @override
  String get repeater_guestPasswordHelper => 'Read-only access password';

  @override
  String get repeater_guestPasswordHelperRoom =>
      'Members log in and post with this password';

  @override
  String get repeater_radioSettings => 'Radio Settings';

  @override
  String get repeater_frequencyMhz => 'Frequency (MHz)';

  @override
  String get repeater_frequencyHelper => '300-2500 MHz';

  @override
  String get repeater_txPower => 'TX Power';

  @override
  String get repeater_txPowerHelper => '-9 – 30 dBm';

  @override
  String get repeater_bandwidth => 'Bandwidth';

  @override
  String get repeater_spreadingFactor => 'Spreading Factor';

  @override
  String get repeater_codingRate => 'Coding Rate';

  @override
  String get repeater_locationSettings => 'Location Settings';

  @override
  String get repeater_latitude => 'Latitude';

  @override
  String get repeater_latitudeHelper => 'Decimal degrees (e.g., 37.7749)';

  @override
  String get repeater_longitude => 'Longitude';

  @override
  String get repeater_longitudeHelper => 'Decimal degrees (e.g., -122.4194)';

  @override
  String get repeater_setOnMap => 'Set on map';

  @override
  String get repeater_setOnMapHint => 'Tap the map where the repeater is.';

  @override
  String get repeater_features => 'Features';

  @override
  String get repeater_packetForwarding => 'Packet Forwarding';

  @override
  String get repeater_packetForwardingSubtitle =>
      'Enable repeater to forward packets';

  @override
  String get repeater_guestAccess => 'Guest Access';

  @override
  String get repeater_guestAccessSubtitle => 'Allow read-only guest access';

  @override
  String get repeater_privacyMode => 'Privacy Mode';

  @override
  String get repeater_privacyModeSubtitle =>
      'Hide name/location in advertisements';

  @override
  String get repeater_advertisementSettings => 'Advertisement Settings';

  @override
  String get repeater_localAdvertInterval => 'Local Advertisement Interval';

  @override
  String repeater_localAdvertIntervalMinutes(int minutes) {
    return '$minutes minutes';
  }

  @override
  String get repeater_floodAdvertInterval => 'Flood Advertisement Interval';

  @override
  String repeater_floodAdvertIntervalHours(int hours) {
    return '$hours hours';
  }

  @override
  String get repeater_encryptedAdvertInterval =>
      'Encrypted Advertisement Interval';

  @override
  String get repeater_dangerZone => 'Danger Zone';

  @override
  String get repeater_rebootRepeater => 'Reboot Repeater';

  @override
  String get repeater_rebootRepeaterSubtitle => 'Restart the repeater device';

  @override
  String get repeater_rebootRepeaterConfirm =>
      'Are you sure you want to reboot this repeater?';

  @override
  String get repeater_radioChangeTitle => 'Change the radio settings?';

  @override
  String get repeater_radioChangeBody =>
      'They take effect when the repeater restarts. After that, this radio reaches it only on the same settings.';

  @override
  String get repeater_regenerateIdentityKey => 'Regenerate Identity Key';

  @override
  String get repeater_regenerateIdentityKeySubtitle =>
      'Generate new public/private key pair';

  @override
  String get repeater_regenerateIdentityKeyConfirm =>
      'This will generate a new identity for the repeater. Continue?';

  @override
  String get repeater_eraseFileSystem => 'Erase File System';

  @override
  String get repeater_eraseFileSystemSubtitle =>
      'Format the repeater file system';

  @override
  String get repeater_eraseFileSystemConfirm =>
      'WARNING: This will erase all data on the repeater. This cannot be undone!';

  @override
  String get repeater_eraseSerialOnly =>
      'Erase is only available over serial console.';

  @override
  String repeater_commandSent(String command) {
    return 'Command sent: $command';
  }

  @override
  String repeater_errorSendingCommand(String error) {
    return 'Error sending command: $error';
  }

  @override
  String get repeater_confirm => 'Confirm';

  @override
  String get repeater_settingsSaved => 'Settings saved successfully';

  @override
  String repeater_errorSavingSettings(String error) {
    return 'Error saving settings: $error';
  }

  @override
  String get repeater_refreshBasicSettings => 'Refresh Basic Settings';

  @override
  String get repeater_refreshRadioSettings => 'Refresh Radio Settings';

  @override
  String get repeater_refreshTxPower => 'Refresh TX power';

  @override
  String get repeater_refreshLocationSettings => 'Refresh Location Settings';

  @override
  String get repeater_refreshPacketForwarding => 'Refresh Packet Forwarding';

  @override
  String get repeater_refreshGuestAccess => 'Refresh Guest Access';

  @override
  String get repeater_refreshPrivacyMode => 'Refresh Privacy Mode';

  @override
  String get repeater_refreshAdvertisementSettings =>
      'Refresh Advertisement Settings';

  @override
  String repeater_refreshed(String label) {
    return '$label refreshed';
  }

  @override
  String repeater_errorRefreshing(String label) {
    return 'Error refreshing $label';
  }

  @override
  String get repeater_cliTitle => 'Repeater CLI';

  @override
  String get repeater_debugNextCommand => 'Debug Next Command';

  @override
  String get repeater_commandHelp => 'Command Help';

  @override
  String get repeater_clearHistory => 'Clear History';

  @override
  String get repeater_noCommandsSent => 'No commands sent yet';

  @override
  String get repeater_typeCommandOrUseQuick =>
      'Type a command below or use quick commands';

  @override
  String get repeater_enterCommandHint => 'Enter command...';

  @override
  String get repeater_previousCommand => 'Previous command';

  @override
  String get repeater_nextCommand => 'Next command';

  @override
  String get repeater_enterCommandFirst => 'Enter a command first';

  @override
  String get repeater_cliCommandFrameTitle => 'CLI Command Frame';

  @override
  String repeater_cliCommandError(String error) {
    return 'Error: $error';
  }

  @override
  String get repeater_cliQuickGetName => 'Get Name';

  @override
  String get repeater_cliQuickGetRadio => 'Get Radio';

  @override
  String get repeater_cliQuickGetTx => 'Get TX';

  @override
  String get repeater_cliQuickNeighbors => 'Neighbors';

  @override
  String get repeater_cliQuickVersion => 'Version';

  @override
  String get repeater_cliQuickAdvertise => 'Advertise';

  @override
  String get repeater_cliQuickClock => 'Clock';

  @override
  String get repeater_cliQuickClockSync => 'Clock Sync';

  @override
  String get repeater_cliQuickDiscovery => 'Discover Neighbors';

  @override
  String get repeater_cliQuickRepeatOn => 'Repeat On';

  @override
  String get repeater_cliQuickRepeatOff => 'Repeat Off';

  @override
  String get repeater_cliHelpAdvert => 'Sends an advertisement packet';

  @override
  String get repeater_cliHelpReboot =>
      'Reboots the device. (note, you\'ll prob get \'Timeout\' which is normal)';

  @override
  String get repeater_cliHelpClock =>
      'Displays current time per device\'s clock.';

  @override
  String get repeater_cliHelpPassword =>
      'Sets a new admin password for the device.';

  @override
  String get repeater_cliHelpVersion =>
      'Shows the device version and firmware build date.';

  @override
  String get repeater_cliHelpClearStats =>
      'Resets various stats counters to zero.';

  @override
  String get repeater_cliHelpSetAf => 'Sets the air-time-factor.';

  @override
  String get repeater_cliHelpSetRepeat =>
      'Enables or disables the repeater role for this node.';

  @override
  String get repeater_cliHelpSetAllowReadOnly =>
      '(Room server) If \'on\', then login in blank password will be allowed, but cannot Post to room. (just read only)';

  @override
  String get repeater_cliHelpSetFloodMax =>
      'Sets the maximum number of hops of inbound flood packet (if >= max, packet is not forwarded)';

  @override
  String get repeater_cliHelpSetIntThresh =>
      'Sets the Interference Threshold (in DB). Default is 14. Set to 0 to disable channel interference detection.';

  @override
  String get repeater_cliHelpSetAgcResetInterval =>
      'Sets the interval to reset the Auto Gain Controller. Set to 0 to disable.';

  @override
  String get repeater_cliHelpSetMultiAcks =>
      'Enables or disables the \'double ACKs\' feature.';

  @override
  String get repeater_cliHelpSetAdvertInterval =>
      'Sets the timer interval in minutes to send a local (zero-hop) advertisement packet. Set to 0 to disable.';

  @override
  String get repeater_cliHelpSetFloodAdvertInterval =>
      'Sets the timer interval in hours to send a flood advertisement packet. Set to 0 to disable.';

  @override
  String get repeater_cliHelpSetGuestPassword =>
      'Sets/updates the guest password. (for repeaters, guest logins can send the \"Get Stats\" request)';

  @override
  String get repeater_cliHelpSetName => 'Sets the advertisement name.';

  @override
  String get repeater_cliHelpSetLat =>
      'Sets the advertisement map latitude. (decimal degrees)';

  @override
  String get repeater_cliHelpSetLon =>
      'Sets the advertisement map longitude. (decimal degrees)';

  @override
  String get repeater_cliHelpSetRadio =>
      'Sets completely new radio params, and saves to preferences. Requires a \"reboot\" command to apply.';

  @override
  String get repeater_cliHelpSetRxDelay =>
      'Sets (experimental) base (must be > 1 for effect) for applying slight delay to received packets, based on signal strength/score. Set to 0 to disable.';

  @override
  String get repeater_cliHelpSetTxDelay =>
      'Sets a factor multiplied with time-on-air for a flood-mode packet and with a randomized slot system, to delay its forwarding. (to decrease likelihood of collisions)';

  @override
  String get repeater_cliHelpSetDirectTxDelay =>
      'Same as txdelay, but for applying a random delay to the forwarding of direct-mode packets.';

  @override
  String get repeater_cliHelpSetBridgeEnabled => 'Enable/Disable bridge.';

  @override
  String get repeater_cliHelpSetBridgeDelay =>
      'Set delay before retransmitting packets.';

  @override
  String get repeater_cliHelpSetBridgeSource =>
      'Choose whether the bridge will retransmit received packets or transmitted packets.';

  @override
  String get repeater_cliHelpSetBridgeBaud =>
      'Set serial link baudrate for rs232 bridges.';

  @override
  String get repeater_cliHelpSetBridgeSecret =>
      'Set bridge secret for espnow bridges.';

  @override
  String get repeater_cliHelpSetAdcMultiplier =>
      'Sets custom factor to adjust reported battery voltage (only supported on select boards).';

  @override
  String get repeater_cliHelpTempRadio =>
      'Sets temporary radio params for the given number of minutes, reverting to original radio params afterward. (does NOT save to preferences).';

  @override
  String get repeater_cliHelpSetPerm =>
      'Modifies the ACL. Removes matching entry (by pubkey prefix) if \"permissions\" is zero. Adds new entry if pubkey-hex is full length and is not currently in ACL. Updates entry by matching pubkey prefix. Permission bits vary per firmware role, but low 2 bits are: 0 (Guest), 1 (Read only), 2 (Read write), 3 (Admin)';

  @override
  String get repeater_cliHelpGetBridgeType =>
      'Gets bridge type none, rs232, espnow';

  @override
  String get repeater_cliHelpLogStart =>
      'Starts packet logging to file system.';

  @override
  String get repeater_cliHelpLogStop => 'Stops packet logging to file system.';

  @override
  String get repeater_cliHelpLogErase =>
      'Erases the packet logs from file system.';

  @override
  String get repeater_cliHelpNeighbors =>
      'Shows a list of other repeater nodes heard via zero-hop adverts. Each line is id-prefix-hex:timestamp:snr-times-4';

  @override
  String get repeater_cliHelpNeighborRemove =>
      'Removes first matching entry (by pubkey prefix (hex)), from neighbors list.';

  @override
  String get repeater_cliHelpRegionLoad =>
      'NOTE: this is a special multi-command invocation. Each subsequent command is a region name (indented with spaces to indicate parent hierarchy, with one space at minimum). Terminated by sending a blank line/command.';

  @override
  String get repeater_cliHelpRegionGet =>
      'Searches for region with given name prefix (or \"*\" for the global scope). Replies with \"-> region-name (parent-name) \'F\'\"';

  @override
  String get repeater_cliHelpRegionPut =>
      'Adds or updates a region definition with given name.';

  @override
  String get repeater_cliHelpRegionRemove =>
      'Removes a region definition with given name. (must match exactly, and have no child regions)';

  @override
  String get repeater_cliHelpRegionAllowf =>
      'Sets the \'F\'lood permission for the given region. (\'*\' for the global/legacy scope)';

  @override
  String get repeater_cliHelpRegionDenyf =>
      'Removes the \'F\'lood permission for the given region. (NOTE: at this stage NOT advised to use this on the global/legacy scope!!)';

  @override
  String get repeater_cliHelpRegionHome =>
      'Replies with the current \'home\' region. (Not applied anywhere yet, reserved for future)';

  @override
  String get repeater_cliHelpRegionHomeSet => 'Sets the \'home\' region.';

  @override
  String get repeater_cliHelpRegionSave =>
      'Persists the region list/map to storage.';

  @override
  String get repeater_cliHelpGps =>
      'Gives status of gps. When gps is off, it replies only off, if on it replies with on, status, fix, sat count';

  @override
  String get repeater_cliHelpGpsOnOff => 'Toggles gps power state.';

  @override
  String get repeater_cliHelpGpsSync => 'Syncs node time with gps clock.';

  @override
  String get repeater_cliHelpGpsSetLoc =>
      'Sets node\'s location to gps coordinates and save preferences.';

  @override
  String get repeater_cliHelpGpsAdvert =>
      'Gives location advert configuration of the node:\n- none: don\'t include location in adverts\n- share: share gps location (from SensorManager)\n- prefs: advert the location stored in preferences';

  @override
  String get repeater_cliHelpGpsAdvertSet =>
      'Sets location advert configuration.';

  @override
  String get repeater_cliHelpIntro =>
      'Tap a command to put it in the box, then replace the parts in curly brackets. Tap a get button to read that setting. These are the commands of firmware 1.18; older firmware may not have them all.';

  @override
  String get repeater_cliSectionRadio => 'Radio';

  @override
  String get repeater_cliSectionPower => 'Power';

  @override
  String get repeater_cliSectionRegions => 'Regions';

  @override
  String get repeater_cliSectionSensors => 'Sensors';

  @override
  String get repeater_cliSectionRoom => 'Room Server';

  @override
  String get repeater_cliHelpAdvertZeroHop =>
      'Sends an advert that only radios in direct range hear. Repeaters don\'t pass it on.';

  @override
  String get repeater_cliHelpClockSync =>
      'Sets the device\'s clock to your phone\'s time. The clock can only move forward.';

  @override
  String get repeater_cliHelpTime =>
      'Sets the clock to a Unix time in seconds. The clock can only move forward.';

  @override
  String get repeater_cliHelpBoard => 'Shows the board\'s maker and model.';

  @override
  String get repeater_cliHelpGetRole =>
      'Shows the firmware\'s role, such as repeater or room server.';

  @override
  String get repeater_cliHelpGetPublicKey => 'Shows the device\'s public key.';

  @override
  String get repeater_cliHelpClkReboot =>
      'Sets the clock back to May 2024 and reboots. Use it when the clock is ahead, then run clock sync.';

  @override
  String get repeater_cliHelpPowerOff =>
      'Turns the device off until its button is pressed or its power is cycled. shutdown does the same.';

  @override
  String get repeater_cliHelpStartOta =>
      'Starts a firmware update over the air, on boards that support it. The reply says how to connect.';

  @override
  String get repeater_cliHelpRoomPost =>
      'Posts a message in the room from the room server itself.';

  @override
  String get repeater_cliHelpGetFreq => 'Shows the radio frequency in MHz.';

  @override
  String get repeater_cliHelpSetTxPower =>
      'Sets the LoRa transmit power in dBm. It takes effect at once.';

  @override
  String get repeater_cliHelpSetDutyCycle =>
      'Sets the share of time the radio may spend sending, in percent. It\'s the air-time factor in other units.';

  @override
  String get repeater_cliHelpSetCad =>
      'Turns channel activity detection on or off: the radio listens for other LoRa signals before it sends.';

  @override
  String get repeater_cliHelpSetRxGain =>
      'Turns boosted receive gain on or off, on radios that have it.';

  @override
  String get repeater_cliHelpSetExtraSf =>
      'LR2021 radios only: also listens for up to three more spreading factors.';

  @override
  String get repeater_cliHelpSetOwnerInfo =>
      'Sets the owner details the device gives with its name and version when asked. Use | for a new line.';

  @override
  String get repeater_cliHelpSetFloodMaxUnscoped =>
      'Like flood.max, but for flood packets sent without a region.';

  @override
  String get repeater_cliHelpSetFloodMaxAdvert =>
      'Like flood.max, but for adverts. The default is 8.';

  @override
  String get repeater_cliHelpSetLoopDetect =>
      'Sets how strictly the repeater drops flood packets that go round in a loop. The default is minimal.';

  @override
  String get repeater_cliHelpSetPathHashMode =>
      'Sets how many bytes each hop adds to a packet\'s path: 0 for 1 byte, 1 for 2 bytes, 2 for 3 bytes.';

  @override
  String get repeater_cliHelpSetPrvKey =>
      'Replaces the device\'s identity with this private key. Reboot to apply. The old identity is lost unless you saved its key.';

  @override
  String get repeater_cliHelpPower =>
      'Shows the battery voltage, and whether USB, solar or other external power is connected.';

  @override
  String get repeater_cliHelpPowerSaving => 'Shows whether power saving is on.';

  @override
  String get repeater_cliHelpPowerSavingSet =>
      'Turns power saving on or off. nRF52 boards start saving at once, ESP32 boards after 2 minutes.';

  @override
  String get repeater_cliHelpGetPwrmgtSupport =>
      'Shows whether the board has power management.';

  @override
  String get repeater_cliHelpGetPwrmgtSource =>
      'Shows whether the device runs on external power or on its battery.';

  @override
  String get repeater_cliHelpGetPwrmgtBootReason =>
      'Shows why the device last started and why it last shut down.';

  @override
  String get repeater_cliHelpGetPwrmgtBootMv =>
      'Shows the battery voltage when the device last started.';

  @override
  String get repeater_cliHelpGetBootloaderVer =>
      'Shows the bootloader version, on nRF52 boards.';

  @override
  String get repeater_cliHelpDiscoverNeighbors =>
      'Asks nearby repeaters to answer, to fill the neighbors list.';

  @override
  String get repeater_cliHelpRegions =>
      'Lists the regions and which ones may flood (F).';

  @override
  String get repeater_cliHelpRegionDef =>
      'Adds regions in one command: each name goes under the one before it. Write name|parent to put the next name under that parent instead.';

  @override
  String get repeater_cliHelpRegionList =>
      'Lists the regions that may flood (allowed) or may not (denied).';

  @override
  String get repeater_cliHelpRegionDefault =>
      'Shows the default region: the one this device\'s own flood packets go out in.';

  @override
  String get repeater_cliHelpRegionDefaultSet =>
      'Sets the default region, or <null> for none. A new name is added as a region. Saved at once.';

  @override
  String get repeater_cliHelpGpsDiag =>
      'Shows GPS details for finding problems.';

  @override
  String get repeater_cliHelpSensorList =>
      'Lists the board\'s sensor settings. Add a number to start further down the list.';

  @override
  String get repeater_cliHelpSensorGet => 'Shows one sensor setting.';

  @override
  String get repeater_cliHelpSensorSet => 'Changes one sensor setting.';

  @override
  String get repeater_cliHelpSetBridgeChannel =>
      'Sets the Wi-Fi channel for ESP-NOW bridges.';

  @override
  String get repeater_commandsListTitle => 'Commands List';

  @override
  String get repeater_commandsListNote =>
      'NOTE: for the various \"set ...\" commands, there is also a \"get ...\" command.';

  @override
  String get repeater_general => 'General';

  @override
  String get repeater_settingsCategory => 'Settings';

  @override
  String get repeater_bridge => 'Bridge';

  @override
  String get repeater_logging => 'Logging';

  @override
  String get repeater_neighborsRepeaterOnly => 'Neighbors (Repeater only)';

  @override
  String get repeater_regionNote =>
      'Region commands have been introduced to manage region definitions and permissions.';

  @override
  String get repeater_gpsManagement => 'GPS Management';

  @override
  String get repeater_gpsNote =>
      'gps command has been introduced to manage location related topics.';

  @override
  String get telemetry_requestTimeout => 'Telemetry request timed out.';

  @override
  String telemetry_errorLoading(String error) {
    return 'Error loading telemetry: $error';
  }

  @override
  String get telemetry_noData => 'No telemetry data available.';

  @override
  String telemetry_updated(String time) {
    return 'Updated $time';
  }

  @override
  String get telemetry_thisRepeater => 'This repeater';

  @override
  String telemetry_sensor(int channel) {
    return 'Sensor $channel';
  }

  @override
  String get telemetry_humidityLabel => 'Humidity';

  @override
  String get telemetry_pressureLabel => 'Pressure';

  @override
  String get telemetry_lightLabel => 'Light';

  @override
  String get telemetry_batteryLabel => 'Battery';

  @override
  String get telemetry_voltageLabel => 'Voltage';

  @override
  String get telemetry_mcuTemperatureLabel => 'MCU Temperature';

  @override
  String get telemetry_temperatureLabel => 'Temperature';

  @override
  String get telemetry_currentLabel => 'Current';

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
  String get neighbors_receivedData => 'Received Neighbors Data';

  @override
  String get neighbors_requestTimedOut => 'Neighbors request timed out.';

  @override
  String neighbors_errorLoading(String error) {
    return 'Error loading neighbors: $error';
  }

  @override
  String get neighbors_repeatersNeighbors => 'Repeaters Neighbors';

  @override
  String get neighbors_noData => 'No neighbors data available.';

  @override
  String neighbors_unknownContact(String pubkey) {
    return 'Unknown $pubkey';
  }

  @override
  String neighbors_heardAgo(String time) {
    return 'Heard: $time ago';
  }

  @override
  String get channelPath_title => 'Packet Path';

  @override
  String get channelPath_viewMap => 'View map';

  @override
  String get channelPath_otherObservedPaths => 'Other Observed Paths';

  @override
  String get channelPath_repeaterHops => 'Repeater Hops';

  @override
  String get channelPath_noHopDetails =>
      'Hop details are not provided for this packet.';

  @override
  String get channelPath_messageDetails => 'Message Details';

  @override
  String get channelPath_senderLabel => 'Sender';

  @override
  String get channelPath_timeLabel => 'Time';

  @override
  String get channelPath_repeatsLabel => 'Repeats';

  @override
  String channelPath_pathLabel(int index) {
    return 'Path $index';
  }

  @override
  String get channelPath_observedLabel => 'Observed';

  @override
  String channelPath_observedPathTitle(int index, String hops) {
    return 'Observed path $index • $hops';
  }

  @override
  String get channelPath_noLocationData => 'No location data';

  @override
  String get channelPath_unknownPath => 'Unknown';

  @override
  String get channelPath_floodPath => 'Flood';

  @override
  String get channelPath_directPath => 'Direct';

  @override
  String chat_meshTraxBytesLeft(int count) {
    return '$count left';
  }

  @override
  String get chat_meshTraxTooLong =>
      'Too long for MeshTrax: goes as a standard message';

  @override
  String get chat_standardMode => 'Standard';

  @override
  String get chat_switchToStandard => 'Send standard messages to this contact';

  @override
  String get chat_switchToMeshTrax => 'Send MeshTrax messages to this contact';

  @override
  String get chat_sentStandard => 'Standard message';

  @override
  String channelPath_pickedUpOnItsWay(String hops) {
    return 'Picked up on its way, $hops still to go';
  }

  @override
  String channelPath_observedZeroOf(int total) {
    return '0 of $total hops';
  }

  @override
  String channelPath_observedSomeOf(int observed, int total) {
    return '$observed of $total hops';
  }

  @override
  String get channelPath_mapTitle => 'Path Map';

  @override
  String get channelPath_noRepeaterLocations =>
      'No repeater locations available for this path.';

  @override
  String channelPath_primaryPath(int index) {
    return 'Path $index (Primary)';
  }

  @override
  String get channelPath_pathLabelTitle => 'Path';

  @override
  String get channelPath_observedPathHeader => 'Observed Path';

  @override
  String channelPath_selectedPathLabel(String label, String prefixes) {
    return '$label • $prefixes';
  }

  @override
  String get channelPath_noHopDetailsAvailable =>
      'No hop details available for this packet.';

  @override
  String get channelPath_unknownRepeater => 'Unknown Repeater';

  @override
  String get community_title => 'Community';

  @override
  String get community_create => 'Create Community';

  @override
  String get community_createDesc =>
      'Create a new community and share via QR code.';

  @override
  String get community_join => 'Join';

  @override
  String get community_joinTitle => 'Join Community';

  @override
  String community_joinConfirmation(String name) {
    return 'Do you want to join the community \"$name\"?';
  }

  @override
  String get community_scanQr => 'Scan Community QR';

  @override
  String get community_scanInstructions =>
      'Point the camera at a community QR code';

  @override
  String get community_showQr => 'Show QR Code';

  @override
  String get community_publicChannel => 'Community Public';

  @override
  String get community_hashtagChannel => 'Community Hashtag';

  @override
  String get community_name => 'Community Name';

  @override
  String get community_enterName => 'Enter community name';

  @override
  String community_created(String name) {
    return 'Community \"$name\" created';
  }

  @override
  String community_joined(String name) {
    return 'Joined community \"$name\"';
  }

  @override
  String get community_qrTitle => 'Share Community';

  @override
  String community_qrInstructions(String name) {
    return 'Scan this QR code to join \"$name\"';
  }

  @override
  String get community_hashtagPrivacyHint =>
      'Community hashtag channels are only joinable by members of the community';

  @override
  String get community_invalidQrCode => 'Invalid community QR code';

  @override
  String get community_alreadyMember => 'Already a Member';

  @override
  String community_alreadyMemberMessage(String name) {
    return 'You are already a member of \"$name\".';
  }

  @override
  String get community_addPublicChannel => 'Add Community Public Channel';

  @override
  String get community_addPublicChannelHint =>
      'Automatically add the public channel for this community';

  @override
  String get community_noCommunities => 'No communities joined yet';

  @override
  String get community_scanOrCreate =>
      'Scan a QR code or create a community to get started';

  @override
  String get community_manageCommunities => 'Manage Communities';

  @override
  String get community_delete => 'Leave Community';

  @override
  String community_deleteConfirm(String name) {
    return 'Leave \"$name\"?';
  }

  @override
  String community_deleteChannelsWarning(int count) {
    return 'This will also delete $count channel(s) and their messages.';
  }

  @override
  String community_deleted(String name) {
    return 'Left community \"$name\"';
  }

  @override
  String get community_regenerateSecret => 'Regenerate Secret';

  @override
  String community_regenerateSecretConfirm(String name) {
    return 'Regenerate the secret key for \"$name\"? All members will need to scan the new QR code to continue communicating.';
  }

  @override
  String get community_regenerate => 'Regenerate';

  @override
  String community_secretRegenerated(String name) {
    return 'Secret regenerated for \"$name\"';
  }

  @override
  String get community_updateSecret => 'Update Secret';

  @override
  String community_secretUpdated(String name) {
    return 'Secret updated for \"$name\"';
  }

  @override
  String community_scanToUpdateSecret(String name) {
    return 'Scan the new QR code to update the secret for \"$name\"';
  }

  @override
  String get community_addHashtagChannel => 'Add Community Hashtag';

  @override
  String get community_addHashtagChannelDesc =>
      'Add a hashtag channel for this community';

  @override
  String get community_selectCommunity => 'Select Community';

  @override
  String get community_regularHashtag => 'Regular Hashtag';

  @override
  String get community_regularHashtagDesc => 'Public hashtag (anyone can join)';

  @override
  String get community_communityHashtag => 'Community Hashtag';

  @override
  String get community_communityHashtagDesc => 'Private to community members';

  @override
  String community_forCommunity(String name) {
    return 'For $name';
  }

  @override
  String get listFilter_tooltip => 'Filter and sort';

  @override
  String get listFilter_sortBy => 'Sort by';

  @override
  String get listFilter_latestMessages => 'Latest messages';

  @override
  String get listFilter_heardRecently => 'Heard recently';

  @override
  String get listFilter_az => 'A-Z';

  @override
  String get listFilter_filters => 'Filters';

  @override
  String get listFilter_source => 'Source';

  @override
  String get listFilter_saved => 'Saved';

  @override
  String get listFilter_discovered => 'Discovered';

  @override
  String get listFilter_all => 'All';

  @override
  String get listFilter_favorites => 'Favorites';

  @override
  String get listFilter_addToFavorites => 'Add to favorites';

  @override
  String get listFilter_removeFromFavorites => 'Remove from favorites';

  @override
  String get listFilter_users => 'Users';

  @override
  String get listFilter_repeaters => 'Repeaters';

  @override
  String get listFilter_roomServers => 'Room servers';

  @override
  String get listFilter_unreadOnly => 'Unread only';

  @override
  String get listFilter_newGroup => 'New group';

  @override
  String get pathTrace_you => 'You';

  @override
  String get pathTrace_failed => 'Path trace failed.';

  @override
  String get pathTrace_notAvailable => 'Path trace not available.';

  @override
  String get pathTrace_refreshTooltip => 'Refresh Path Trace.';

  @override
  String get pathTrace_someHopsNoLocation =>
      'One or more of the hops is missing a location!';

  @override
  String get pathTrace_clearTooltip => 'Clear path.';

  @override
  String get pathTrace_tapDestination => 'Tap the repeater you want to reach.';

  @override
  String get pathTrace_pathfinderPicked =>
      'Pathfinder picked the way. Tap Trace to test it.';

  @override
  String get pathTrace_pickWay => 'Tap or type the repeaters in order.';

  @override
  String get pathTrace_pickNext =>
      'Tap or type the next repeater, or tap Trace.';

  @override
  String pathTrace_noWayToPick(String name) {
    return 'Pathfinder knows no way to $name yet. Tap or type the repeaters in order.';
  }

  @override
  String get pathTrace_to => 'To';

  @override
  String get pathTrace_out => 'Out';

  @override
  String get pathTrace_back => 'Back';

  @override
  String get pathTrace_backIsGuess =>
      'The same way back: no way back is known yet.';

  @override
  String pathTrace_pathfinderWay(int n) {
    return 'Pathfinder\'s way $n';
  }

  @override
  String pathTrace_likely(int percent) {
    return '$percent% likely';
  }

  @override
  String pathTrace_outByWay(int n, int count) {
    return 'Out by way $n of $count';
  }

  @override
  String pathTrace_backByWay(int n, int count) {
    return 'Back by way $n of $count';
  }

  @override
  String get pathTrace_otherWays => 'Other ways';

  @override
  String get pathTrace_trace => 'Trace';

  @override
  String get pathTrace_chooseMyself => 'Choose the way myself';

  @override
  String get pathTrace_letPathfinder => 'Let Pathfinder choose';

  @override
  String pathTrace_noWayShort(String name) {
    return 'Pathfinder knows no way to $name yet.';
  }

  @override
  String customPath_to(String name) {
    return 'To $name';
  }

  @override
  String customPath_full(int n) {
    return 'A path holds at most $n repeaters.';
  }

  @override
  String get repeaterBox_label => 'Add by code or name';

  @override
  String repeaterBox_codeLength(int chars) {
    return 'Each code is $chars characters.';
  }

  @override
  String get repeaterBox_noSuchName => 'No repeater has that name.';

  @override
  String repeaterBox_codeUnknown(String code) {
    return 'No contact has $code. + adds it all the same.';
  }

  @override
  String get pathTrace_backSameWay => 'Come back the same way';

  @override
  String get pathTrace_levelStrong => 'Strong';

  @override
  String get pathTrace_levelGood => 'Good';

  @override
  String get pathTrace_levelFair => 'Fair';

  @override
  String get pathTrace_levelWeak => 'Weak';

  @override
  String get pathTrace_levelVeryWeak => 'Poor';

  @override
  String get pathTrace_waiting => 'Sent. Waiting for it to come back.';

  @override
  String get pathTrace_notSent => 'Not sent';

  @override
  String get pathTrace_showOnMap => 'Show on map';

  @override
  String get repeaterPing_pinging => 'Pinging…';

  @override
  String get repeaterPing_again => 'Ping again';

  @override
  String pathTrace_notSentWidth(int width) {
    return 'A trace needs 1-byte or 2-byte repeater codes. This way is written in $width-byte codes.';
  }

  @override
  String get pathTrace_notSentRefused => 'The radio did not take the trace.';

  @override
  String get pathTrace_notSentOffline => 'Not connected to the radio.';

  @override
  String get pathTrace_tracing => 'Tracing…';

  @override
  String pathTrace_tryOf(int n, int total) {
    return 'Try $n of $total';
  }

  @override
  String get pathTrace_tryingAgain => 'Trying again';

  @override
  String get pathTrace_noAnswerSoFar =>
      'No answer yet. A trace is sent once at each repeater, so one busy moment loses it.';

  @override
  String get pathTrace_reached => 'Reached';

  @override
  String get pathTrace_noAnswer => 'No answer';

  @override
  String pathTrace_tookFirstTry(String seconds) {
    return '$seconds s · first try';
  }

  @override
  String pathTrace_tookTry(String seconds, int n) {
    return '$seconds s · try $n';
  }

  @override
  String get pathTrace_cameLate =>
      'It came back after the tries were given up.';

  @override
  String pathTrace_triesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tries',
      one: '1 try',
    );
    return '$_temp0';
  }

  @override
  String get pathTrace_thereAndBack => 'There and back.';

  @override
  String pathTrace_weakestLink(String from, String to) {
    return 'The weakest link is $from to $to.';
  }

  @override
  String get pathTrace_didNotComeBack => 'The trace did not come back.';

  @override
  String get pathTrace_didNotComeBackEither =>
      'The trace did not come back, by Pathfinder’s next best way either.';

  @override
  String get pathTrace_again => 'Trace again';

  @override
  String get pathTrace_changeWay => 'Change the way';

  @override
  String get contacts_pathTrace => 'Path Trace';

  @override
  String get contacts_ping => 'Ping';

  @override
  String get contacts_showOnMap => 'Show on map';

  @override
  String get contacts_repeaterPathTrace => 'Path trace to repeater';

  @override
  String get contacts_repeaterPing => 'Ping repeater';

  @override
  String get contacts_roomPathTrace => 'Path trace to room server';

  @override
  String get contacts_roomPing => 'Ping room server';

  @override
  String get contacts_chatTraceRoute => 'Path trace route';

  @override
  String contacts_pathTraceTo(String name) {
    return 'Trace route to $name';
  }

  @override
  String get contacts_clipboardEmpty => 'Clipboard is empty.';

  @override
  String get contacts_invalidAdvertFormat => 'Invalid contact data';

  @override
  String get contacts_contactImported => 'Contact has been imported.';

  @override
  String get contacts_contactImportFailed => 'Failed to import contact.';

  @override
  String contacts_alreadyInContacts(String name) {
    return '$name is already in your contacts.';
  }

  @override
  String get contacts_zeroHopAdvert => 'Zero Hop Advert';

  @override
  String get contacts_floodAdvert => 'Flood Advert';

  @override
  String get contacts_copyAdvertToClipboard => 'Copy Advert to Clipboard';

  @override
  String get contacts_addContactFromClipboard => 'Add Contact from Clipboard';

  @override
  String get contacts_ShareContactZeroHop => 'Share contact by advert';

  @override
  String get contacts_shareByAdvertFailed =>
      'The radio could not share this contact. It has to hear the contact\'s advert first.';

  @override
  String get contacts_zeroHopContactAdvertSent => 'Sent contact by advert.';

  @override
  String get contacts_zeroHopContactAdvertFailed => 'Failed to send contact.';

  @override
  String get contacts_contactAdvertCopyFailed =>
      'Copying advert to Clipboard failed.';

  @override
  String get contacts_addContact => 'Add Contact';

  @override
  String get notification_activityTitle => 'MeshCore Activity';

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
      other: 'channel messages',
      one: 'channel message',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newNodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'new nodes',
      one: 'new node',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newTypeDiscovered(String contactType) {
    return 'New $contactType discovered';
  }

  @override
  String get notification_receivedNewMessage => 'Received new message';

  @override
  String get settings_gpxExportRepeaters =>
      'Export repeaters / room server to GPX';

  @override
  String get settings_gpxExportRepeatersSubtitle =>
      'Exports repeaters / roomserver with a location to GPX file.';

  @override
  String get settings_gpxExportContacts => 'Export companions to GPX';

  @override
  String get settings_gpxExportContactsSubtitle =>
      'Exports companions with a location to GPX file.';

  @override
  String get settings_gpxExportAll => 'Export all contacts to GPX';

  @override
  String get settings_gpxExportAllSubtitle =>
      'Exports all contacts with a location to GPX file.';

  @override
  String get settings_gpxExportSuccess => 'Successfully exported GPX file.';

  @override
  String get settings_gpxExportNoContacts => 'No contacts to export.';

  @override
  String get settings_gpxExportNotAvailable =>
      'Not supported on your device/OS';

  @override
  String get settings_gpxExportError => 'There was an error when exporting.';

  @override
  String get settings_gpxExportRepeatersRoom =>
      'Repeater & room server locations';

  @override
  String get settings_gpxExportChat => 'Companion locations';

  @override
  String get settings_gpxExportAllContacts => 'All contacts locations';

  @override
  String get settings_gpxExportShareText => 'Map data exported from MeshTrax';

  @override
  String get settings_gpxExportShareSubject => 'MeshTrax GPX map data export';

  @override
  String get snrIndicator_nearByRepeaters => 'Nearby Repeaters';

  @override
  String get channelLoad_title => 'Channel load at this radio';

  @override
  String get channelLoad_measuring => 'Measuring, about 2 minutes...';

  @override
  String channelLoad_figure(int busy, int errors) {
    return '$busy% busy · $errors% errors';
  }

  @override
  String channelLoad_minutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get nearbyHelp_tooltip => 'About this list';

  @override
  String get nearbyHelp_intro =>
      'The repeaters your radio hears directly, and which of them can hear you. Your messages enter the mesh through one of these.';

  @override
  String get nearbyHelp_discoverHead => 'Discover';

  @override
  String get nearbyHelp_discover =>
      'Asks every repeater in range to answer. The ones that answer can hear you right now. A repeater answers at most 4 times every 2 minutes.';

  @override
  String get nearbyHelp_listHead => 'The list';

  @override
  String get nearbyHelp_answered =>
      'Answered the latest Discover: it hears you.';

  @override
  String get nearbyHelp_answeredBefore =>
      'Answered an earlier Discover, not the latest.';

  @override
  String get nearbyHelp_heardOnly =>
      'Heard only: your radio hears it, but it has not answered.';

  @override
  String get nearbyHelp_shared =>
      'Heard by a short code several contacts share. The name in italics is the nearest of them. Tap the row to see them all.';

  @override
  String get nearbyHelp_location => 'Its location is known.';

  @override
  String get nearbyHelp_regions =>
      'The regions it carries, asked after a Discover you start.';

  @override
  String get nearbyHelp_up =>
      'Up: how well it heard you. SNR in dB, higher is better.';

  @override
  String get nearbyHelp_down =>
      'Down: how well you hear it. SNR in dB, higher is better.';

  @override
  String get nearbyHelp_tap => 'Tap a repeater to log in to it.';

  @override
  String get channelLoad_helpTitle => 'Channel load';

  @override
  String get channelLoad_helpBusy =>
      'Busy is how much of the time this radio hears the channel in use.';

  @override
  String get channelLoad_helpTick =>
      'The bar shows the last 5 minutes. The tick across it shows the last hour.';

  @override
  String get channelLoad_helpLimit =>
      'Radios on a mesh do not take turns, so packets start to collide long before the channel is full. Over 25% the mesh slows down. Over 40% many messages are lost.';

  @override
  String get channelLoad_helpErrors =>
      'Errors are packets this radio heard but could not read, mostly from collisions or weak signals.';

  @override
  String get channelLoad_helpHere =>
      'All of this is the view from your companion radio, where it is now. Location matters: move it and the list and the load change. A repeater on a hill hears more of the mesh and may be much busier.';

  @override
  String get snrIndicator_lastSeen => 'Last seen';

  @override
  String get contactsSettings_title => 'Contacts settings';

  @override
  String get contactsSettings_autoAddTitle => 'Automatic Discovery';

  @override
  String get contactsSettings_otherTitle => 'Other contact related settings';

  @override
  String get contactsSettings_autoAddUsersTitle => 'Auto-add users';

  @override
  String get contactsSettings_autoAddUsersSubtitle =>
      'Allow the companion to automatically add discovered users.';

  @override
  String get contactsSettings_autoAddRepeatersTitle => 'Auto-add repeaters';

  @override
  String get contactsSettings_autoAddRepeatersSubtitle =>
      'Allow the companion to automatically add discovered repeaters.';

  @override
  String get contactsSettings_autoAddRoomServersTitle =>
      'Auto-add room servers';

  @override
  String get contactsSettings_autoAddRoomServersSubtitle =>
      'Allow the companion to automatically add discovered room servers.';

  @override
  String get contactsSettings_autoAddSensorsTitle => 'Auto-add sensors';

  @override
  String get contactsSettings_autoAddSensorsSubtitle =>
      'Allow the companion to automatically add discovered sensors.';

  @override
  String get contactsSettings_overwriteOldestTitle => 'Overwrite Oldest';

  @override
  String get contactsSettings_overwriteOldestSubtitle =>
      'When the contact list is full, the oldest non-favorited contact will be replaced.';

  @override
  String get discoveredContacts_Title => 'Discovered Contacts';

  @override
  String get discoveredContacts_noMatching => 'No matching contacts';

  @override
  String get listFilter_searchHint => 'Search...';

  @override
  String get discoveredContacts_searchHint => 'Search discovered contacts';

  @override
  String get discoveredContacts_contactAdded => 'Contact added';

  @override
  String get discoveredContacts_addContact => 'Add Contact';

  @override
  String get discoveredContacts_deleteContact => 'Delete Discovered Contact';

  @override
  String get discoveredContacts_deleteContactAll =>
      'Delete Discovered Contacts';

  @override
  String get discoveredContacts_deleteContactAllContent =>
      'Are you sure you want to delete all discovered contacts?';

  @override
  String get chat_sendCooldown => 'Please wait a moment before sending again.';

  @override
  String get chat_notConnected => 'Not connected to a radio. Message not sent.';

  @override
  String get appSettings_jumpToOldestUnread => 'Jump to oldest unread';

  @override
  String get appSettings_jumpToOldestUnreadSubtitle =>
      'When opening a chat with unread messages, scroll to the first unread instead of the latest.';

  @override
  String get appSettings_languageHu => 'Hungarian';

  @override
  String get appSettings_languageJa => 'Japanese';

  @override
  String get appSettings_languageKo => 'Korean';

  @override
  String get radioStats_screenTitle => 'Radio stats';

  @override
  String get radioStats_notConnected =>
      'Connect to a device to view radio statistics.';

  @override
  String get radioStats_firmwareTooOld =>
      'Radio statistics require companion firmware v8 or newer.';

  @override
  String get radioStats_waiting => 'Waiting for data…';

  @override
  String radioStats_noiseFloor(int noiseDbm) {
    return 'Noise floor: $noiseDbm dBm';
  }

  @override
  String radioStats_lastRssi(int rssiDbm) {
    return 'Last RSSI: $rssiDbm dBm';
  }

  @override
  String radioStats_lastSnr(String snr) {
    return 'Last SNR: $snr dB';
  }

  @override
  String radioStats_txAir(int seconds) {
    return 'TX airtime (total): $seconds s';
  }

  @override
  String radioStats_rxAir(int seconds) {
    return 'RX airtime (total): $seconds s';
  }

  @override
  String get radioStats_chartCaption =>
      'Noise floor (dBm) over recent samples.';

  @override
  String radioStats_stripNoise(int noiseDbm) {
    return 'Noise floor: $noiseDbm dBm';
  }

  @override
  String get radioStats_stripWaiting => 'Fetching radio stats…';

  @override
  String get radioStats_settingsTile => 'Radio stats';

  @override
  String get radioStats_settingsSubtitle =>
      'Noise floor, RSSI, SNR, and airtime';

  @override
  String get translation_title => 'Translation';

  @override
  String get translation_enableTitle => 'Enable translation';

  @override
  String get translation_enableSubtitle =>
      'Translate incoming messages and allow pre-send translation.';

  @override
  String get translation_composerTitle => 'Translate before sending';

  @override
  String get translation_composerSubtitle =>
      'Controls the default state of the composer translation icon.';

  @override
  String get translation_targetLanguage => 'Target language';

  @override
  String get translation_useAppLanguage => 'Use app language';

  @override
  String get translation_downloadedModelLabel => 'Downloaded model';

  @override
  String get translation_presetModelLabel => 'Preset Hugging Face model';

  @override
  String get translation_manualUrlLabel => 'Manual model URL';

  @override
  String get translation_downloadModel => 'Download model';

  @override
  String get translation_downloading => 'Downloading...';

  @override
  String get translation_working => 'Working...';

  @override
  String get translation_stop => 'Stop';

  @override
  String get translation_mergingChunks =>
      'Merging downloaded chunks into final file...';

  @override
  String get translation_downloadedModels => 'Downloaded models';

  @override
  String get translation_deleteModel => 'Delete model';

  @override
  String get translation_modelDownloaded => 'Translation model downloaded.';

  @override
  String get translation_downloadStopped => 'Download stopped.';

  @override
  String translation_downloadFailed(String error) {
    return 'Download failed: $error';
  }

  @override
  String get translation_enterUrlFirst => 'Enter a model URL first.';

  @override
  String get scanner_linuxPairingShowPin => 'Show PIN';

  @override
  String get scanner_linuxPairingHidePin => 'Hide PIN';

  @override
  String get scanner_linuxPairingPinTitle => 'Bluetooth Pairing PIN';

  @override
  String scanner_linuxPairingPinPrompt(String deviceName) {
    return 'Enter PIN for $deviceName (leave blank if none).';
  }

  @override
  String get translation_messageTranslation => 'Message translation';

  @override
  String get translation_translateBeforeSending => 'Translate before sending';

  @override
  String get translation_composerEnabledHint =>
      'Messages will be translated before send.';

  @override
  String get translation_composerDisabledHint =>
      'Send messages in the original typed language.';

  @override
  String translation_translateTo(String language) {
    return 'Translate to $language';
  }

  @override
  String get translation_translationOptions => 'Translation options';

  @override
  String get translation_systemLanguage => 'System language';

  @override
  String get routing_title => 'Routing';

  @override
  String routing_route(String route) {
    return 'Stored path: $route';
  }

  @override
  String get routing_noRoute =>
      'none yet — the next message floods and learns one';

  @override
  String get routing_noRoutePathfinder => 'none stored';

  @override
  String get routing_auto => 'Automatic';

  @override
  String get routing_autoSubtitle =>
      'Use the radio\'s stored path. Recommended.';

  @override
  String get routing_pathfinderOn =>
      'Pathfinder on: tries learned routes first';

  @override
  String get routing_flood => 'Always flood';

  @override
  String get routing_floodSubtitle => 'Every message goes to the whole mesh';

  @override
  String get routing_custom => 'Custom path';

  @override
  String get routing_customSubtitle => 'Choose the repeaters yourself';

  @override
  String get routing_forget => 'Reset path';

  @override
  String get routing_forgetDone =>
      'Path reset. The next message floods and learns a fresh one.';

  @override
  String get routing_forgetDonePathfinder => 'Path reset.';

  @override
  String get routing_pathfinder => 'What Pathfinder knows';

  @override
  String get routing_pathfinderSubtitle =>
      'Repeaters that hear you and them, and learned routes there and back';

  @override
  String get path_direct => 'Direct — no repeaters';

  @override
  String get path_directSubtitle =>
      'Only when the contact can hear this radio itself';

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
  String get chat_statusQueued => 'Queued';

  @override
  String get chat_channelNoSign => 'Sent · no sign of who got it';

  @override
  String chat_sentByItsClock(String time) {
    return 'sent $time by its clock';
  }

  @override
  String chat_narrowHashNotice(String name) {
    return '$name\'s radio sends short repeater codes (1 byte). Pathfinder cannot learn routes to them until their radio uses 2-byte codes.';
  }

  @override
  String chat_statusSending(String kind) {
    return 'Sending · $kind';
  }

  @override
  String chat_statusRetrying(int attempt, int max, String kind) {
    return 'Retrying · $kind · attempt $attempt of $max';
  }

  @override
  String chat_statusDelivered(String kind, String secs) {
    return 'Received · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredAttempt(int attempt, String kind, String secs) {
    return 'Received on attempt $attempt · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredLate(String kind, String secs) {
    return 'Received late · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredShort(String secs) {
    return 'Received · $secs s';
  }

  @override
  String chat_statusFailed(int attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: 'attempts',
      one: 'attempt',
    );
    return 'Failed after $attempts $_temp0 · tap to resend';
  }

  @override
  String get chat_statusFailedShort => 'Failed · tap to resend';

  @override
  String get chat_resending => 'Resending';

  @override
  String get pathfinderHelp_title => 'What Pathfinder does';

  @override
  String get pathfinderHelp_what =>
      'Your radio remembers one route to each contact. When a message on that route fails, MeshTrax floods the whole mesh instead. Pathfinder listens to everything the radio hears: repeater announcements, channel chatter, other people\'s messages. From that it builds a map of which repeaters hear each other, which ones hear you, and which ones hear each of your contacts.';

  @override
  String get pathfinderHelp_how =>
      'When you send a message, Pathfinder tries its best route first, then its next best, and floods only as a last resort. An amber path icon marks a message that went out on a Pathfinder route.';

  @override
  String get pathfinderHelp_learning =>
      'It needs time. A fresh map knows nothing, so at first your messages flood the mesh until it learns a route. After some hours of listening in one place it starts to offer routes, and every delivery or failure teaches it more. Expect little from it on the first day, and less again whenever you move somewhere new.';

  @override
  String get pathfinderHelp_discover =>
      'When it isn\'t sure which repeaters can hear you here, Pathfinder sends one short Discover (at most every 10 minutes, only after a send has failed) and, with a GPS radio, remembers on this phone which repeaters heard you in each area of about 500 m, never your exact spot.';

  @override
  String get pathfinderHelp_off =>
      'Turn Pathfinder off and the radio routes exactly as it did before.';

  @override
  String get pathfinderHelp_dontShowAgain => 'Don\'t show this again';

  @override
  String get pathfinderHelp_ok => 'OK';

  @override
  String get settings_pathGraph => 'Pathfinder';

  @override
  String get settings_pathGraphSubtitle =>
      'Learns routes from everything the radio hears and tries its best ones first when you send a DM. An amber path icon marks a message sent on a Pathfinder route.';

  @override
  String get map_routeAndTrace => 'Route & trace';

  @override
  String get map_pathfinderTrace => 'Trace there and back';

  @override
  String get map_pathfinderTraceSubtitle =>
      'Out on Pathfinder\'s best route, back on its best route back';

  @override
  String get map_routeBackMirrored =>
      'No route back known yet — coming back the same way';

  @override
  String get map_traceHelpTitle => 'Path trace buttons';

  @override
  String get map_traceHelpCustom => 'Type or pick the repeaters yourself.';

  @override
  String get map_traceHelpRun =>
      'Sends a trace out along the repeaters you tapped, one way.';

  @override
  String get map_traceHelpThereAndBack => 'There and back';

  @override
  String get map_traceHelpThereAndBackSubtitle =>
      'Sends the trace out, then back over the same repeaters in reverse.';

  @override
  String get map_traceHelpPathfinder =>
      'Pathfinder picks the best route through the last two repeaters you tapped, and the best route back to you. The result teaches Pathfinder which links really work. Needs two repeaters tapped.';

  @override
  String get map_traceHelpRemoveLast => 'Takes the last repeater off the path.';

  @override
  String get map_traceHelpCancel =>
      'Stops building the trace. Shown before any repeater is tapped.';

  @override
  String get chat_resendingByRoute => 'Resending using your set route';

  @override
  String get room_mute => 'Mute room';

  @override
  String get room_unmute => 'Unmute room';

  @override
  String get room_roleAdmin => 'admin';

  @override
  String get room_roleMember => 'member';

  @override
  String get room_roleReadOnly => 'read-only';

  @override
  String room_clockOff(int minutes) {
    return 'Room clock is off by about $minutes min — message times may be wrong';
  }

  @override
  String get room_fixClock => 'Fix clock';

  @override
  String get room_clockSyncSent => 'Clock sync sent to the room';

  @override
  String get room_readOnlyNotice =>
      'Read-only: the room hasn\'t accepted your password, so messages you send won\'t reach other members.';

  @override
  String get room_postAnnouncement => 'Post announcement';

  @override
  String get room_postAnnouncementSubtitle =>
      'Send a message from the room itself to all members';

  @override
  String get room_announcementSent => 'Announcement posted';

  @override
  String get room_announcementFailed => 'Posting the announcement failed';

  @override
  String get room_users => 'Room users';

  @override
  String get room_usersSubtitle => 'See admins and set user roles';

  @override
  String get room_usersAdminsNote =>
      'The room only lists its admins. Members who joined with the room password aren\'t shown.';

  @override
  String get room_usersLoadFailed => 'Couldn\'t load the admin list';

  @override
  String get room_setUserRole => 'Set user role';

  @override
  String get room_removeAccess => 'Remove access';

  @override
  String get room_removeOnlyUnknown =>
      'This user isn\'t in your contacts, so they can only be removed, not changed.';

  @override
  String get room_roleUpdated => 'Role updated';

  @override
  String get room_roleUpdateFailed => 'Changing the role failed';

  @override
  String get room_postsStored => 'Posts stored';

  @override
  String get room_postsDelivered => 'Posts delivered';

  @override
  String get room_reloadPosts => 'Reload recent posts';

  @override
  String get room_reloadPostsExplain =>
      'Asks the room to send its recent posts again (it keeps up to 32). You\'ll be asked to log in with the room password. Messages you already have are kept.';

  @override
  String get room_reloadFailed => 'Couldn\'t reset the room on the radio';

  @override
  String get companionCli_title => 'Command line';

  @override
  String get companionCli_settingsSubtitle =>
      'Type text commands for this radio';

  @override
  String get companionCli_rebooting => 'Restarting the radio…';

  @override
  String get companionCli_cancelled => 'Cancelled';

  @override
  String get companionCli_poweringOff => 'Turning the radio off…';

  @override
  String get companionCli_noReply => 'No reply from the radio. Try again.';

  @override
  String get companionCli_powerOffTitle => 'Turn the radio off?';

  @override
  String get companionCli_powerOffBody =>
      'It stays off until you press its button or plug it in.';

  @override
  String get companionCli_powerOff => 'Turn off';

  @override
  String get companionCli_quickBoard => 'Board';

  @override
  String get companionCli_quickWifiStatus => 'WiFi status';

  @override
  String get companionCli_quickWifiAddress => 'WiFi address';

  @override
  String get companionCli_helpBoard => 'Shows the board\'s maker and model.';

  @override
  String get companionCli_helpReboot => 'Restarts the radio.';

  @override
  String get companionCli_helpPowerOff => 'Turns the radio off.';

  @override
  String get companionCli_helpSetPin =>
      'Sets the Bluetooth pairing PIN. Applies after a restart.';

  @override
  String get companionCli_helpSetTzOffset =>
      'Sets the hours added to UTC for the clock on the radio\'s own screen (-12 to +14).';

  @override
  String get companionCli_helpSetTx =>
      'Sets the transmit power in dBm. Applies at once.';

  @override
  String get companionCli_helpSetIntThresh =>
      'Sets the interference threshold in dB. 0 turns interference detection off.';

  @override
  String get companionCli_helpSetCad =>
      'Listens for other radios before sending (channel activity detection).';

  @override
  String get companionCli_helpSetRxGain =>
      'Boosted receive gain, on SX126x radios.';

  @override
  String get companionCli_helpSetPathHashMode =>
      'Bytes per repeater in a route: 0 = 1 byte, 1 = 2 bytes, 2 = 3 bytes.';

  @override
  String get companionCli_helpWifiStatus =>
      'Shows whether the radio is on the WiFi network.';

  @override
  String get companionCli_helpWifiIp =>
      'Shows the radio\'s address on the WiFi network.';

  @override
  String get companionCli_helpWifiSsid =>
      'Sets the WiFi network name. Applies after a restart.';

  @override
  String get companionCli_helpWifiPwd =>
      'Sets the WiFi password. Applies after a restart.';

  @override
  String get companionCli_helpWifiEnabled =>
      'Turns WiFi on (1) or off (0). Applies after a restart.';

  @override
  String get companionCli_helpWifiClear =>
      'Forgets the WiFi network. Applies after a restart.';

  @override
  String get companionCli_remoteNoReply =>
      'No reply. The other radio needs firmware 1.18 or newer, and must allow you to use its command line.';

  @override
  String get companionCli_remoteSentNoAnswer =>
      'Sent. A radio does not answer a restart or power-off.';

  @override
  String companionCli_blocked(String name, String command) {
    return '$name tried to use your radio\'s command line: \"$command\". It was not allowed.';
  }

  @override
  String companionCli_blockedBody(String command) {
    return 'Tried to use your radio\'s command line: \"$command\". It was not allowed.';
  }

  @override
  String get contact_remoteCli => 'Allow remote command line';

  @override
  String get contact_remoteCliSubtitle =>
      'Lets this contact run commands on your radio';

  @override
  String contact_remoteCliWarningTitle(String name) {
    return 'Let $name control your radio?';
  }

  @override
  String contact_remoteCliWarning(String name) {
    return '$name will be able to change your radio\'s settings, read your WiFi password, rename your radio, and restart or turn it off. Only allow someone you trust completely.';
  }

  @override
  String get contact_remoteCliAllow => 'Allow';

  @override
  String get connection_secondApp =>
      'Another app is connected to this radio. Messages and settings can get mixed up. Close the other app.';

  @override
  String get wifi_title => 'WiFi';

  @override
  String get wifi_settingsSubtitle => 'Network, password and connection';

  @override
  String get wifi_use => 'Use WiFi';

  @override
  String get wifi_networkName => 'Network name';

  @override
  String get wifi_password => 'Password';

  @override
  String get wifi_passwordUnchanged => 'Unchanged';

  @override
  String get wifi_showPassword => 'Show password';

  @override
  String get wifi_nameMissing => 'Enter the network name';

  @override
  String get wifi_nameTooLong =>
      'The network name is too long (32 bytes at most)';

  @override
  String get wifi_passwordTooLong =>
      'The password is too long (63 bytes at most)';

  @override
  String get wifi_savedRestart =>
      'Saved. WiFi changes apply after the radio restarts.';

  @override
  String get wifi_forget => 'Forget network';

  @override
  String get wifi_forgetConfirm =>
      'Forget this WiFi network? The radio stops using WiFi after it restarts.';

  @override
  String wifi_notAccepted(String reply) {
    return 'The radio did not accept that: $reply';
  }

  @override
  String get wifi_noReply => 'No reply from the radio. Try again.';

  @override
  String get wifi_restartTitle => 'Restart the radio?';

  @override
  String get wifi_later => 'Later';

  @override
  String get wifi_loadFailed =>
      'Could not read the WiFi settings from the radio.';

  @override
  String wifi_connectedTo(String address) {
    return 'Connected · $address';
  }

  @override
  String get wifi_notConnected => 'Not connected to WiFi';

  @override
  String wifi_portNote(int port) {
    return 'Apps on the same network can connect on port $port';
  }

  @override
  String get wifi_connectOverWifi => 'Connect over WiFi';

  @override
  String wifi_connectOverWifiBody(String address, int port) {
    return 'MeshTrax will disconnect from this radio and open the TCP screen with $address, port $port filled in. Tap Connect there.';
  }

  @override
  String get wifi_noteRestart => 'Changes apply after the radio restarts.';

  @override
  String get wifi_noteSecurity =>
      'Anyone on your WiFi network can connect to the radio on port 5000. There is no password for that.';

  @override
  String get wifi_noteBattery =>
      'WiFi keeps the radio awake, so the battery runs down faster.';

  @override
  String get wifi_noteWrongPassword =>
      'If the password is wrong, the radio keeps trying every few seconds. Bluetooth keeps working.';

  @override
  String get room_selfDemoteWarning =>
      'You\'re changing your own access. If you drop your admin role, only the room\'s own console can give it back.';

  @override
  String get scanner_offlineMaps => 'Offline maps';

  @override
  String get appSettings_offlineMaps => 'Offline maps';

  @override
  String get appSettings_offlineMapsNone => 'None downloaded';

  @override
  String appSettings_offlineMapsRegions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count regions',
      one: '1 region',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsChartAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chart areas',
      one: '1 chart area',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count updates available',
      one: '1 update available',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_mapDownloadsWifiOnly => 'Download on Wi‑Fi only';

  @override
  String get appSettings_mapDownloadsWifiOnlySubtitle =>
      'Downloads wait for Wi‑Fi';

  @override
  String get offlineMaps_title => 'Offline maps';

  @override
  String get offlineMaps_tabMaps => 'Maps';

  @override
  String get offlineMaps_tabCharts => 'Charts';

  @override
  String get offlineMaps_chartsNotice => 'Not for navigation · Why?';

  @override
  String offlineMaps_chartsSuggested(String coast) {
    return 'Suggested · $coast';
  }

  @override
  String get offlineMaps_chartsByCoast => 'Chart areas by coast';

  @override
  String offlineMaps_chartsCoastSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count areas',
      one: '1 area',
    );
    return '$_temp0 · $size';
  }

  @override
  String offlineMaps_chartsDownloadedCount(int count) {
    return '$count downloaded';
  }

  @override
  String offlineMaps_chartsSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get offlineMaps_selectAll => 'Select all';

  @override
  String get offlineMaps_clearSelection => 'Clear';

  @override
  String offlineMaps_chartsAlsoIn(String coasts) {
    return 'Also in $coasts';
  }

  @override
  String get offlineMaps_chartsNotAvailable => 'Not available yet';

  @override
  String get offlineMaps_chartsHint =>
      'NOAA charts are picked by coast, in the Charts tab.';

  @override
  String offlineMaps_chartsName(String area) {
    return '$area NOAA charts';
  }

  @override
  String offlineMaps_chartsAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count areas',
      one: '1 area',
    );
    return '$_temp0';
  }

  @override
  String get offlineMaps_tabDownloaded => 'Downloaded';

  @override
  String get offlineMaps_refresh => 'Check for new maps';

  @override
  String get offlineMaps_loading => 'Loading available maps…';

  @override
  String get offlineMaps_serverError => 'Can\'t reach the map server';

  @override
  String get offlineMaps_unavailable => 'No maps are available yet';

  @override
  String get offlineMaps_unavailableHint => 'Check again later.';

  @override
  String get offlineMaps_chartsUnavailable =>
      'No NOAA charts are available yet';

  @override
  String offlineMaps_cachedFrom(String date) {
    return 'Showing the list from $date';
  }

  @override
  String get offlineMaps_needsNewerApp =>
      'Update MeshTrax to get the newest maps.';

  @override
  String get offlineMaps_world => 'World';

  @override
  String get offlineMaps_suggested => 'Suggested';

  @override
  String get offlineMaps_regions => 'Regions';

  @override
  String offlineMaps_regionsIn(String name) {
    return 'Regions in $name';
  }

  @override
  String offlineMaps_inside(int count) {
    return '$count inside';
  }

  @override
  String offlineMaps_storageUsed(String size) {
    return '$size of offline maps on this device';
  }

  @override
  String offlineMaps_storageUsedCard(String size) {
    return '$size of offline maps on the SD card';
  }

  @override
  String get offlineMaps_storeOn => 'Store maps on';

  @override
  String get offlineMaps_storeOnCard => 'SD card';

  @override
  String get offlineMaps_storeOnPhone => 'This phone';

  @override
  String offlineMaps_spaceFree(String size) {
    return '$size free';
  }

  @override
  String get offlineMaps_cardNotIn => 'Not in the phone';

  @override
  String offlineMaps_moveToCardProgress(String done, String total) {
    return 'Moving maps to the SD card: $done of $total';
  }

  @override
  String offlineMaps_moveToPhoneProgress(String done, String total) {
    return 'Moving maps to this phone: $done of $total';
  }

  @override
  String get offlineMaps_moveCopied =>
      'The maps are copied. Close MeshTrax and open it again to finish moving them.';

  @override
  String get offlineMaps_moveWaiting =>
      'The maps are copied. To finish moving them, let the map downloads finish or cancel them, then close MeshTrax and open it again.';

  @override
  String get offlineMaps_moveReopen =>
      'Close MeshTrax and open it again to store maps on this phone.';

  @override
  String offlineMaps_moveNoRoom(String needed, String free) {
    return 'Not enough room to move the maps: $needed needed, $free free.';
  }

  @override
  String offlineMaps_downloadNoRoom(String needed, String free) {
    return 'Not enough space to download: $needed needed, $free free.';
  }

  @override
  String offlineMaps_moveFailed(String error) {
    return 'Moving the maps stopped: $error';
  }

  @override
  String get offlineMaps_cardOut =>
      'The SD card with your maps is not in the phone. Put it back and open MeshTrax again, or store maps on this phone.';

  @override
  String get offlineMaps_cardTakenOut =>
      'The SD card with your maps was taken out. Put it back, then close MeshTrax and open it again.';

  @override
  String get offlineMaps_cardBack =>
      'The SD card is back. Close MeshTrax and open it again to use its maps.';

  @override
  String get offlineMaps_downloadsWaitCard =>
      'Downloads wait: the SD card with your maps is out.';

  @override
  String offlineMaps_updates(int count) {
    return 'Updates ($count)';
  }

  @override
  String offlineMaps_updateAll(String size) {
    return 'Update all $size';
  }

  @override
  String get offlineMaps_downloading => 'Downloading';

  @override
  String get offlineMaps_update => 'Update';

  @override
  String offlineMaps_downloadedOn(String date) {
    return 'Downloaded $date';
  }

  @override
  String get offlineMaps_updateAvailable => 'Update available';

  @override
  String get offlineMaps_otherFiles => 'Other map files';

  @override
  String get offlineMaps_emptyTitle => 'No offline maps yet';

  @override
  String get offlineMaps_emptyBody =>
      'Download a region to use the map without a connection.';

  @override
  String get offlineMaps_findMaps => 'Find maps';

  @override
  String offlineMaps_deleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String offlineMaps_deleteBody(String size) {
    return 'This frees $size. You can download it again later.';
  }

  @override
  String offlineMaps_deleteOtherBody(String size) {
    return 'This frees $size. It isn\'t in the map catalogue, so it can\'t be downloaded again.';
  }

  @override
  String offlineMaps_deleted(String name) {
    return '$name deleted';
  }

  @override
  String offlineMaps_bytesProgress(String done, String total) {
    return '$done of $total';
  }

  @override
  String get offlineMaps_kindMap => 'Map';

  @override
  String get offlineMaps_kindMapDetail =>
      'OpenStreetMap streets, trails, places';

  @override
  String get offlineMaps_kindContours => 'Contours';

  @override
  String get offlineMaps_kindContoursDetail =>
      'Elevation lines, also used for line of sight';

  @override
  String get offlineMaps_kindUsgs => 'USGS topo map';

  @override
  String get offlineMaps_kindUsgsDetail => 'Trails, streams, reserves';

  @override
  String get offlineMaps_kindTerrain => 'Hill shading';

  @override
  String get offlineMaps_kindTerrainDetail =>
      'Hills and mountains, shaded under the map';

  @override
  String get offlineMaps_kindCharts => 'NOAA charts';

  @override
  String get offlineMaps_usOnly => 'United States only';

  @override
  String offlineMaps_download(String size) {
    return 'Download $size';
  }

  @override
  String get offlineMaps_downloadTotal => 'Download';

  @override
  String offlineMaps_largeDownload(String size) {
    return 'Large download ($size). Use Wi‑Fi and keep your device charging.';
  }

  @override
  String get offlineMaps_waiting => 'Waiting…';

  @override
  String get offlineMaps_checking => 'Checking download…';

  @override
  String get offlineMaps_retrying => 'Retrying…';

  @override
  String offlineMaps_failed(String error) {
    return 'Download failed: $error';
  }

  @override
  String get offlineMaps_pause => 'Pause';

  @override
  String get offlineMaps_resume => 'Resume';

  @override
  String get offlineMaps_deleteRegion => 'Delete region';

  @override
  String get offlineMaps_notInCatalogue => 'Not available for this region';

  @override
  String get offlineMaps_notificationRunning => 'Downloading';

  @override
  String get offlineMaps_notificationPaused => 'Download paused';

  @override
  String get offlineMaps_notificationFailed => 'Download failed';

  @override
  String get map_notForNavigation => 'Not for navigation';

  @override
  String get map_chartsNoticeIntro =>
      'MeshTrax draws these charts from NOAA\'s chart data to help you see the water around your radios and plan. They are not official charts. Don\'t steer by them.';

  @override
  String get map_chartsNoticeWhy => 'Why:';

  @override
  String get map_chartsNoticeOutOfDate =>
      'They go out of date. NOAA corrects its charts all the time; a downloaded chart stays as it is until you update it in Offline maps.';

  @override
  String get map_chartsNoticeLeftOut =>
      'They leave things out. Many chart symbols, light sectors and notes aren\'t drawn, and some labels hide until you zoom in.';

  @override
  String get map_chartsNoticePositions =>
      'Locations can be wrong or old. GPS can be off by 10 m (30 ft) or more, and a node is only where it last reported.';

  @override
  String get map_chartsNoticeNotPlotter =>
      'MeshTrax isn\'t a certified chart plotter.';

  @override
  String get map_chartsNoticeUse =>
      'To navigate, use official, up-to-date NOAA charts (paper, or NOAA ENCs in a certified chart plotter) with the latest Notices to Mariners.';

  @override
  String get map_downloadForDetail => 'Download a region for detail';

  @override
  String get map_noCharts => 'No charts here';

  @override
  String get map_myLocation => 'My location';

  @override
  String get map_zoomIn => 'Zoom in';

  @override
  String get map_zoomOut => 'Zoom out';

  @override
  String get gps_on => 'GPS on';

  @override
  String get gps_off => 'GPS off';

  @override
  String get gps_noPosition =>
      'No location yet. Outdoors, the first one can take a few minutes.';

  @override
  String get gps_position => 'Location';

  @override
  String get gps_altitude => 'Altitude';

  @override
  String get gps_turnOnTitle => 'Turn on GPS?';

  @override
  String get gps_turnOnBody =>
      'The radio\'s GPS is off. A fix can take a few minutes.';

  @override
  String get gps_turnOn => 'Turn on';

  @override
  String get gps_notNow => 'Not now';

  @override
  String get map_zoomInForCharts => 'Zoom in to see your charts';

  @override
  String map_downloadRegion(String region, String size) {
    return 'Download $region · $size';
  }

  @override
  String get mapLayers_title => 'Map layers';

  @override
  String get mapLayers_mapType => 'Map type';

  @override
  String get mapLayers_standard => 'Standard';

  @override
  String get mapLayers_usgs => 'USGS topo';

  @override
  String get mapLayers_charts => 'Charts';

  @override
  String get mapLayers_notDownloaded => 'Not downloaded';

  @override
  String get mapLayers_details => 'Map details';

  @override
  String get mapLayers_contours => 'Contours';

  @override
  String get mapLayers_hillShading => 'Hill shading';

  @override
  String get mapLayers_places => 'Places';

  @override
  String get mapLayers_parks => 'Parks';

  @override
  String get mapLayers_dark => 'Dark map';

  @override
  String get mapLayers_downloadedAreas => 'Downloaded areas';

  @override
  String get mapLayers_nodes => 'Nodes';

  @override
  String get mapLayers_pins => 'Pins';

  @override
  String get mapLayers_guessed => 'Guessed';

  @override
  String get mapLayers_moreFilters => 'More filters';

  @override
  String get mapLayers_moreFiltersDetail => 'Last seen, key prefix, overlaps';

  @override
  String get map_legend => 'Legend';

  @override
  String get scanner_map => 'Map';

  @override
  String get structured_openMap => 'Open map';

  @override
  String get structured_addToCalendar => 'Add to calendar';

  @override
  String get structured_details => 'Details';

  @override
  String get structured_sos => 'SOS';

  @override
  String get structured_event => 'Event';

  @override
  String get structured_notice => 'Notice';

  @override
  String get structured_repeaterStatus => 'Repeater status';

  @override
  String get repeaterStatus_stateCritical => 'critical';

  @override
  String get repeaterStatus_stateVeryLow => 'very low';

  @override
  String get repeaterStatus_stateLow => 'low';

  @override
  String get repeaterStatus_stateOk => 'OK';

  @override
  String get repeaterStatus_waiting => 'waiting for its advert';

  @override
  String get repeaterStatus_unreachable => 'unreachable';

  @override
  String get repeaterStatus_noReading => 'no reading';

  @override
  String repeaterStatus_tx(String value) {
    return 'TX $value';
  }

  @override
  String get repeaterStatus_repeatOn => 'repeat on';

  @override
  String get repeaterStatus_repeatOff => 'repeat off';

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
    return '$time ago';
  }

  @override
  String repeaterStatus_nextPoll(String time) {
    return 'next poll in $time';
  }

  @override
  String repeaterStatus_missed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missed polls',
      one: '1 missed poll',
    );
    return '$_temp0';
  }

  @override
  String repeaterStatus_was(String state) {
    return 'was $state';
  }

  @override
  String repeaterStatus_lastStage(String state) {
    return 'last stage $state';
  }

  @override
  String repeaterStatus_for(String name) {
    return 'for $name';
  }

  @override
  String repeaterStatus_readingIgnored(String value) {
    return 'reading $value ignored';
  }

  @override
  String repeaterStatus_page(int page, int pages) {
    return 'Page $page of $pages';
  }

  @override
  String get repeaterStatus_dryRun => 'Simulation only';

  @override
  String get structured_allDay => 'All day';

  @override
  String get structured_calendarFailed => 'Could not open the calendar';

  @override
  String get structured_today => 'Today';

  @override
  String get structured_tomorrow => 'Tomorrow';

  @override
  String structured_inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count days',
      one: 'In 1 day',
    );
    return '$_temp0';
  }

  @override
  String get structured_past => 'Past';

  @override
  String structured_dayOfDays(int day, int total) {
    return 'Day $day of $total';
  }

  @override
  String structured_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get dialog_eventEndDate => 'End date';

  @override
  String get dialog_eventSameDay => 'Same day';

  @override
  String get structured_map => 'Map';

  @override
  String get structured_navigate => 'Navigate';

  @override
  String get route_otherApp => 'Open in another app';

  @override
  String get navigate_otherApp => 'Another app';

  @override
  String get navigate_showDownload => 'Show download';

  @override
  String get navigate_pickStart => 'Pick a start';

  @override
  String navigate_routingMissing(String region) {
    return 'Offline routing for $region isn\'t on this phone.';
  }

  @override
  String navigate_routingSize(String size) {
    return 'Its download is $size.';
  }

  @override
  String get navigate_noRoutingHere =>
      'There\'s no offline routing for this area yet.';

  @override
  String get navigate_noPosition =>
      'No GPS location. Pick a start on the map, or use another app.';

  @override
  String get structured_channel => 'Channel';

  @override
  String get structured_contact => 'Contact';

  @override
  String get structured_room => 'Room';

  @override
  String get structured_repeater => 'Repeater';

  @override
  String get structured_sensor => 'Sensor';

  @override
  String get structured_joinChannel => 'Join channel';

  @override
  String get structured_addContact => 'Add contact';

  @override
  String get structured_addRoom => 'Add room';

  @override
  String get structured_addRepeater => 'Add repeater';

  @override
  String get structured_addSensor => 'Add sensor';

  @override
  String get structured_open => 'Open chat';

  @override
  String get structured_added => 'Added';

  @override
  String get tray_add => 'Add';

  @override
  String get tray_myLocation => 'My location';

  @override
  String get tray_pointOnMap => 'Point on map';

  @override
  String get tray_sos => 'SOS';

  @override
  String get tray_event => 'Event';

  @override
  String get tray_notice => 'Notice';

  @override
  String get tray_noRadioPosition =>
      'Your radio has no location yet. Pick one on the map.';

  @override
  String get location_sendPositionOnly => 'Only the position';

  @override
  String get location_sendWithMotion => 'Position, heading, speed and altitude';

  @override
  String get location_time => 'Time';

  @override
  String get location_timeNow => 'Now';

  @override
  String get location_motionNotKnown => 'Heading and speed aren\'t known yet';

  @override
  String get add_title => 'New Channel or Contact';

  @override
  String get add_or => 'Or';

  @override
  String get add_hashtagRow => 'Join a hashtag channel';

  @override
  String get add_hashtagRowHelp => 'Type its name after the #';

  @override
  String get add_keyRow => 'Enter a name and a key';

  @override
  String get add_keyRowHelp =>
      'A channel\'s secret key, or a contact\'s public key';

  @override
  String get add_name => 'Name';

  @override
  String get add_key => 'Key';

  @override
  String get add_keyInvalid =>
      'A channel\'s key is 32 characters, a contact\'s 64.';

  @override
  String get add_typePerson => 'Person';

  @override
  String get add_box => 'Paste or type';

  @override
  String get add_boxHint =>
      'A meshcore:// link, <key:type:name>, #hashtag or a key';

  @override
  String get add_paste => 'Paste';

  @override
  String get add_clipboardEmpty => 'There\'s nothing to paste.';

  @override
  String get add_unreadableTitle => 'Nothing to add yet';

  @override
  String get add_unreadable =>
      'For a contact: a meshcore:// link, <key:type:name>, a contact card or a 64-character key. For a channel: a meshcore:// link, a #hashtag, or a 32-character secret key with its name.';

  @override
  String get add_contactName => 'Name (optional)';

  @override
  String get add_scanInstructions => 'Scan a contact or channel QR code';

  @override
  String get add_scanUnreadable =>
      'That QR code isn\'t a contact or a channel.';

  @override
  String get copy_link => 'Copy link';

  @override
  String get copy_asText => 'Copy as text';

  @override
  String get share_asText => 'As text';

  @override
  String get dialog_insert => 'Insert';

  @override
  String get dialog_eventTitle => 'Title';

  @override
  String get dialog_eventDate => 'Date';

  @override
  String get dialog_eventStart => 'Start';

  @override
  String get dialog_eventEnd => 'End';

  @override
  String get dialog_eventNoEnd => 'No end time';

  @override
  String get dialog_eventPlace => 'Place (optional)';

  @override
  String get dialog_pickOnMap => 'Pick on map';

  @override
  String get dialog_sosTitle => 'Send SOS';

  @override
  String get dialog_sosText => 'What happened?';

  @override
  String get sos_alsoPublic => 'Also send to Public';

  @override
  String get sos_alsoPublicHint =>
      'Anyone in range can read it and your location. Sent once.';

  @override
  String get sos_askingRadio => 'Asking the radio for its location…';

  @override
  String sos_positionFrom(String time, String age) {
    return 'Radio location from $time ($age)';
  }

  @override
  String sos_positionNotNew(String time, String age) {
    return 'No new location. Last known $time ($age).';
  }

  @override
  String get sos_positionAgeUnknown => 'Last known location, age unknown.';

  @override
  String get sos_positionTyped => 'Your own location: every repeat sends it.';

  @override
  String get sos_repeats =>
      'Repeats every 2 min with your location until you cancel; every 5 min after a Got it.';

  @override
  String get sos_publicOnce => 'In Public it goes once.';

  @override
  String get sos_traxOnly => 'TRAX mode: only TRAX radios hear it.';

  @override
  String sos_replacesOther(String chat) {
    return 'This cancels your SOS in $chat.';
  }

  @override
  String get sos_active => 'Your SOS is active';

  @override
  String sos_lastSent(String time) {
    return 'Last sent $time';
  }

  @override
  String get sos_waitingForRadio => 'Waiting for the radio to send it';

  @override
  String sos_gotItBy(int count, String names) {
    return 'Got it ($count): $names';
  }

  @override
  String get sos_noGotIt => 'No Got it yet';

  @override
  String get sos_cancel => 'Cancel SOS';

  @override
  String sos_cancelBody(String chat) {
    return 'Everyone in $chat gets \"SOS cancelled\".';
  }

  @override
  String get sos_keep => 'Keep SOS';

  @override
  String get sos_cancelPending =>
      'SOS cancelled. Sends when the radio connects.';

  @override
  String sos_stopped(String time) {
    return 'SOS stopped when MeshTrax closed. Last sent $time.';
  }

  @override
  String get sos_sendAgain => 'Send again';

  @override
  String get sos_gotIt => 'Got it';

  @override
  String sos_updated(String time) {
    return 'Updated $time';
  }

  @override
  String sos_cancelledAt(String time) {
    return 'Cancelled $time';
  }

  @override
  String sos_sentAt(String time) {
    return 'Sent $time';
  }

  @override
  String sos_activeLastSent(String time) {
    return 'Your SOS is active · last sent $time';
  }

  @override
  String get sos_activeWaiting => 'Your SOS is active · waiting for the radio';

  @override
  String get sos_stoppedSendAgain => 'Your SOS stopped · Send again';

  @override
  String get sos_cancelledWaiting => 'SOS cancelled · waiting for the radio';

  @override
  String get sos_dndStepsSamsung =>
      'Settings opens on Do not disturb. Tap App notifications, then Add apps, pick MeshTrax and turn on SOS alerts only.';

  @override
  String get sos_dndStepsOther =>
      'Settings opens on SOS alerts: turn on Override Do Not Disturb. If your phone has no such switch there, open Do Not Disturb, find the apps allowed to interrupt, add MeshTrax and turn on SOS alerts.';

  @override
  String get notification_sosChannel => 'SOS alerts';

  @override
  String get notification_sosChannelDescription =>
      'An SOS sent to you or to a chat you are in';

  @override
  String notification_sosFrom(String name) {
    return 'SOS from $name';
  }

  @override
  String notification_sosCancelledBy(String name) {
    return 'SOS cancelled by $name';
  }

  @override
  String get notification_mySosChannel => 'Your SOS';

  @override
  String get notification_mySosChannelDescription =>
      'Your own SOS, while it is active';

  @override
  String get appSettings_sosAlerts => 'SOS alerts';

  @override
  String get appSettings_sosAlways =>
      'An SOS always alerts, even in a muted chat or with message notifications off.';

  @override
  String get appSettings_sosThroughDnd => 'It sounds through Do Not Disturb.';

  @override
  String get appSettings_sosLetThroughDnd =>
      'Do Not Disturb silences it. Tap to let it through.';

  @override
  String get appSettings_sosBlocked =>
      'The phone has SOS alerts turned off. Tap to turn them on.';

  @override
  String get appSettings_sosApple =>
      'Focus and silent mode can still silence it on this device.';

  @override
  String get appSettings_sosOff =>
      'Notifications are off, so SOS alerts are off too.';

  @override
  String get dialog_noticeTitle => 'Notice';

  @override
  String get dialog_noticeText => 'What should everyone know?';

  @override
  String get dialog_labelTitle => 'Point on map';

  @override
  String get dialog_note => 'Note (optional)';

  @override
  String get paste_convertLocation =>
      'Looks like a maps link. Convert it to a Location?';

  @override
  String get paste_convertEvent =>
      'Looks like a calendar share. Convert it to an Event?';

  @override
  String get paste_convert => 'Convert';

  @override
  String get paste_resolveFailed => 'Could not resolve the link';

  @override
  String get paste_shortLinkNoPosition =>
      'This short link has no location in it. Open it in your maps app and copy the coordinates.';

  @override
  String get pinned_dismiss => 'Dismiss';

  @override
  String get tray_gif => 'GIF';

  @override
  String link_joinChannelBody(String name) {
    return 'Join channel $name?';
  }

  @override
  String link_addContactBody(String name) {
    return 'Add $name to your contacts?';
  }

  @override
  String link_alreadyJoined(String name) {
    return 'You are already in $name';
  }

  @override
  String link_channelJoined(String name) {
    return 'Joined $name';
  }

  @override
  String get map_pickPositionHint => 'Tap the map to pick a location';

  @override
  String get map_legendMesh => 'Mesh';

  @override
  String get chartLegend_title => 'Chart symbols';

  @override
  String get chartLegend_sectionBuoys => 'Buoys and beacons';

  @override
  String get chartLegend_sectionLights => 'Lights';

  @override
  String get chartLegend_sectionHazards => 'Hazards';

  @override
  String get chartLegend_sectionTides => 'Tides and currents';

  @override
  String get chartLegend_sectionDepths => 'Depths and seabed';

  @override
  String get chartLegend_sectionAreas => 'Areas, lanes and lines';

  @override
  String get chartLegend_sectionLandmarks => 'Landmarks';

  @override
  String get chartLegend_sectionAbbreviations => 'Abbreviations';

  @override
  String get chartLegend_chartNo1 => 'Every chart symbol: U.S. Chart No. 1';

  @override
  String get chartLegend_portBuoy => 'Green can buoy';

  @override
  String get chartLegend_portBuoyHint =>
      'Keep it on your left coming in from sea';

  @override
  String get chartLegend_starboardBuoy => 'Red nun buoy';

  @override
  String get chartLegend_starboardBuoyHint =>
      'Keep it on your right coming in: red, right, returning';

  @override
  String get chartLegend_junctionBuoy => 'Banded buoy';

  @override
  String get chartLegend_junctionBuoyHint =>
      'A channel junction: treat it as the colour of its top band';

  @override
  String get chartLegend_safeWaterBuoy => 'Red and white stripes';

  @override
  String get chartLegend_safeWaterBuoyHint =>
      'Safe water all around, often at a channel entrance';

  @override
  String get chartLegend_isolatedDangerBuoy => 'Black and red bands';

  @override
  String get chartLegend_isolatedDangerBuoyHint =>
      'A small danger with safe water around it: keep clear';

  @override
  String get chartLegend_specialBuoy => 'Yellow buoy';

  @override
  String get chartLegend_specialBuoyHint =>
      'Special purpose, not for steering by: anchorage, cable, research';

  @override
  String get chartLegend_cardinalBuoy => 'Black and yellow';

  @override
  String get chartLegend_cardinalBuoyHint =>
      'Cardinal mark: pass on the side it\'s named for (rare in the US)';

  @override
  String get chartLegend_mooringBuoy => 'Mooring buoy';

  @override
  String get chartLegend_portBeacon => 'Green square daybeacon';

  @override
  String get chartLegend_portBeaconHint =>
      'Like a green buoy: keep it on your left coming in';

  @override
  String get chartLegend_starboardBeacon => 'Red triangle daybeacon';

  @override
  String get chartLegend_starboardBeaconHint =>
      'Like a red buoy: keep it on your right coming in';

  @override
  String get chartLegend_otherBeacon => 'Diamond daybeacon';

  @override
  String get chartLegend_otherBeaconHint =>
      'Information or a warning, not a side of the channel';

  @override
  String get chartLegend_beaconTower => 'Light tower or beacon structure';

  @override
  String get chartLegend_topmark => 'Topmark';

  @override
  String get chartLegend_topmarkHint =>
      'The shape on top of a mark adds to its meaning';

  @override
  String get chartLegend_light => 'Light';

  @override
  String get chartLegend_lightHint =>
      'The magenta flare marks a light; its label tells how it flashes';

  @override
  String get chartLegend_lightExample => 'Flashing green, every 4 seconds';

  @override
  String get chartLegend_lightExampleHint =>
      'A light\'s label: rhythm, colour, then period';

  @override
  String get chartLegend_lightFixed => 'Fixed';

  @override
  String get chartLegend_lightFixedHint => 'A steady light';

  @override
  String get chartLegend_lightFlashing => 'Flashing';

  @override
  String get chartLegend_lightFlashingHint =>
      'Short flashes, longer dark between';

  @override
  String get chartLegend_lightGroup => 'Group flashing';

  @override
  String get chartLegend_lightGroupHint =>
      'Flashes in groups, here 2, then dark';

  @override
  String get chartLegend_lightComposite => 'Composite group';

  @override
  String get chartLegend_lightCompositeHint =>
      '2 flashes, then 1: marks a channel junction';

  @override
  String get chartLegend_lightQuick => 'Quick';

  @override
  String get chartLegend_lightQuickHint => 'About one flash a second';

  @override
  String get chartLegend_lightIsophase => 'Isophase';

  @override
  String get chartLegend_lightIsophaseHint => 'Equal light and dark';

  @override
  String get chartLegend_lightOcculting => 'Occulting';

  @override
  String get chartLegend_lightOccultingHint => 'On longer than off';

  @override
  String get chartLegend_lightMorse => 'Morse code A';

  @override
  String get chartLegend_lightMorseHint => 'Short, long: safe water';

  @override
  String get chartLegend_lightAlternating => 'Alternating';

  @override
  String get chartLegend_lightAlternatingHint => 'Changes colour';

  @override
  String get chartLegend_lightColours => 'White, red, green, yellow';

  @override
  String get chartLegend_lightPeriod => 'Period';

  @override
  String get chartLegend_lightPeriodHint => 'Seconds for one full cycle';

  @override
  String get chartLegend_rock => 'Underwater rock';

  @override
  String get chartLegend_rockHint => 'Always covered, but may be shallow';

  @override
  String get chartLegend_rockAwash => 'Rock awash';

  @override
  String get chartLegend_rockAwashHint => 'Near the surface at low tide';

  @override
  String get chartLegend_rockCovers => 'Rock that covers and uncovers';

  @override
  String get chartLegend_rockCoversHint =>
      'Shows at low tide, covered at high tide';

  @override
  String get chartLegend_wreckDangerous => 'Dangerous wreck';

  @override
  String get chartLegend_wreckDangerousHint => 'Shallow enough to hit';

  @override
  String get chartLegend_wreck => 'Wreck';

  @override
  String get chartLegend_wreckHint =>
      'Deep enough for boats on the surface; don\'t anchor';

  @override
  String get chartLegend_wreckShowing => 'Wreck showing';

  @override
  String get chartLegend_wreckShowingHint => 'Part of it shows above the water';

  @override
  String get chartLegend_obstruction => 'Obstruction';

  @override
  String get chartLegend_obstructionHint =>
      'Something on the bottom; its depth when known';

  @override
  String get chartLegend_foulGround => 'Foul ground';

  @override
  String get chartLegend_foulGroundHint =>
      'Safe to pass over, but don\'t anchor or trawl';

  @override
  String get chartLegend_hazardArea => 'Edge of a danger area';

  @override
  String get chartLegend_hazardAreaHint =>
      'Rocks, wrecks or obstructions inside';

  @override
  String get chartLegend_pile => 'Pile or post';

  @override
  String get chartLegend_floodStream => 'Flood stream';

  @override
  String get chartLegend_floodStreamHint => 'Tidal stream while the tide rises';

  @override
  String get chartLegend_ebbStream => 'Ebb stream';

  @override
  String get chartLegend_ebbStreamHint => 'Tidal stream while the tide falls';

  @override
  String get chartLegend_current => 'Current';

  @override
  String get chartLegend_currentHint => 'Flows the same way whatever the tide';

  @override
  String get chartLegend_rips => 'Tide rips or eddies';

  @override
  String get chartLegend_ripsHint => 'Rough, swirling water';

  @override
  String get chartLegend_breakers => 'Breakers';

  @override
  String get chartLegend_breakersHint => 'Waves breaking over shallows';

  @override
  String get chartLegend_sounding => 'Sounding';

  @override
  String get chartLegend_soundingHint => 'Depth at an average low tide';

  @override
  String get chartLegend_depthContour => 'Depth contour';

  @override
  String get chartLegend_depthContourHint => 'Its label gives the depth';

  @override
  String get chartLegend_drying => 'Dries at low tide';

  @override
  String get chartLegend_dredged => 'Dredged channel';

  @override
  String get chartLegend_dredgedHint => 'Kept to the depth shown';

  @override
  String get chartLegend_swept => 'Swept area';

  @override
  String get chartLegend_sweptHint => 'Checked clear to the depth shown';

  @override
  String get chartLegend_unsurveyed => 'Unsurveyed';

  @override
  String get chartLegend_unsurveyedHint => 'No depths measured';

  @override
  String get chartLegend_weed => 'Kelp or weed';

  @override
  String get chartLegend_restricted => 'Restricted area';

  @override
  String get chartLegend_restrictedHint =>
      'Entry limited; the ticks point inside';

  @override
  String get chartLegend_regulatedLimit => 'Limit of a regulated area';

  @override
  String get chartLegend_regulatedLimitHint =>
      'Anchorage, cable area, firing area and more: see its label';

  @override
  String get chartLegend_greyLimit => 'Spoil ground, fishing ground or farm';

  @override
  String get chartLegend_anchorage => 'Anchorage';

  @override
  String get chartLegend_anchorBerth => 'Anchor berth';

  @override
  String get chartLegend_noAnchoring => 'No anchoring';

  @override
  String get chartLegend_caution => 'Caution area';

  @override
  String get chartLegend_cautionHint => 'Take extra care here';

  @override
  String get chartLegend_trafficLane => 'Traffic lane';

  @override
  String get chartLegend_trafficLaneHint =>
      'Big ships, one way: cross at right angles';

  @override
  String get chartLegend_separationZone => 'Separation zone';

  @override
  String get chartLegend_separationZoneHint =>
      'Between traffic lanes: keep out';

  @override
  String get chartLegend_precautionary => 'Precautionary area';

  @override
  String get chartLegend_precautionaryHint => 'Ships converge: take care';

  @override
  String get chartLegend_fairway => 'Fairway';

  @override
  String get chartLegend_fairwayHint => 'A main channel';

  @override
  String get chartLegend_track => 'Recommended track';

  @override
  String get chartLegend_ferry => 'Ferry route';

  @override
  String get chartLegend_leadingLine => 'Leading line';

  @override
  String get chartLegend_leadingLineHint =>
      'Line up its two marks to stay in the channel';

  @override
  String get chartLegend_cable => 'Submarine cable';

  @override
  String get chartLegend_cableHint => 'Don\'t anchor';

  @override
  String get chartLegend_pipeline => 'Submarine pipeline';

  @override
  String get chartLegend_pipelineHint => 'Don\'t anchor';

  @override
  String get chartLegend_overhead => 'Overhead cable';

  @override
  String get chartLegend_overheadHint => 'Its clearance is labelled VC';

  @override
  String get chartLegend_tower => 'Tower';

  @override
  String get chartLegend_windTurbine => 'Wind turbine';

  @override
  String get chartLegend_chimney => 'Chimney';

  @override
  String get chartLegend_mast => 'Mast or antenna';

  @override
  String get chartLegend_church => 'Church or spire';

  @override
  String get chartLegend_flagstaff => 'Flagstaff';

  @override
  String get chartLegend_dome => 'Dome';

  @override
  String get chartLegend_landmark => 'Other landmark';

  @override
  String get chartLegend_abbrAnch => 'Anchorage';

  @override
  String get chartLegend_abbrWk => 'Wreck';

  @override
  String get chartLegend_abbrBr => 'Breakers';

  @override
  String get chartLegend_abbrWd => 'Weed';

  @override
  String get chartLegend_abbrVar => 'Magnetic variation';

  @override
  String get chartLegend_abbrVc => 'Vertical clearance under a bridge or cable';

  @override
  String get chartLegend_abbrTr => 'Tower';

  @override
  String get chartLegend_abbrCh => 'Church';

  @override
  String get chartLegend_abbrChy => 'Chimney';

  @override
  String get chartLegend_abbrFs => 'Flagstaff';

  @override
  String get chartLegend_abbrTk => 'Tank';

  @override
  String get chartLegend_abbrRBn => 'Radio beacon';

  @override
  String get chartLegend_abbrCg => 'Coast Guard station';

  @override
  String get chartLegend_abbrRacon => 'Radar beacon: shows on radar';

  @override
  String get chartLegend_abbrFog =>
      'Fog signal: horn, bell, gong, whistle or siren';

  @override
  String get chartLegend_abbrVAis => 'Virtual aid: shown only on AIS';

  @override
  String chartLegend_depthRange(String from, String to) {
    return '$from to $to';
  }

  @override
  String chartLegend_depthOver(String depth) {
    return 'Deeper than $depth';
  }

  @override
  String get parkLegend_title => 'Park and trail symbols';

  @override
  String get parkLegend_campsite => 'Campsite';

  @override
  String get parkLegend_picnicSite => 'Picnic site';

  @override
  String get parkLegend_shelter => 'Shelter';

  @override
  String get parkLegend_toilets => 'Toilets';

  @override
  String get parkLegend_drinkingWater => 'Drinking water';

  @override
  String get parkLegend_parking => 'Parking';

  @override
  String get parkLegend_viewpoint => 'Viewpoint';

  @override
  String get parkLegend_attraction => 'Attraction';

  @override
  String get parkLegend_gate => 'Gate';

  @override
  String get parkLegend_telephone => 'Telephone';

  @override
  String get parkLegend_information => 'Information board';

  @override
  String get parkLegend_guidepost => 'Guidepost';

  @override
  String get roadLegend_title => 'Roads, trails and lines';

  @override
  String get roadLegend_freeway => 'Freeway';

  @override
  String get roadLegend_majorRoad => 'Highway or major road';

  @override
  String get roadLegend_road => 'Road';

  @override
  String get roadLegend_track => 'Dirt road or track';

  @override
  String get roadLegend_trail => 'Trail';

  @override
  String get roadLegend_walkway => 'Walkway or bike path';

  @override
  String get roadLegend_interstate => 'Interstate';

  @override
  String get roadLegend_usRoute => 'US highway';

  @override
  String get roadLegend_stateRoute => 'State route';

  @override
  String get roadLegend_autobahn => 'Autobahn (Germany)';

  @override
  String get roadLegend_bundesstrasse => 'Bundesstraße (Germany)';

  @override
  String get roadLegend_railway => 'Railway';

  @override
  String get roadLegend_stream => 'River or stream';

  @override
  String get roadLegend_contour => 'Contour line';

  @override
  String get roadLegend_park => 'Park boundary';

  @override
  String get roadLegend_wilderness => 'Wilderness or national forest';

  @override
  String get roadLegend_boundary => 'State or county line';

  @override
  String get dialog_noticeExpires => 'Expires';

  @override
  String get dialog_noticeNoExpiry => 'Never';

  @override
  String get dialog_noticeExpiryRequired => 'Pick a date (required in a room)';

  @override
  String get dialog_noticeExpiryTime => 'Time';

  @override
  String get dialog_noticeEndOfDay => 'End of day';

  @override
  String structured_until(String when) {
    return 'Until $when';
  }

  @override
  String get structured_expired => 'Expired';

  @override
  String get structured_announcement => 'Announcement';

  @override
  String structured_locationOf(String name) {
    return '$name\'s location';
  }

  @override
  String get reaction_searchHint => 'Search emoji';

  @override
  String get reaction_noResults => 'No emoji found';

  @override
  String get share_qrAndLink => 'Share QR code and link';

  @override
  String get share_roomTitle => 'Share Room';

  @override
  String get share_contactTitle => 'Share Contact';

  @override
  String get share_roomInstructions =>
      'Scan to add this room. You\'ll need its password to log in.';

  @override
  String get share_contactInstructions => 'Scan to add this contact.';

  @override
  String get clearChat_body =>
      'Delete messages from this chat on this device. New messages still arrive here.';

  @override
  String get clearChat_olderThanDay => 'Older than 1 day';

  @override
  String get clearChat_olderThanWeek => 'Older than 1 week';

  @override
  String get clearChat_olderThanMonth => 'Older than 1 month';

  @override
  String get clearChat_everything => 'All messages';

  @override
  String get chats_markAllRead => 'Mark all as read';

  @override
  String chats_markAllReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mark $count chats as read?',
      one: 'Mark 1 chat as read?',
    );
    return '$_temp0';
  }

  @override
  String get chats_markRead => 'Mark read';

  @override
  String get chats_nothingUnread => 'No unread messages';

  @override
  String chats_markShownReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mark the $count chats shown as read?',
      one: 'Mark the 1 chat shown as read?',
    );
    return '$_temp0';
  }

  @override
  String get chats_filterAll => 'All';

  @override
  String get chats_filterUnread => 'Unread';

  @override
  String get chats_filterChannels => 'Channels';

  @override
  String get chats_filterPeople => 'People';

  @override
  String get chats_filterRooms => 'Rooms';

  @override
  String chats_filterEmpty(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'No channels',
      'people': 'No chats with people',
      'rooms': 'No rooms',
      'other': 'No chats',
    });
    return '$_temp0';
  }

  @override
  String chats_filterEmptyUnread(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'No unread channels',
      'people': 'No unread chats with people',
      'rooms': 'No unread rooms',
      'other': 'No unread chats',
    });
    return '$_temp0';
  }

  @override
  String get chats_filterShowAll => 'Show all';

  @override
  String get chats_draft => 'Draft';

  @override
  String get chats_traxLabel => 'TRAX';

  @override
  String get chats_muted => 'Muted';

  @override
  String get chats_pin => 'Pin';

  @override
  String get chats_unpin => 'Unpin';

  @override
  String get chats_pinned => 'Pinned';

  @override
  String chats_pinLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You can pin up to $count chats',
      one: 'You can pin 1 chat',
    );
    return '$_temp0';
  }

  @override
  String get chatIcon_change => 'Change icon';

  @override
  String get chatIcon_onlyHere => 'Only on this phone';

  @override
  String get chatIcon_emoji => 'Emoji';

  @override
  String get chatIcon_icons => 'Icons';

  @override
  String get chatIcon_photo => 'Photo';

  @override
  String get chatIcon_moreEmoji => 'More emoji';

  @override
  String get chatIcon_pickEmoji => 'Pick an emoji';

  @override
  String get chatIcon_choosePhoto => 'Choose photo';

  @override
  String get chatIcon_takePhoto => 'Take photo';

  @override
  String get chatIcon_remove => 'Remove icon';

  @override
  String get chatIcon_cropTitle => 'Move and scale';

  @override
  String get chatIcon_usePhoto => 'Use photo';

  @override
  String get chatIconName_trax => 'MeshTrax';

  @override
  String get chatIconName_tower => 'Tower';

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
  String get chatIconName_alert => 'Alert';

  @override
  String get chatIconName_medical => 'Medical';

  @override
  String get chatIconName_fire => 'Fire';

  @override
  String get chatIconName_quake => 'Earthquake';

  @override
  String get chatIconName_power => 'Power';

  @override
  String get chatIconName_weather => 'Weather';

  @override
  String get chatIconName_sun => 'Sun';

  @override
  String get chatIconName_snow => 'Snow';

  @override
  String get chatIconName_mountain => 'Mountain';

  @override
  String get chatIconName_forest => 'Forest';

  @override
  String get chatIconName_water => 'Water';

  @override
  String get chatIconName_map => 'Map';

  @override
  String get chatIconName_flag => 'Flag';

  @override
  String get chatIconName_camp => 'Camp';

  @override
  String get chatIconName_waves => 'Waves';

  @override
  String get chatIconName_sailing => 'Sailing';

  @override
  String get chatIconName_anchor => 'Anchor';

  @override
  String get chatIconName_hike => 'Hiking';

  @override
  String get chatIconName_vehicle => 'Vehicle';

  @override
  String get chatIconName_motorcycle => 'Motorcycle';

  @override
  String get chatIconName_bicycle => 'Bicycle';

  @override
  String get chatIconName_boat => 'Boat';

  @override
  String get chatIconName_aircraft => 'Aircraft';

  @override
  String get chatIconName_city => 'City';

  @override
  String get chatIconName_home => 'Home';

  @override
  String get chatIconName_group => 'Group';

  @override
  String get chatIconName_family => 'Family';

  @override
  String get chatIconName_heart => 'Heart';

  @override
  String get chatIconName_star => 'Star';

  @override
  String get chatIconName_chat => 'Chat';

  @override
  String get chatIconName_news => 'News';

  @override
  String get chatIconName_event => 'Event';

  @override
  String get chatIconName_fun => 'Fun';

  @override
  String get chatIconName_book => 'Book';

  @override
  String get chatIconName_code => 'Code';

  @override
  String get contact_teleBlockedTitle => 'Blocked by your radio';

  @override
  String contact_teleBlockedBody(String name) {
    return 'Your radio\'s privacy settings share this with nobody, so $name won\'t get it. Change them so the contacts you allow get it?';
  }

  @override
  String get contact_teleNotNow => 'Not now';

  @override
  String contact_teleRadioDenies(String mode) {
    return 'Your radio shares this with nobody ($mode)';
  }

  @override
  String contact_teleRadioAllowsAll(String mode) {
    return 'Your radio shares this with everyone ($mode)';
  }

  @override
  String get contact_sharesPosition => 'Can get your location';

  @override
  String get pathfinder_meshTitle => 'A different mesh?';

  @override
  String pathfinder_meshSwitchBody(String other, String graph) {
    return 'Most repeaters heard since connecting are in the Pathfinder graph “$other”, not “$graph”. Switch to it?';
  }

  @override
  String get pathfinder_meshSwitch => 'Switch';

  @override
  String get pathfinder_meshKeep => 'Keep this one';

  @override
  String get pathfinder_graphNameTitle => 'Name the new graph';

  @override
  String get pathfinder_graphNameHint => 'For example, Washington';

  @override
  String get pathfinder_graphCreate => 'Create';

  @override
  String get route_pathPaved => 'Paved';

  @override
  String get route_pathDirt => 'Dirt';

  @override
  String get route_pathHiking => 'Hiking';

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
    return 'To $destination';
  }

  @override
  String get route_clear => 'Clear route';

  @override
  String get route_finding => 'Finding a route…';

  @override
  String get route_none => 'No route found';

  @override
  String route_endsShortPaved(String distance, String destination) {
    return 'Ends $distance before $destination, where the pavement ends.';
  }

  @override
  String route_endsShortDirt(String distance, String destination) {
    return 'Ends $distance before $destination, where the road ends.';
  }

  @override
  String route_endsShortHiking(String distance, String destination) {
    return 'Ends $distance before $destination, where the trails end.';
  }

  @override
  String get route_directions => 'Directions';

  @override
  String get route_here => 'Route here';

  @override
  String route_destinationNow(String destination) {
    return 'Destination now: $destination';
  }

  @override
  String route_startNow(String start) {
    return 'Start now: $start';
  }

  @override
  String get route_startNowYou => 'Start now: your location';

  @override
  String route_from(String start) {
    return 'From $start';
  }

  @override
  String get route_fromYou => 'From your location';

  @override
  String get route_useMyPosition => 'Use my location';

  @override
  String get route_noHeights => 'No heights for this area.';

  @override
  String get route_noHeightsHiking =>
      'No heights for this area, so the time leaves out climbs.';

  @override
  String get route_options => 'Route options';

  @override
  String get route_optionsReset => 'Reset';

  @override
  String get route_prefer => 'Prefer';

  @override
  String get route_dirtFastest => 'Fastest';

  @override
  String get route_dirtBalanced => 'Balanced';

  @override
  String get route_dirtDirect => 'Most direct';

  @override
  String get route_dirtFastestHelp => 'Dirt roads only where they\'re quicker.';

  @override
  String get route_dirtBalancedHelp =>
      'A dirt road when it saves real distance.';

  @override
  String get route_dirtDirectHelp =>
      'The shortest way, however slow its tracks.';

  @override
  String get route_avoid => 'Avoid';

  @override
  String get route_avoidHighways => 'Highways';

  @override
  String get route_avoidTolls => 'Tolls';

  @override
  String get route_avoidFerries => 'Ferries';

  @override
  String get route_hardestTrail => 'Hardest trail';

  @override
  String get route_trailT1 => 'T1 Hiking';

  @override
  String get route_trailT2 => 'T2 Mountain hiking';

  @override
  String get route_trailT3 => 'T3 Demanding mountain hiking';

  @override
  String get route_trailT4 => 'T4 Alpine hiking';

  @override
  String get route_trailT5 => 'T5 Demanding alpine hiking';

  @override
  String get route_trailT6 => 'T6 Difficult alpine hiking';

  @override
  String get route_climbs => 'Climbs';

  @override
  String get route_climbsAvoid => 'Avoid';

  @override
  String get route_climbsSome => 'Some';

  @override
  String get route_climbsAny => 'Don\'t mind';

  @override
  String get route_pace => 'Pace';

  @override
  String get route_paceSlow => 'Slow';

  @override
  String get route_paceNormal => 'Normal';

  @override
  String get route_paceFast => 'Fast';

  @override
  String get place_nrhp => 'National Register of Historic Places';

  @override
  String get place_textCredit => 'Text: Wikipedia, CC BY-SA 4.0';

  @override
  String get place_readOnWikipedia => 'Read on Wikipedia';

  @override
  String place_photoCredit(String author, String licence) {
    return 'Photo: $author, $licence';
  }

  @override
  String get search_hint => 'Search places, addresses or coordinates';

  @override
  String get search_noPlaces =>
      'Download Points of interest to search places. Coordinates work without it.';

  @override
  String get search_noResults => 'No matches';

  @override
  String search_near(String name) {
    return 'near $name';
  }

  @override
  String get coordFormat_decimalDegrees => 'Decimal degrees';

  @override
  String get coordFormat_degreesMinutes => 'Degrees and minutes';

  @override
  String get coordFormat_dms => 'Degrees, minutes, seconds';

  @override
  String get coordFormat_utm => 'UTM';

  @override
  String get coordFormat_mgrs => 'MGRS / USNG';

  @override
  String get coordFormat_maidenhead => 'Maidenhead grid';

  @override
  String get coordFormat_geohash => 'Geohash';

  @override
  String get poiKind_peak => 'Peak';

  @override
  String get poiKind_volcano => 'Volcano';

  @override
  String get poiKind_saddle => 'Saddle';

  @override
  String get poiKind_pass => 'Mountain pass';

  @override
  String get poiKind_spring => 'Spring';

  @override
  String get poiKind_hotSpring => 'Hot spring';

  @override
  String get poiKind_waterfall => 'Waterfall';

  @override
  String get poiKind_cave => 'Cave';

  @override
  String get poiKind_arch => 'Arch';

  @override
  String get poiKind_glacier => 'Glacier';

  @override
  String get poiKind_rock => 'Rock';

  @override
  String get poiKind_cliff => 'Cliff';

  @override
  String get poiKind_beach => 'Beach';

  @override
  String get poiKind_trailhead => 'Trailhead';

  @override
  String get poiKind_campground => 'Campground';

  @override
  String get poiKind_picnicSite => 'Picnic site';

  @override
  String get poiKind_hut => 'Hut';

  @override
  String get poiKind_shelter => 'Shelter';

  @override
  String get poiKind_drinkingWater => 'Drinking water';

  @override
  String get poiCaveat_spring => 'May be dry or unsafe';

  @override
  String get poiCaveat_drinkingWater => 'May be turned off';

  @override
  String get poiKind_toilets => 'Toilets';

  @override
  String get poiKind_viewpoint => 'Viewpoint';

  @override
  String get poiKind_attraction => 'Attraction';

  @override
  String get poiKind_observatory => 'Observatory';

  @override
  String get poiKind_zoo => 'Zoo';

  @override
  String get poiKind_themePark => 'Theme park';

  @override
  String get poiKind_placeOfWorship => 'Place of worship';

  @override
  String get poiKind_mine => 'Mine';

  @override
  String get poiKind_mineShaft => 'Mine shaft';

  @override
  String get poiKind_adit => 'Adit';

  @override
  String get poiKind_ghostTown => 'Ghost town';

  @override
  String get poiKind_ruins => 'Ruins';

  @override
  String get poiKind_monument => 'Monument';

  @override
  String get poiKind_memorial => 'Memorial';

  @override
  String get poiKind_fort => 'Fort';

  @override
  String get poiKind_historic => 'Historic place';

  @override
  String get poiKind_rangerStation => 'Ranger station';

  @override
  String get poiKind_visitorCenter => 'Visitor center';

  @override
  String get poiKind_hospital => 'Hospital';

  @override
  String get poiKind_police => 'Police';

  @override
  String get poiKind_fireStation => 'Fire station';

  @override
  String get poiKind_emergencyPhone => 'Emergency phone';

  @override
  String get poiKind_fuel => 'Fuel';

  @override
  String get poiKind_restArea => 'Rest area';

  @override
  String get poiKind_travelCenter => 'Services';

  @override
  String get poiKind_museum => 'Museum';

  @override
  String get poiKind_city => 'City';

  @override
  String get poiKind_town => 'Town';

  @override
  String get poiKind_locality => 'Area';

  @override
  String get poiKind_lake => 'Lake';

  @override
  String get poiKind_river => 'River';

  @override
  String get poiKind_valley => 'Valley';

  @override
  String get poiKind_range => 'Mountain range';

  @override
  String get poiKind_trail => 'Trail';

  @override
  String get poiKind_dirtRoad => 'Dirt road';

  @override
  String get poiKind_road => 'Road';

  @override
  String get poiKind_address => 'Address';

  @override
  String get poiKind_place => 'Place';

  @override
  String get offlineMaps_kindRouting => 'Trail routing';

  @override
  String get offlineMaps_kindRoutingDetail =>
      'Routes on trails, dirt roads and paved roads';

  @override
  String get offlineMaps_kindPoi => 'Points of interest';

  @override
  String get offlineMaps_kindPoiDetail =>
      'Places to search for, with Wikipedia';

  @override
  String get offlineMaps_kindAddresses => 'Addresses';

  @override
  String get offlineMaps_kindAddressesDetail => 'House addresses to search for';

  @override
  String get offlineMaps_useDrive => 'Use a drive';

  @override
  String offlineMaps_onDrive(String name, String date) {
    return 'Maps on the drive $name, from $date';
  }

  @override
  String get offlineMaps_backToInternet => 'Back to internet';

  @override
  String get offlineMaps_keepOpen =>
      'Installing from the drive. Keep MeshTrax open.';

  @override
  String get offlineMaps_driveRemoved =>
      'The drive was removed. Showing internet maps.';

  @override
  String get offlineMaps_readingDrive => 'Reading the drive…';

  @override
  String get offlineMaps_noMapsOnDrive =>
      'No MeshTrax maps there. Choose the MeshTrax-maps folder on the drive.';

  @override
  String offlineMaps_driveError(String error) {
    return 'Couldn\'t read the drive: $error';
  }

  @override
  String get offlineMaps_stopDriveTitle => 'Stop installing from the drive?';

  @override
  String get offlineMaps_stopDriveBody =>
      'What\'s already installed stays on this device.';

  @override
  String get offlineMaps_stopDrive => 'Stop';

  @override
  String get offlineMaps_keepInstalling => 'Keep installing';

  @override
  String offlineMaps_install(String size) {
    return 'Install $size';
  }

  @override
  String get offlineMaps_installTotal => 'Install';

  @override
  String get offlineMaps_routingDriveOlder =>
      'This device has newer routing than the drive.';

  @override
  String get offlineMaps_routingDriveIncomplete =>
      'The drive\'s routing doesn\'t cover every region on this device.';

  @override
  String get offlineMaps_kindWaterRouting => 'Water routing';

  @override
  String get offlineMaps_kindWaterRoutingDetail => 'Routes on the water';

  @override
  String get offlineMaps_waterRoutingWithChart =>
      'Routes on the water. Its chart comes too.';

  @override
  String get offlineMaps_waterRoutingUpdatesChart =>
      'Routes on the water. Its chart updates too.';

  @override
  String get offlineMaps_waterRoutingRebuilding =>
      'Being rebuilt for new charts';

  @override
  String get map_search => 'Search';

  @override
  String get map_fullScreen => 'Full screen';

  @override
  String get map_leaveFullScreen => 'Leave full screen';

  @override
  String get map_fullScreenHintBack =>
      'To leave full screen, press Back or tap the same button.';

  @override
  String get map_fullScreenHintTap =>
      'To leave full screen, tap the same button.';

  @override
  String get map_fullScreenHintKey =>
      'To leave full screen, press Esc or click the same button.';

  @override
  String get route_fromHere => 'Route from here';

  @override
  String get route_startSet => 'Route start set. Now choose where to go.';

  @override
  String get route_noStart =>
      'No starting location. Long-press the map and choose Route from here.';

  @override
  String get route_noData =>
      'Download Trail routing for this region in Offline maps.';

  @override
  String get route_pin => 'Dropped pin';

  @override
  String get water_yourBoat => 'Your boat';

  @override
  String get water_yourBoatIntro =>
      'Every trip on the water keeps to these. Change them later in Route options.';

  @override
  String water_boatDraft(String draft, String keel) {
    return '$draft draft + $keel';
  }

  @override
  String water_boatOffLand(String distance) {
    return '$distance off land';
  }

  @override
  String water_boatMast(String height) {
    return '$height mast';
  }

  @override
  String get water_classRestricted => 'Restricted area';

  @override
  String get water_classCaution => 'Caution area';

  @override
  String get water_classMilitary => 'Military area';

  @override
  String get water_classAnchorage => 'Anchorage';

  @override
  String get water_classDumping => 'Dumping ground';

  @override
  String get water_classTrafficLane => 'Traffic lane';

  @override
  String get water_classSeparation => 'Separation zone';

  @override
  String get water_classPrecautionary => 'Precautionary area';

  @override
  String get water_classInshoreTraffic => 'Inshore traffic zone';

  @override
  String get water_classMarineFarm => 'Marine farm';

  @override
  String get water_classBridge => 'Bridge';

  @override
  String get water_classCable => 'Overhead cable';

  @override
  String get water_classPipe => 'Overhead pipe';

  @override
  String get water_classConveyor => 'Conveyor';

  @override
  String get water_classGate => 'Gate';

  @override
  String get water_movedLand => 'that point is on land or off the charts';

  @override
  String get water_movedShallow => 'it\'s too shallow there';

  @override
  String get water_movedHazard =>
      'it\'s near a hazard too shallow for the boat';

  @override
  String get water_movedNoEntry => 'entry is prohibited there';

  @override
  String get water_movedMast => 'something there is lower than the mast';

  @override
  String water_startMoved(String distance, String why) {
    return 'Starts $distance from the point picked: $why.';
  }

  @override
  String water_endMoved(String distance, String why) {
    return 'Ends $distance from the point picked: $why.';
  }

  @override
  String water_endsShortDepth(
    String distance,
    String destination,
    String band,
    String draft,
  ) {
    return 'Ends $distance before $destination: charted $band. Drafts to $draft get through.';
  }

  @override
  String water_endsShortTooShallow(
    String distance,
    String destination,
    String band,
  ) {
    return 'Ends $distance before $destination: charted $band, too shallow to get through.';
  }

  @override
  String water_endsShortMast(
    String distance,
    String destination,
    String objects,
  ) {
    return 'Ends $distance before $destination: $objects too low for the mast.';
  }

  @override
  String water_endsShortNoWater(String distance, String destination) {
    return 'Ends $distance before $destination: no charted water joins them.';
  }

  @override
  String water_endsShortTooLong(String distance, String destination) {
    return 'Ends $distance before $destination: too long for one route. Plan it in parts.';
  }

  @override
  String water_leastDepth(String depth) {
    return 'Least depth: charted $depth';
  }

  @override
  String water_lowestClearance(String height) {
    return 'Lowest clearance $height';
  }

  @override
  String water_lowestClearanceUnder(String height, String name) {
    return 'Lowest clearance $height, $name';
  }

  @override
  String water_shallower(String depth) {
    return 'Shallower than $depth';
  }

  @override
  String get water_poorSurvey => 'Poorly surveyed';

  @override
  String get water_needsOpening => 'needs opening';

  @override
  String get water_magneticModelOld =>
      'Bearings from a magnetic model valid to 2030';

  @override
  String water_couldntKeep(String distance) {
    return 'Closer than $distance to land';
  }

  @override
  String get water_onTheWay => 'On the way';

  @override
  String water_stretch(String length, String from) {
    return '$length, from $from along';
  }

  @override
  String get water_speed => 'Speed';

  @override
  String get water_draft => 'Draft';

  @override
  String get water_underKeel => 'Room under the keel';

  @override
  String get water_preferDepth => 'Preferred depth';

  @override
  String get water_none => 'None';

  @override
  String get water_mastHeight => 'Mast height';

  @override
  String get water_offLand => 'Distance off land';

  @override
  String get water_avoidLanes => 'Traffic lanes';

  @override
  String get water_avoidSecurity => 'Security zones';

  @override
  String get water_avoidOpening => 'Bridges that open';

  @override
  String get water_notForNavigation => 'Not for navigation';

  @override
  String get water_noData =>
      'Download Water routing for this chart area in Offline maps.';

  @override
  String water_routingMissing(String area) {
    return 'Water routing for $area isn\'t on this phone.';
  }

  @override
  String get route_onLand => 'Route on land';

  @override
  String get route_onWater => 'Route on the water';

  @override
  String get water_noTiles => 'No water routing here';

  @override
  String get water_mixedBuilds =>
      'Update water routing in Offline maps: its areas are of different builds.';

  @override
  String get water_noWater => 'No water here the boat can use';

  @override
  String water_unchartedSpans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Under $count spans with no charted clearance',
      one: 'Under 1 span with no charted clearance',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_coordinateFormat => 'Coordinate format';

  @override
  String get map_copyPosition => 'Copy location';

  @override
  String get sheet_copyKey => 'Copy key';

  @override
  String get poiKind_park => 'Park';

  @override
  String get poiKind_protectedArea => 'Protected area';

  @override
  String get common_more => 'More';

  @override
  String get common_less => 'Less';

  @override
  String get locationSharing_noPosition =>
      'Your radio has no location yet, so nobody can see it';

  @override
  String get locationSharing_adverts => 'Location in adverts';

  @override
  String get dialog_positionHint => 'Paste coordinates or a maps link';

  @override
  String get dialog_positionUnreadable => 'Can\'t read a location here';

  @override
  String get locationSharing_share => 'Share my location';

  @override
  String get chats_advertise => 'Advertise';

  @override
  String get tray_drawing => 'Drawing';

  @override
  String get drawing_tabDraw => 'Draw';

  @override
  String get drawing_tabPaste => 'Paste';

  @override
  String get drawing_toolPen => 'Pen';

  @override
  String get drawing_toolLine => 'Line';

  @override
  String get drawing_toolRect => 'Rectangle';

  @override
  String get drawing_toolCircle => 'Circle';

  @override
  String get drawing_toolEllipse => 'Ellipse';

  @override
  String get drawing_toolArrow => 'Arrow';

  @override
  String get drawing_undo => 'Undo';

  @override
  String get drawing_caption => 'Caption';

  @override
  String get drawing_captionHint => 'Optional, shown under the picture';

  @override
  String drawing_bytes(int used, int max) {
    return '$used / $max bytes';
  }

  @override
  String drawing_points(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String get drawing_keptAll => 'Every point you drew is kept.';

  @override
  String drawing_simplified(String percent) {
    return 'Simplified: lines stay within $percent% of the drawing\'s size.';
  }

  @override
  String get drawing_tooDetailed =>
      'Too detailed for one message, even simplified. Undo a stroke, or use shapes, which cost far less.';

  @override
  String get drawing_empty => 'Draw with your finger, or pick a shape.';

  @override
  String get drawing_pasteHint =>
      'Paste an SVG file, or path data such as M10 10h80v80H10z';

  @override
  String get drawing_pasteUse => 'Use this SVG';

  @override
  String get drawing_pasteNote =>
      'Colors and fills don\'t travel: it\'s sent as lines in the reader\'s pen color.';

  @override
  String get drawing_pasteEmpty => 'Paste some SVG or path data first.';

  @override
  String get drawing_pasteTooBig =>
      'That is too big or too detailed to read. Paste a smaller SVG.';

  @override
  String get drawing_pasteUnreadable => 'That isn\'t SVG the app can read.';

  @override
  String get drawing_pasteNothing => 'Nothing visible to draw in that SVG.';

  @override
  String get drawing_copySvg => 'Copy SVG';

  @override
  String get appSettings_drawings => 'Drawings';

  @override
  String get appSettings_drawingsSubtitle =>
      'Pictures sent as SVG, and how they look here';

  @override
  String get drawingSettings_show => 'Show drawings';

  @override
  String get drawingSettings_showSubtitle => 'Off shows the SVG code instead';

  @override
  String get drawingSettings_penColor => 'Pen color';

  @override
  String get drawingSettings_colorCode => 'Color code';

  @override
  String get drawingSettings_lineWidth => 'Line width';

  @override
  String get drawingSettings_glow => 'Glow';

  @override
  String get drawingSettings_scanlines => 'Scanlines';

  @override
  String get drawing_toolRoute => 'Route';

  @override
  String get drawing_toolX => 'X mark';

  @override
  String get drawing_routeHint =>
      'Tap to add points. Tap the last one again to finish.';

  @override
  String get drawing_mapNone => 'No map';

  @override
  String get drawing_mapUsgs => 'USGS';

  @override
  String get drawing_drawHere => 'Draw here';

  @override
  String get drawing_moveMap => 'Move map';

  @override
  String get drawing_mapHint =>
      'Pan and zoom to the place, then tap Draw here.';

  @override
  String drawing_mapAcross(String map, String distance) {
    return '$map, $distance across';
  }

  @override
  String get drawing_mapNotDownloaded => 'This area isn\'t downloaded';

  @override
  String get listFilter_hopsAway => 'Hops away';

  @override
  String get listFilter_lastHeard => 'Last heard';

  @override
  String get listFilter_heardAnyTime => 'Any time';

  @override
  String get listFilter_heardHour => 'Last hour';

  @override
  String get listFilter_heardTwoDays => 'Last 48 hours';

  @override
  String get listFilter_heardWeek => 'Last 7 days';

  @override
  String settings_radioFirmware(String version) {
    return 'Radio firmware $version';
  }

  @override
  String get settings_locationTapMap =>
      'Tap the map to set the location, or type the numbers.';

  @override
  String get settings_locationGpsNote =>
      'With GPS on, the radio replaces this location as soon as its GPS has a fix.';

  @override
  String get settings_gpsSleep => 'GPS sleep';

  @override
  String get settings_gpsSleepAlwaysOn => 'Always on';

  @override
  String settings_gpsSleepMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wakes every $count minutes',
      one: 'Wakes every minute',
    );
    return '$_temp0';
  }

  @override
  String settings_gpsSleepHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wakes every $count hours',
      one: 'Wakes every hour',
    );
    return '$_temp0';
  }

  @override
  String get settings_gpsSleepNote =>
      'Saves power. The position can be this old.';

  @override
  String get settings_gpsSleepFailed =>
      'The radio didn\'t change its GPS sleep';

  @override
  String get settings_gpsSleepTrax => 'TRAX keeps it on until you leave';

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
  String get los_lineOfSight => 'Line of sight';

  @override
  String get los_reachFromMe => 'Radio reach from me';

  @override
  String get los_lineFromMe => 'Line of sight from me';

  @override
  String get los_reachFromHere => 'Radio reach from here';

  @override
  String los_reachFrom(String name) {
    return 'Radio reach from $name';
  }

  @override
  String get los_reach => 'Radio reach';

  @override
  String get los_clear => 'Clear';

  @override
  String get los_marginal => 'Marginal';

  @override
  String get los_blocked => 'Blocked';

  @override
  String get los_cantTell => 'Can\'t tell';

  @override
  String get los_checking => 'Checking…';

  @override
  String get los_failed => 'Line of sight couldn\'t be worked out here.';

  @override
  String get los_pickTarget => 'Tap a person or a place on the map.';

  @override
  String get los_noPosition =>
      'Your location isn\'t known yet. Tap the map to start from there.';

  @override
  String get los_nothingInWay => 'Nothing in the way.';

  @override
  String los_groundAbove(String distance, String height) {
    return 'The ground $distance from you is $height above the line.';
  }

  @override
  String los_groundAboveStart(String distance, String height) {
    return 'The ground $distance from the start is $height above the line.';
  }

  @override
  String los_groundWithin(String distance, String height) {
    return 'The ground $distance from you comes within $height of the line.';
  }

  @override
  String los_groundWithinStart(String distance, String height) {
    return 'The ground $distance from the start comes within $height of the line.';
  }

  @override
  String get los_higherHelps => 'Higher ground or a higher antenna helps.';

  @override
  String los_noContours(String length) {
    return 'No contour lines for $length of this line.';
  }

  @override
  String los_noContoursIn(String length, String regions) {
    return 'No contour lines for $length of this line ($regions).';
  }

  @override
  String get los_noContoursArea => 'No contour lines for part of this area.';

  @override
  String los_noContoursAreaIn(String regions) {
    return 'No contour lines for part of this area ($regions).';
  }

  @override
  String get los_noHeightData => 'No height data for this area yet.';

  @override
  String los_downloadContours(String regions, String size) {
    return 'Download $regions contours ($size)';
  }

  @override
  String get los_downloadBeforeTrip =>
      'Download contours here before your trip (needs internet).';

  @override
  String get los_spotBelowLowest => 'Below sea level: height unknown.';

  @override
  String los_nameBelowLowest(String name) {
    return '$name is below sea level: height unknown.';
  }

  @override
  String get los_youBelowLowest =>
      'You\'re below sea level: height unknown. With GPS on, the radio\'s altitude is used.';

  @override
  String get los_noLinesNear =>
      'No contour lines near this end: height unknown.';

  @override
  String get los_from => 'From';

  @override
  String get los_to => 'To';

  @override
  String get los_thisRadio => 'This radio';

  @override
  String get los_me => 'Me';

  @override
  String los_meAgo(String age) {
    return 'Me, $age';
  }

  @override
  String get los_meByHand => 'Me, location set by hand';

  @override
  String get los_meNotYetGps => 'Me, not yet updated by GPS';

  @override
  String los_nameAgo(String name, String age) {
    return '$name, $age';
  }

  @override
  String get los_antenna => 'Antenna';

  @override
  String get los_handHeld => 'Hand-held';

  @override
  String get los_vehicle => 'Vehicle';

  @override
  String get los_raised => 'Raised';

  @override
  String get los_raisedTitle => 'Raised antenna';

  @override
  String get los_raisedLabel => 'Height above the ground';

  @override
  String get los_terrainOnly => 'Terrain only, from your contours.';

  @override
  String los_credits(String credits) {
    return 'Heights: $credits';
  }

  @override
  String get los_aboutTitle => 'About line of sight';

  @override
  String get los_helpBody =>
      'The answer comes from the ground alone, read from the contour lines you downloaded. It knows nothing of trees, buildings, people, power lines or other antennas, and a hilltop can be up to one contour line higher than drawn.\n\nClear means the ground isn\'t in the way. It doesn\'t promise that a message gets through. Marginal means the ground comes close to the line. Blocked means the ground is in the way: a message may still get over one low ridge, but don\'t count on it.\n\nTest it with your own radios in the field before you rely on it.';

  @override
  String los_reachShaded(String distance) {
    return 'Shaded: clear ground to a hand-held, up to $distance.';
  }

  @override
  String get los_reachUnknownPart =>
      'Some ground can\'t be worked out (below sea level), so it isn\'t shaded.';

  @override
  String get los_reachTapHint =>
      'Tap the map or a name for the line of sight to it.';

  @override
  String get los_positionGuessed => 'Location guessed';

  @override
  String los_positionGuessedVia(String names) {
    return 'Location guessed, heard via $names';
  }

  @override
  String los_lookFurther(String distance) {
    return 'Look further ($distance)';
  }

  @override
  String los_nobodyWithin(String distance) {
    return 'No one with a location within $distance.';
  }

  @override
  String get offlineMaps_losContours => 'Contours for line of sight';

  @override
  String get contacts_deleteComesBack =>
      'Your radio saves this kind of contact by itself, so it comes back the next time it is heard.';

  @override
  String get tray_contact => 'Contact';

  @override
  String get shareContact_title => 'Share a contact';

  @override
  String get shareContact_myContact => 'My contact';

  @override
  String get regions_title => 'Regions';

  @override
  String get regions_settingsSubtitle =>
      'Keep a channel\'s messages to one area';

  @override
  String get regions_intro =>
      'A region keeps a channel\'s messages to the repeaters that serve one area. A repeater that doesn\'t know the region won\'t pass the message on, so use the names your area\'s repeaters use.';

  @override
  String get regions_yourRegions => 'Your regions';

  @override
  String get regions_empty =>
      'No regions yet. Add the name your area\'s repeaters use.';

  @override
  String get regions_add => 'Add region';

  @override
  String get regions_nameLabel => 'Region name';

  @override
  String get regions_nameHelp =>
      'Capitals count: SF and sf are two different regions.';

  @override
  String get regions_nameBadCharacter =>
      'Spaces, dots, commas and most punctuation aren\'t allowed.';

  @override
  String get regions_nameTooLong => 'Too long: 30 bytes at most.';

  @override
  String get regions_nameExists => 'Already in your list.';

  @override
  String regions_usedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Used by $count channels',
      one: 'Used by 1 channel',
      zero: 'No channel uses it',
    );
    return '$_temp0';
  }

  @override
  String regions_deleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String regions_deleteInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count channels use this region. They go back to no region.',
      one: '1 channel uses this region. It goes back to no region.',
    );
    return '$_temp0';
  }

  @override
  String get regions_radioDefault => 'Radio default region';

  @override
  String get regions_radioDefaultHelp =>
      'Saved on the radio. Channels without a region of their own, direct messages and adverts use it, whichever app sends them.';

  @override
  String get regions_none => 'None';

  @override
  String get regions_radioNoAnswer =>
      'The radio didn\'t take the change. Try again.';

  @override
  String get regions_inQr => 'Region in channel QR codes';

  @override
  String get regions_inQrSubtitle =>
      'When on, a channel\'s QR code carries its region, and scanning a code sets the region it carries.';

  @override
  String get regions_unsupported =>
      'This radio\'s firmware is too old for regions.';

  @override
  String get channelRegion_title => 'Region';

  @override
  String channelRegion_noneWithDefault(String name) {
    return 'None (radio default: $name)';
  }

  @override
  String get channelRegion_everywhere => 'Everywhere (no region)';

  @override
  String get channelRegion_help =>
      'Messages on this channel go only through repeaters that know its region.';

  @override
  String get channelRegion_manage => 'Manage regions';

  @override
  String channelRegion_qrLine(String name) {
    return 'Region: $name';
  }

  @override
  String get repeaterRegions_subtitle =>
      'Which regions this repeater passes on';

  @override
  String get repeaterRegions_reading => 'Reading the repeater\'s regions…';

  @override
  String get repeaterRegions_tooOld =>
      'This repeater\'s firmware is too old to manage its regions here. It needs 1.15 or newer.';

  @override
  String get repeaterRegions_noAnswer =>
      'The repeater didn\'t answer. Try again.';

  @override
  String get repeaterRegions_noRegion => 'Repeat messages with no region';

  @override
  String get repeaterRegions_noRegionHelp =>
      'Most people send without a region. Turned off, this repeater stops passing their messages on.';

  @override
  String get repeaterRegions_noRegionOffTitle =>
      'Stop repeating messages with no region?';

  @override
  String get repeaterRegions_noRegionOffBody =>
      'Everyone nearby who doesn\'t use a region will no longer be repeated by this repeater.';

  @override
  String get repeaterRegions_turnOff => 'Turn off';

  @override
  String get repeaterRegions_own => 'Repeater\'s own region';

  @override
  String get repeaterRegions_ownHelp =>
      'Its adverts use it, and so do its replies when it can\'t tell which region a request came in.';

  @override
  String get repeaterRegions_onRepeater => 'Regions on this repeater';

  @override
  String get repeaterRegions_empty =>
      'No regions yet. A message with a region is repeated here only once its region is added.';

  @override
  String get repeaterRegions_mayBeIncomplete =>
      'The repeater\'s list is long and its reply was cut, so some regions may be missing here.';

  @override
  String get repeaterRegions_repeated => 'Repeated';

  @override
  String get repeaterRegions_notRepeated => 'Not repeated';

  @override
  String repeaterRegions_removeTitle(String name) {
    return 'Remove $name from the repeater?';
  }

  @override
  String get repeaterRegions_hasChildren =>
      'The repeater still has regions under this one. Remove those first.';

  @override
  String repeaterRegions_refused(String reply) {
    return 'The repeater said: $reply';
  }

  @override
  String get repeaterRegions_fromYours => 'From your regions';

  @override
  String get repeaterRegions_alreadyThere => 'Already on this repeater.';

  @override
  String channelRegion_qrInclude(String name) {
    return 'Include the region $name';
  }

  @override
  String get channelRegion_nearbyOption => 'Nearby only (no repeaters)';

  @override
  String get channelRegion_nearby => 'Nearby only';

  @override
  String get channelRegion_nearbyHelp =>
      'Only radios in range hear it. Sent once, with no retries.';

  @override
  String get channelRegion_nearbyTrip =>
      'TRAX reports on this channel won\'t be passed on by other radios.';

  @override
  String nearbyRegions_withPlain(String names) {
    return 'Regions: $names, and messages with no region';
  }

  @override
  String nearbyRegions_only(String names) {
    return 'Regions: $names only, not messages with no region';
  }

  @override
  String get nearbyRegions_noneButPlain => 'No regions';

  @override
  String get nearbyRegions_nothing =>
      'Repeats nothing: no regions, and not messages with no region';

  @override
  String nearbyRegions_old(String line, String ago) {
    return '$line · $ago ago';
  }

  @override
  String channelRegion_carriers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nearby repeaters',
      one: '1 nearby repeater',
    );
    return '$_temp0';
  }

  @override
  String get channelRegion_noCarrier => 'No nearby repeater carries it';

  @override
  String get regions_heardNearby => 'Heard from nearby repeaters';

  @override
  String regions_nearbySpelling(String name) {
    return 'Nearby repeaters spell it $name';
  }

  @override
  String get regions_useSpelling => 'Use it';

  @override
  String channelPath_regionUnknown(String code) {
    return 'One you don\'t know (code $code)';
  }

  @override
  String chat_channelNoSignRegion(String region) {
    return 'Sent in $region · no sign of who got it. Repeaters that don\'t know $region drop it.';
  }

  @override
  String get myLocation_title => 'My location';

  @override
  String get myLocation_onlyYou => 'Only you';

  @override
  String get myLocation_people => 'People you picked can ask';

  @override
  String get myLocation_everyone => 'Everyone saved on your radio can ask';

  @override
  String get myLocation_adverts => 'In your adverts';

  @override
  String get myLocation_gpsNoFix => 'GPS on, no fix yet';

  @override
  String get myLocation_radioGps => 'Radio GPS';

  @override
  String myLocation_fix(String ago, String position) {
    return 'Fix $ago ago · $position';
  }

  @override
  String get myLocation_noFix => 'No fix yet.';

  @override
  String get myLocation_offSaves => 'Off saves battery.';

  @override
  String myLocation_lastFix(String time) {
    return 'Last fix $time.';
  }

  @override
  String get myLocation_inAdverts => 'In my adverts';

  @override
  String get myLocation_advertsHint => 'Anyone who hears your radio';

  @override
  String get myLocation_advertsInfo =>
      'Your adverts carry your location to anyone who hears them: the GPS fix, or with the GPS off the last fix or a typed location. They go out only when you send one, or TRAX does.';

  @override
  String get myLocation_peopleWho => 'People who can ask';

  @override
  String get myLocation_nobody => 'Nobody';

  @override
  String myLocation_allSaved(int count) {
    return 'Everyone saved on your radio ($count)';
  }

  @override
  String get myLocation_pickPeople => 'Pick people instead';

  @override
  String get myLocation_batterySensors => 'Battery and sensors';

  @override
  String get myLocation_peopleHint =>
      'They can ask your radio where it is, and its battery.';

  @override
  String get myLocation_addSomeone => 'Add someone';

  @override
  String myLocation_search(int count) {
    return 'Search $count contacts';
  }

  @override
  String get myLocation_recent => 'Recent messages';

  @override
  String get myLocation_canAsk => 'Can ask';

  @override
  String get myLocation_gpsFix => 'GPS fix';

  @override
  String get myLocation_fix3d => '3D fix';

  @override
  String get myLocation_fix2d => '2D fix';

  @override
  String get myLocation_fixNow => 'Fix';

  @override
  String get myLocation_noFixNow => 'No fix';

  @override
  String get myLocation_satellitesLabel => 'Satellites in use';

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
  String get myLocation_searchingLabel => 'Searching for a fix';

  @override
  String myLocation_searching(String time) {
    return 'Searching $time';
  }

  @override
  String get myLocation_gpsPeriod => 'GPS period';

  @override
  String myLocation_every(String time) {
    return 'Every $time';
  }

  @override
  String get myLocation_nextFixLabel => 'Next fix';

  @override
  String myLocation_nextFix(String time) {
    return 'Next fix in $time';
  }

  @override
  String get myLocation_gpsSwitch => 'GPS switch';

  @override
  String get myLocation_switchedOff => 'Off on the radio';

  @override
  String get myLocation_locateNow => 'Locate now';

  @override
  String get myLocation_locateFailed => 'The GPS did not wake';

  @override
  String get iconHelp_title => 'What the icons mean';

  @override
  String get iconHelp_tap => 'Tap an icon in the bar to open it.';

  @override
  String get iconHelp_radio => 'Radio';

  @override
  String get iconHelp_battery => 'Radio battery';

  @override
  String get iconHelp_batteryText => 'Tap for volts.';

  @override
  String get iconHelp_signal => 'Signal';

  @override
  String get iconHelp_signalText =>
      'How well your radio hears the best repeater near you. Tap for the list.';

  @override
  String get iconHelp_repeaters => 'Repeaters heard';

  @override
  String get iconHelp_repeatersText =>
      'How many · the best one\'s code · how long ago';

  @override
  String get iconHelp_traxOff => 'TRAX mode off';

  @override
  String get iconHelp_traxOn => 'TRAX mode on';

  @override
  String get iconHelp_traxOnText => 'Your radio is on the group\'s frequency.';

  @override
  String get iconHelp_who => 'My location: who can see it';

  @override
  String get iconHelp_people => 'People you picked';

  @override
  String get iconHelp_peopleText => 'They can ask your radio where it is.';

  @override
  String get iconHelp_advertsText => 'Anyone who hears your radio.';

  @override
  String get iconHelp_gps => 'My location: radio GPS';

  @override
  String get iconHelp_filled => 'Filled: GPS on';

  @override
  String get iconHelp_outline => 'Outline: GPS off';

  @override
  String get iconHelp_dashed => 'Dashed: no GPS fix yet';

  @override
  String get iconHelp_red => 'Red: no fix, and someone can see it';

  @override
  String get traxGuide_title => 'How TRAX works';

  @override
  String get traxGuide_lead =>
      'TRAX shares where everyone is over your radios alone: no cell service, no repeaters. Say you\'re out front, friends are behind you, and more join tomorrow.';

  @override
  String get traxGuide_beforeTitle => 'Before you go';

  @override
  String get traxGuide_before =>
      'Make a private channel for the trip. Everyone joins it, adds each other as contacts and posts on it once.';

  @override
  String get traxGuide_trailheadTitle => 'At the trailhead';

  @override
  String get traxGuide_trailhead =>
      'Once your radio has a GPS fix, tap the boot print and Switch to TRAX. Your radio moves to the group\'s frequency, and the others get “Switch too?”.';

  @override
  String get traxGuide_trailTitle => 'On the trail';

  @override
  String get traxGuide_trail =>
      'Each phone sends its radio\'s location to the trip channel every minute or two, and its track now and then. The three people button on the map lists everyone: how far, which way, when heard.';

  @override
  String get traxGuide_behindTitle => 'Friends behind you';

  @override
  String get traxGuide_behind =>
      'Every radio passes the others\' messages on, so theirs reach the front through you. They see you as your icon on the map; a tap shows your track to follow.';

  @override
  String get traxGuide_quietTitle => 'Someone quiet?';

  @override
  String get traxGuide_quiet =>
      'Their card says when they were last heard. Ask their radio: it answers by itself, even with their phone off.';

  @override
  String get traxGuide_joinTitle => 'Joining the next day';

  @override
  String get traxGuide_join =>
      'Add the trip channel. In TRAX settings pick it and the trip\'s end, and Long range if the group uses it. Then switch. Everyone\'s track from the last 2 days arrives bit by bit.';

  @override
  String get traxGuide_sosTitle => 'SOS';

  @override
  String get traxGuide_sos =>
      'In the trip chat, tap + then SOS. The group gets your location every 2 minutes until you cancel.';

  @override
  String get traxGuide_endTitle => 'When the trip ends';

  @override
  String get traxGuide_end =>
      'MeshTrax asks you to leave. Until you do, the regular mesh can\'t hear you.';

  @override
  String get traxGuide_iconsTitle => 'The icons';

  @override
  String get traxGuide_member => 'A member, as the icon they picked';

  @override
  String get traxGuide_memberText => 'Yours is in TRAX settings.';

  @override
  String get traxGuide_old => 'Grey: their GPS position may be old';

  @override
  String get traxGuide_you => 'You';

  @override
  String get traxGuide_yourTrack => 'Your track';

  @override
  String get traxGuide_theirTrack => 'Their track, while their card is open';

  @override
  String get traxGuide_tripChannel => 'The trip channel';

  @override
  String get traxGuide_tripChannelText => 'First in Chats while TRAX is on.';

  @override
  String get traxGuide_dontShowAgain => 'Don\'t show this again';

  @override
  String get trex_title => 'TREX';

  @override
  String get trex_import => 'Import';

  @override
  String get trex_importing => 'Importing…';

  @override
  String get trex_empty => 'No TREX yet';

  @override
  String get trex_emptyHint =>
      'Import GPX files, or a zip of them, to see them on the map and follow them.';

  @override
  String get trex_search => 'Search TREX';

  @override
  String get trex_sort => 'Sort';

  @override
  String get trex_sortNearMe => 'Near me';

  @override
  String get trex_sortName => 'Name';

  @override
  String get trex_sortNewest => 'Newest';

  @override
  String get trex_sortLength => 'Length';

  @override
  String trex_importAdded(int count) {
    return '$count TREX imported';
  }

  @override
  String trex_importDuplicates(int count) {
    return '$count already in TREX';
  }

  @override
  String trex_importPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos brought back',
      one: '1 photo brought back',
    );
    return '$_temp0';
  }

  @override
  String trex_importPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos couldn\'t be read',
      one: '1 photo couldn\'t be read',
    );
    return '$_temp0';
  }

  @override
  String trex_importEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files had no line',
      one: '1 file had no line',
    );
    return '$_temp0';
  }

  @override
  String trex_importUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files couldn\'t be read',
      one: '1 file couldn\'t be read',
    );
    return '$_temp0';
  }

  @override
  String get trex_importNothing => 'Nothing to import';

  @override
  String trex_away(String distance) {
    return '$distance away';
  }

  @override
  String trex_climbFact(String height) {
    return '$height climb';
  }

  @override
  String get trex_descent => 'Descent';

  @override
  String trex_atLeast(String value) {
    return 'at least $value';
  }

  @override
  String get trex_noContours => 'No heights: no contours are downloaded here.';

  @override
  String get trex_downloadContours => 'Download contours';

  @override
  String get trex_workingOutHeights => 'Working out heights…';

  @override
  String get trex_caveat =>
      'MeshTrax doesn\'t know closures, washouts or which tracks need 4x4.';

  @override
  String get trex_waypoints => 'Waypoints';

  @override
  String trex_offLine(String distance) {
    return '$distance off the TREX';
  }

  @override
  String get trex_follow => 'Follow';

  @override
  String get trex_stopFollowing => 'Stop following';

  @override
  String get trex_exportGpx => 'Export GPX';

  @override
  String get trex_showOnMap => 'Show on map';

  @override
  String get trex_rename => 'Rename';

  @override
  String get trex_colour => 'Colour';

  @override
  String get trex_select => 'Select';

  @override
  String trex_selected(int count) {
    return '$count selected';
  }

  @override
  String trex_deleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count TREX?',
      one: 'Delete this TREX?',
    );
    return '$_temp0';
  }

  @override
  String get trex_deleteBody => 'This can\'t be undone.';

  @override
  String trex_deleteBodyPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos go too. This can\'t be undone.',
      one: 'Its photo goes too. This can\'t be undone.',
    );
    return '$_temp0';
  }

  @override
  String get trex_exportFailed => 'Not exported';

  @override
  String get mapLayers_trex => 'TREX';

  @override
  String get trex_followReversed => 'Follow from the end';

  @override
  String get trex_turnAround => 'Turn around';

  @override
  String get trex_waitingForPosition =>
      'Waiting for a position from your radio\'s GPS. It needs a clear view of the sky.';

  @override
  String get trex_offWarning => 'Warn when off the TREX';

  @override
  String trex_offWarningHint(String distance) {
    return 'A tone, a vibration and a notification after 30 s more than $distance off';
  }

  @override
  String trex_backOnTrexAlert(String name) {
    return 'Back on $name';
  }

  @override
  String trex_noMap(String distance) {
    return 'No map downloaded for $distance of this TREX';
  }

  @override
  String trex_noContoursFor(String distance) {
    return 'No contours for $distance of this TREX';
  }

  @override
  String get trex_download => 'Download';

  @override
  String get trex_saveMyTrack => 'Save my track as a TREX';

  @override
  String get trex_saveTrackTitle => 'Save your track as a TREX?';

  @override
  String get trex_saveTrackText =>
      'The line behind you, to follow again or share. Breaks in it stay gaps.';

  @override
  String get trex_sinceTrax => 'Since TRAX mode started';

  @override
  String trex_lastHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'The last $hours hours',
      one: 'The last hour',
    );
    return '$_temp0';
  }

  @override
  String trex_allKept(int hours) {
    return 'All of it, the last $hours hours';
  }

  @override
  String get trex_noTrackYet => 'No track to save yet';

  @override
  String trex_trackName(String when) {
    return 'Track $when';
  }

  @override
  String get trex_alreadyKept => 'Already in TREX';

  @override
  String trex_savedAs(String name) {
    return 'Saved as $name';
  }

  @override
  String get trex_open => 'Open';

  @override
  String get trex_fromTrax => 'From your TRAX track';

  @override
  String get trex_edit => 'Edit';

  @override
  String get trex_editTitle => 'Edit TREX';

  @override
  String get trex_undo => 'Undo';

  @override
  String get trex_redo => 'Redo';

  @override
  String get trex_editHint =>
      'Tap a point to change it, tap the line to add one, or long-press to add a waypoint.';

  @override
  String get trex_pointHint => 'Tap the map to move this point.';

  @override
  String get trex_startHere => 'Start here';

  @override
  String get trex_endHere => 'End here';

  @override
  String get trex_splitHere => 'Split here';

  @override
  String get trex_deletePoint => 'Delete point';

  @override
  String get trex_keepTwoPoints => 'A line needs two points';

  @override
  String trex_splitTitle(String name) {
    return 'Split $name here?';
  }

  @override
  String get trex_splitText =>
      'The part after this point becomes a TREX of its own. Your changes so far are saved with it, and can\'t be undone after.';

  @override
  String get trex_split => 'Split';

  @override
  String trex_splitPartName(String name) {
    return '$name, part 2';
  }

  @override
  String get trex_splitDone => 'Split in two';

  @override
  String get trex_join => 'Join another TREX';

  @override
  String trex_joinTitle(String name) {
    return 'Join $name to the end?';
  }

  @override
  String get trex_joinStraight => 'With a straight stretch between';

  @override
  String get trex_joinGap => 'With a gap between';

  @override
  String get trex_joinButton => 'Join';

  @override
  String get trex_waypoint => 'Waypoint';

  @override
  String get trex_waypointName => 'Name';

  @override
  String get trex_waypointNote => 'Note';

  @override
  String get trex_change => 'Change';

  @override
  String get trex_move => 'Move';

  @override
  String get trex_waypointMoveHint => 'Tap the map where the waypoint goes.';

  @override
  String get trex_leaveTitle => 'Leave without saving?';

  @override
  String trex_leaveText(String name) {
    return 'Your changes to $name will be lost.';
  }

  @override
  String get trex_keepEditing => 'Keep editing';

  @override
  String get trex_leave => 'Leave';

  @override
  String get trex_new => 'New TREX';

  @override
  String get trex_newTitle => 'New TREX';

  @override
  String get trex_newName => 'New TREX';

  @override
  String get trex_nameTitle => 'Name this TREX';

  @override
  String get trex_noRouteHere => 'No way along paths here: a straight stretch';

  @override
  String get trex_findingWay => 'Finding the way…';

  @override
  String get trex_buildFirstHint => 'Tap the map where it starts.';

  @override
  String get trex_buildNextHint => 'Tap the map for the next stop.';

  @override
  String get trex_noRoutingData =>
      'No routing data is downloaded, so stretches are straight.';

  @override
  String trex_offPaths(String distance) {
    return '$distance off paths';
  }

  @override
  String get trex_straight => 'Straight';

  @override
  String get trex_backToStart => 'Back to start';

  @override
  String get trex_returnSameWay => 'Return the same way';

  @override
  String get trex_saveFailed => 'Couldn\'t save the TREX. Try again.';

  @override
  String trex_redoLastAs(String type) {
    return 'Redo last stretch as $type';
  }

  @override
  String get trex_leaveNewText => 'This new TREX will be lost.';

  @override
  String get trex_saveRoute => 'Save as TREX';

  @override
  String trex_routeName(String destination) {
    return 'To $destination';
  }

  @override
  String get trex_buildModeHint =>
      'The buttons below choose how it gets there.';

  @override
  String get trex_share => 'Share';

  @override
  String get trex_shareOn => 'Share on';

  @override
  String trex_shareTitle(String name, String channel) {
    return 'Share $name on $channel?';
  }

  @override
  String trex_shareText(int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets packets',
      one: '1 packet',
    );
    return '$_temp0, about like a photo. Everyone on the channel with MeshTrax can save it. Its notes and photos stay on this phone.';
  }

  @override
  String trex_shareHashtagChannel(String channel) {
    return '$channel is a hashtag channel: anyone who knows its name can read this route, with its start, finish and waypoints. Only MeshTrax shows it, so most people there won\'t see it, but every repeater sends all of it again.';
  }

  @override
  String get trex_noChannel =>
      'TREX go on private and hashtag channels. Add one to share.';

  @override
  String trex_shareWaypointsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The last $count waypoints don\'t fit, so they aren\'t sent.',
      one: 'The last waypoint doesn\'t fit, so it isn\'t sent.',
    );
    return '$_temp0';
  }

  @override
  String get trex_notConnected => 'Connect a radio to share';

  @override
  String get trex_radioTooOld =>
      'This radio\'s firmware is too old to share a TREX. It needs 1.15 or newer.';

  @override
  String trex_sendingPacket(int packet, int packets) {
    return 'Packet $packet of $packets';
  }

  @override
  String get trex_notSent => 'Not sent';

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
    return 'From $name';
  }

  @override
  String get trex_saved => 'Saved';

  @override
  String get trex_cantRead => 'This TREX can\'t be read';

  @override
  String get trex_waitTitle => 'Wait to share';

  @override
  String trex_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Wait $minutes minutes',
      one: 'Wait a minute',
    );
    return '$_temp0: on MeshCore frequencies, photos and TREX sent through repeaters share the air.';
  }

  @override
  String trex_incoming(String name, int have, int count) {
    return 'TREX from $name: $have of $count';
  }

  @override
  String trex_aheadOfYou(String distance) {
    return '$distance ahead of you on the TREX';
  }

  @override
  String trex_behindYou(String distance) {
    return '$distance behind you on the TREX';
  }

  @override
  String get trex_withYou => 'With you on the TREX';

  @override
  String get trex_gpsOff => 'Your radio\'s GPS is off, so there\'s no progress';

  @override
  String get trex_notConnectedFollow => 'Connect your radio to follow';

  @override
  String trex_notConnectedLastKnown(String time) {
    return 'Radio not connected · last known $time';
  }

  @override
  String trex_lastKnown(String time) {
    return 'Last known $time';
  }

  @override
  String trex_toGo(String distance) {
    return '$distance to go';
  }

  @override
  String trex_doneSoFar(String distance) {
    return '$distance done';
  }

  @override
  String trex_nextAt(String distance, String name) {
    return '$distance to $name';
  }

  @override
  String trex_itsTo(String direction) {
    return 'It\'s to the $direction';
  }

  @override
  String trex_offTrexAlertWay(String distance, String name, String direction) {
    return 'Off TREX: $distance from $name. It\'s to the $direction.';
  }

  @override
  String trex_stoppedFollowing(String name) {
    return 'Stopped following $name';
  }

  @override
  String trex_followingOtherWay(String name) {
    return 'Following $name the other way';
  }

  @override
  String trex_followingName(String name) {
    return 'Following $name';
  }

  @override
  String get trex_whatIs =>
      'TRAX are the tracks behind you. TREX are the routes ahead of you.';

  @override
  String get trexGuide_title => 'How TREX works';

  @override
  String get trexGuide_lead =>
      'TRAX are the tracks behind people. TREX are the routes they follow: a line on the map, its waypoints and its heights.';

  @override
  String get trexGuide_getTitle => 'Get one';

  @override
  String get trexGuide_get =>
      'Import GPX files or a zip of them, save your TRAX track, build one stop by stop with New TREX, or save one a friend shared in a chat.';

  @override
  String get trexGuide_followTitle => 'Follow it';

  @override
  String get trexGuide_follow =>
      'Tap a TREX, then Follow. The bar over the map shows how far is left and the next waypoint. Follow from the end to go the other way.';

  @override
  String get trexGuide_offTitle => 'Off the TREX';

  @override
  String trexGuide_off(String distance) {
    return 'More than $distance off it for 30 s, your phone warns you and says which way it is. It goes by your radio\'s GPS: with GPS off or an old position, the bar says so and doesn\'t warn.';
  }

  @override
  String get trexGuide_straightTitle => 'Dashed stretches';

  @override
  String get trexGuide_straight =>
      'A dashed stretch runs straight, off paths: across a wash, dunes or open ground. Nothing says you can get through there.';

  @override
  String get trexGuide_heightsTitle => 'Heights';

  @override
  String get trexGuide_shareOn =>
      'Share sends a TREX over the radio on a private or hashtag channel, in a few packets, at a photo\'s pace. On a hashtag channel anyone who knows its name can read the route.';

  @override
  String get trexGuide_heights =>
      'The climb and the height profile come from your contours packs, not from the file, so every TREX is measured the same way.';

  @override
  String get trexGuide_shareTitle => 'Share it';

  @override
  String get trexGuide_photosTitle => 'Photos';

  @override
  String get trexGuide_photos =>
      'Add photos to a TREX from its sheet, placed where they were taken. One you take in MeshTrax is kept in your phone\'s photos too. They stay out of backups: Export GPX with photos keeps them with the TREX.';

  @override
  String get trex_sendAgain => 'Send again';

  @override
  String trex_incomingLost(String name, int have, int count) {
    return 'TREX from $name didn\'t all arrive ($have of $count)';
  }

  @override
  String get tray_trex => 'TREX';

  @override
  String get trex_pickToShare => 'Share a TREX';

  @override
  String get trex_openTrex => 'Open the TREX';

  @override
  String trex_waypointAlong(String distance, String name) {
    return '$distance along $name';
  }

  @override
  String get trex_selectAll => 'Select all';

  @override
  String trex_importCouldntRead(String names) {
    return 'Couldn\'t read $names';
  }

  @override
  String get trex_symbolPlace => 'Place';

  @override
  String get trex_symbolFlag => 'Flag';

  @override
  String get trex_symbolCamp => 'Camp';

  @override
  String get trex_symbolWater => 'Water';

  @override
  String get trex_symbolLodge => 'Lodge or hut';

  @override
  String get trex_symbolMine => 'Mine';

  @override
  String get trex_symbolInfo => 'Information';

  @override
  String get trex_colourPurple => 'Purple';

  @override
  String get trex_colourPink => 'Pink';

  @override
  String get trex_colourTeal => 'Teal';

  @override
  String get trex_colourBrown => 'Brown';

  @override
  String get trex_colourOlive => 'Olive';

  @override
  String get trex_colourIndigo => 'Indigo';

  @override
  String get trex_photos => 'Photos';

  @override
  String get trex_addPhoto => 'Add photo';

  @override
  String get trex_photoUntitled => 'Photo';

  @override
  String get trex_openPhoto => 'Open photo';

  @override
  String get trex_takePhoto => 'Take a photo';

  @override
  String get trex_fromPhotos => 'From your photos';

  @override
  String get trex_placePhotoTitle => 'Where was it taken?';

  @override
  String get trex_placeTaken => 'From the photo';

  @override
  String get trex_placeHere => 'Where I am';

  @override
  String get trex_placeOnMap => 'Pick on the map';

  @override
  String trex_alongTrex(String distance) {
    return '$distance along the TREX';
  }

  @override
  String get trex_photoCaption => 'Caption';

  @override
  String get trex_add => 'Add';

  @override
  String get trex_next => 'Next';

  @override
  String get trex_photoBackupHint =>
      'Photos stay out of backups: Export GPX with photos keeps them.';

  @override
  String trex_photoAddedOn(String date) {
    return 'Added $date';
  }

  @override
  String trex_photoLabel(String name, String distance) {
    return '$name, $distance along';
  }

  @override
  String get trex_photoAdded => 'Photo added';

  @override
  String get trex_photoAddedSaved =>
      'Photo added, and kept in your phone\'s photos';

  @override
  String get trex_photoNotKept => 'The photo couldn\'t be kept';

  @override
  String get trex_photoMissing => 'Photo not on this phone';

  @override
  String get trex_photoMissingHint =>
      'Photos stay out of backups. Export GPX with photos keeps them.';

  @override
  String get trex_photoBringBack =>
      'Import the zip from Export GPX with photos to bring it back.';

  @override
  String get trex_coverSet => 'Use as cover';

  @override
  String get trex_coverIs => 'Cover photo';

  @override
  String get trex_movePhoto => 'Move';

  @override
  String get trex_deletePhotoTitle => 'Delete this photo?';

  @override
  String get trex_deletePhotoBody =>
      'It comes off the TREX and off this phone.';

  @override
  String get trex_placePickHint => 'Tap the map where the photo was taken.';

  @override
  String get trex_placeHereButton => 'Place here';

  @override
  String get trex_exportGpxOnly => 'GPX only';

  @override
  String get trex_exportWithPhotos => 'GPX with photos';

  @override
  String trex_photoAt(String distance, String name, String time) {
    return '$distance along $name · added $time';
  }

  @override
  String channelRegion_observers(String region) {
    return 'Check with observers in $region';
  }

  @override
  String get channelRegion_observersOn =>
      'Asks observers whether each send here was heard';

  @override
  String get channelRegion_observersOff =>
      'No observer checks here, and no extra send after only one repeater';

  @override
  String channelRegion_observersQuiet(int count, String when) {
    return 'No observer heard the last $count sends here. Trying again $when';
  }

  @override
  String get appSettings_youTubeThumbnails => 'YouTube thumbnails';

  @override
  String get appSettings_youTubeThumbnailsSubtitle =>
      'Show a picture for YouTube links in chats, fetched from YouTube';

  @override
  String get appSettings_autoPlayGifs => 'Auto-play GIFs';

  @override
  String get appSettings_autoPlayGifsSubtitle =>
      'Off: a GIF shows its first picture until you tap it';

  @override
  String get alert_warning => 'Weather warning';

  @override
  String get alert_watch => 'Weather watch';

  @override
  String get alert_advisory => 'Weather advisory';

  @override
  String get alert_statement => 'Weather statement';

  @override
  String get alert_general => 'Alert';

  @override
  String alert_updated(String time) {
    return 'Updated $time';
  }

  @override
  String alert_cancelledAt(String time) {
    return 'Cancelled $time';
  }

  @override
  String alert_cancelNotVerified(String name) {
    return 'Cancel from $name, not verified';
  }

  @override
  String alert_updateNotVerified(String name) {
    return 'Update from $name, not verified';
  }

  @override
  String get alert_test => 'Test';

  @override
  String alert_relayedFrom(String source) {
    return 'From $source · relayed';
  }

  @override
  String get alert_relayed => 'Relayed alert';

  @override
  String get weather_report => 'Weather';

  @override
  String weather_forecast(String period) {
    return 'Forecast · $period';
  }

  @override
  String weather_sky(String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': 'clear',
      'sunny': 'sunny',
      'fair': 'fair',
      'partly': 'partly cloudy',
      'cloudy': 'cloudy',
      'overcast': 'overcast',
      'fog': 'fog',
      'frz_fog': 'freezing fog',
      'mist': 'mist',
      'haze': 'haze',
      'smoke': 'smoke',
      'dust': 'dust',
      'sand': 'sand',
      'ash': 'ash',
      'drizzle': 'drizzle',
      'rain': 'rain',
      'showers': 'showers',
      'tstorm': 'thunderstorm',
      'snow': 'snow',
      'blsnow': 'blowing snow',
      'sleet': 'sleet',
      'frz_rain': 'freezing rain',
      'hail': 'hail',
      'wind': 'wind',
      'funnel': 'funnel cloud',
      'other': '$sky',
    });
    return '$_temp0';
  }

  @override
  String weather_light(String sky) {
    return 'light $sky';
  }

  @override
  String weather_heavy(String sky) {
    return 'heavy $sky';
  }

  @override
  String get weather_skyLabel => 'Sky';

  @override
  String get weather_temperature => 'Temperature';

  @override
  String weather_feelsLike(String value) {
    return 'Feels like $value';
  }

  @override
  String weather_dewPoint(String value) {
    return 'Dew point $value';
  }

  @override
  String weather_high(String value) {
    return 'High $value';
  }

  @override
  String weather_low(String value) {
    return 'Low $value';
  }

  @override
  String weather_sea(String value) {
    return 'Sea $value';
  }

  @override
  String get weather_humidity => 'Humidity';

  @override
  String get weather_wind => 'Wind';

  @override
  String weather_gusts(String speed) {
    return 'gusts $speed';
  }

  @override
  String get weather_pressure => 'Pressure';

  @override
  String get weather_visibility => 'Visibility';

  @override
  String get weather_cloud => 'Cloud cover';

  @override
  String get weather_rain => 'Rain';

  @override
  String get weather_snow => 'Snow';

  @override
  String get weather_rainChance => 'Chance of rain or snow';

  @override
  String get weather_uv => 'UV index';

  @override
  String get weather_airQuality => 'Air quality';

  @override
  String get weather_lightning => 'Nearest lightning in the last 15 minutes';

  @override
  String get weather_waves => 'Waves';

  @override
  String get weather_tide => 'Tide';

  @override
  String get weather_river => 'River stage / flood stage';

  @override
  String get weather_space => 'Space weather';

  @override
  String get weather_sun => 'Sunrise and sunset';

  @override
  String get weather_station => 'Station';

  @override
  String get weather_alertInForce => 'Alert in force';

  @override
  String get tray_voice => 'Voice note';

  @override
  String get voice_settingsTitle => 'Voice notes';

  @override
  String voice_enableHint(String size) {
    return 'Record, send and play voice notes over the radio. Needs the $size voice model on this phone.';
  }

  @override
  String get voice_modelTitle => 'Voice model';

  @override
  String voice_modelNeeded(String size) {
    return 'Needed to record and play voice notes: $size';
  }

  @override
  String get voice_downloadModel => 'Download voice model';

  @override
  String get voice_deleteModel => 'Delete voice model';

  @override
  String get voice_deleteModelTitle => 'Delete the voice model?';

  @override
  String voice_deleteModelBody(String size) {
    return 'Voice notes can\'t be recorded or played until it\'s downloaded again ($size).';
  }

  @override
  String voice_downloadName(int index, int count) {
    return 'Voice model ($index of $count)';
  }

  @override
  String voice_downloadLicenceName(int index, int count) {
    return 'Voice model licence ($index of $count)';
  }

  @override
  String voice_licencesLink(String credit) {
    return '$credit · Licences';
  }

  @override
  String get voice_licencesTitle => 'Voice model licences';

  @override
  String get voice_licencesIntro =>
      'Voice notes are coded with Kyutai\'s Mimi (CC BY 4.0) and cleared of background noise with Xiph\'s RNNoise (BSD-3-Clause). These are the notices and licences that come with them.';

  @override
  String get voice_licencesMissing =>
      'The licence texts download with the voice model.';

  @override
  String get voice_noiseFilter => 'Noise filter';

  @override
  String get voice_noiseFilterHint =>
      'Takes out background noise before a note is sent';

  @override
  String get voice_quality => 'Sound quality';

  @override
  String get voice_qualityLow => 'Low';

  @override
  String get voice_qualityMedium => 'Medium';

  @override
  String get voice_qualityHigh => 'High';

  @override
  String get voice_qualityDrops => 'A longer note drops lower to fit';

  @override
  String voice_qualityPerPacket(String seconds) {
    return 'About $seconds s of speech in each packet';
  }

  @override
  String get voice_title => 'Voice note';

  @override
  String get voice_cantRead => 'This voice note can\'t be read';

  @override
  String get voice_newer => 'This voice note needs a newer MeshTrax';

  @override
  String get voice_playOnPhone => 'Play it on your phone';

  @override
  String get voice_getVoice => 'Get voice notes';

  @override
  String voice_getVoiceHint(String size) {
    return 'To play it, this phone needs the voice model: $size.';
  }

  @override
  String get voice_offHint => 'Voice notes are off on this phone.';

  @override
  String get voice_getVoiceTitle => 'Get voice notes?';

  @override
  String voice_getVoiceBody(String size) {
    return 'MeshTrax downloads the voice model, $size, so it can record and play voice notes. Keep MeshTrax open until it finishes; it also shows in App settings, Messaging, Voice notes.';
  }

  @override
  String get voice_play => 'Play';

  @override
  String get voice_stop => 'Stop';

  @override
  String get voice_preparing => 'Getting it ready…';

  @override
  String voice_partial(int have, int count) {
    return '$have of $count packets';
  }

  @override
  String get voice_noMemory =>
      'Not enough free memory. Close other apps and try again.';

  @override
  String get voice_playFailed => 'It couldn\'t be played';

  @override
  String voice_incoming(String name, int have, int count) {
    return 'Voice note from $name: $have of $count';
  }

  @override
  String voice_incomingLost(String name, int have, int count) {
    return 'Voice note from $name didn\'t all arrive ($have of $count)';
  }

  @override
  String get voice_playWhatCame => 'Play what came';

  @override
  String get voice_notConnected => 'Connect a radio to send a voice note';

  @override
  String get voice_radioTooOld =>
      'This radio\'s firmware is too old to send voice notes. It needs 1.15 or newer.';

  @override
  String get voice_waitTitle => 'Wait to send';

  @override
  String voice_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Wait $minutes minutes',
      one: 'Wait a minute',
    );
    return '$_temp0: on MeshCore frequencies, photos, TREX and voice notes sent through repeaters share the air.';
  }

  @override
  String get voice_starting => 'Getting ready…';

  @override
  String get voice_recording => 'Recording';

  @override
  String voice_recorded(String speech, String left) {
    return '$speech · about $left left';
  }

  @override
  String get voice_recordHint =>
      'Pauses are shortened. It stops by itself when the note is full.';

  @override
  String get voice_finishing => 'Finishing…';

  @override
  String get voice_full => 'The note is full';

  @override
  String voice_droppedTo(String quality) {
    return '$quality quality, so it fits';
  }

  @override
  String voice_ready(String length, int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets packets',
      one: '1 packet',
    );
    return '$length in $_temp0 + repair';
  }

  @override
  String voice_waitAfter(int minutes) {
    return 'Then photos, TREX and voice notes through repeaters wait $minutes min';
  }

  @override
  String voice_openChannel(String channel) {
    return '$channel is open: anyone who joins it can hear this.';
  }

  @override
  String get voice_send => 'Send';

  @override
  String get voice_listen => 'Listen';

  @override
  String get voice_again => 'Record again';

  @override
  String get voice_nothingHeard => 'No speech was heard';

  @override
  String get voice_noMicrophone =>
      'MeshTrax may not use the microphone. Allow it in the phone\'s settings.';

  @override
  String get voice_failed => 'The recording stopped';

  @override
  String get repair_settingsTitle => 'Help others get the rest';

  @override
  String get repair_settingsHint =>
      'When someone is missing part of a photo, voice note or TREX you got, your phone can send it to them. The phone closest to them goes first.';

  @override
  String get repair_offerTitle => 'Help others get the rest?';

  @override
  String repair_offerBody(String channel) {
    return 'Photos, voice notes and TREX travel over the mesh in small pieces. Sometimes a piece gets lost, and the person missing it taps Ask for the rest.\n\nSomeone on $channel just asked, and your phone has the pieces they\'re missing.\n\nTurn this on and your phone can send those pieces for them. The phone closest to them goes first, so usually only one phone sends.\n\nIt uses a little of your radio\'s time now and then. You can change this any time in Settings.';
  }

  @override
  String get repair_notNow => 'Not now';

  @override
  String get repair_turnOn => 'Turn on';

  @override
  String keyClash_strip(int count) {
    return '$count contacts on the radio share a key start';
  }

  @override
  String get keyClash_title => 'Key clash on the radio';

  @override
  String get keyClash_risk =>
      'Standard DMs may go to the wrong one or show in the wrong chat';

  @override
  String keyClash_messaged(String when) {
    return 'Messaged $when';
  }

  @override
  String get keyClash_neverMessaged => 'Never messaged';

  @override
  String get keyClash_removeOthers => 'Remove the others from the radio';

  @override
  String keyClash_removeConfirm(String names) {
    return 'Remove $names from the radio? Your chats with them are deleted too.';
  }

  @override
  String keyClash_with(String names) {
    return 'Key clash with $names';
  }

  @override
  String get gif_cantLoad => 'Can\'t load GIF\nTap to retry';

  @override
  String get gif_tapToLoad => 'Tap to load GIF';

  @override
  String get contacts_clockCorrected =>
      'Sender\'s clock is wrong — showing time received';

  @override
  String get appSettings_privacy => 'Privacy';

  @override
  String get appSettings_termsOfUse => 'Terms of Use';

  @override
  String get appSettings_noBlocked =>
      'No blocked users. Long-press a message to block or report a sender.';

  @override
  String get appSettings_blockedContact => 'Blocked contact';

  @override
  String get appSettings_blockedChannelSender => 'Blocked channel sender';

  @override
  String get appSettings_unblock => 'Unblock';

  @override
  String get appSettings_connection => 'Connection';

  @override
  String get appSettings_autoConnect => 'Auto-connect on startup';

  @override
  String get appSettings_autoConnectSubtitle =>
      'Automatically connect to the last Bluetooth device when the app opens. Disconnect from the menu to choose a different device.';

  @override
  String get appSettings_autoFavorite => 'Auto set as favorite on chat';

  @override
  String get appSettings_autoFavoriteSubtitle =>
      'Automatically mark a contact as a favorite when starting a chat. The hardware will possibly overwrite a contact that is not a favorite, so it is recommended to keep this enabled.';

  @override
  String get appSettings_autoFavoriteOn => 'Auto-favorite enabled';

  @override
  String get appSettings_autoFavoriteOff => 'Auto-favorite disabled';

  @override
  String get appSettings_inlineGifs => 'Inline GIFs';

  @override
  String get appSettings_inlineGifsSubtitle =>
      'Render Giphy links as animated GIFs in chat';

  @override
  String get appSettings_gifsAsLinks => 'Send GIFs as links';

  @override
  String get appSettings_gifsAsLinksSubtitle =>
      'Sends a Giphy https link instead of a g: code. People on apps that can\'t decode g: codes can tap the link to see the GIF.';

  @override
  String get signal_wait => 'Wait';

  @override
  String notification_reacted(String emoji) {
    return 'Reacted $emoji';
  }

  @override
  String get notification_sentGif => 'Sent a GIF';

  @override
  String get notification_sentDrawing => 'Sent a drawing';

  @override
  String get background_title => 'MeshTrax running';

  @override
  String get background_text => 'Keeping radio connected';

  @override
  String get background_channelName => 'MeshTrax Background';

  @override
  String get background_channelDescription =>
      'Keeps MeshTrax running in the background.';

  @override
  String get discoveredContacts_deleteSubtitle =>
      'Remove discovered contacts from this device.';

  @override
  String get discoveredContacts_includeRepeaters => 'Include Repeaters';

  @override
  String discoveredContacts_olderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Older than $days days',
      one: 'Older than 1 day',
    );
    return '$_temp0';
  }

  @override
  String discoveredContacts_deletedOlderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Deleted discovered contacts older than $days days.',
      one: 'Deleted discovered contacts older than 1 day.',
    );
    return '$_temp0';
  }

  @override
  String get discoveredContacts_all => 'All Discovered Contacts';

  @override
  String get discoveredContacts_deletedAll =>
      'Deleted all discovered contacts.';

  @override
  String repeater_settingsFailedCount(int failed, int total, String first) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed of $total failed: $first',
      one: '1 of $total failed: $first',
    );
    return '$_temp0';
  }

  @override
  String chat_retryingCount(int attempt, int max) {
    return 'Retrying ($attempt/$max)';
  }

  @override
  String chat_via(String path) {
    return 'via $path';
  }

  @override
  String chat_unknownAuthor(String id) {
    return 'Unknown [$id]';
  }

  @override
  String get map_publicKeyPrefixHint => 'e.g. ab12';

  @override
  String get common_unknown => 'Unknown';

  @override
  String get backup_abortedNotConnected =>
      'Backup aborted: the radio is not connected';

  @override
  String backup_abortedTimeout(String step) {
    return 'Backup aborted: $step did not finish in time';
  }

  @override
  String get backup_stepChannelSync => 'channel sync';

  @override
  String get backup_stepContactSync => 'contact sync';

  @override
  String get backup_stepFullContactSync => 'full contact sync';

  @override
  String get restore_identityNotAccepted =>
      'Radio identity key was not accepted';

  @override
  String restore_notAccepted(String what) {
    return '$what was not accepted';
  }

  @override
  String restore_commandNotAccepted(String command) {
    return '\"$command\" was not accepted';
  }

  @override
  String restore_commandNoReply(String command) {
    return '\"$command\" got no reply';
  }

  @override
  String restore_channelNotAccepted(String name) {
    return 'Channel \"$name\" was not accepted';
  }

  @override
  String restore_channelSlotNotAccepted(int slot) {
    return 'Channel slot $slot was not accepted';
  }

  @override
  String restore_channelSlotNotCleared(int slot) {
    return 'Channel slot $slot was not cleared';
  }

  @override
  String restore_contactNotAccepted(String name) {
    return 'Contact \"$name\" was not accepted';
  }

  @override
  String get restore_identityNotConfirmed =>
      'Radio did not confirm the restored identity in time';

  @override
  String get restore_contactsStillSyncing =>
      'Contact list was still syncing back when the restore finished';

  @override
  String channelHealth_noName(int slot) {
    return 'Slot $slot is keyed but has no name.';
  }

  @override
  String channelHealth_duplicate(String slots, String name) {
    return 'Duplicate channel: slots $slots share the same key ($name). Delete the extra slot.';
  }

  @override
  String channelHealth_sharedHash(String names) {
    return 'Channels $names share an on-air hash — delivery still works, but expect slower decode and identical-looking traffic to sniffers.';
  }

  @override
  String get restore_whyNotInBackup => 'not in the backup';

  @override
  String get restore_whyUnsupported =>
      'not supported by this radio\'s firmware';

  @override
  String get restore_whyOnOffOnly =>
      'this radio can only turn it on or off, and the backup allows some types but not others';

  @override
  String get restore_whyNoWifi => 'this radio has no WiFi';

  @override
  String restore_settingNote(String what, String why) {
    return '$what ($why)';
  }

  @override
  String get restore_repeatTurnedOff =>
      'Client repeat was turned off: the backed-up frequency is not allowed for repeating';

  @override
  String get restore_wifiPasswordNote =>
      'WiFi password (backups never keep it: enter it in WiFi settings, then restart the radio)';

  @override
  String get restore_labelRadioSettings => 'Radio settings';

  @override
  String get restore_labelTxPower => 'Transmit power';

  @override
  String get restore_labelPathHashSize => 'Path hash size';

  @override
  String get restore_labelTelemetryAdvert => 'Telemetry and advert settings';

  @override
  String get restore_labelAutoAddSettings => 'Contact auto-add settings';

  @override
  String get restore_labelFloodScope => 'Default flood scope';

  @override
  String get restore_labelTuning => 'Tuning settings';

  @override
  String restore_labelSetting(String key) {
    return 'Setting $key';
  }

  @override
  String get restore_labelClientRepeat => 'Client repeat';

  @override
  String get restore_labelTelemetrySharing => 'Telemetry sharing';

  @override
  String get restore_labelAutoAdd => 'Contact auto-add';

  @override
  String get restore_labelAutoAddHops => 'Auto-add hop limit';

  @override
  String restore_labelRadioSettingsNamed(String names) {
    return 'Radio settings $names';
  }

  @override
  String get restore_labelCliSettings => 'Command-line settings';

  @override
  String get restore_labelWifi => 'WiFi';

  @override
  String get backup_notSavedTelemetry => 'telemetry sharing';

  @override
  String get backup_notSavedAdvertLocation => 'location in adverts';

  @override
  String get backup_notSavedMultiAcks => 'multiple acks';

  @override
  String get backup_notSavedAutoAdd => 'contact auto-add';

  @override
  String get backup_notSavedAutoAddHops => 'auto-add hop limit';

  @override
  String get backup_notSavedClientRepeat => 'client repeat';

  @override
  String get backup_notSavedPathHash => 'path hash size';

  @override
  String get backup_notSavedFloodScope => 'default flood scope';

  @override
  String get backup_notSavedTuning => 'tuning';

  @override
  String get backup_notSavedCli => 'command-line settings';

  @override
  String get settings_infoFirmwareVersion => 'Firmware Version';

  @override
  String get settings_infoProtocolVersion => 'Protocol Version';

  @override
  String get settings_infoTransportType => 'Transport Type';

  @override
  String get settings_infoCurrentTxPower => 'Current TX Power';

  @override
  String get settings_infoMaxTxPower => 'Max TX Power';

  @override
  String get settings_infoFrequency => 'Frequency';

  @override
  String get settings_infoSpreadingFactor => 'Spreading Factor (SF)';

  @override
  String get settings_infoCodingRate => 'Coding Rate (CR)';

  @override
  String get settings_pathHashSize => 'Path Hash Size';

  @override
  String get settings_pathHashSizeSubtitle =>
      'Configure the path hash size (1-2 bytes)';

  @override
  String get settings_forgetRoutes => 'Forget all routes';

  @override
  String get settings_forgetRoutesSubtitle =>
      'Relearn every route at the current path hash size. The next message to each contact floods once.';

  @override
  String get settings_purgeContacts => 'Purge Contacts';

  @override
  String get settings_purgeContactsSubtitle =>
      'Remove non-favorite contacts from device';

  @override
  String get settings_backUp => 'Back up this radio';

  @override
  String get settings_backUpSubtitle =>
      'Save the radio\'s identity, settings, channels, contacts, and app settings to a file';

  @override
  String get settings_restore => 'Restore this radio';

  @override
  String get settings_restoreSubtitle => 'Set up the radio from a backup file';

  @override
  String get settings_noLearnedRoutes => 'The radio holds no learned routes.';

  @override
  String settings_forgetRoutesConfirm(int routes, int bytes) {
    String _temp0 = intl.Intl.pluralLogic(
      routes,
      locale: localeName,
      other: 'The radio keeps $routes learned routes',
      one: 'The radio keeps 1 learned route',
    );
    String _temp1 = intl.Intl.pluralLogic(
      bytes,
      locale: localeName,
      other: '$bytes bytes',
      one: '1 byte',
    );
    return '$_temp0, each at the hash size it was learned with. Forgetting them makes the next message to each contact flood once and relearn the route at $_temp1.';
  }

  @override
  String get settings_forget => 'Forget';

  @override
  String get settings_forgettingRoutes => 'Forgetting routes…';

  @override
  String settings_forgotRoutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Forgot $count routes.',
      one: 'Forgot 1 route.',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeHelp =>
      'Select the number of bytes per hop. Larger hashes reduce collisions but decrease the maximum hop count (1 byte ≈ 64 hops, 2 bytes ≈ 32 hops).';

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
  String get settings_pathHashSizeUpdated => 'Path hash size updated.';

  @override
  String get settings_purgeContactsConfirm =>
      'This will remove contacts from the device memory. This cannot be undone unless you have a backup.';

  @override
  String get settings_purgeIncludeFavorites => 'Include Favorites';

  @override
  String get settings_purgeIncludeFavoritesSubtitle =>
      'If checked, even starred contacts will be removed.';

  @override
  String get settings_purge => 'Purge';

  @override
  String get settings_backUpConfirmTitle => 'Back up this radio?';

  @override
  String get settings_backUpConfirm =>
      'The backup saves the radio\'s identity, name, radio settings, channels, contacts, and this app\'s settings.\n\nThe file contains the radio\'s private key, channel keys, and saved repeater passwords. Anyone with the file can read your messages and send as this radio, so store it somewhere safe.\n\nOnly settings this radio\'s firmware reports are saved. Settings that only exist on the radio\'s own screen (such as the buzzer) are not included.';

  @override
  String get settings_backUpAction => 'Back up';

  @override
  String get settings_backupReadingSettings => 'Reading radio settings...';

  @override
  String get settings_backingUp => 'Backing up';

  @override
  String settings_backupReadingContact(int done, int total) {
    return 'Reading contact $done of $total...';
  }

  @override
  String settings_backupFailed(String error) {
    return 'Backup failed: $error';
  }

  @override
  String settings_backupSavedTo(String path) {
    return 'Backup saved to: $path';
  }

  @override
  String get settings_backupUnknownFirmware => 'unknown version';

  @override
  String get settings_backupSavedNoKey => 'Backup saved without identity key';

  @override
  String get settings_backupSaved => 'Backup saved';

  @override
  String get settings_backupNoKeyExplained =>
      'This radio\'s firmware does not allow exporting its identity key. Restoring this backup will set up a radio with a new identity, and your contacts will need to hear from it before they can message it.';

  @override
  String settings_backupNotSaved(String firmware, String settings) {
    return 'This radio\'s firmware ($firmware) does not report these settings, so they were not saved: $settings. Restoring this backup leaves them as they are on the radio.';
  }

  @override
  String get settings_backupParseFailed =>
      'Failed to parse backup data. Ensure it is a valid MeshTrax backup file.';

  @override
  String settings_restoringContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restoring $count contacts...',
      one: 'Restoring 1 contact...',
    );
    return '$_temp0';
  }

  @override
  String get settings_contactsRestored => 'Contacts restored successfully.';

  @override
  String get settings_restoreConfirmTitle => 'Restore this radio?';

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
      other: '$channels channels',
      one: '1 channel',
    );
    return 'Backup of \"$name\", with $_temp0 and $_temp1.';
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
      other: '$channels channels',
      one: '1 channel',
    );
    return 'Backup of \"$name\", made $made, with $_temp0 and $_temp1.';
  }

  @override
  String get settings_restoreReplaces =>
      'This replaces everything on the connected radio — its identity, name, radio settings, channels, and contacts. This can\'t be undone.';

  @override
  String get settings_restoreReplacesOrApp =>
      'This replaces everything on the connected radio — its identity, name, radio settings, channels, and contacts. You can also overwrite this app\'s settings with the ones in the backup. This can\'t be undone.';

  @override
  String get settings_restoreNoIdentity =>
      'This backup has no identity key, so the radio keeps its current identity.';

  @override
  String settings_restoreNewerFirmware(String backup, String radio) {
    return 'The backup came from a radio with newer firmware ($backup) than this one ($radio). Settings this radio does not have are left as they are.';
  }

  @override
  String get settings_restoreRadioOnly => 'Radio only';

  @override
  String get settings_restoreRadioAndApp => 'Radio + app settings';

  @override
  String get settings_restoreAction => 'Restore';

  @override
  String get settings_restoreStarting => 'Starting...';

  @override
  String get settings_restoring => 'Restoring';

  @override
  String get settings_restoreStepIdentity => 'Restoring identity...';

  @override
  String settings_restoreStepSettings(int done, int total) {
    return 'Writing settings ($done of $total)...';
  }

  @override
  String settings_restoreStepChannels(int done, int total) {
    return 'Writing channels ($done of $total)...';
  }

  @override
  String settings_restoreStepRemoveContacts(int done, int total) {
    return 'Removing contacts not in the backup ($done of $total)...';
  }

  @override
  String settings_restoreStepContacts(int done, int total) {
    return 'Writing contacts ($done of $total)...';
  }

  @override
  String get settings_restoreStepResync => 'Re-reading the radio...';

  @override
  String settings_restoreFailed(String error) {
    return 'Restore failed: $error';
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
      other: '$channels channels',
      one: '1 channel',
    );
    return '$_temp0 and $_temp1 restored.';
  }

  @override
  String get settings_restoreIdentityRestored =>
      'The radio now uses the backed-up identity. If the original radio is still set up, keep only one of them powered on.';

  @override
  String get settings_restoreIdentityUnsupported =>
      'This radio\'s firmware does not allow importing an identity key, so it keeps its own identity.';

  @override
  String get settings_restoreIdentityMissing =>
      'The backup has no identity key, so the radio keeps its own identity.';

  @override
  String settings_restoreContactsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count contacts that were not in the backup were removed from the radio.',
      one: '1 contact that was not in the backup was removed from the radio.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreChannelsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count channels did not fit on this radio and were skipped.',
      one: '1 channel did not fit on this radio and was skipped.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreProblems(String list) {
    return 'Problems:\n$list';
  }

  @override
  String settings_restoreLeftUnchanged(String list) {
    return 'Left unchanged:\n$list';
  }

  @override
  String get settings_restoreRestartApp =>
      'Restart the app to apply all restored app settings.';

  @override
  String get settings_restoreFinishedWithProblems =>
      'Restore finished with problems';

  @override
  String get settings_restoreComplete => 'Restore complete';

  @override
  String get settings_restoreRestartRadio => 'Restart radio';

  @override
  String get settings_restoreDone => 'Done';

  @override
  String get nearby_listening => 'Listening...';

  @override
  String get nearby_repeater => 'Repeater';

  @override
  String get nearby_up => '↑ Up';

  @override
  String get nearby_down => '↓ Down';

  @override
  String get nearby_waiting => 'Waiting for answers...';

  @override
  String get nearby_noneHeard => 'No repeaters heard yet.';

  @override
  String get nearby_asking => 'Asking the repeaters that can hear you...';

  @override
  String nearby_answeredSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeaters answered so far...',
      one: '1 repeater answered so far...',
    );
    return '$_temp0';
  }

  @override
  String get nearby_tapDiscover =>
      'Tap Discover to ask which repeaters can hear you right now.';

  @override
  String nearby_noAnswer(String ago) {
    return 'No repeater answered ($ago ago). Repeaters answer at most 4 times every 2 minutes, so try again shortly.';
  }

  @override
  String nearby_answeredAgo(int count, String ago) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeaters answered ($ago ago)',
      one: '1 repeater answered ($ago ago)',
    );
    return '$_temp0';
  }

  @override
  String nearby_rowAnswered(String ago) {
    return 'answered $ago ago';
  }

  @override
  String nearby_rowHeard(String ago) {
    return 'heard $ago ago';
  }

  @override
  String nearby_shareCode(int count, String code) {
    return '$count share $code';
  }

  @override
  String nearby_nearest(String distance) {
    return 'nearest $distance';
  }

  @override
  String get nearby_noPosition => 'no position';

  @override
  String get nearby_notInContacts => 'Not in contacts';

  @override
  String nearby_ambiguous(int count) {
    return '$count contacts share this code — cannot tell which';
  }

  @override
  String get nearby_codeOnly => 'Only its code is known — Discover to log in';

  @override
  String contacts_autoAdded(String name) {
    return '$name automatically added to contacts.';
  }

  @override
  String contacts_couldNotSave(String name) {
    return 'Could not save $name to contacts.';
  }

  @override
  String get qr_cameraNotSupported =>
      'Camera not supported.\nUse the gallery button.';

  @override
  String get qr_cameraPermissionDenied =>
      'Camera permission denied.\nPlease enable camera access in settings.';

  @override
  String get qr_cameraUnsupportedDevice =>
      'Camera not supported on this device.';

  @override
  String qr_cameraFailed(String details) {
    return 'Failed to start camera.\n$details';
  }

  @override
  String get map_failedToLoad => 'The map could not be loaded.';

  @override
  String get offlineMaps_startFailed => 'Could not start the download';

  @override
  String get offlineMaps_restartFailed => 'Could not restart the download';

  @override
  String get offlineMaps_installFailed => 'Could not install the map';

  @override
  String get offlineMaps_copyDriveRemoved => 'The drive was removed';

  @override
  String get terms_title => 'Community Guidelines';

  @override
  String get terms_body =>
      'MeshTrax lets you exchange messages over a decentralized LoRa mesh. By continuing you agree to our Terms of Use:\n\n• No objectionable, abusive, harassing, or illegal content.\n• There is zero tolerance for such content and behavior.\n• You can report content and block users from any message.\n\nContent travels peer-to-peer; the developer does not host or control it, but will act on reports. You can review the full Terms in Settings → Privacy.';

  @override
  String get terms_decline => 'Decline';

  @override
  String get terms_agree => 'Agree';

  @override
  String get report_noEmailApp => 'No email app available to send the report.';

  @override
  String get offlineMaps_fileMissing => 'The downloaded file is missing';

  @override
  String get offlineMaps_checkFailed => 'The file did not pass its check';

  @override
  String get offlineMaps_notOnDrive => 'The file is not on the drive';

  @override
  String get offlineMaps_copyFailed => 'Could not copy from the drive';

  @override
  String get offlineMaps_couldNotCheck => 'Could not check the downloaded file';

  @override
  String get offlineMaps_noConnection => 'No connection to the server';

  @override
  String get offlineMaps_storageOrNetworkError => 'Storage or network error';

  @override
  String get offlineMaps_badAddress => 'Invalid download address';

  @override
  String get offlineMaps_resumeFailed =>
      'Could not continue the download where it stopped';

  @override
  String get offlineMaps_unknownError => 'Unknown error';

  @override
  String get offlineMaps_fileInstallFailed =>
      'Could not install the downloaded file';

  @override
  String get healthRule_radioNameTitle => 'Radio still has its default name';

  @override
  String get healthRule_radioNameWhy =>
      'Your radio is still using its default name, a string of letters and numbers, so people can\'t tell who you are.';

  @override
  String get healthRule_radioFrequencyTitle =>
      'Radio is not on a regional preset';

  @override
  String get healthRule_radioFrequencyWhy =>
      'The radio\'s settings do not match any regional preset in the app. If your local mesh uses a preset, you may not hear it or be heard by it.';

  @override
  String get healthRule_radioFactorySettingsTitle =>
      'Radio is still on its factory frequency';

  @override
  String get healthRule_radioFactorySettingsWhy =>
      'Outside the EU, the UK and Switzerland, choose your region\'s preset so you can hear your local mesh and be heard by it. If this already matches your local mesh, tap Don\'t show again.';

  @override
  String get healthRule_radioPositionTitle => 'Radio has no position';

  @override
  String get healthRule_radioGpsTitle => 'GPS is off';

  @override
  String get healthRule_radioGpsFix => 'Turn GPS on.';

  @override
  String get healthRule_radioAutoAddUsersTitle => 'Auto-add users is off';

  @override
  String get healthRule_radioAutoAddUsersWhy =>
      'People you hear are not saved to your radio, and it can only read direct messages from saved contacts. Someone new cannot reach you until you add them.';

  @override
  String get healthRule_radioAutoAddUsersFix => 'Turn on auto-add for users.';

  @override
  String get healthRule_radioAutoAddRepeatersTitle =>
      'Auto-add repeaters is on';

  @override
  String get healthRule_radioAutoAddRepeatersWhy =>
      'Every repeater you hear takes a place in the radio\'s limited contact list, leaving less room for people. The app still lists the ones it hears, so you can add one when you need it.';

  @override
  String get healthRule_radioAutoAddRepeatersFix =>
      'Turn off auto-add for repeaters.';

  @override
  String get healthRule_radioAutoAddRoomsTitle => 'Auto-add room servers is on';

  @override
  String get healthRule_radioAutoAddRoomsWhy =>
      'Every room server you hear takes a place in the radio\'s limited contact list, leaving less room for people. The app still lists the ones it hears, so you can add the ones you use.';

  @override
  String get healthRule_radioAutoAddRoomsFix =>
      'Turn off auto-add for room servers.';

  @override
  String get healthRule_radioAutoAddSensorsTitle => 'Auto-add sensors is on';

  @override
  String get healthRule_radioAutoAddSensorsWhy =>
      'Every sensor you hear takes a place in the radio\'s limited contact list, leaving less room for people. The app still lists the ones it hears, so you can add the ones you use.';

  @override
  String get healthRule_radioAutoAddSensorsFix =>
      'Turn off auto-add for sensors.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestTitle =>
      'Overwrite oldest contact is off';

  @override
  String get healthRule_radioAutoAddOverwriteOldestWhy =>
      'When the contact list is full, new contacts are not saved. This setting makes room by replacing the oldest contact that is not a favorite. A replaced contact leaves your chats once its messages are read, and they are kept. Replying adds it back.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestFix =>
      'Turn on overwrite oldest contact.';

  @override
  String get healthRule_radioClientRepeatTitle =>
      'This radio is repeating other people\'s traffic';

  @override
  String get healthRule_radioClientRepeatWhy =>
      'Client repeat is on. A phone-connected radio that repeats adds noise to the mesh and drains its battery faster.';

  @override
  String get healthRule_radioPathHashWidthTitle =>
      'Radio uses 1-byte repeater codes';

  @override
  String get healthRule_radioPathHashWidthWhy =>
      'Pathfinder cannot learn from 1-byte codes because too many repeaters share the same one, so it will not work properly. Switch to 2-byte codes. Repeaters on firmware older than 1.14 do not forward them.';

  @override
  String get healthRule_radioPathHashWidthFix =>
      'Switch this radio to 2-byte repeater codes.';

  @override
  String healthRule_radioFirmwareTitle(String version) {
    return 'Radio firmware is older than $version';
  }

  @override
  String get healthRule_radioFirmwareWhy =>
      'Newer firmware fixes bugs and adds features this app can use. Updating needs a computer with Chrome or Edge.';

  @override
  String get healthRule_firmwareFlasher => 'Open the firmware flasher';

  @override
  String get healthRule_radioTraxFirmwareTitle =>
      'This radio can\'t relay, so TRAX mode won\'t work';

  @override
  String get healthRule_radioTraxFirmwareWhy =>
      'TRAX mode needs the radio to relay for the group, which takes firmware 1.13 or newer. There\'s no internet in the field to update it, so update before the trip.';

  @override
  String get healthRule_radioClockTitle => 'Radio clock is far off';

  @override
  String get healthRule_radioClockWhy =>
      'The radio puts its own time on its adverts and on when it last heard each contact. When the clock is far off, other radios can show the wrong time for you and may ignore your adverts.';

  @override
  String get healthRule_radioClockFix =>
      'Set the radio\'s clock from this device.';

  @override
  String get healthRule_radioClockAhead =>
      'The radio\'s clock is ahead of this device. The firmware will not wind a clock back, so the app cannot fix this.';

  @override
  String get healthRule_radioContactsFullTitle =>
      'Contact table is nearly full';

  @override
  String get healthRule_radioContactsFullWhy =>
      'When the radio\'s contact list is full, it cannot add anyone new unless it overwrites the oldest contact that is not a favorite.';

  @override
  String get healthRule_radioStorageFullTitle => 'Radio storage is nearly full';

  @override
  String get healthRule_radioStorageFullWhy =>
      'The radio keeps contacts and settings in a small flash store. When it fills, saves can fail.';

  @override
  String get healthRule_radioBatteryLowTitle => 'Radio battery is low';

  @override
  String get healthRule_radioChannelsTitle => 'Channel slots need attention';

  @override
  String get healthRule_radioChannelsWhy =>
      'Two slots share a key, a keyed slot has no name, or two channels look the same on the air. The details are listed below.';

  @override
  String get healthRule_radioSecondAppTitle =>
      'Another app seems to be using this radio';

  @override
  String get healthRule_radioSecondAppWhy =>
      'Messages and settings can get mixed up. Close the other app. This warning stays until you reconnect.';

  @override
  String get healthRule_regionsNoPlainNearbyTitle =>
      'Nearby repeaters only repeat messages in a region';

  @override
  String get healthRule_regionsNoPlainNearbyWhy =>
      'The repeaters that answered your Discover lately don\'t pass on messages without a region, like Public. Put your channels in a region they carry: Settings → Regions lists them.';

  @override
  String get healthRule_regionsChannelNotCarriedTitle =>
      'A channel\'s region isn\'t carried nearby';

  @override
  String get healthRule_regionsChannelNotCarriedWhy =>
      'No repeater that answered your Discover lately carries these regions, so these channels\' messages go no further than radios in range.';

  @override
  String get healthRule_appMapWifiOnlyTitle =>
      'Downloads allowed on mobile data';

  @override
  String get healthRule_appMapWifiOnlyFix => 'Download on Wi-Fi only.';

  @override
  String get healthRule_appMapThemeTitle => 'Map theme';

  @override
  String get healthRule_appMapThemeFix => 'Use the light map theme.';

  @override
  String get healthRule_appNotificationsOffTitle => 'Notifications are off';

  @override
  String get healthRule_appNotificationsOffWhy =>
      'You will not hear about new messages unless the app is open.';

  @override
  String get healthRule_appNotificationsOffFix => 'Turn notifications on.';

  @override
  String get healthRule_appNotificationsBlockedTitle =>
      'This device is blocking notifications';

  @override
  String get healthRule_appNotificationsBlockedWhy =>
      'Notifications are on in MeshTrax, but this device is not allowing all of them, so some or all will not appear.';

  @override
  String get healthRule_appSosDndTitle =>
      'SOS alerts can\'t get through Do Not Disturb';

  @override
  String get healthRule_appSosDndWhy =>
      'If someone in your group sends an SOS at night while this phone is on Do Not Disturb, the phone keeps it silent, or does not show it at all, so it will not wake you. Let SOS alerts override Do Not Disturb.';

  @override
  String get healthRule_appSosAlarmVolumeTitle => 'Alarm volume is off or low';

  @override
  String get healthRule_appSosAlarmVolumeWhy =>
      'An SOS alert sounds at this phone\'s alarm volume, the one its alarm clock uses, not the ringer or media volume. With it off or low, an SOS at night may not wake you.';

  @override
  String get healthRule_appNotifyDmTitle =>
      'Direct message notifications are off';

  @override
  String get healthRule_appNotifyDmWhy =>
      'You will not know someone sent you a direct message unless the app is open.';

  @override
  String get healthRule_appNotifyDmFix =>
      'Turn on direct message notifications.';

  @override
  String get healthRule_appNotifyChannelTitle =>
      'Channel message notifications are off';

  @override
  String get healthRule_appNotifyChannelWhy =>
      'You will not know about new messages in your channels unless the app is open. If a channel is too busy, mute that channel instead.';

  @override
  String get healthRule_appNotifyChannelFix =>
      'Turn on channel message notifications.';

  @override
  String get healthRule_appNotifyMentionTitle =>
      'Mention notifications are off';

  @override
  String get healthRule_appNotifyMentionWhy =>
      'You will not know when someone mentions you or replies to you. With these on, you hear about it even in channels you have muted.';

  @override
  String get healthRule_appNotifyMentionFix => 'Turn on mention notifications.';

  @override
  String get healthRule_appNotifyAdvertTitle => 'Advert notifications are on';

  @override
  String get healthRule_appNotifyAdvertWhy =>
      'You get a notification each time a new radio or repeater is heard, which adds up quickly on a busy mesh.';

  @override
  String get healthRule_appNotifyAdvertFix => 'Turn off advert notifications.';

  @override
  String get healthRule_appNotifyPublicChannelTitle =>
      'The Public channel sends you notifications';

  @override
  String get healthRule_appNotifyPublicChannelWhy =>
      'Everyone on the mesh can post in Public, so it can notify you often. Mute it, and leave mention notifications on: you will still know when someone is talking to you or about you.';

  @override
  String get healthRule_appNotifyPublicChannelFix => 'Mute the Public channel.';

  @override
  String get healthRule_appMessageTracingTitle => 'Message tracing is off';

  @override
  String get healthRule_appMessageTracingFix => 'Turn message tracing on.';

  @override
  String get healthRule_appDmRetriesTitle =>
      'Direct messages get too few tries';

  @override
  String get healthRule_appDmRetriesWhy =>
      'With fewer than 4 tries, a direct message gets one try on a route before the app floods the whole mesh. With 4 or 5, it can get a second try on a route first, if the app has one to try, so more messages can arrive without flooding. If not, the extra try floods.';

  @override
  String get healthRule_appDmRetriesFix => 'Set direct message tries to 4.';

  @override
  String get healthRule_appChannelRetriesTitle => 'Channel message retries';

  @override
  String get healthRule_appChannelRetriesFix =>
      'Set channel message retries to 1.';

  @override
  String get healthRule_appChannelRetriesObserversTitle =>
      'Give unheard channel messages more tries';

  @override
  String get healthRule_appChannelRetriesObserversWhy =>
      'When your radio hears no repeater pass a channel message on, MeshTrax sends it again at most once. With Check sends with observers on, it asks the observer server first and never resends a message an observer heard, so extra tries only go to messages that really didn\'t get out. Fix sets channel retries to 2.';

  @override
  String get healthRule_appChannelRetriesObserversFix =>
      'Set channel message retries to 2.';

  @override
  String get healthRule_appAutoFavoriteTitle =>
      'New chats are not set as favorites';

  @override
  String get healthRule_appAutoFavoriteWhy =>
      'When the contact list is full, the radio can overwrite a contact that is not a favorite. Marking people as favorites when you start a chat keeps them on the radio.';

  @override
  String get healthRule_appAutoFavoriteFix =>
      'Set new chats as favorites automatically.';

  @override
  String get healthRule_appJumpToOldestUnreadTitle =>
      'Chats open at the latest message';

  @override
  String get healthRule_appJumpToOldestUnreadWhy =>
      'A chat with unread messages opens at the newest one, so you can miss the ones before it. Jump to oldest unread starts you at the first one you have not read.';

  @override
  String get healthRule_appJumpToOldestUnreadFix =>
      'Turn on jump to oldest unread.';

  @override
  String get healthRule_appSenderNameColorsTitle =>
      'Channel senders all share one name color';

  @override
  String get healthRule_appSenderNameColorsWhy =>
      'Giving each sender their own color makes it easier to see who said what in a busy channel.';

  @override
  String get healthRule_appSenderNameColorsFix =>
      'Turn on colorful sender names.';

  @override
  String get healthRule_appTextFormattingTitle => 'Text formatting is off';

  @override
  String get healthRule_appTextFormattingWhy =>
      'Messages show the raw characters, such as **bold**, instead of the formatting they stand for.';

  @override
  String get healthRule_appTextFormattingFix => 'Turn text formatting on.';

  @override
  String get healthRule_appAutoConnectTitle =>
      'Auto-connect to the last radio is off';

  @override
  String get healthRule_appAutoConnectFix =>
      'Turn on auto-connect to the last radio.';

  @override
  String get healthRule_appIncrementalSyncTitle =>
      'Contacts download in full on every connect';

  @override
  String get healthRule_appIncrementalSyncWhy =>
      'Each time the app connects it downloads your whole contact list, which can take 25 seconds with a few hundred contacts. Incremental sync asks only for what changed, so reconnecting is much faster.';

  @override
  String get healthRule_appIncrementalSyncFix =>
      'Turn on incremental contact sync.';

  @override
  String get healthRule_appPathfinderTitle => 'Pathfinder is off';

  @override
  String get healthRule_appPathfinderWhy =>
      'Your radio remembers one route to each contact and floods the whole mesh when that route fails. Pathfinder learns routes from everything the radio hears, tries its best ones first, and floods only as a last resort. It needs some hours of listening before it helps, and until it has learned a route, messages to that contact flood.';

  @override
  String get healthRule_appPathfinderFix => 'Turn Pathfinder on.';

  @override
  String get healthRule_appDebugLogTitle => 'App debug log is on';

  @override
  String get healthRule_appDebugLogWhy =>
      'The debug log keeps up to 20,000 lines, in memory and in a file. Turn it off unless you are chasing a problem.';

  @override
  String get healthRule_appDebugLogFix => 'Turn the debug log off.';

  @override
  String get healthRule_appBatterySleepTitle =>
      'Your phone may put MeshTrax to sleep';

  @override
  String get healthRule_appBatterySleepWhy =>
      'This phone can stop apps in the background to save battery, which cuts off your radio. Messages can stop arriving when the screen is off.';
}
