import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart' as crypto;
import 'package:pointycastle/export.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter/widgets.dart'
    show AppLifecycleState, WidgetsBinding, WidgetsBindingObserver;
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_blue_plus_platform_interface/flutter_blue_plus_platform_interface.dart';
import 'package:path_graph/path_graph.dart' show StartState, TryStart;
import 'package:traxproto/traxproto.dart';

import '../l10n/app_localizations.dart';
import '../models/channel.dart';
import '../models/channel_datagram.dart';
import '../models/channel_load.dart';
import '../models/channel_message.dart';
import '../models/companion_radio_stats.dart';
import '../models/contact.dart';
import '../models/contact_note.dart';
import '../models/device_backup.dart';
import '../models/message.dart';
import '../utils/restore_settings.dart';
import '../models/path_selection.dart';
import '../models/radio_gps_status.dart';
import '../helpers/advert_signature.dart';
import '../helpers/cayenne_lpp.dart';
import '../helpers/channel_packet.dart';
import '../helpers/firmware_version.dart';
import '../helpers/gif_helper.dart';
import '../helpers/gps_reading_check.dart';
import '../helpers/structured_message.dart';
import '../helpers/meshtrax_dm.dart';
import '../helpers/meshtrax_packet.dart';
import '../helpers/passing_copy.dart';
import '../helpers/path_helper.dart';
import '../helpers/repeater_identity.dart';
import '../helpers/reaction_helper.dart';
import '../helpers/region_helper.dart';
import '../helpers/smaz.dart';
import '../helpers/timeout_helper.dart';
import '../services/app_debug_log_service.dart';
import '../services/ble_debug_log_service.dart';
import '../services/dm_measure_log.dart';
import '../services/companion_cli_service.dart';
import '../services/linux_ble_error_classifier.dart';
import '../services/linux_ble_pairing_service_stub.dart'
    if (dart.library.io) '../services/linux_ble_pairing_service.dart';
import '../services/message_retry_service.dart';
import '../services/server_login_service.dart';
import '../services/storage_service.dart';
import '../services/app_settings_service.dart';
import '../services/background_service.dart';
import '../services/notification_service.dart';
import '../services/path_graph/frame_adapter.dart' show payloadFingerprint;
import '../services/region_service.dart';
import '../services/sender_names.dart';
import 'meshcore_connector_usb.dart';
import 'meshcore_connector_tcp.dart';
import '../storage/arrival_clock.dart';
import '../storage/channel_message_store.dart';
import '../storage/channel_order_store.dart';
import '../storage/channel_settings_store.dart';
import '../storage/channel_store.dart';
import '../storage/contact_discovery_store.dart';
import '../storage/contact_note_store.dart';
import '../storage/contact_settings_store.dart';
import '../storage/contact_store.dart';
import '../storage/history_record_store.dart';
import '../storage/message_store.dart';
import '../storage/prefs_manager.dart';
import '../utils/app_logger.dart';
import '../utils/battery_utils.dart';
import '../utils/platform_info.dart';
import '../utils/tracked_list.dart';
import '../utils/usb_port_labels.dart';
import 'air_queue.dart';
import 'ble_attempts.dart';
import 'meshcore_uuids.dart';
import 'meshcore_protocol.dart';
import 'second_app_detector.dart';

class DirectRepeater {
  static const int maxAgeMinutes = 30; // Max age for direct repeater info

  /// Rows the Nearby repeaters list keeps; the dialog's table scrolls.
  static const int maxTracked = 20;
  final Uint8List pubkeyPrefix; // leading bytes of the pub key (on-air hash)
  Uint8List? publicKey;
  String? name;
  double snr;
  DateTime lastUpdated;

  DirectRepeater({
    required this.pubkeyPrefix,
    this.publicKey,
    this.name,
    required this.snr,
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  String get prefixHex => PathHelper.hopHex(pubkeyPrefix);

  /// Heard by exactly this code before: the same bytes, the same width.
  bool hasCode(List<int> hash) =>
      hash.isNotEmpty &&
      pubkeyPrefix.length == hash.length &&
      _startsWith(pubkeyPrefix, hash);

  /// Known by a full key that [hash] is the start of.
  bool keyStartsWith(List<int> hash) {
    final key = publicKey;
    return key != null &&
        hash.isNotEmpty &&
        key.length >= hash.length &&
        _startsWith(key, hash);
  }

  static bool _startsWith(List<int> bytes, List<int> prefix) {
    for (var i = 0; i < prefix.length; i++) {
      if (bytes[i] != prefix[i]) return false;
    }
    return true;
  }


  /// How this repeater heard ME, as it reported in its answer to a
  /// Discover. Null when it was only ever overheard: [snr] is always how I
  /// heard it.
  double? uplinkSnr;

  /// The Discover it last answered ([MeshCoreConnector.discoverScan]), and
  /// when. Only an answer carrying that request's tag sets these.
  int? answeredScan;
  DateTime? answeredAt;

  void update(double newSNR) {
    snr = newSNR;
    lastUpdated = DateTime.now();
  }

  void markAnswered(double uplink, int scan) {
    uplinkSnr = uplink;
    answeredScan = scan;
    answeredAt = DateTime.now();
  }

  /// The entry in [tracked] that a newly heard node refers to, or null when a
  /// new one should be started. One row per code: a code used to match every
  /// row it agreed with on their shared bytes, so a 1-byte A3 fitted both an
  /// A3 row and an A377 row, refreshed neither and started another, until
  /// the list was the same repeater twenty times (owner, 2026-10-26).
  ///
  /// A node heard by its full key matches on that key alone. It may still
  /// adopt the one entry heard only by this same code — that is how a
  /// neighbour learns its own identity — but never when two such entries
  /// hold it, because then the code names neither of them.
  ///
  /// A node heard by its code alone refreshes the entry heard by that code
  /// before. Failing that it may refresh the one keyed entry whose key starts
  /// with the code, if the code is at least two bytes: one byte names a
  /// quarter of the band, and refreshing a keyed row from it put another
  /// repeater's level next to its own answer. That only moves an SNR and a
  /// timestamp; identity is never written from a code.
  static DirectRepeater? findTracked(
    List<DirectRepeater> tracked, {
    Uint8List? fullKey,
    required List<int> hashPrefix,
  }) {
    if (fullKey != null && fullKey.isNotEmpty) {
      final hex = pubKeyToHex(fullKey);
      for (final r in tracked) {
        if (r.publicKey != null && pubKeyToHex(r.publicKey!) == hex) return r;
      }
      // Rows the key starts with: its own code, or a code of 2+ bytes
      // heard on longer paths (a zero-hop advert arrives with a 1-byte
      // code on a 2-byte mesh). The longest is the most specific.
      final adoptable = tracked
          .where((r) =>
              r.publicKey == null &&
              (r.hasCode(hashPrefix) ||
                  (r.pubkeyPrefix.length >= 2 &&
                      r.pubkeyPrefix.length <= fullKey.length &&
                      _startsWith(fullKey, r.pubkeyPrefix))))
          .toList();
      if (adoptable.isEmpty) return null;
      final longest = adoptable
          .map((r) => r.pubkeyPrefix.length)
          .reduce(math.max);
      final best =
          adoptable.where((r) => r.pubkeyPrefix.length == longest).toList();
      return best.length == 1 ? best.first : null;
    }
    for (final r in tracked) {
      if (r.publicKey == null && r.hasCode(hashPrefix)) return r;
    }
    if (hashPrefix.length < 2) return null;
    final keyed =
        tracked.where((r) => r.keyStartsWith(hashPrefix)).toList();
    return keyed.length == 1 ? keyed.first : null;
  }

  static int compare(DirectRepeater a, DirectRepeater b) {
    final snrCmp = b.snr.compareTo(a.snr);
    if (snrCmp != 0) return snrCmp;
    return b.lastUpdated.compareTo(a.lastUpdated);
  }

  bool isStale() {
    return DateTime.now().difference(lastUpdated) >
        const Duration(minutes: maxAgeMinutes);
  }
}

enum MeshCoreConnectionState {
  disconnected,
  scanning,
  connecting,
  connected,
  disconnecting,
}

enum MeshCoreTransportType { bluetooth, usb, tcp }

enum MeshCoreBleFailure {
  /// The OS pairing prompt was declined, timed out, or failed.
  pairingFailed,

  /// The link opened but the radio never answered the handshake. An unpaired
  /// radio looks exactly like this: it accepts the connection and stays silent.
  handshakeTimeout,
}

/// A BLE connect that got as far as a link but not a working session. These
/// stop auto-reconnect: retrying without the user changing something (pairing,
/// PIN) would just loop.
class MeshCoreBleFailureException implements Exception {
  const MeshCoreBleFailureException(this.kind, {this.detail});

  final MeshCoreBleFailure kind;

  /// Platform-level reason, when there is one (e.g. Windows' pairing status).
  final String? detail;

  @override
  String toString() {
    final base = switch (kind) {
      MeshCoreBleFailure.pairingFailed => 'Bluetooth pairing failed',
      MeshCoreBleFailure.handshakeTimeout =>
        'Radio did not respond to the handshake',
    };
    return detail == null ? base : '$base ($detail)';
  }
}

class RepeaterBatterySnapshot {
  final int millivolts;
  final DateTime updatedAt;
  final String source;

  const RepeaterBatterySnapshot({
    required this.millivolts,
    required this.updatedAt,
    required this.source,
  });
}

class MeshCoreRadioStateSnapshot {
  final int freqHz;
  final int bwHz;
  final int sf;
  final int cr;
  final int txPowerDbm;

  const MeshCoreRadioStateSnapshot({
    required this.freqHz,
    required this.bwHz,
    required this.sf,
    required this.cr,
    required this.txPowerDbm,
  });
}

enum PathState {
  unknown,
  searching,
  found,
  failed,
}

enum SyncStatus {
  deviceInfo,
  contacts,
  channels,
  messages,
}

/// What can be done about a radio whose clock disagrees with the phone's.
enum DeviceClockAction {
  /// Close enough to leave alone.
  ok,

  /// The radio is behind us; the firmware accepts a forward set.
  windForward,

  /// The radio is ahead of us, and CMD_SET_DEVICE_TIME rejects any time
  /// earlier than the radio's own, so this app cannot fix it.
  stuckAhead,
}

/// Outcome of a room server login, observed on the frame stream or implied
/// by a post arriving from the room (the server only pushes to logged-in
/// clients, so an incoming post proves the session even when the LOGIN_OK
/// frame was lost on the air).
class RoomLoginEvent {
  final String roomKeyHex;
  final bool success;

  /// Null for implied events — a pushed post says nothing about permissions.
  final bool? isAdmin;

  /// Raw ACL permissions byte from the login response (low 2 bits are the
  /// role: 0 guest, 1 read-only, 2 member, 3 admin). Null for implied
  /// events and legacy 8-byte responses.
  final int? permissions;

  /// The room server's own clock when it accepted the login — lets the app
  /// warn when the room's clock is off (posts carry its timestamps).
  final DateTime? serverClock;
  final bool implied;
  final DateTime at;

  RoomLoginEvent({
    required this.roomKeyHex,
    required this.success,
    required this.isAdmin,
    this.permissions,
    this.serverClock,
    required this.implied,
    required this.at,
  });

  /// Role from the low 2 bits of [permissions]; null when unknown.
  int? get role => permissions == null ? null : permissions! & 0x3;
}

/// The radio's own GPS reading, and when the app read it.
/// A channel datagram read before the slot map was verified.
typedef _HeldDatagram = ({
  int slot,
  int dataType,
  Uint8List payload,
  DateTime receivedAt,
  bool fromBacklog,
  int pathLen,
});

typedef SelfGpsReading = ({
  double latitude,
  double longitude,
  double altitude,
  DateTime at,
});

/// Pathfinder's routes to a contact for a DM's try, each rated with the
/// chances the try has on it: [oneChanceFor] says whether a route of that
/// many bytes leaves it one, at its end (dm-rules.md, "Two chances",
/// decided for each route).
typedef RoutesByChance = List<PathSelection>? Function(Contact contact,
    {bool Function(int routeBytes)? oneChanceFor});

class MeshCoreConnector extends ChangeNotifier with WidgetsBindingObserver {
  // Message windowing to limit memory usage

  MeshCoreConnectionState _state = MeshCoreConnectionState.disconnected;
  BluetoothDevice? _device;
  BluetoothCharacteristic? _rxCharacteristic;
  BluetoothCharacteristic? _txCharacteristic;
  String? _deviceDisplayName;
  String? _deviceId;
  BluetoothDevice? _lastDevice;
  String? _lastDeviceId;
  String? _lastDeviceDisplayName;
  bool _launchAutoConnectAttempted = false;
  /// Bumped by every [connect] call so a superseded attempt can tell that it no
  /// longer owns the connector and bow out instead of tearing down its successor.
  int _bleConnectAttempt = 0;

  /// Bumped by each TCP connect and by Cancel: a connect cancelled while
  /// its socket was still opening finishes late, and must leave the next
  /// connect alone.
  int _tcpConnectAttempt = 0;

  /// One Bluetooth attempt per radio: a second request waits for it.
  final _bleAttempts = BleAttempts();
  static const String _lastBleDeviceIdKey = 'last_ble_device_id';
  static const String _lastTransportKey = 'last_transport';
  static const String _lastTcpHostKey = 'last_tcp_host';
  static const String _lastTcpPortKey = 'last_tcp_port';
  static const String _lastUsbPortKey = 'last_usb_port';
  static const String _lastUsbHardwareIdKey = 'last_usb_hardware_id';
  static const String _lastBleDeviceNameKey = 'last_ble_device_name';
  bool _manualDisconnect = false;
  final MeshCoreUsbManager _usbManager = MeshCoreUsbManager();
  final LinuxBlePairingService _linuxBlePairingService =
      LinuxBlePairingService();
  StreamSubscription<Uint8List>? _usbFrameSubscription;
  final MeshCoreTcpConnector _tcpConnector = MeshCoreTcpConnector();
  MeshCoreTransportType _activeTransport = MeshCoreTransportType.bluetooth;

  final List<ScanResult> _scanResults = [];
  final List<ScanResult> _linuxSystemScanResults = [];
  // Tracked: the copies and the author index below are kept until these
  // change, not rebuilt on every read.
  final TrackedList<Contact> _contacts = TrackedList();
  final TrackedList<Contact> _discoveredContacts = TrackedList();
  final List<Channel> _channels = [];
  /// Mirror of the watched per-channel unread COUNT query — lets legacy
  /// synchronous callers (badges, notification totals) read DB-authoritative
  /// values. Single writer: the subscription in
  /// [_resubscribeChannelUnreadWatch].
  Map<String, int> _channelUnreadByIdKey = const {};
  StreamSubscription<Map<String, int>>? _channelUnreadSub;
  Map<String, ({ChannelMessage message, int sortUs, ChannelMessage? unread})>
      _channelLatestByIdKey = const {};
  StreamSubscription<Map<String, ({ChannelMessage message, int sortUs, ChannelMessage? unread})>>?
      _channelLatestSub;
  Map<String, int> _contactUnreadByKey = const {};
  StreamSubscription<Map<String, int>>? _contactUnreadSub;
  Map<String, ({Message message, int arrivalUs})> _contactLatestByKey =
      const {};
  StreamSubscription<Map<String, ({Message message, int arrivalUs})>>?
      _contactLatestSub;
  final List<String> _pendingChannelSentQueue = [];
  final List<_PendingCommandAck> _pendingGenericAckQueue = [];
  static const String _reactionSendQueuePrefix = '__reaction_send__';
  int _reactionSendQueueSequence = 0;
  final Map<String, Set<String>> _processedChannelReactions =
      {}; // channel idKey -> Set of "targetHash_emoji"
  final Map<String, Set<String>> _processedContactReactions =
      {}; // contactPubKeyHex -> Set of "targetHash_emoji"
  final Map<String, DateTime> _localDiscoveredTimes = {};

  DateTime? getLocalDiscoveredTime(String pubKeyHex) {
    return _localDiscoveredTimes[pubKeyHex];
  }

  /// When this radio last heard [contact]: the advert it heard this run,
  /// else the time the contact's own clock gave, unless that clock was dead
  /// (then the start of time, so it sorts last and no window keeps it).
  DateTime heardAt(Contact contact) =>
      getLocalDiscoveredTime(contact.publicKeyHex) ??
      (contact.lastSeen.year > 2000
          ? contact.lastSeen
          : DateTime.fromMillisecondsSinceEpoch(0));

  // Room server admin sessions for this connection, keyed by room pubkey hex.
  // Lets the room chat offer the management hub without re-prompting for the
  // password; cleared on disconnect.
  final Map<String, String> _roomAdminPasswords = {};

  void recordRoomLogin(String pubKeyHex, String password, bool isAdmin) {
    if (isAdmin) {
      _roomAdminPasswords[pubKeyHex] = password;
    } else {
      _roomAdminPasswords.remove(pubKeyHex);
    }
    notifyListeners();
  }

  String? roomAdminPassword(String pubKeyHex) => _roomAdminPasswords[pubKeyHex];

  // Last login outcome per room, kept connection-scoped like the admin
  // sessions. A dialog that missed the LOGIN_OK frame reads it here instead
  // of being stranded on its own frame subscription.
  final Map<String, RoomLoginEvent> _lastRoomLoginEvents = {};
  final StreamController<RoomLoginEvent> _roomLoginEventsController =
      StreamController<RoomLoginEvent>.broadcast();

  Stream<RoomLoginEvent> get roomLoginEvents =>
      _roomLoginEventsController.stream;

  final StreamController<BlockedCliCommand> _blockedCliCommandsController =
      StreamController<BlockedCliCommand>.broadcast();

  Stream<BlockedCliCommand> get blockedCliCommands =>
      _blockedCliCommandsController.stream;

  final StreamController<({ChannelMessage message, bool fromBacklog})>
  _channelMessagesInController = StreamController.broadcast();

  /// Every new channel message from someone else, before the notification
  /// settings are looked at. [fromBacklog]: the radio heard it while this
  /// app was away.
  Stream<({ChannelMessage message, bool fromBacklog})> get channelMessagesIn =>
      _channelMessagesInController.stream;

  final StreamController<ChannelDatagram> _channelDatagramsController =
      StreamController.broadcast();

  /// Every channel datagram the radio reads, any app's, once its channel is
  /// known.
  Stream<ChannelDatagram> get channelDatagrams =>
      _channelDatagramsController.stream;

  // Held like channel messages until the slot map is verified: the radio's
  // queue never gives them again.
  final List<_HeldDatagram> _heldDatagrams = [];

  /// TRAX mode's button on a channel message's notification, by action id
  /// ([NotificationService.traxFollowAction]), or null. Wired by the app.
  String? Function(ChannelMessage message, {required bool fromBacklog})?
  traxActionFor;

  final StreamController<SensorPush> _sensorPushController =
      StreamController<SensorPush>.broadcast();

  /// Telemetry pushes from subscribed sensors (firmware 1.18). A push names
  /// no sender: its tag (see [newSensorPushTag]) says which subscription.
  Stream<SensorPush> get sensorPushes => _sensorPushController.stream;

  // Last full (14-byte) LOGIN_OK per room: the server's clock and the
  // permissions byte. Kept apart from the session events: a pushed post
  // proves the session but carries neither, and must not erase them.
  final Map<String, RoomLoginEvent> _lastMeasuredRoomLogins = {};

  RoomLoginEvent? lastRoomLoginEvent(String pubKeyHex) =>
      _lastRoomLoginEvents[pubKeyHex];

  /// The last LOGIN_OK from this room that carried its clock and
  /// permissions, this session.
  RoomLoginEvent? lastMeasuredRoomLogin(String pubKeyHex) =>
      _lastMeasuredRoomLogins[pubKeyHex];

  /// The room server's clock minus ours, in seconds, from the last LOGIN_OK
  /// that carried a clock; 0 for a room not yet measured this session; null
  /// for anything that isn't a room. The server stamps every post it stores
  /// with this clock, so it is the offset between our own post's row time
  /// and the stamp every other member holds for it.
  int? roomSkewSecs(Contact? contact) {
    if (contact?.type != advTypeRoom) return null;
    final event = _lastMeasuredRoomLogins[contact!.publicKeyHex];
    final clock = event?.serverClock;
    return clock == null ? 0 : clock.difference(event!.at).inSeconds;
  }

  void _recordRoomLoginEvent(RoomLoginEvent event) {
    _lastRoomLoginEvents[event.roomKeyHex] = event;
    if (event.success && event.permissions != null) {
      _lastMeasuredRoomLogins[event.roomKeyHex] = event;
    }
    _roomLoginEventsController.add(event);
    // The chat screen's role badge and clock-skew banner read the last
    // event from a Consumer build.
    notifyListeners();
  }

  /// A message is queued, on the air or awaiting its ACK, on any contact or
  /// channel. Logins sent while this is true would have their RESP_CODE_SENT
  /// taken for a message's.
  bool get hasSendsInFlight =>
      (_retryService?.hasMessagesInFlight ?? false) ||
      _pendingChannelSentQueue.isNotEmpty;

  /// A DM or room post is queued, on the air, awaiting its ACK or parked
  /// for a repeater: a send Pathfinder routes still wants to go (channel
  /// messages are not its concern).
  bool get hasDmSendsInFlight => _retryService?.hasMessagesWaiting ?? false;

  /// A channel message is waiting for the radio's OK.
  bool get hasChannelSendsQueued => _pendingChannelSentQueue.isNotEmpty;

  /// When a Discover that was not ours was last heard: somebody else's
  /// request, or a repeater's answer carrying another tag. Repeaters
  /// answer at most 4 Discovers per 2 minutes from everyone combined
  /// (simple_repeater RateLimiter), so one of ours right after would get
  /// silence that means nothing.
  DateTime? get foreignDiscoverHeardAt => _foreignDiscoverHeardAt;
  DateTime? _foreignDiscoverHeardAt;

  /// Whether the last Discover was Pathfinder's own, not the user's.
  /// A Discover the user started has closed, with the full keys of the
  /// repeaters that answered it (the regions hook).
  void Function(List<Uint8List> answered)? onManualDiscoverDone;

  bool get lastDiscoverAutomatic => _lastDiscoverAutomatic;
  bool _lastDiscoverAutomatic = false;

  // When a room's route was last relearned after a flooded post.
  final Map<String, DateTime> _roomRouteRelearnAt = {};
  static const _roomRouteRelearnCooldown = Duration(minutes: 5);
  static const _roomRouteRelearnForcedCooldown = Duration(seconds: 20);
  final Map<String, DateTime> _roomRouteForcedRelearnAt = {};

  /// A room server answers a posted message with a plain ACK, never a PATH,
  /// so a post delivered by flood teaches the radio no route and the room
  /// would stay on flood until the next login. A login sent by flood IS
  /// answered with a PATH return, so send one: the last password that
  /// worked, or a blank one, which the room accepts from a client it knows,
  /// and it knows us, since it just ACKed our post.
  void _relearnRoomRouteAfterFlood(Contact snapshot) =>
      unawaited(relearnRoomRoute(snapshot));

  /// Logs in to [snapshot]'s room by flood so its radio relearns the way
  /// back (a room ACKs a post on its stored route back whatever way the
  /// post came, and only a flooded login resets that route:
  /// simple_room_server MyMesh.cpp). [force]: do it although the radio
  /// holds a firmware route, because Pathfinder knows that route ends
  /// where this radio no longer is.
  Future<void> relearnRoomRoute(Contact snapshot, {bool force = false}) async {
    final room = _contacts.cast<Contact?>().firstWhere(
      (c) => c!.publicKeyHex == snapshot.publicKeyHex,
      orElse: () => null,
    );
    if (room == null || room.type != advTypeRoom) return;
    if (room.pathOverride != null) return;
    // A route the radio holds because the firmware learned it is enough; one
    // the app (the keeper) just wrote is Pathfinder's guess, not knowledge.
    if (!force && room.pathLength >= 0 && !wroteContactPath(room)) return;
    if (!isConnected || hasSendsInFlight) return;
    // Forced: the five-minute cooldown is for relearning after floods that
    // got through; a login sent from the old area is no reason to wait
    // after a move (simulator deaf-here, 2026-10-25). Forced relearns keep
    // their own short cooldown so a burst of posts sends one login, not
    // one each.
    final stamps = force ? _roomRouteForcedRelearnAt : _roomRouteRelearnAt;
    final last = stamps[room.publicKeyHex];
    if (last != null &&
        DateTime.now().difference(last) <
            (force ? _roomRouteRelearnForcedCooldown : _roomRouteRelearnCooldown)) {
      return;
    }
    stamps[room.publicKeyHex] = DateTime.now();
    final password =
        await StorageService().getRepeaterPassword(room.publicKeyHex) ?? '';
    appLogger.info(
      'Relearning route to ${room.name}: login by flood',
      tag: 'Routing',
    );
    await ServerLoginService(this).login(
      room,
      password,
      maxAttempts: 1,
      tag: 'Routing',
      forceFlood: true,
    );
  }

  /// Pathfinder's word that this room's way back ends where the radio no
  /// longer is: a post would arrive and its ACK would die, so the room is
  /// logged in to by flood first. Null while Pathfinder is off.
  bool Function(Contact room)? graphRoomNeedsRelearn;

  // When a clock sync was last sent per room. The skew banner measures from
  // the LAST login response, so after a fix it must stay down until a newer
  // login re-measures — otherwise it re-warns from the stale reading.
  final Map<String, DateTime> _roomClockSyncSentAt = {};

  void markRoomClockSyncSent(String pubKeyHex) {
    _roomClockSyncSentAt[pubKeyHex] = DateTime.now();
  }

  DateTime? roomClockSyncSentAt(String pubKeyHex) =>
      _roomClockSyncSentAt[pubKeyHex];

  void _handleRoomLoginPush(Uint8List frame) {
    if (frame.length < 8) return;
    final prefix = frame.sublist(2, 8);
    final room = _contacts.cast<Contact?>().firstWhere(
      (c) => c!.type == advTypeRoom && _matchesPrefix(c.publicKey, prefix),
      orElse: () => null,
    );
    if (room == null) return;
    // New-style success push (14 bytes) carries the server's clock, the ACL
    // permissions byte and the firmware version level past the prefix; the
    // legacy 8-byte form has none of them.
    int? permissions;
    DateTime? serverClock;
    if (frame[0] == pushCodeLoginSuccess && frame.length >= 14) {
      final secs = frame[8] |
          (frame[9] << 8) |
          (frame[10] << 16) |
          (frame[11] << 24);
      if (secs > 0) {
        serverClock = DateTime.fromMillisecondsSinceEpoch(secs * 1000);
      }
      permissions = frame[12];
    }
    _recordRoomLoginEvent(RoomLoginEvent(
      roomKeyHex: room.publicKeyHex,
      success: frame[0] == pushCodeLoginSuccess,
      // Byte 1 is 1 for admin, 2 for guest, 0 otherwise.
      isAdmin: frame[1] == 1,
      permissions: permissions,
      serverClock: serverClock,
      implied: false,
      at: DateTime.now(),
    ));
    // The skew just became known (or changed): reactions parked against
    // our own posts may now hash into the widened stamp window.
    if (serverClock != null) {
      unawaited(_rescanRoomOrphans(room.publicKeyHex));
    }
  }

  StreamSubscription<List<ScanResult>>? _scanSubscription;
  int _scanGeneration = 0;
  StreamSubscription<BluetoothConnectionState>? _connectionSubscription;
  StreamSubscription<List<int>>? _notifySubscription;
  Timer? _notifyListenersTimer;
  bool _disposed = false;
  Timer? _selfInfoRetryTimer;
  Timer? _reconnectTimer;
  Timer? _batteryPollTimer;
  Timer? _usbSilenceTimer;
  DateTime? _lastRadioFrameAt;
  Timer? _gpsPollTimer;
  Timer? _radioStatsPollTimer;
  Timer? _channelLoadPollTimer;

  /// How busy the channel is where this radio sits, read from its counters
  /// once a minute while it is connected.
  final ChannelLoad channelLoad = ChannelLoad();
  final Map<String, Timer> _channelMessageTimers = {};
  final Map<String, Timer> _channelRepeatTimers = {};
  final Map<String, int> _channelMessageRetries = {};

  /// How long a channel send waits for a repeater to pass it on: a
  /// message after the radio took it, a photo after its last packet. Tests
  /// shorten it.
  static Duration channelRepeatWait = const Duration(seconds: 30);

  /// The repeater codes heard carrying each channel message of mine that
  /// waits for a second repeater, over all its copies. Car repeaters are
  /// left out.
  final Map<String, Set<String>> _repeatersHeard = {};
  // The connector holds one itself: send pacing reads the radio's airtime
  // from these stats ([_airtimeBumpStopwatch]).
  int _radioStatsPollRefCount = 1;
  final ValueNotifier<CompanionRadioStats?> radioStatsNotifier =
      ValueNotifier<CompanionRadioStats?>(null);
  int _selfPositionViewers = 0;
  int _gpsDetailViewers = 0;
  int _speedViewers = 0;

  /// The radio's latest GPS reading ([requestSelfPosition]), for the GPS
  /// dialog. A notifier, so a reading that changes nothing rebuilds only it.
  final ValueNotifier<SelfGpsReading?> selfGps = ValueNotifier(null);

  /// Whether a GPS reading this connection has differed from the position
  /// SELF_INFO gave at connect. Until one does, the reading may be the
  /// position the radio stored before its last restart, reported as if
  /// current (seen 2026-10-22), so nothing treats it as where the radio is.
  bool _selfPositionLive = false;
  bool get selfPositionIsLive => _selfPositionLive;

  /// How long the GPS position counts as fresh after its reading last
  /// changed. A radio with a fix reports a slightly different reading
  /// almost every time, while one that lost its fix repeats its last one
  /// exactly. 3 min is three reads at the 60 s poll; a bench test with a
  /// real radio (standing still with a fix, then losing it) decides it.
  static const selfGpsFreshFor = Duration(minutes: 3);

  /// The last GPS reading this connection, to tell a change from a repeat.
  ({double latitude, double longitude, double altitude})? _selfGpsLast;
  DateTime? _selfGpsChangedAt;
  Timer? _selfGpsFreshTimer;

  /// Drops a reading that cannot be true as if it never came: the position
  /// stays where it was, as "no fix". Kept while the app stays on one
  /// radio ([_selfGpsCheckKey]), also over a reconnect: the radio holds a
  /// refused position until its chip has a fix again, and over a restart.
  GpsReadingCheck _selfGpsCheck = GpsReadingCheck();
  String? _selfGpsCheckKey;

  /// A GPS chip that has run away gets its power off and on: first at once,
  /// then after this wait, doubled each time up to [gpsRestartWaitMax]
  /// while no reading is taken. A cold start takes about 10 minutes.
  static const gpsRestartWait = Duration(minutes: 15);
  static const gpsRestartWaitMax = Duration(hours: 2);
  static const gpsRestartOffFor = Duration(seconds: 5);
  DateTime? _gpsRestartedAt;
  Duration _gpsRestartWait = gpsRestartWait;
  int _gpsRestarts = 0;

  /// When the GPS reading last changed this connection: "Last known 14:02".
  DateTime? get selfGpsChangedAt => _selfGpsChangedAt;

  /// Whether the GPS had a fix in the last [selfGpsFreshFor]: by the
  /// radio's own report ([radioGps]), else by its reading changing. For the
  /// screen only: Pathfinder goes by [selfPositionIsLive], which must never
  /// expire (#206).
  bool get selfGpsIsFresh => _selfGpsFreshTimer?.isActive ?? false;

  /// The radio's GPS is on but its position isn't fresh: the map shows it
  /// grey, as last known, and the dialogs and cards that use it say so. A
  /// position typed into the radio (GPS off) is shown as it is.
  bool get selfPositionMayBeOld => gpsOn && !selfGpsIsFresh;
  int _reconnectAttempts = 0;
  // Which transport the live _reconnectTimer belongs to: the resume hook
  // only brings a TCP retry forward and must leave a BLE one alone.
  bool _tcpReconnectPending = false;
  // A TCP retry's connect attempt is running: its timer is already spent,
  // so a failed attempt's disconnect must leave the background service to
  // the retry loop, which re-arms or ends right after.
  bool _tcpRetryInFlight = false;
  bool _tcpResumeProbeInFlight = false;
  bool _lifecycleObserved = false;

  // TCP auto-reconnect: endpoint of the last session that completed a
  // handshake, and whether the current session got that far. Only an
  // established session arms reconnection — a failed first attempt to a
  // wrong address must not start a retry loop.
  String? _lastTcpHost;
  int? _lastTcpPort;
  bool _tcpSessionEstablished = false;

  /// 'ble' | 'usb' | 'tcp' — the transport of the last successful
  /// connection, persisted so launch auto-connect targets what the user
  /// actually uses instead of unconditionally hunting the last BLE radio.
  String? _lastTransport;

  /// Path and USB ids of the port of the last USB session, so launch
  /// auto-connect and reconnects find the radio again under a new port name.
  /// A session counts once the radio has answered (SELF_INFO): only then is
  /// a drop worth reconnecting.
  String? _lastUsbPort;
  String? _lastUsbHardwareId;
  bool _usbSessionEstablished = false;
  bool _usbAccessRefused = false;
  bool _notifyListenersDirty = false;
  static const Duration _notifyListenersDebounce = Duration(milliseconds: 50);

  final StreamController<Uint8List> _receivedFramesController =
      StreamController<Uint8List>.broadcast();
  final StreamController<int> _errorStreamController =
      StreamController<int>.broadcast();
  final StreamController<void> _contactTableFullController =
      StreamController<void>.broadcast();

  Uint8List? _selfPublicKey;
  String? _selfName;
  int? _currentTxPower;
  int? _maxTxPower;
  int? _currentFreqHz;
  int? _currentBwHz;
  int? _currentSf;
  int? _currentCr;
  bool? _clientRepeat;
  MeshCoreRadioStateSnapshot? _rememberedNonRepeatRadioState;
  int? _firmwareVerCode;
  int? _blePin;
  String? _firmwareVersion;
  int _pathHashByteWidth = 1;
  CompanionRadioStats? _latestRadioStats;
  Stopwatch? _airtimeBumpStopwatch;
  int _prevTotalAirSecs = 0;
  int? _batteryMillivolts;
  double? _selfLatitude;
  double? _selfLongitude;
  final List<DirectRepeater> _directRepeaters = List.empty(growable: true);
  int? _pendingDiscoverTag;
  Timer? _discoverTimer;
  // Waiting messages go when the call's time for answers is up
  // ([_discoverAnswered]).
  Timer? _discoverWakeTimer;
  int _discoverScan = 0;
  DateTime? _discoverStartedAt;
  String? _nearbyRadioKey;
  int? _pendingTraceTag;
  Timer? _traceTagTimer;
  bool _isDiscovering = false;
  bool _isLoadingContacts = false;
  int _expectedContactsCount = 0;
  int _loadedContactsCount = 0;
  // One contact download in flight: timing for the debug log, the cursor it
  // was asked with (0 = full), the radio's total from CONTACTS_START (sent
  // even when `since` filters), and whether an incremental pass found the
  // counts disagree.
  Stopwatch? _contactSyncStopwatch;
  int _contactSyncSince = 0;
  int _contactSyncRadioTotal = 0;
  bool _contactFullResyncPending = false;
  // A full contact download asked for while a partial one was streaming.
  bool _fullContactSyncAfterStream = false;
  // During a full download, the saved contacts the radio has not re-sent yet.
  Set<String>? _unconfirmedContactKeys;
  // Why what the download did not send proves nothing, if it does not. A
  // contact removed while it streams makes the radio skip the next one
  // (firmware removeContact shifts the list under its iterator); one added
  // is sent over the total it began with; and a radio that says it is busy
  // refused a second download, maybe this app's, so the list may be another
  // app's.
  String? _downloadDoubt;
  // The distinct contacts the download brought, to set against its total.
  final Set<String> _downloadedContactKeys = {};
  // DMs from a sender not in the list yet; the radio has no other copy.
  final List<Uint8List> _heldContactMessages = [];
  // Sender prefixes a whole list showed the radio no longer holds, so the rest
  // of their queued messages do not each cost a download.
  final Set<String> _absentSenders = {};
  static const _heldContactMessageCap = 32;
  // Adverts the radio saved during a download, to fetch when it ends.
  final Map<String, Uint8List> _fetchAfterDownload = {};
  // Contacts whose next frame carries a lastmod from accepting a shared copy.
  final Set<String> _sharedCopyKeys = {};
  // The last advert heard, if a neighbour shared it. The radio logs a packet
  // and then handles it, so what it pushes next is about this same copy.
  ({String key, int secs})? _lastSharedAdvert;
  Timer? _contactPersistTimer;
  bool _isLoadingChannels = false;
  bool _hasLoadedChannels = false;
  DateTime _lastRadioRxTime = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastContactMsgRxTime = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastChannelMsgRxTime = DateTime.fromMillisecondsSinceEpoch(0);
  /// The radio silence a send waits for after the radio last heard anything;
  /// tests shorten it.
  @visibleForTesting
  static int radioQuietMs = 3000;

  /// When companion radio stats are unavailable, keep the legacy fixed backoff.
  static const int _contactMsgBackoffFallbackMs = 5000;
  static const int _contactMsgBackoffMinMs = 500;
  static const int _contactMsgBackoffMaxMs = TimeoutHelper.contactMsgBackoffMaxMs;
  int _pollingInterval = 30;
  bool _batteryRequested = false;
  bool _awaitingSelfInfo = false;

  /// This link's radio has sent its SELF_INFO. The key it gave is kept over
  /// a dropped link, so only this says the radio answers now.
  bool _selfInfoThisLink = false;
  // CONTACTS_START has arrived for the contact pass in progress.
  bool _contactStreamStarted = false;
  // SELF_INFOs still owed to readRadioSettings. A late one is still a read.
  int _unansweredSettingsReads = 0;
  bool _shareReplyPending = false;
  bool _hasReceivedDeviceInfo = false;
  bool _pendingInitialChannelSync = false;
  bool _pendingInitialContactsSync = false;
  bool _bleInitialSyncStarted = false;
  bool _pendingDeferredChannelSyncAfterContacts = false;
  bool _webInitialHandshakeRequestSent = false;
  bool _initialSyncComplete = false;
  bool _preserveContactsOnRefresh = false;
  bool _autoAddUsers = false;
  bool _autoAddRepeaters = false;
  bool _autoAddRoomServers = false;
  bool _autoAddSensors = false;
  bool _overwriteOldest = false;
  int? _autoAddMaxHops;
  bool _manualAddContacts = false;
  int _manualAddRaw = 0;
  int _telemetryModeBase = 0;
  int _telemetryModeLoc = 0;
  int _telemetryModeEnv = 0;
  int _advertLocPolicy = 0;
  int _multiAcks = 1; // Extra ACKs: 1 = 2 ACKs sent. Replaced by the radio's value.
  // Opens the routed DMs and room posts the firmware drops while they still
  // have hops to go (see PassingCopy). It holds the radio's private key, in
  // memory only: read as the radio identifies itself, kept while the same
  // radio is connected or its link is coming back, and dropped on
  // Disconnect or for another radio ([_forgetRadioKey]).
  PassingCopyOpener? _passingCopyOpener;
  Uint8List? _passingCopyScopeKey;
  // Counts the links that went ([_forgetPassingCopies]): a key read that a
  // link asked for and that answers after it went belongs to no link.
  int _linksGone = 0;
  // The link ([_linksGone]) the radio's default flood scope was last read
  // on: once a link.
  int? _floodScopeReadOn;
  // DMs and room posts the app opened itself before this link's first
  // queue drain ended ([_handOpened]). Kept over a Bluetooth drop, which
  // keeps the radio and its contacts, for the next link's drain; stored at
  // once before anything forgets them (disconnect, a new handshake,
  // another radio). Never dropped, and saved as they come under the
  // radio's key ([_saveOpenedWaiting]): they were answered already, and an
  // app the phone closes before the drain would lose them.
  final List<
      ({Uint8List frame, String? passingCopyHopsLeft, Uint8List? meshTraxPath})>
      _openedWaiting = [];
  static const int _maxOpenedWaiting = 64;
  // The device this link goes to ([_linkTo]), and the one the radio's key
  // was read over: a link to another device may be another radio.
  String? _thisLink;
  String? _radioKeyLink;
  final Set<String> _passingCopyAcked = {};
  // ACKs seen in the RX log for my sends, each left to the radio for a
  // moment before the app counts it (see _noteAckHeard).
  final Map<int, Timer> _heardAckTimers = {};
  final Map<int, HeardAck> _heardAcks = {};

  // By ACK code, while a MeshTrax ACK is handed to the retry ladder: the
  // try it names.
  final Map<int, int> _meshTraxAckedTry = {};
  // Pathfinder on: the radio sends one ACK, and the app the second on
  // another of Pathfinder's routes (owner, 2026-11-19). See _applyAckMode.
  bool _appSendsSecondAck = false;
  final Set<String> _secondAckSent = {};
  // By ACK code, while a flooded DM's second ACK waits for the flood's
  // other copies: the first repeater of the copy heard best.
  final Map<String, ({String? hop, int width, int snr})> _floodCopyBest = {};
  // Per message (contact, sender's timestamp, text type), the routes its
  // ACKs have taken; a resend keeps all three.
  final Map<String, Set<String>> _ackRoutesTried = {};
  // By ACK code, a second ACK that never reached the radio, and whether it
  // was its message's first ([_secondAckPackets]).
  final Map<String, bool> _secondAckUnsent = {};
  // By ACK code, the app's queued stand-ins for the radio's ACK to a copy it
  // picked up on its way: dropped if the radio opens its own copy first.
  final Map<String, List<Timer>> _standInAcks = {};
  // Every raw packet still held for sending (_queueRawPackets).
  final Set<Timer> _rawPacketTimers = {};
  // For a held packet of an answer to their DM: what to take back out of
  // the answer records ([_forgetRadioKey]) if the link goes before it
  // reaches the radio, so a copy heard on the next link is answered.
  final Map<Timer, void Function()> _unsentAnswers = {};
  bool? _pathfinderWasOn;

  static const int _defaultMaxContacts = 32;
  static const int _defaultMaxChannels = 8;
  int _maxContacts = _defaultMaxContacts;
  int _maxChannels = _defaultMaxChannels;
  bool _isSyncingQueuedMessages = false;
  int _queuedMessagesRead = 0;
  bool _queuedMessageSyncInFlight = false;
  bool _didInitialQueueSync = false;
  // True once the FIRST queue drain of this connection has fully finished.
  // Messages arriving during that first drain are BACKLOG (the radio heard
  // them while we were away — old sender timestamps are legitimate).
  // Everything after is LIVE: the packet was heard seconds ago, so a
  // sender timestamp far in the past is a broken clock, never a real date.
  // A first drain that gives up latches it too, or the sync banner would
  // stay up all session; what the queue still holds then reads as live
  // (see [_readingQueueLeftovers]).
  bool _completedFirstQueueDrain = false;
  // Per-channel causality floor, SNAPSHOTTED at first backlog use in this
  // drain: the newest message stored BEFORE sync. Live-reading the watched
  // latest-map instead would ratchet as the drain writes — one broken clock
  // rewritten to "now" would drag the floor to "now" and collapse the rest
  // of a week-away backlog onto the sync date.
  final Map<String, DateTime?> _drainFloorByIdKey = {};
  // From a drain's give-up until a drain reaches NO_MORE_MESSAGES. What the
  // radio hands over meanwhile can have waited there for hours, and the live
  // rule shows it as new: such a message keeps its claimed time for a "sent
  // 14:00 by its clock" line ([heldClaimToShow]).
  bool _readingQueueLeftovers = false;
  // An arrival stamp taken as this connection's first drain starts: the
  // rows below it are what each chat held before the sync, a leftover's floor.
  int? _queueSyncStartUs;
  bool _pendingQueueSync = false;
  bool _pendingChannelSyncAfterQueueSync = false;
  Timer? _queueSyncTimeout;
  int _queueSyncRetries = 0;
  static const int _maxQueueSyncRetries = 3;
  static const int _queueSyncTimeoutMs = 5000; // 5 second timeout
  // After a drain gives up, the next try waits each of these in turn, the
  // last one repeating, until a drain reaches NO_MORE_MESSAGES.
  Timer? _queueDrainRetryTimer;
  int _queueDrainGiveUps = 0;
  static const List<int> _queueDrainRetrySecs = [30, 60, 120, 240, 300];
  // Serializes path operations (setContactPath/clearContactPath) to prevent
  // interleaved async calls from leaving in-memory state inconsistent with device.
  Future<void> _pathOpLock = Future.value();
  // Holders plus waiters: at zero the lock is free and is taken at once.
  int _pathLockUsers = 0;
  static final Object _pathLockZoneKey = Object();
  // The hold of the route lock running now ([withPathLock]): its body's
  // zone carries the same token.
  Object? _pathLockHolder;
  Map<String, String>? _currentCustomVars;

  // Channel syncing state (sequential pattern)
  bool _isSyncingChannels = false;
  bool _channelSyncInFlight = false;
  Timer? _channelSyncTimeout;
  int _channelSyncRetries = 0;
  int _nextChannelIndexToRequest = 0;
  int _totalChannelsToRequest = 0;
  List<Channel> _previousChannelsCache = [];
  static const int _maxChannelSyncRetries = 3;
  static const int _channelSyncTimeoutMs = 2000; // 2 second timeout per channel
  static const Duration _batteryPollInterval = Duration(seconds: 120);
  static const Duration _usbSilenceLimit = Duration(seconds: 20);

  // Services
  MessageRetryService? _retryService;
  AppSettingsService? _appSettingsService;
  BackgroundService? _backgroundService;
  final NotificationService _notificationService = NotificationService();
  BleDebugLogService? _bleDebugLogService;
  AppDebugLogService? _appDebugLogService;
  final ChannelMessageStore _channelMessageStore = ChannelMessageStore();
  final MessageStore _messageStore = MessageStore();
  final ChannelOrderStore _channelOrderStore = ChannelOrderStore();
  final ChannelSettingsStore _channelSettingsStore = ChannelSettingsStore();
  final ContactSettingsStore _contactSettingsStore = ContactSettingsStore();
  final ContactStore _contactStore = ContactStore();
  final ContactDiscoveryStore _discoveryContactStore = ContactDiscoveryStore();
  final ContactNoteStore _contactNoteStore = ContactNoteStore();
  Map<String, ContactNote> _contactNotes = const {};
  StreamSubscription<Map<String, ContactNote>>? _contactNotesSub;
  Map<String, ({String name, bool guess})>? _nicknamesByHandle;
  Object? _nicknamesByHandleStamp;
  final ChannelStore _channelStore = ChannelStore();
  List<Channel> _cachedChannels = [];
  final Map<String, bool> _channelSmazEnabled = {}; // keyed by Channel.idKey
  bool _lastSentWasCliCommand =
      false; // Track if last sent message was a CLI command
  final Map<String, bool> _contactSmazEnabled = {};
  final Set<String> _knownContactKeys = {};
  final Map<String, RepeaterBatterySnapshot> _repeaterBatterySnapshots = {};
  final Map<String, _RepeaterAckContext> _pendingRepeaterAcks = {};
  String? _activeContactKey;
  int? _activeChannelIndex;

  /// The chats on screen, as the chat screens report them.
  String? get activeContactKey => _activeContactKey;
  int? get activeChannelIndex => _activeChannelIndex;

  /// Backgrounded, from paused or hidden until fully resumed. An open chat
  /// isn't being read meanwhile. Inactive alone doesn't count: the
  /// notification shade doesn't take the chat off the screen.
  bool _appAway = false;
  List<int> _channelOrder = [];

  int _storageUsedKb = -1;
  int _storageTotalKb = -1;

  // Getters
  MeshCoreConnectionState get state => _state;
  BluetoothDevice? get device => _device;
  String? get deviceId => _deviceId;
  String get deviceIdLabel => _deviceId ?? 'Unknown';

  MeshCoreTransportType get activeTransport => _activeTransport;

  /// The link of the last session the radio answered on; Bluetooth when
  /// none is remembered.
  MeshCoreTransportType get lastTransport => switch (_lastTransport) {
    'usb' => MeshCoreTransportType.usb,
    'tcp' => MeshCoreTransportType.tcp,
    _ => MeshCoreTransportType.bluetooth,
  };
  String? get activeUsbPort => _usbManager.activePortKey;
  String? get activeUsbPortDisplayLabel => _usbManager.activePortDisplayLabel;
  bool get isUsbTransportConnected =>
      _state == MeshCoreConnectionState.connected &&
      _activeTransport == MeshCoreTransportType.usb;
  bool get isAutoReconnectScheduled =>
      (_shouldAutoReconnect ||
          _shouldAutoReconnectTcp ||
          _shouldAutoReconnectUsb) &&
      (_reconnectTimer?.isActive ?? false);
  /// True as soon as a non-manual disconnect occurs, even before the reconnect
  /// timer fires. Use this in build() checks to avoid the race where the timer
  /// hasn't been set yet when notifyListeners() triggers the first rebuild.
  bool get willAutoReconnect =>
      _shouldAutoReconnect ||
      _shouldAutoReconnectTcp ||
      _shouldAutoReconnectUsb;
  String? get activeTcpEndpoint => _tcpConnector.activeEndpoint;
  bool get isTcpTransportConnected =>
      _state == MeshCoreConnectionState.connected &&
      _activeTransport == MeshCoreTransportType.tcp;

  String get deviceDisplayName {
    if (_selfName != null && _selfName!.isNotEmpty) {
      return _selfName!;
    }
    // Our own name comes from the advert we just heard (or the name the radio
    // reported last time). BluetoothDevice.platformName is the OS's cached
    // GATT name, which Android does not refresh when a device renames itself,
    // so it is the last resort rather than the second choice.
    if (_deviceDisplayName != null && _deviceDisplayName!.isNotEmpty) {
      return _deviceDisplayName!;
    }
    final platformName = _device?.platformName;
    if (platformName != null && platformName.isNotEmpty) {
      return platformName;
    }
    return 'Unknown Device';
  }

  List<ScanResult> get scanResults => List.unmodifiable(_scanResults);

  /// Changes whenever a saved or a discovered contact, or the radio's own
  /// key, does: what a screen keeps built from contacts can key on it.
  Object get contactsStamp =>
      (_contacts.revision, _discoveredContacts.revision, _selfPublicKey);

  // Message rows read these many times a frame; each copy is kept until
  // its lists change (owner, 2026-10-26: glitches scrolling messages).
  List<Contact>? _contactsView;
  Object? _contactsViewStamp;
  List<Contact>? _allContactsView;
  Object? _allContactsViewStamp;
  List<Contact>? _unfilteredView;
  Object? _unfilteredViewStamp;
  List<Contact>? _discoveredView;
  Object? _discoveredViewStamp;

  List<Contact> get contacts {
    final stamp = (_contacts.revision, _selfPublicKey);
    if (_contactsViewStamp != stamp) {
      final selfKey = _selfPublicKey;
      _contactsView = List.unmodifiable(selfKey == null
          ? _contacts
          : _contacts
              .where((contact) => !listEquals(contact.publicKey, selfKey)));
      _contactsViewStamp = stamp;
    }
    return _contactsView!;
  }

  List<List<Contact>>? _keyClashes;
  Object? _keyClashesStamp;

  /// Contacts on the radio whose keys start with the same six bytes. The
  /// radio sends a text to the first one it holds with the six it is given
  /// (CMD_SEND_TXT_MSG), and names who a message or an answer came from by
  /// those six only, which this app gives to the first it lists.
  List<List<Contact>> get keyClashes {
    final stamp = (_contacts.revision, _selfPublicKey);
    if (_keyClashesStamp != stamp) {
      final byStart = <String, List<Contact>>{};
      for (final contact in contacts) {
        byStart
            .putIfAbsent(contact.publicKeyHex.substring(0, 12), () => [])
            .add(contact);
      }
      _keyClashes = List.unmodifiable([
        for (final group in byStart.values)
          if (group.length > 1) List<Contact>.unmodifiable(group),
      ]);
      _keyClashesStamp = stamp;
    }
    return _keyClashes!;
  }

  /// The others on the radio whose keys start as [contact]'s does.
  List<Contact> keyClashWith(Contact contact) => [
    for (final group in keyClashes)
      if (group.contains(contact)) ...group.where((c) => c != contact),
  ];

  /// When this phone last sent each of [contacts] a message, by key; one
  /// never sent one is left out.
  Future<Map<String, DateTime>> lastSentTo(Iterable<Contact> contacts) async {
    final sent = await _messageStore.lastSentUs(
      contacts.map((c) => c.publicKeyHex),
    );
    return sent.map(
      (key, us) => MapEntry(key, DateTime.fromMicrosecondsSinceEpoch(us)),
    );
  }

  List<Contact> get allContacts {
    final stamp = contactsStamp;
    if (_allContactsViewStamp != stamp) {
      _allContactsView = List.unmodifiable([
        ..._contacts,
        ..._discoveredContacts.where(
          (c) => !c.isActive && c.publicKeyHex != selfPublicKeyHex,
        ),
      ]);
      _allContactsViewStamp = stamp;
    }
    return _allContactsView!;
  }

  List<Contact> get allContactsUnfiltered {
    final stamp = (_contacts.revision, _discoveredContacts.revision);
    if (_unfilteredViewStamp != stamp) {
      _unfilteredView =
          List.unmodifiable([..._contacts, ..._discoveredContacts]);
      _unfilteredViewStamp = stamp;
    }
    return _unfilteredView!;
  }

  List<Contact> get discoveredContacts {
    if (_discoveredViewStamp != _discoveredContacts.revision) {
      _discoveredView = List.unmodifiable(_discoveredContacts);
      _discoveredViewStamp = _discoveredContacts.revision;
    }
    return _discoveredView!;
  }

  Map<int, Contact>? _byKeyPrefix4;
  Object? _byKeyPrefix4Stamp;

  /// The contact whose key starts with these four bytes, saved ones before
  /// discovered ones: a room post names its author that way. One map read
  /// instead of a scan that copied every contact, for each room row built.
  Contact? contactByKeyPrefix4(Uint8List prefix) {
    if (prefix.length < 4) return null;
    final stamp = (_contacts.revision, _discoveredContacts.revision);
    var index = _byKeyPrefix4;
    if (index == null || _byKeyPrefix4Stamp != stamp) {
      index = <int, Contact>{};
      for (final list in [_contacts, _discoveredContacts]) {
        for (final contact in list) {
          if (contact.publicKey.length < 4) continue;
          index.putIfAbsent(_keyPrefix4(contact.publicKey), () => contact);
        }
      }
      _byKeyPrefix4 = index;
      _byKeyPrefix4Stamp = stamp;
    }
    return index[_keyPrefix4(prefix)];
  }

  static int _keyPrefix4(Uint8List key) =>
      key[0] << 24 | key[1] << 16 | key[2] << 8 | key[3];

  /// During a slot resync `_channels` is rebuilt from empty over several
  /// seconds (slow on BLE) — serving it raw made Public vanish from the UI
  /// on every phone reconnect (field-reported disappear/reappear; bench
  /// D10). Display always sees the last SETTLED table; filing and sending
  /// keep using the live one via [_liveChannelByIdKey].
  List<Channel> get channels => List.unmodifiable(
        _isSyncingChannels ? _previousChannelsCache : _channels,
      );

  /// True once this connection's slot map has been confirmed against the
  /// radio. Sends and slot-indexed filing stay blocked while false.
  bool get channelsVerified => _channelsVerified;
  bool get isConnected => _state == MeshCoreConnectionState.connected;
  bool get isLoadingContacts => _isLoadingContacts;

  /// True once this connection's first sync has finished and the radio is not
  /// streaming anything.
  bool get isSynced =>
      _initialSyncComplete &&
      !_awaitingSelfInfo &&
      !_isLoadingContacts &&
      !_isLoadingChannels &&
      !_isSyncingChannels &&
      !_isSyncingQueuedMessages;

  bool get isLoadingChannels => _isLoadingChannels;
  Stream<Uint8List> get receivedFrames => _receivedFramesController.stream;
  Stream<int> get errorStream => _errorStreamController.stream;

  /// The radio could not take another contact: PUSH_CODE_CONTACTS_FULL (an
  /// advert found no free slot to be auto-added), or ERR_CODE_TABLE_FULL
  /// while the table is at its limit. That code alone says nothing about
  /// contacts: the firmware answers it to every send that finds none of its
  /// 16 packet buffers free (DMs, logins, requests, Discover), and a radio
  /// holding 13 contacts was told its list was full (user report,
  /// 2026-10-26).
  Stream<void> get contactTableFullEvents => _contactTableFullController.stream;

  /// Whether the radio holds as many contacts as it can, give or take the
  /// two the list may not have caught up with.
  bool get contactTableFull => _contacts.length + 2 >= _maxContacts;
  Uint8List? get selfPublicKey => _selfPublicKey;
  // Hex of the key bytes currently held, computed once per key object.
  Uint8List? _selfHexSource;
  String _selfHex = '';
  String get selfPublicKeyHex {
    final key = _selfPublicKey;
    if (key == null) return '';
    if (!identical(key, _selfHexSource)) {
      _selfHexSource = key;
      _selfHex = pubKeyToHex(key);
    }
    return _selfHex;
  }
  String? get selfName => _selfName;

  /// True when the radio still has a name its firmware gave it: the first 4
  /// bytes of its public key as hex, its MAC address as hex (some BLE builds,
  /// and the app can't read the MAC, so 12 hex characters counts), or a name
  /// fixed in the build. False while the name is not known yet.
  bool get hasFactoryName {
    final name = _selfName?.trim();
    if (name == null) return false;
    if (name.isEmpty || name == 'NONAME' || name == 'ME25LS01 Chat') {
      return true;
    }
    final key = selfPublicKeyHex;
    if (key.length >= 8 &&
        name.toLowerCase() == key.substring(0, 8).toLowerCase()) {
      return true;
    }
    return RegExp(r'^[0-9a-fA-F]{12}$').hasMatch(name);
  }

  double? get selfLatitude => _selfLatitude;
  double? get selfLongitude => _selfLongitude;
  List<DirectRepeater> get directRepeaters => _directRepeaters;
  bool get isDiscovering => _isDiscovering;

  /// Counts Discover requests sent; a repeater whose
  /// [DirectRepeater.answeredScan] equals it answered the latest one.
  int get discoverScan => _discoverScan;

  DateTime? get discoverStartedAt => _discoverStartedAt;

  /// How long a Discover listens for answers.
  static const discoverWindow = Duration(seconds: 30);
  int? get pendingDiscoverTag => _pendingDiscoverTag;

  /// Tag of the trace this app last sent; replies with any other tag are
  /// someone else's trace the radio happened to hear. Forgotten after a
  /// minute, longer than any trace can take.
  int? get pendingTraceTag => _pendingTraceTag;

  /// The tags of every trace this app sent lately: a trace is tried up to
  /// three times, each with its own tag, and the answer to an earlier try
  /// can come during a later one or after all were given up
  /// ([PathTraceRun]). Each is forgotten after five minutes.
  Set<int> get pendingTraceTags => _recentTraceTags;
  final Set<int> _recentTraceTags = {};
  final Map<int, Timer> _pendingTraceTags = {};

  set pendingTraceTag(int? tag) {
    _pendingTraceTag = tag;
    if (tag != null) {
      _pendingTraceTags[tag]?.cancel();
      _recentTraceTags.add(tag);
      _pendingTraceTags[tag] = Timer(
        const Duration(minutes: 5),
        () {
          _pendingTraceTags.remove(tag);
          _recentTraceTags.remove(tag);
        },
      );
    }
    _traceTagTimer?.cancel();
    if (tag != null) {
      _traceTagTimer = Timer(const Duration(seconds: 60), () {
        _pendingTraceTag = null;
      });
    }
  }
  int? get currentTxPower => _currentTxPower;
  int? get maxTxPower => _maxTxPower;

  int get pathHashByteWidth => _pathHashByteWidth;

  CompanionRadioStats? get latestRadioStats => _latestRadioStats;

  bool get supportsCompanionRadioStats => (_firmwareVerCode ?? 0) >= 8;

  bool get supportsCompanionCli => (_firmwareVerCode ?? 0) >= 14;

  /// The `gps` CLI commands: firmware 1.19, whose ver code is still 14.
  bool get supportsGpsStatus =>
      supportsCompanionCli && firmwareAtLeast(_firmwareVersion, 1, 19);

  /// The GPS as the radio reports it, or null on older firmware or when it
  /// does not answer: its state (`gps`), and with [details] its receiver
  /// (`gps fix`, `gps diag`) for the My location sheet. It becomes
  /// [radioGps] and decides how fresh the position is ([selfGpsIsFresh]).
  Future<RadioGpsStatus?> readGpsStatus({bool details = true}) async {
    if (!isConnected || !supportsGpsStatus) return null;
    final radio = selfPublicKeyHex;
    final RadioGpsStatus? status;
    try {
      Future<String> value(String command) async =>
          CliReply(await companionCli.run(command)).value;
      final state = await value('gps');
      final fix = details ? await value('gps fix') : null;
      final diag = details ? await value('gps diag') : null;
      status = RadioGpsStatus.parse(state: state, fix: fix, diag: diag);
    } on Exception {
      // No answer in time, or the radio dropped between the commands.
      return null;
    }
    // A read that spanned a reconnect may be another radio's.
    if (status != null && isConnected && selfPublicKeyHex == radio) {
      _noteRadioGps(status);
    }
    return status;
  }

  /// The radio's latest GPS report while it counts ([radioGpsCountsFor]),
  /// firmware 1.19. A new one notifies only when it changes what the
  /// position looks like: the My location sheet reads it every second.
  RadioGpsStatus? get radioGps => _radioGps;
  RadioGpsStatus? _radioGps;
  Timer? _radioGpsExpiry;
  Timer? _radioGpsAsked;
  bool _radioGpsAsking = false;

  /// After this, a report no longer counts: the position is judged by its
  /// reading changing again, as on older firmware.
  static const radioGpsCountsFor = Duration(minutes: 2);

  /// The radio is asked at most this often ([askRadioGps]).
  static const radioGpsAskEvery = Duration(seconds: 9);

  /// How long a GPS woken from its sleep looks for a fix
  /// (GPS_PERIODIC_ACQUISITION_TIMEOUT_MS), and the reply's rounding.
  static const _gpsWakeFor = Duration(minutes: 6);

  /// The GPS sleeps between fixes, as set, and its last fix is from its
  /// last wake: it works, though the position is as old as that fix.
  bool get gpsAsleepWithFix {
    final gps = _radioGps;
    final age = gps?.fixAge, period = gps?.period;
    return gps != null &&
        gps.activity == GpsActivity.waiting &&
        age != null &&
        period != null &&
        age <= period + _gpsWakeFor;
  }

  /// Asks for [radioGps] with the position: not while the radio syncs, and
  /// not twice within [radioGpsAskEvery] unless [now], once, for the
  /// receiver's details the My location sheet waits for
  /// ([addGpsDetailViewer]).
  void askRadioGps({bool now = false}) {
    final details = _gpsDetailViewers > 0;
    if (_radioGpsAsking ||
        !supportsGpsStatus ||
        !_initialSyncComplete ||
        ((_radioGpsAsked?.isActive ?? false) &&
            (!now || (_radioGps?.detailed ?? false)))) {
      return;
    }
    _radioGpsAsking = true;
    _radioGpsAsked = Timer(radioGpsAskEvery, () {});
    unawaited(
      readGpsStatus(details: details).whenComplete(() {
        _radioGpsAsking = false;
        // The sheet opened while a read without them was under way.
        if (!details && _gpsDetailViewers > 0) askRadioGps(now: true);
      }),
    );
  }

  /// The radio's report says how old its position is, so a radio standing
  /// still with a fix is current, which its unchanging reading can't show.
  /// While readings are refused as impossible, its fix counts for nothing.
  void _noteRadioGps(RadioGpsStatus status) {
    final wasFresh = selfGpsIsFresh;
    final wasAsleep = gpsAsleepWithFix;
    final wasAt = _selfGpsChangedAt;
    final wasLive = _selfPositionLive;
    final wasPeriod = _gpsPeriod;
    _radioGps = status;
    // The report's mode is the GPS sleep as the radio has it, changed here
    // or elsewhere (its own CLI, another app). On, it always names one: no
    // period is continuous.
    if (_gpsPeriod != null && status.on) {
      _gpsPeriod = status.period ?? Duration.zero;
    }
    _radioGpsExpiry?.cancel();
    _radioGpsExpiry = Timer(radioGpsCountsFor, () {
      _radioGps = null;
      notifyListeners();
    });
    final age = status.on ? status.fixAge : null;
    final refused = _selfGpsCheck.refused > 0;
    final now = DateTime.now();
    if (age != null && !refused) {
      // The age is rounded down: keep a time it allows, else take the
      // oldest one it does.
      final newest = now.subtract(age);
      final oldest = newest.subtract(
        age < const Duration(minutes: 1)
            ? const Duration(seconds: 1)
            : age < const Duration(hours: 1)
            ? const Duration(minutes: 1)
            : const Duration(hours: 1),
      );
      final at = _selfGpsChangedAt;
      if (at == null || at.isAfter(newest) || at.isBefore(oldest)) {
        _selfGpsChangedAt = oldest;
      }
    }
    final left = age == null || refused
        ? Duration.zero
        : selfGpsFreshFor - now.difference(_selfGpsChangedAt!);
    _selfGpsFreshTimer?.cancel();
    _selfGpsFreshTimer = left > Duration.zero
        ? Timer(left, notifyListeners)
        : null;
    // A fix since the radio started: its position is no stored one.
    if (left > Duration.zero) _selfPositionLive = true;
    if (selfGpsIsFresh != wasFresh ||
        gpsAsleepWithFix != wasAsleep ||
        _selfPositionLive != wasLive ||
        _gpsPeriod != wasPeriod ||
        (!selfGpsIsFresh && _selfGpsChangedAt != wasAt)) {
      notifyListeners();
    }
  }

  @visibleForTesting
  void noteRadioGpsForTest(RadioGpsStatus status) => _noteRadioGps(status);

  /// CMD_SET_DEVICE_PIN and the PIN in the device info: firmware 1.4.0
  /// (ver 3) and newer.
  bool get supportsBlePin => (_firmwareVerCode ?? 0) >= 3;

  late final CompanionCliService companionCli = CompanionCliService(this);

  /// Null until probed. Only BLE+WiFi builds of firmware 1.18+ know the
  /// wifi.* CLI keys; the protocol has no capability bit for it.
  bool? get hasWifi => _hasWifi;
  bool? _hasWifi;

  /// The name the radio advertises over Bluetooth, firmware 1.19+: null
  /// until it answered `get ble.name`, which older firmware does not know.
  String? get bleName => _bleName;
  String? _bleName;

  /// Whether the radio's buzzer sounds, on a board that has one, firmware
  /// 1.19+: null where `get buzzer` is not known.
  bool? get buzzerOn => _buzzerOn;
  bool? _buzzerOn;

  /// How long the radio's GPS sleeps between fixes (`gps period`, firmware
  /// 1.19); zero is always on. Null: not known, or older firmware.
  Duration? get gpsPeriod => _gpsPeriod;
  Duration? _gpsPeriod;

  final SecondAppDetector _secondAppDetector = SecondAppDetector();
  bool _secondAppSeen = false;
  bool _secondAppDismissed = false;

  /// Another app seems to be connected to this radio, and the user has not
  /// dismissed the warning this connection.
  bool get secondAppSuspected => _secondAppSeen && !_secondAppDismissed;

  void dismissSecondAppWarning() {
    _secondAppDismissed = true;
    notifyListeners();
  }

  void _noteSecondApp(int replyCode) {
    // During our own handshake, retries and stale frames blur "unrequested".
    if (!_initialSyncComplete || _secondAppSeen) return;
    _secondAppSeen = true;
    _appDebugLogService?.warn(
      'Another app seems to be connected to this radio: got reply code '
      '$replyCode to a request MeshTrax never made',
      tag: 'Connector',
    );
    notifyListeners();
  }

  void _resetSecondApp() {
    _secondAppDetector.reset();
    _secondAppSeen = false;
    _secondAppDismissed = false;
  }

  // Requests the radio answers with RESP_CODE_SENT that are not messages
  // (every RESP_CODE_SENT in companion_radio MyMesh.cpp besides the DM's).
  // Unclaimed, their SENT fell through to "promote the newest pending DM",
  // marking a queued DM sent although it never went out. The telemetry
  // request only answers SENT when it names a contact.
  static const Set<int> _requestCommandsAnsweredBySent = {
    cmdSendLogin,
    cmdSendStatusReq,
    cmdSendTracePath,
    cmdSendTelemetryReq,
    cmdSendBinaryReq,
    cmdSendPathDiscoveryReq,
    cmdSendAnonReq,
  };

  // The writes still waiting for the SENT the radio answers them with, in
  // the order they were written: requests (with who waits for the SENT,
  // [sentFor]) and DMs. A refused one gets ERR instead, which goes to it
  // when it is older than every write waiting for an OK or ERR. One whose
  // answer was lost lapses after [requestSentWindow].
  final List<
    ({int seq, int code, DateTime at, Completer<Uint8List?>? sent})
  >
  _sentClaims = [];
  /// How long a request's SENT can take. The radio can answer seconds
  /// late, while it saves its contacts; one later than this is lost, and
  /// its claim would take the next request's. Whoever waits for a reply
  /// starts its time once the SENT is in.
  static Duration requestSentWindow = const Duration(seconds: 10);
  final Expando<Completer<Uint8List?>> _sentTo = Expando();

  /// Every write, numbered as it goes: the radio answers them in this
  /// order.
  int _writeSeq = 0;

  /// The radio's answer to [frame], a request about to go to [sendFrame]:
  /// its RESP_CODE_SENT, or the ERR it refused it with. The radio answers
  /// in order, so it is this write's, never that of a write just before
  /// it. Null when the answer was lost or the link went.
  Future<Uint8List?> sentFor(Uint8List frame) =>
      (_sentTo[frame] ??= Completer<Uint8List?>()).future;

  /// [frame]'s request is no longer waited on: its claim goes, so a later
  /// request's SENT isn't taken for it should its own be lost.
  void forgetSentFor(Uint8List frame) {
    final waiting = _sentTo[frame];
    if (waiting == null) return;
    final index = _sentClaims.indexWhere((c) => identical(c.sent, waiting));
    if (index >= 0) _endSentClaim(_sentClaims.removeAt(index), null);
  }

  void _recordOutgoing(Uint8List frame, int seq) {
    _secondAppDetector.onSent(frame);
    if (frame.isEmpty) return;
    final code = frame[0];
    if (_isLoadingContacts) {
      if (code == cmdRemoveContact) {
        _downloadDoubt ??= 'a contact was removed while it streamed';
      } else if (code == cmdImportContact ||
          (code == cmdAddUpdateContact &&
              frame.length > pubKeySize &&
              !_downloadedContactKeys.contains(
                pubKeyToHex(frame.sublist(1, 1 + pubKeySize)),
              ))) {
        // Until the list has sent a contact, a write for it may add it back.
        _downloadDoubt ??= 'a contact was added while it streamed';
      }
    }
    if (code != cmdSendTxtMsg &&
        !_requestCommandsAnsweredBySent.contains(code)) {
      return;
    }
    if (code == cmdSendTelemetryReq && frame.length < 4 + pubKeySize) {
      return;
    }
    _sentClaims.add(
      (seq: seq, code: code, at: DateTime.now(), sent: _sentTo[frame]),
    );
  }

  void _lapseSentClaims() {
    final now = DateTime.now();
    while (_sentClaims.isNotEmpty &&
        now.difference(_sentClaims.first.at) > requestSentWindow) {
      _endSentClaim(_sentClaims.removeAt(0), null);
    }
  }

  void _endSentClaim(
    ({int seq, int code, DateTime at, Completer<Uint8List?>? sent}) claim,
    Uint8List? sent,
  ) {
    final waiting = claim.sent;
    if (waiting != null && !waiting.isCompleted) waiting.complete(sent);
  }

  /// A SENT no DM claimed by its ACK: the oldest request's, to whoever
  /// waits for it. With no request waiting it is a DM's the retry service
  /// didn't know (false), and the oldest DM claim goes.
  bool _takeRequestSentClaim(Uint8List frame) {
    _lapseSentClaims();
    final request = _sentClaims.indexWhere((c) => c.code != cmdSendTxtMsg);
    if (request < 0) {
      _takeDmSentClaim();
      return false;
    }
    _endSentClaim(_sentClaims.removeAt(request), frame);
    return true;
  }

  /// A DM's SENT, known by its ACK: its claim, the oldest DM one, goes.
  void _takeDmSentClaim() {
    final index = _sentClaims.indexWhere((c) => c.code == cmdSendTxtMsg);
    if (index >= 0) _sentClaims.removeAt(index);
  }

  /// An ERR answers the oldest write still waiting: a claim older than
  /// every OK/ERR entry takes it (true).
  bool _takeRefusedSentClaim(Uint8List err) {
    _lapseSentClaims();
    if (_sentClaims.isEmpty) return false;
    final entry = _pendingGenericAckQueue.firstOrNull;
    if (entry != null && entry.seq < _sentClaims.first.seq) return false;
    _endSentClaim(_sentClaims.removeAt(0), err);
    return true;
  }

  void _clearSentClaims() {
    for (final claim in _sentClaims) {
      _endSentClaim(claim, null);
    }
    _sentClaims.clear();
  }

  /// The bookkeeping [sendFrame] does before a write, for tests that
  /// replace the transport write.
  @visibleForTesting
  void recordOutgoingForTest(Uint8List frame) =>
      _recordOutgoing(frame, ++_writeSeq);

  @visibleForTesting
  void markInitialSyncCompleteForTest() => _initialSyncComplete = true;

  @visibleForTesting
  void markSelfPositionLiveForTest() => _selfPositionLive = true;

  /// Moves the last GPS change [by] into the past, as a phone that slept
  /// through the freshness timer finds it on waking.
  @visibleForTesting
  void backdateSelfGpsChangeForTest(Duration by) =>
      _selfGpsChangedAt = _selfGpsChangedAt?.subtract(by);

  @visibleForTesting
  void markChannelsVerifiedForTest() => _channelsVerified = true;

  @visibleForTesting
  Future<void> probeWifiForTest() => _probeWifi();

  Future<void> _probeWifi() async {
    if (!supportsCompanionCli) return;
    try {
      final reply = CliReply(await companionCli.run('get wifi.enabled'));
      _hasWifi = reply.kind == CliReplyKind.value;
    } catch (_) {
      return; // No answer: stays unknown until the next connect.
    }
    notifyListeners();
  }

  @visibleForTesting
  Future<void> probeCliSettingsForTest() => _probeCliSettings();

  /// The settings firmware 1.19 added to the radio's CLI: each is shown
  /// only where the radio answers its `get`.
  Future<void> _probeCliSettings() async {
    if (!supportsCompanionCli) return;
    try {
      final name = CliReply(await companionCli.run('get ble.name'));
      _bleName = name.kind == CliReplyKind.value ? name.value : null;
      final buzzer = CliReply(await companionCli.run('get buzzer'));
      _buzzerOn = buzzer.kind == CliReplyKind.value
          ? buzzer.value == 'on'
          : null;
      if (supportsGpsStatus) await readGpsPeriod();
    } catch (_) {
      return; // No answer: they stay unknown until the next connect.
    }
    notifyListeners();
  }

  /// Asks the radio for its GPS sleep ([gpsPeriod]); null when it doesn't
  /// say or doesn't answer.
  Future<Duration?> readGpsPeriod() async {
    if (!isConnected || !supportsGpsStatus) return null;
    try {
      final period = CliReply(await companionCli.run('gps period'));
      _gpsPeriod = period.kind == CliReplyKind.value
          ? _parseGpsPeriod(period.value)
          : null;
    } on Exception {
      return null;
    }
    return _gpsPeriod;
  }

  /// Sets the name the radio advertises over Bluetooth; empty, back to its
  /// own ("MeshCore-" and the node's name). The radio uses it from its
  /// next reboot. False: the radio did not take it.
  Future<bool> setBleName(String name) async {
    try {
      final reply = CliReply(
        await companionCli.run(
          name.isEmpty ? 'set ble.name' : 'set ble.name $name',
        ),
      );
      if (reply.kind != CliReplyKind.value && reply.kind != CliReplyKind.ok) {
        return false;
      }
      final now = CliReply(await companionCli.run('get ble.name'));
      if (now.kind == CliReplyKind.value) _bleName = now.value;
    } catch (_) {
      return false;
    }
    notifyListeners();
    return true;
  }

  /// "0 (continuous)" or the seconds.
  static Duration? _parseGpsPeriod(String value) {
    final seconds = int.tryParse(value.split(' ').first);
    return seconds == null ? null : Duration(seconds: seconds);
  }

  /// Sets how long the radio's GPS sleeps between fixes; zero, always on.
  /// The radio also turns its GPS on. False: the radio did not take it.
  Future<bool> setGpsPeriod(Duration period) async {
    try {
      final reply = CliReply(
        await companionCli.run('gps period ${period.inSeconds}'),
      );
      if (reply.kind != CliReplyKind.ok) return false;
    } catch (_) {
      return false;
    }
    _gpsPeriod = period;
    if (!gpsOn) {
      _currentCustomVars = {...?_currentCustomVars, 'gps': '1'};
      _updateGpsPolling();
    }
    notifyListeners();
    // Its report then shows the new sleep at once (its next fix, Locate
    // now), not at the next poll.
    unawaited(readGpsStatus(details: _gpsDetailViewers > 0));
    return true;
  }

  /// Wakes a GPS asleep between fixes for one now (`gps once`, firmware
  /// 1.19), and reads its report. False: the radio did not take it.
  Future<bool> locateNow() async {
    try {
      final reply = CliReply(await companionCli.run('gps once'));
      if (reply.kind != CliReplyKind.ok) return false;
    } catch (_) {
      return false;
    }
    await readGpsStatus(details: _gpsDetailViewers > 0);
    return true;
  }

  /// Turns the radio's buzzer on or off. False: the radio did not take it.
  Future<bool> setBuzzer(bool on) async {
    try {
      final reply = CliReply(
        await companionCli.run('set buzzer ${on ? 'on' : 'off'}'),
      );
      if (reply.kind != CliReplyKind.ok) return false;
    } catch (_) {
      return false;
    }
    _buzzerOn = on;
    notifyListeners();
    return true;
  }

  int? get currentFreqHz => _currentFreqHz;
  int? get currentBwHz => _currentBwHz;
  int? get currentSf => _currentSf;
  int? get currentCr => _currentCr;
  MeshCoreRadioStateSnapshot? get rememberedNonRepeatRadioState =>
      _rememberedNonRepeatRadioState;
  bool? get autoAddUsers => _autoAddUsers;
  bool? get autoAddRepeaters => _autoAddRepeaters;
  bool? get autoAddRoomServers => _autoAddRoomServers;
  bool? get autoAddSensors => _autoAddSensors;
  bool? get autoAddOverwriteOldest => _overwriteOldest;
  int? get autoAddMaxHops => _autoAddMaxHops;
  int get telemetryModeBase => _telemetryModeBase;
  int get telemetryModeLoc => _telemetryModeLoc;
  int get telemetryModeEnv => _telemetryModeEnv;

  /// What [contact] gets when it asks this radio for telemetry. The
  /// firmware answers only with base allowed and adds location and
  /// environment on top, each by the radio's own setting or, on "Allow by
  /// contact flags", by the contact's flag. Only chat contacts ask, and
  /// only those the radio holds: it cannot read a request from anyone else.
  ({bool base, bool location, bool environment}) telemetryGrantedTo(
    Contact contact,
  ) {
    if (contact.type != advTypeChat || !contact.isActive) {
      return (base: false, location: false, environment: false);
    }
    bool allowed(int mode, bool flag) =>
        mode == teleModeAllowAll || (mode == teleModeAllowFlags && flag);
    final base = allowed(telemetryModeBase, contact.teleBaseEnabled);
    return (
      base: base,
      location: base && allowed(telemetryModeLoc, contact.teleLocEnabled),
      environment: base && allowed(telemetryModeEnv, contact.teleEnvEnabled),
    );
  }

  /// Whether [contact] is allowed this radio's position when it asks for
  /// telemetry.
  bool sharesPositionWith(Contact contact) =>
      telemetryGrantedTo(contact).location;

  /// The radio has a position to give away: typed in, or from its GPS.
  bool get hasSelfPosition => hasValidLocation(selfLatitude, selfLongitude);

  /// Everyone who hears this radio's adverts sees its position.
  bool get advertsSharePosition =>
      advertLocationPolicy != 0 && hasSelfPosition;

  /// [contact] sees this radio's position if it asks now. Counted with the
  /// GPS on or off: boards with their own GPS code (T1000-E, Wireless
  /// Tracker, ...) answer with the last fix or the typed position, the rest
  /// only while the GPS runs, and the app cannot tell them apart.
  bool positionVisibleTo(Contact contact) =>
      hasSelfPosition && sharesPositionWith(contact);

  /// Someone can see this radio's position now: everyone who hears its
  /// adverts, or a contact that may ask for it.
  bool get positionVisible {
    if (!hasSelfPosition) return false;
    if (advertLocationPolicy != 0) return true;
    if (telemetryModeBase == teleModeDeny ||
        telemetryModeLoc == teleModeDeny) {
      return false;
    }
    return contacts.any(sharesPositionWith);
  }

  int get advertLocationPolicy => _advertLocPolicy;
  int get multiAcks => _multiAcks;
  bool? get clientRepeat => _clientRepeat;
  void rememberNonRepeatRadioState(MeshCoreRadioStateSnapshot snapshot) {
    _rememberedNonRepeatRadioState = snapshot;
  }

  int? get firmwareVerCode => _firmwareVerCode;

  /// The Bluetooth PIN saved on the radio; 0 = the radio's default.
  int? get blePin => _blePin;

  /// The radio sends and passes on channel datagrams (companion v1.15,
  /// firmware ver code 11).
  bool get supportsChannelData => (_firmwareVerCode ?? 0) >= 11;
  String? get firmwareVersion => _firmwareVersion;
  Map<String, String>? get currentCustomVars => _currentCustomVars;

  /// The radio lists a `gps` setting only when it detected a GPS module.
  bool get hasGps => _currentCustomVars?.containsKey('gps') ?? false;
  bool get gpsOn => _currentCustomVars?['gps'] == '1';
  int? get batteryMillivolts => _batteryMillivolts;
  int? get storageUsedKb => _storageUsedKb;
  int? get storageTotalKb => _storageTotalKb;
  int get maxContacts => _maxContacts;
  int get maxChannels => _maxChannels;
  Set<String> get knownContactKeys => Set.unmodifiable(_knownContactKeys);
  SyncStatus? get currentSyncStatus {
    // A full contact download is always long enough to deserve the banner,
    // including the manual Refresh Contacts after the initial sync. The
    // incremental pass stays silent once the initial sync is done.
    if (_isLoadingContacts && _contactSyncSince == 0) {
      return SyncStatus.contacts;
    }
    if (_initialSyncComplete) return null;
    if (_awaitingSelfInfo) return SyncStatus.deviceInfo;
    if (_isLoadingContacts) return SyncStatus.contacts;
    if (_isLoadingChannels) return SyncStatus.channels;
    if (_isSyncingQueuedMessages) return SyncStatus.messages;
    return null;
  }

  bool get isSyncingQueuedMessages => _isSyncingQueuedMessages;
  int get queuedMessagesRead => _queuedMessagesRead;
  bool get isSyncingChannels => _isSyncingChannels;
  
  bool isChannelMessageRetrying(String messageId) {
    return _channelRepeatTimers.containsKey(messageId) ||
           _channelMessageTimers.containsKey(messageId) ||
           _repeatWaits.contains(messageId);
  }

  /// My channel rows waiting for repeats that another part of the app
  /// listens for itself (a photo's packets): shown as still going, not as
  /// unheard, until it says the wait is over.
  final Set<String> _repeatWaits = {};

  /// My channel row [messageId] waits for repeats, or no longer does.
  void waitForRepeats(String messageId, {required bool waiting}) {
    final changed = waiting
        ? _repeatWaits.add(messageId)
        : _repeatWaits.remove(messageId);
    if (changed) notifyListeners();
  }

  /// Marks my channel row [messageId] failed: a photo whose packets the
  /// radio stopped taking.
  Future<void> failOwnSend(String messageId) async {
    final (updated, _) = await _channelMessageStore.updateAnyByMessageId(
      messageId,
      (m) => m.isOutgoing
          ? m.copyWith(status: ChannelMessageStatus.failed)
          : m,
    );
    if (updated) notifyListeners();
  }

  /// Marks my channel row [messageId] sent again after [failOwnSend]: it
  /// goes again.
  Future<void> markOwnSent(String messageId) async {
    final (updated, _) = await _channelMessageStore.updateAnyByMessageId(
      messageId,
      (m) => m.isOutgoing && m.status == ChannelMessageStatus.failed
          ? m.copyWith(status: ChannelMessageStatus.sent)
          : m,
    );
    if (updated) notifyListeners();
  }

  /// Writes on my channel row [messageId] what was heard of it, for a send
  /// that hears its own copies (a photo's packets): the [copies] heard, the
  /// [paths] they came through in [pathHashSize]-byte codes, and delivered
  /// once [delivered]. A delivered row stays delivered.
  Future<void> recordOwnRepeats(
    String messageId, {
    required int copies,
    required List<Uint8List> paths,
    required int pathHashSize,
    required bool delivered,
  }) async {
    final (updated, _) = await _channelMessageStore.updateAnyByMessageId(
      messageId,
      (m) => !m.isOutgoing
          ? m
          : _withHeardPaths(m, paths, pathHashSize).copyWith(
              repeatCount: copies,
              status: delivered ? ChannelMessageStatus.delivered : m.status,
            ),
    );
    if (updated) notifyListeners();
  }

  /// [m] with the paths of a copy of it, [heard] in [width]-byte codes,
  /// among those it keeps ([PathHelper.keepHeardPaths]): it shows the
  /// longest. [hops]: the hop count of a copy that came with no path. A
  /// hop count in narrower codes than the row keeps says as little as a
  /// path in them, the copy's and the row's own alike.
  ChannelMessage _withHeardPaths(
    ChannelMessage m,
    List<Uint8List> heard,
    int width, {
    int? hops,
  }) {
    final kept = PathHelper.keepHeardPaths(
      m.pathVariants,
      m.pathHashSize,
      heard,
      width,
    );
    var longest = Uint8List(0);
    for (final p in kept.paths) {
      if (p.length > longest.length) longest = p;
    }
    return m.copyWith(
      pathBytes: longest,
      pathHashSize: kept.width,
      pathLength: _mergePathLength(
        m.pathHashSize < kept.width ? null : m.pathLength,
        width < kept.width ? null : hops,
        longest,
        kept.width,
      ),
      pathVariants: kept.paths,
    );
  }

  /// A repeater's transmission reached this radio in the last 10 minutes
  /// (MessageRetryService.repeaterHeardWindow).
  bool get repeaterHeardRecently =>
      _retryService?.repeaterHeardRecently ?? false;

  /// A repeater's transmission reached this radio within [window].
  bool repeaterHeardWithin(Duration window) =>
      _retryService?.repeaterHeardWithin(window) ?? false;

  /// Channel retries in App settings: how often a channel message no
  /// repeater passed on goes again (0 to 3).
  int get channelRetries =>
      _appSettingsService?.settings.maxChannelMessageRetries ?? 1;

  /// Whether channel slot [channelIndex] is Nearby only: its sends go out
  /// zero hop, whatever they ask for.
  bool isNearbyOnlyChannel(int channelIndex) {
    final channel = _findChannelByIndex(channelIndex);
    return channel != null && _isNearbyOnly(channel.idKey);
  }
  int get channelSyncProgress =>
      _isSyncingChannels && _totalChannelsToRequest > 0
      ? ((_nextChannelIndexToRequest / _totalChannelsToRequest) * 100).round()
      : 0;
  int get loadedChannelsCount => _nextChannelIndexToRequest;
  int get expectedChannelsCount => _totalChannelsToRequest;
  int get loadedContactsCount => _loadedContactsCount;
  int get expectedContactsCount => _expectedContactsCount;
  int get contactsSyncProgress =>
      _isLoadingContacts && _expectedContactsCount > 0
          ? ((_loadedContactsCount / _expectedContactsCount) * 100).round()
          : 0;
  int? get batteryPercent => _batteryMillivolts == null
      ? null
      : estimateBatteryPercentFromMillivolts(
          _batteryMillivolts!,
          _batteryChemistryForDevice(),
        );
  RepeaterBatterySnapshot? getRepeaterBatterySnapshot(String contactKeyHex) =>
      _repeaterBatterySnapshots[contactKeyHex];
  int? getRepeaterBatteryMillivolts(String contactKeyHex) =>
      _repeaterBatterySnapshots[contactKeyHex]?.millivolts;

  void updateRepeaterBatterySnapshot(
    String contactKeyHex,
    int millivolts, {
    String source = 'unknown',
  }) {
    if (contactKeyHex.isEmpty || millivolts <= 0) return;
    final previous = _repeaterBatterySnapshots[contactKeyHex];
    final snapshot = RepeaterBatterySnapshot(
      millivolts: millivolts,
      updatedAt: DateTime.now(),
      source: source,
    );
    _repeaterBatterySnapshots[contactKeyHex] = snapshot;
    if (previous?.millivolts != millivolts) {
      notifyListeners();
    }
  }

  String _batteryChemistryForDevice() {
    final deviceId = _device?.remoteId.toString();
    if (deviceId == null || _appSettingsService == null) return 'nmc';
    return _appSettingsService!.batteryChemistryForDevice(deviceId);
  }

  /// Deletes [message]; [byUser] when the user asked for it, not when a
  /// retry replaces it.
  Future<void> deleteMessage(Message message, {bool byUser = false}) async {
    await _messageStore.deleteMessage(
      message.senderKeyHex,
      message.messageId,
    );
    if (byUser) {
      unawaited(HistoryRecordStore.instance.noteContactDelete(
        contactKey: message.senderKeyHex,
        scope: _messageStore.publicKeyHex,
        messageId: message.messageId,
        text: message.text,
      ));
    }
    _contactOrphanRows[message.senderKeyHex]
        ?.removeWhere((o) => o.messageId == message.messageId);
    notifyListeners();
  }

  /// A contact became known this session: ensure its read watermark exists
  /// so pre-existing history never floods unread (Phase 3d — messages live
  /// in the database and reach the UI through watched queries).
  Future<void> _loadMessagesForContact(String contactKeyHex) async {
    await _messageStore.initializeReadMarkIfAbsent(contactKeyHex);
  }

  Channel? _liveChannelByIdKey(String idKey) {
    for (final c in _channels) {
      if (c.idKey == idKey) return c;
    }
    return null;
  }

  /// Live stream of a channel's messages — the UI's ONLY read path.
  /// Ordering, paging, and dedup belong to the database (Phase 3d);
  /// identity is the key, so slot churn and resyncs can't blank a screen.
  Stream<List<ChannelMessage>> watchChannelMessages(
    Channel channel, {
    int limit = 200,
  }) =>
      _channelMessageStore.watchChannelMessages(channel.idKey, limit: limit);

  /// One-shot read for non-reactive consumers (export, bench).
  Future<List<ChannelMessage>> loadChannelMessagesFor(Channel channel) =>
      _channelMessageStore.loadChannelMessages(channel.idKey);

  /// The unread message standing highest in the chat, for the New-messages
  /// line, among the [count] newest arrivals; null when [count] is 0.
  Future<ChannelMessage?> oldestUnreadChannelMessage(
    Channel channel,
    int count,
  ) =>
      _channelMessageStore.oldestUnread(channel.idKey, count);

  /// How many messages stand below [messageId] in the chat; null when it is
  /// not stored.
  Future<int?> channelMessageFromNewest(Channel channel, String messageId) =>
      _channelMessageStore.fromNewest(channel.idKey, messageId);

  /// The map's pin candidates, by channel identity key: messages that could
  /// carry a Location or SOS pin, in [loadChannelMessagesFor] order.
  Future<Map<String, List<ChannelMessage>>> loadPossiblePinChannelMessages(
    Iterable<Channel> channels,
  ) => _channelMessageStore.loadPossiblePinMessages(
    channels.map((c) => c.idKey),
  );

  /// SQL-backed full-history search (the channel search UI): matches text
  /// and sender names case-insensitively without loading the history.
  Future<List<({ChannelMessage message, int fromNewest})>>
      searchChannelMessages(Channel channel, String query) =>
          _channelMessageStore.searchChannelMessages(channel.idKey, query);

  /// The stored row [reply] quotes, and how far it sits from the newest row.
  Future<({ChannelMessage message, int fromNewest})?> findChannelReplyTarget(
    Channel channel,
    ChannelMessage reply,
  ) =>
      _channelMessageStore.findReplyTarget(channel.idKey, reply);

  /// Watched unread counts per channel identity (chats-screen badges).
  Stream<Map<String, int>> watchChannelUnreadCounts() =>
      _channelMessageStore.watchUnreadCounts();

  /// Watched newest message per channel identity, with its arrival stamp
  /// (subtitles + tile ordering).
  Stream<Map<String, ({ChannelMessage message, int sortUs, ChannelMessage? unread})>>
      watchChannelLatest() => _channelMessageStore.watchLatestPerChannel();

  // Messages received for a radio slot whose identity the app doesn't know
  // yet. Held until CHANNEL_INFO reveals the slot's channel, then filed by
  // identity — never stored under a bare index.
  final Map<
          int,
          List<
              ({
                ChannelMessage message,
                bool fromBacklog,
                bool leftover,
                DateTime receivedAt,
              })>>
      _pendingUntrackedChannelMessages = {};
  final Set<int> _slotsToRequery = {};
  bool _pendingQueueSyncAfterChannelSync = false;

  /// Set when a forced channel resync arrives while a pass is in flight
  /// (rapid setChannel/deleteChannel): the running pass may already be past
  /// the changed slot, so a follow-up pass runs when it completes.
  bool _pendingForceChannelResync = false;
  // Pubkey of the node whose per-node state is currently loaded; a change
  // means all channel state must be wiped before loading the new node's.
  String? _lastLoadedNodeKey;
  // False from disconnect until a channel sync completes on the current
  // connection. While false the slot->identity map may be stale (slots can
  // be rearranged externally while we're away), so slot-indexed messages
  // must buffer rather than file through it.
  bool _channelsVerified = false;
  // Sends attempted while the map was unverified. Messages file to the DB
  // at once (pending, keyed by the caller's trusted idKey) and transmit when
  // a sync pass completes; reactions wait as raw text (messageId == null).
  final List<({String idKey, String? messageId, String text})>
  _pendingUnverifiedSends = [];
  // Queued sends have no transmit timer of their own — the 30s send timeout is
  // armed only once a frame goes out. Without this a row whose map never
  // re-verifies sits on the pending clock forever, with no failure to retry.
  final Map<String, Timer> _unverifiedSendTimers = {};
  static const Duration _unverifiedSendMaxWait = Duration(seconds: 60);
  // Pending sends stamped before this belong to an earlier run of the app:
  // their timers are gone, so they are failed when the store is scoped.
  final DateTime _startedAt = DateTime.now();
  // Re-attempts a channel sync that died with the connection still up —
  // without it the session stays send-gated until the next reconnect.
  Timer? _channelSyncRetryTimer;

  Future<void> deleteChannelMessage(ChannelMessage message) async {
    final channelIndex = message.channelIndex;
    if (channelIndex == null) return;
    final channel = _findChannelByIndex(channelIndex);
    if (channel == null) return;
    await _channelMessageStore.deleteMessage(channel.idKey, message.messageId);
    unawaited(HistoryRecordStore.instance.noteChannelDelete(
      idKey: channel.idKey,
      scope: _channelMessageStore.publicKeyHex,
      message: message,
    ));
    _channelOrphanRows[channel.idKey]
        ?.removeWhere((o) => o.messageId == message.messageId);
    for (final listener in List.of(channelMessageDeletedListeners)) {
      listener(message.messageId);
    }
    notifyListeners();
  }

  /// Each is told the id of every channel message the user deletes, so
  /// what it keeps for the row goes with it (a photo's files).
  final channelMessageDeletedListeners = <void Function(String messageId)>[];

  /// The names and note the user gave a contact, if any.
  ContactNote? contactNote(String publicKeyHex) =>
      _contactNotes[publicKeyHex.toLowerCase()];

  /// The name the user gave a contact, for lists: its full name, else its
  /// nickname, or null.
  String? realNameFor(String publicKeyHex) =>
      contactNote(publicKeyHex)?.listName;

  /// Saves what the user wrote about a contact; an empty note removes it.
  Future<void> setContactNote(String publicKeyHex, ContactNote note) =>
      _contactNoteStore.save(publicKeyHex, note);

  /// The name the user gave whoever sent a channel message as [senderName],
  /// for the pill beside the handle. Channel messages carry only that
  /// handle, no key, so this matches contacts by it (see
  /// [nicknamesByHandle]).
  ({String name, bool guess})? nicknameForSender(String senderName) {
    final stamp = (contactsStamp, _contactNotes);
    if (_nicknamesByHandleStamp != stamp) {
      _nicknamesByHandle = nicknamesByHandle(
        allContacts,
        (key) => contactNote(key)?.pillName,
        selfPublicKeyHex,
      );
      _nicknamesByHandleStamp = stamp;
    }
    return _nicknamesByHandle![senderName.trim().toLowerCase()];
  }

  /// [nameOf] each chat contact the user named, by handle (trimmed, lower
  /// case). A handle more than one contact uses is a [guess], named after
  /// the one heard most recently.
  @visibleForTesting
  static Map<String, ({String name, bool guess})> nicknamesByHandle(
    Iterable<Contact> contacts,
    String? Function(String publicKeyHex) nameOf,
    String? selfPublicKeyHex,
  ) {
    final seen = <String>{};
    final users = <String, int>{};
    final named = <String, (Contact, String)>{};
    for (final contact in contacts) {
      if (contact.type != advTypeChat ||
          contact.publicKeyHex == selfPublicKeyHex ||
          !seen.add(contact.publicKeyHex)) {
        continue;
      }
      final handle = contact.name.trim().toLowerCase();
      users[handle] = (users[handle] ?? 0) + 1;
      final name = nameOf(contact.publicKeyHex);
      if (name == null) continue;
      final kept = named[handle];
      if (kept == null || contact.lastSeen.isAfter(kept.$1.lastSeen)) {
        named[handle] = (contact, name);
      }
    }
    return {
      for (final MapEntry(:key, :value) in named.entries)
        key: (name: value.$2, guess: users[key]! > 1),
    };
  }

  int getUnreadCountForContact(Contact contact) {
    if (contact.type == advTypeRepeater) return 0;
    return getUnreadCountForContactKey(contact.publicKeyHex);
  }

  int getUnreadCountForContactKey(String contactKeyHex) {
    if (!_shouldTrackUnreadForContactKey(contactKeyHex)) return 0;
    return _contactUnreadByKey[contactKeyHex] ?? 0;
  }

  int getUnreadCountForChannel(Channel channel) {
    return _channelUnreadByIdKey[channel.idKey] ?? 0;
  }

  int getUnreadCountForChannelIndex(int channelIndex) {
    final channel = _findChannelByIndex(channelIndex);
    if (channel == null) return 0;
    return _channelUnreadByIdKey[channel.idKey] ?? 0;
  }

  /// The contacts Chats lists: the saved ones, and any the radio overwrote
  /// while they had unread messages, until those are read (owner, 2026-11-02).
  /// Hidden, such messages were easy to never see.
  List<Contact> get chatContacts => [
        ..._contacts,
        for (final row in _discoveredContacts)
          if (!row.isActive &&
              !_knownContactKeys.contains(row.publicKeyHex) &&
              getUnreadCountForContact(row) > 0)
            row,
      ];

  int getTotalUnreadCount() {
    var total = 0;
    // Both sides come from watched COUNT queries (DB-authoritative).
    for (final contact in chatContacts) {
      total += getUnreadCountForContact(contact);
    }
    for (final count in _channelUnreadByIdKey.values) {
      total += count;
    }
    return total;
  }

  /// Chats (contacts and channels) with at least one unread message. The
  /// channels are the ones the chats list shows ([channels]): during a
  /// resync the live table is half refilled.
  int get unreadChatCount =>
      chatContacts.where((c) => getUnreadCountForContact(c) > 0).length +
      channels.where((ch) => getUnreadCountForChannel(ch) > 0).length;

  /// Marks every chat with unread messages read.
  void markAllRead() => markChatsRead(chatContacts, channels);

  /// Marks the chats of [contacts] and [channels] with unread messages read.
  /// Channels by identity: a slot index may point elsewhere mid-resync.
  void markChatsRead(Iterable<Contact> contacts, Iterable<Channel> channels) {
    for (final contact in contacts) {
      if (getUnreadCountForContact(contact) > 0) {
        markContactRead(contact.publicKeyHex);
      }
    }
    for (final channel in channels) {
      if (getUnreadCountForChannel(channel) == 0) continue;
      channel.unreadCount = 0;
      unawaited(_channelMessageStore.markRead(channel.idKey));
      _notificationService.clearChannelNotification(
        channel.index,
        getTotalUnreadCount(),
      );
    }
    notifyListeners();
  }

  bool isChannelSmazEnabled(int channelIndex) {
    final channel = _findChannelByIndex(channelIndex);
    if (channel == null) return false;
    return _channelSmazEnabled[channel.idKey] ?? false;
  }

  bool isContactSmazEnabled(String contactKeyHex) {
    return _contactSmazEnabled[contactKeyHex] ?? false;
  }

  void ensureContactSmazSettingLoaded(String contactKeyHex) {
    _ensureContactSmazSettingLoaded(contactKeyHex);
  }

  Future<void> loadCachedChannels() async {
    _cachedChannels = await _channelStore.loadChannels();
  }

  void setActiveContact(String? contactKeyHex) {
    if (contactKeyHex != null &&
        !_shouldTrackUnreadForContactKey(contactKeyHex)) {
      _activeContactKey = null;
      return;
    }
    _activeContactKey = contactKeyHex;
    if (contactKeyHex != null) {
      markContactRead(contactKeyHex);
      // First open this session: scan for parked reactions and land any
      // whose target is already stored (see the retroactive pass).
      unawaited(_contactOrphans(contactKeyHex));
    }
  }

  void setActiveChannel(int? channelIndex) {
    _activeChannelIndex = channelIndex;
    if (channelIndex != null) {
      markChannelRead(channelIndex);
      final idKey = _findChannelByIndex(channelIndex)?.idKey;
      if (idKey != null) {
        unawaited(_channelOrphans(idKey));
      }
    }
  }

  void markContactRead(String contactKeyHex) {
    if (!_shouldTrackUnreadForContactKey(contactKeyHex)) return;
    // The read watermark is the unread authority; the watched COUNT
    // updates every consumer.
    unawaited(_messageStore.markRead(contactKeyHex));
    _notificationService.clearContactNotification(
      contactKeyHex,
      getTotalUnreadCount(),
    );
    notifyListeners();
  }

  void markChannelRead(int channelIndex) {
    final channel = _findChannelByIndex(channelIndex);
    if (channel == null) return;
    channel.unreadCount = 0;
    // The read watermark is the unread authority; the watched COUNT updates
    // every consumer.
    unawaited(_channelMessageStore.markRead(channel.idKey));
    _notificationService.clearChannelNotification(
      channelIndex,
      getTotalUnreadCount(),
    );
    notifyListeners();
  }

  Future<void> setChannelSmazEnabled(int channelIndex, bool enabled) async {
    final channel = _findChannelByIndex(channelIndex);
    if (channel == null) return;
    _channelSmazEnabled[channel.idKey] = enabled;
    await _channelSettingsStore.saveSmazEnabled(channel.idKey, enabled);
    notifyListeners();
  }

  Future<void> setContactSmazEnabled(String contactKeyHex, bool enabled) async {
    _contactSmazEnabled[contactKeyHex] = enabled;
    await _contactSettingsStore.saveSmazEnabled(contactKeyHex, enabled);
    notifyListeners();
  }

  Future<void> _loadChannelOrder() async {
    _channelOrder = await _channelOrderStore.loadChannelOrder();
    _applyChannelOrder();
    notifyListeners();
  }

  void initialize({
    required MessageRetryService retryService,
    AppSettingsService? appSettingsService,
    BleDebugLogService? bleDebugLogService,
    AppDebugLogService? appDebugLogService,
    BackgroundService? backgroundService,
  }) {
    _retryService = retryService;
    _appSettingsService = appSettingsService;
    _pathfinderWasOn = appSettingsService?.settings.pathGraphEnabled;
    appSettingsService?.addListener(_onAppSettingsChanged);
    _bleDebugLogService = bleDebugLogService;
    _appDebugLogService = appDebugLogService;
    _backgroundService = backgroundService;
    _usbManager.setDebugLogService(_appDebugLogService);
    _tcpConnector.setDebugLogService(_appDebugLogService);
    if (!_lifecycleObserved) {
      WidgetsBinding.instance.addObserver(this);
      _lifecycleObserved = true;
    }

    // Initialize notification service
    _notificationService.initialize();
    _loadChannelOrder();
    _restoreLastBleDevice();
    _contactNotesSub ??= _contactNoteStore.watchAll().listen((notes) {
      _contactNotes = notes;
      notifyListeners();
    });

    // Initialize retry service callbacks
    _retryService?.initialize(
      RetryServiceConfig(
        sendMessage: _sendMessageDirect,
        maxSendHoldMs: TimeoutHelper.maxSendHoldMs,
        measureLog: _measure,
        sendOnRoute: sendOnRoute,
        addMessage: _addMessage,
        updateMessage: _updateMessage,
        clearContactPath: clearContactPath,
        setContactPath: (contact, path, hops, width) =>
            setContactPath(contact, path, hops, hashSize: width),
        calculateTimeout: (pathLength, messageBytes, {Contact? contact}) =>
            calculateTimeout(
              pathLength: pathLength,
              messageBytes: messageBytes,
              contact: contact,
            ),
        getSelfPublicKey: () => _selfPublicKey,
        pathHashByteWidth: () => _pathHashByteWidth,
        estimateAirtime: _estimateAirtimeMs,
        prepareContactOutboundText: prepareContactOutboundText,
        wireTimestampFor: wireTimestampFor,
        onFloodDelivered: _relearnRoomRouteAfterFlood,
        graphRoutes: (contact, {oneChanceFor}) =>
            graphRouteCandidates?.call(contact, oneChanceFor: oneChanceFor),
        floodsWhateverTheStart: (contact) =>
            graphFloodsWhateverTheStart?.call(contact) ?? false,
        startState: () => graphStartState?.call(),
        sendsMeshTrax: (contact) => sendsMeshTrax(contact.publicKeyHex),
        tryStart: (first) => graphTryStart?.call(first) ?? TryStart.proved,
        oneChance: (contact, textBytes, routeBytes, attempt) =>
            !_goesAsMeshTrax(contact, textBytes) &&
            !standardDmHasTwoChances(contact,
                textBytes: textBytes, routeBytes: routeBytes, attempt: attempt),
        onAttemptResult: _attemptResult,
        onArrivedAfterAll: _arrivedAfterAll,
        hearsPassOnBy: _hearsPassOnBy,
        askWhoHearsMe: () =>
            unawaited(sendRepeaterDiscovery(automatic: true)),
        othersWaitForHearer: () => _packetsWaitForHearer,
        onHeardByRepeater: _resumeWaitingPackets,
        onPassedOn: (contact, selection, {required counts, code, wire}) =>
            onOwnCopyPassedOn?.call(contact, selection,
                counts: counts, number: code, tryNumber: wire),
        onAttemptStarted: (contact, selection, attempt) =>
            onSendAttemptStarted?.call(contact, selection, attempt),
        onAckMatched: (contact, hash) => onAckHeard?.call(contact, hash),
        onLadderEnded: (contactKey, {required delivered}) =>
            onSendLadderEnded?.call(contactKey, delivered: delivered),
        onSendOutcome: (contactKey, {required delivered, required echoHeard}) =>
            onSendOutcome?.call(contactKey,
                delivered: delivered, echoHeard: echoHeard),
        onFloodAttemptEnded: (contact, {required delivered}) =>
            onFloodAttemptEnded?.call(contact, delivered: delivered),
        floodScoped: () => _passingCopyScopeKey != null,
        appSettingsService: appSettingsService,
        debugLogService: _appDebugLogService,
      ),
    );
  }

  Future<void> loadContactCache() async {
    final cached = await _contactStore.loadContacts();
    _knownContactKeys
      ..clear()
      ..addAll(cached.map((c) => c.publicKeyHex));
    _contacts
      ..clear()
      ..addAll(cached);
    for (final contact in cached) {
      _ensureContactSmazSettingLoaded(contact.publicKeyHex);
    }
  }

  Future<void> _loadDiscoveredContactCache(Future<void> contactsLoaded) async {
    final cached = await _discoveryContactStore.loadContacts();
    await contactsLoaded;
    // Merge, never clobber: anything discovered while this load was in
    // flight is newer than its cached row and must survive.
    final live = {for (final c in _discoveredContacts) c.publicKeyHex};
    // Rows are stored unsaved. Left so, each saved contact would be listed
    // twice until a download ends, and tapping the row would overwrite the
    // radio's record of it.
    _discoveredContacts.addAll(
      cached
          .where((c) => !live.contains(c.publicKeyHex))
          .map(
            (c) => c.copyWith(
              isActive: _knownContactKeys.contains(c.publicKeyHex),
            ),
          ),
    );
  }

  Future<void> loadChannelSettings({int? maxChannels}) async {
    _channelSmazEnabled.clear();
    final known = _channels.isNotEmpty ? _channels : _cachedChannels;
    for (final channel in known) {
      if (channel.isEmpty) continue;
      _channelSmazEnabled[channel.idKey] =
          await _channelSettingsStore.loadSmazEnabled(channel.idKey);
    }
  }

  /// After an incoming flood (a channel message, or a DM that came as one),
  /// wait before TX so we do not collide with repeaters still passing it
  /// on. With companion stats, scale wait by RF conditions (up to
  /// [_contactMsgBackoffMaxMs]); otherwise use [_contactMsgBackoffFallbackMs].
  ///
  /// Field, 2026-11-28: the wait ran to 13 s before most DMs. It was up to
  /// 15 s, it followed a routed DM too, which no repeater passes on after
  /// it has arrived, and its clock started again whenever the radio's
  /// airtime counter moved, which on a busy mesh is always. The radio
  /// itself never sends over a packet it is receiving (Dispatcher.cpp
  /// checkSend: it rechecks every 200 ms), and the app's line to the air ([AirQueue]) then
  /// waits for the air it can hear to go quiet.
  int _contactMessageBackoffTargetMs() {
    if (!supportsCompanionRadioStats || _latestRadioStats == null) {
      return _contactMsgBackoffFallbackMs;
    }
    final stats = _latestRadioStats!;
    final nf = stats.noiseFloorDbm.toDouble();
    // Quieter (more negative) → lower score; noisier → higher.
    const noiseQuietDbm = -118.0;
    const noiseNoisyDbm = -88.0;
    final noiseT = ((nf - noiseQuietDbm) / (noiseNoisyDbm - noiseQuietDbm))
        .clamp(0.0, 1.0);

    final snr = stats.lastSnrDb;
    const snrGood = 12.0;
    const snrBad = -2.0;
    final snrT = (1.0 - ((snr - snrBad) / (snrGood - snrBad))).clamp(0.0, 1.0);

    final airBusy = _recentAirtimeBusyFraction();
    final severity = (math.max(noiseT, snrT) * 0.82 + airBusy * 0.18).clamp(
      0.0,
      1.0,
    );

    return (_contactMsgBackoffMinMs +
            severity * (_contactMsgBackoffMaxMs - _contactMsgBackoffMinMs))
        .round();
  }

  /// 1.0 shortly after TX/RX airtime counters increase, decaying to 0 over ~8s.
  double _recentAirtimeBusyFraction() {
    final sw = _airtimeBumpStopwatch;
    if (sw == null || !sw.isRunning) return 0;
    final ms = sw.elapsedMilliseconds;
    const windowMs = 8000;
    if (ms >= windowMs) return 0;
    return 1.0 - (ms / windowMs);
  }

  /// How long until others' air counts as quiet: after a flooded message
  /// that just came in, it is still being passed on; then the radio must
  /// have heard nothing for [radioQuietMs]. Zero when it is.
  Duration get channelQuietIn {
    final now = DateTime.now();
    final flood = _lastChannelMsgRxTime.isAfter(_lastContactMsgRxTime)
        ? _lastChannelMsgRxTime
        : _lastContactMsgRxTime;
    final backoff = _contactMessageBackoffTargetMs() -
        now.difference(flood).inMilliseconds;
    final quiet =
        radioQuietMs - now.difference(_lastRadioRxTime).inMilliseconds;
    return Duration(milliseconds: math.max(0, math.max(backoff, quiet)));
  }

  /// [channelQuietIn], and our own last packet too: the air is not quiet
  /// while it goes, nor for [radioQuietMs] after, while it is passed on
  /// ([AirQueue.quietIn]). Local repair spreads from others' air only, so
  /// keeps to [channelQuietIn] (QUICKFIX, 2026-12-18).
  Duration _airQuietIn() {
    final own = radioQuietMs -
        DateTime.now().difference(_ownSendEnd).inMilliseconds;
    final others = channelQuietIn;
    return own > others.inMilliseconds
        ? Duration(milliseconds: own)
        : others;
  }

  /// When this radio's last packet ends on the air: the air is not quiet
  /// while it goes, nor while it is passed on.
  DateTime _ownSendEnd = DateTime.fromMillisecondsSinceEpoch(0);

  /// Moves on with every packet heard or sent ([AirQueue.heard]).
  int _airHeard = 0;

  /// The line to the air every packet of the app's takes its turn in.
  late final AirQueue _air = AirQueue(
    quietIn: _airQuietIn,
    heard: () => _airHeard,
    airtimeMs: (bytes) => estimatePacketAirtimeMs(bytes),
    say: (line) => _appDebugLogService?.info(line, tag: 'Connector'),
  );

  /// The random spread a held send waits ([AirQueue.random]); a test sets
  /// its own.
  @visibleForTesting
  set quietSpread(math.Random random) => _air.random = random;

  /// Frames that go straight to the air, with no turn ([AirQueue]): TRAX's,
  /// off the mesh's frequency and sent again anyway (owner, 2026-12-18).
  final Expando<bool> _straightOut = Expando();

  /// The turn given for the next frame of the app's to go on the air
  /// ([_airTurn]).
  Object? _turnGiven;

  /// Waits for a turn on the air for a packet of [bytes]; the next frame
  /// that goes on the air takes it. The caller hands it back once that
  /// frame went, or when none will ([_dropTurn]).
  Future<Object> _airTurn(Air air, int bytes) async {
    final turn = await _air.turn(air, bytes);
    final old = _turnGiven;
    if (old != null) _air.done(old);
    return _turnGiven = turn;
  }

  /// [turn] is over, used or not: the next may come.
  void _dropTurn(Object? turn) {
    if (turn == null) return;
    if (identical(_turnGiven, turn)) _turnGiven = null;
    _air.done(turn);
  }

  @visibleForTesting
  Air? airOfForTest(Uint8List data) => _airOf(data);

  /// Where [data] takes its turn on the air; null when it does not go on
  /// the mesh's air from here.
  Air? _airOf(Uint8List data) {
    if (data.isEmpty || _straightOut[data] == true) return null;
    switch (data[0]) {
      case cmdSendTxtMsg:
      case cmdSendTelemetryReq:
        // With no contact key it asks this radio for its own GPS and
        // sensors: the radio answers itself and nothing goes on the air.
        // Polled every 3 s while the map follows, it must not take a turn
        // or count as a packet of this phone's.
        return data.length > 4 ? Air.waiting : null;
      case cmdSendLogin:
      case cmdSendStatusReq:
      case cmdSendTracePath:
      case cmdSendBinaryReq:
      case cmdSendPathDiscoveryReq:
      case cmdSendControlData:
      case cmdSendAnonReq:
      case cmdSendRawPacket:
        return Air.waiting;
      case cmdSendChannelTxtMsg:
      case cmdSendSelfAdvert:
        return Air.message;
      case cmdSendChannelData:
        return Air.bulk;
    }
    return null;
  }

  /// A channel packet's size on the air as the radio builds it, sealing
  /// [plainBytes]: its header and path length, the channel's hash, a MAC
  /// and the AES blocks (BaseChatMesh sendGroupMessage, sendGroupData).
  static int _channelPacketBytes(int plainBytes) =>
      2 + 1 + 2 + ((plainBytes + 15) ~/ 16) * 16;

  /// A channel text's: its time and flags, then "name: text".
  int _channelTextBytes(String text) => _channelPacketBytes(
      5 + utf8.encode('${_selfName ?? ''}: $text').length);

  Future<void> _sendMessageDirect(
    Contact contact,
    String text,
    int attempt,
    int timestampSeconds,
  ) async {
    if (!isConnected || text.isEmpty) return;
    Object? airTurn;
    try {
      airTurn = await _airTurn(Air.waiting,
          _standardDmBytes(utf8.encode(text).length, attempt, contact));
      // An earlier copy's ACK came during the wait: this one would only be
      // ACKed again, and its SENT would find no message waiting for it. Or
      // its attempt ended during the wait: sent now, it would be taken for
      // the next attempt.
      final retry = _retryService;
      if (retry != null &&
          !retry.awaitsAck(
              contact.publicKeyHex, timestampSeconds, text, attempt)) {
        _dropTurn(airTurn);
        appLogger.info(
          'Not sending attempt $attempt to ${contact.name}: it was '
          'delivered, heard passed on, or its turn ended while it waited '
          'for a quiet radio',
          tag: 'AckHash',
        );
        return;
      }
      await _rechooseIfRouteChanged(contact, timestampSeconds, text);
      final outboundText = prepareContactOutboundText(contact, text);
      // The wait is over: the radio's answer is due from now.
      retry?.radioTakes(contact.publicKeyHex, timestampSeconds, text);
      // Known to run MeshTrax as this try goes: it then says which way it
      // went, MeshTrax's or, when it could not, the firmware's.
      final theirsRunsMeshTrax = runsMeshTrax(contact.publicKeyHex);
      // Its name: the ACK code it expects, the same for either kind.
      final me = _selfPublicKey;
      final code = me == null
          ? null
          : MessageRetryService.computeExpectedAckHash(
              wireTimestampFor(contact, timestampSeconds),
              attempt,
              outboundText,
              me);
      final ours = code != null &&
          await _sendMeshTraxDm(
              contact, text, attempt, timestampSeconds, code);
      if (theirsRunsMeshTrax) {
        retry?.noteSentVia(contact.publicKeyHex, timestampSeconds, text,
            meshTrax: ours);
      }
      if (ours) return;
      if (!_fitsStandardDm(contact, text)) {
        // Too long for a standard DM, and this try could not go as
        // MeshTrax's (a route longer than the text leaves room for): it is
        // not sent, and the next try takes another way.
        _dropTurn(airTurn);
        appLogger.info(
          'Attempt $attempt to ${contact.name} not sent: the text fits a '
          'MeshTrax DM only, and this try could not go as one',
          tag: 'AckHash',
        );
        return;
      }
      if (code != null) {
        _noteTry(contact, timestampSeconds, attempt, text, code);
      }
      await sendFrame(
        buildSendTextMsgFrame(
          contact.publicKey,
          outboundText,
          // A number above 3 rides in the radio's tail byte, which a text
          // over [maxTextBytesForLateAttempt] has no room for: the radio
          // refuses it (BaseChatMesh::composeMsgPacket). Such a try goes
          // under its own number, which names the same ACK: a long standard
          // DM goes once a try (dm-rules.md, "No packet twice").
          attempt: utf8.encode(outboundText).length > maxTextBytesForLateAttempt
              ? attempt & 3
              : attempt,
          timestampSeconds: wireTimestampFor(contact, timestampSeconds),
        ),
      );
    } catch (e) {
      appLogger.error('Failed to send message: $e', tag: 'Connector');
    } finally {
      _dropTurn(airTurn);
    }
  }

  // My tries, by [_tryId]: how each went ([_MyTry]); and the radio they
  // went from.
  final Map<String, _MyTry> _myTries = {};
  String? _myTriesRadio;

  /// Names a try of mine to [contactKey]: the ACK code it expects
  /// ([MessageRetryService.computeExpectedAckHash]) and the number it went
  /// out with ([wire]), which a MeshTrax DM carries as its try number.
  /// Pathfinder holds each failure under it, so a delivery takes back only
  /// the try it names (dm-rules.md, section 2, "A timed-out try is told at
  /// once"), even of two messages in one second (review, 2026-12-17).
  static String _tryId(String contactKey, int? code, int? wire) =>
      '$contactKey:$code:$wire';

  /// Try [wire] of the DM [text] to [contact] stamped [stamp], expecting
  /// the ACK [code], goes now: as MeshTrax DM [number], or a standard DM.
  /// Whether its delivery would show an end is judged as it goes, on the
  /// route it goes on: only a standard DM with one chance does, which
  /// their radio alone opens, from its last repeater's copy (dm-rules.md,
  /// "Where a route may end").
  void _noteTry(Contact contact, int stamp, int wire, String text, int code,
      {int? number}) {
    final key = contact.publicKeyHex;
    final id = _tryId(key, code, wire);
    final textBytes =
        utf8.encode(prepareContactOutboundText(contact, text)).length;
    final routeBytes = _routeBytesNow(contact);
    _myTries.remove(id);
    _myTries[id] = _MyTry(key, stamp, code, wire, text, textBytes, routeBytes,
        number: number,
        showsEnd: number == null &&
            !standardDmHasTwoChances(contact,
                textBytes: textBytes,
                routeBytes: routeBytes ?? 0,
                attempt: wire));
    _cap(_myTries);
  }

  /// The bytes of route a try to [contact] goes on now: the route on the
  /// radio for it ([sendOnRoute]), else the one the radio stores; null for
  /// a flood.
  int? _routeBytesNow(Contact contact) {
    final onRadio = _routeOnRadio;
    final route = onRadio != null && onRadio.key == contact.publicKeyHex
        ? onRadio.selection
        : _storedRoute(contact);
    return route == null || route.useFlood
        ? null
        : route.hopCount * route.hashSize;
  }

  /// A standard DM of [textBytes], try number [attempt], as the radio
  /// builds it: on a route of [routeBytes], or as a flood (null), which
  /// alone carries transport codes, when a flood scope is set
  /// (MyMesh::sendFloodScoped; sendDirect adds none).
  int _standardDmSize(int textBytes, int attempt, int? routeBytes) =>
      standardDmPacketBytes(textBytes,
          attempt: attempt,
          routeBytes: routeBytes ?? 0,
          transportCodes: routeBytes == null && _passingCopyScopeKey != null);

  /// A standard DM of [textBytes] to [contact], try number [attempt], on
  /// the way it goes now.
  int _standardDmBytes(int textBytes, int attempt, Contact contact) =>
      _standardDmSize(textBytes, attempt, _routeBytesNow(contact));

  /// How a routed try ended ([RetryServiceConfig.onAttemptResult]), for
  /// Pathfinder: named, and whether its delivery shows an end. One told
  /// failed has had its ACK wait end.
  void _attemptResult(Contact contact, PathSelection route, bool delivered,
      int? tripMs, int? hopsHeard,
      {int? code, int? wire}) {
    final t = _myTries[_tryId(contact.publicKeyHex, code, wire)];
    if (!delivered) t?.failedOn = route;
    onSendAttemptResult?.call(contact, route, delivered, tripMs, hopsHeard,
        showsEnd: t?.showsEnd ?? false, number: code, tryNumber: wire);
  }

  /// A try told failed was acked after all
  /// ([RetryServiceConfig.onArrivedAfterAll]): its failure is taken back.
  void _arrivedAfterAll(Contact contact, PathSelection route, int? hopsHeard,
      {int? code, int? wire}) {
    final t = _myTries[_tryId(contact.publicKeyHex, code, wire)];
    _sayTakenBack(contact, t, wire, 'its ACK came late');
    onSendArrivedAfterAll?.call(contact, route, hopsHeard,
        showsEnd: t?.showsEnd ?? false, number: code, tryNumber: wire);
  }

  /// One line for each failure taken back (the simulator reads it).
  void _sayTakenBack(Contact contact, _MyTry? t, int? wire, String why) {
    _appDebugLogService?.info(
      'Failure taken back: try number $wire of '
      '"${t == null ? '?' : MessageRetryService.shortText(t.text)}" to '
      '${contact.name} arrived after all ($why)',
      tag: 'AckHash',
    );
  }

  /// Pathfinder hooks. The radio reported PATH_UPDATED for a contact and
  /// this is the contact as it now holds it; a direct DM attempt ended;
  /// the retry ladder asks for ranked routes (null while Pathfinder is off).
  void Function(Contact contact)? onFirmwarePathLearned;

  /// A direct DM attempt ended. [showsEnd]: its delivery shows which copy
  /// they opened, a standard DM with one chance (dm-rules.md, "Where a
  /// route may end"). [number] and [tryNumber] name the try: the ACK code
  /// it expects and the number it went out with ([_tryId]).
  void Function(Contact, PathSelection, bool delivered, int? tripMs,
      int? hopsHeard,
      {bool showsEnd, int? number, int? tryNumber})? onSendAttemptResult;

  /// A path packet from [Contact] to this radio was heard: [path]
  /// ([width] bytes a hop) is the way it names for my packets to reach
  /// them, read from the packet itself. The radio stores it and says so
  /// ([onFirmwarePathLearned]), but the contact read back then can already
  /// hold a route the app wrote since.
  void Function(Contact contact, Uint8List path, int width)? onPathReplyHeard;

  /// A repeater was heard passing a packet of mine to [Contact] on, a DM
  /// try or an ACK, sent on [PathSelection]: its first repeater heard this
  /// radio. [counts]: it enters that repeater's record as carried (this
  /// radio listened for it, and the packet had not counted yet); otherwise
  /// it only proves (dm-rules.md, "Its record"). [number] and [tryNumber]
  /// name a try of mine, as [onSendAttemptResult]'s, so the "not heard"
  /// held for it is the one taken back.
  void Function(Contact, PathSelection,
      {bool counts, int? number, int? tryNumber})? onOwnCopyPassedOn;
  void Function(Contact, PathSelection, int attempt)? onSendAttemptStarted;
  void Function(Contact, int ackHash)? onAckHeard;

  /// Pathfinder's routes to a contact, best first. An ACK asks with two
  /// chances, as it always has; a DM's try with the chances it has on each
  /// route.
  RoutesByChance? graphRouteCandidates;

  /// Pathfinder's start in use, in doubt or silent; null while it knows
  /// none of this mesh ([MessageRetryService]).
  StartState? Function()? graphStartState;

  /// Pathfinder floods to [Contact] whatever the start: rule 2, or nothing
  /// known of them ([MessageRetryService]).
  bool Function(Contact contact)? graphFloodsWhateverTheStart;

  /// Pathfinder: whether a route may start at the repeater named now (the
  /// ACK of a DM they sent again, [_sendMeshTraxAck]).
  bool Function(String repeaterHash)? graphStartsRoutesNow;

  /// Pathfinder: what a try whose route starts at the repeater named (null:
  /// none) does before it goes ([MessageRetryService]).
  TryStart Function(String? first)? graphTryStart;

  /// A routed DM or room post of theirs reached this radio itself, the
  /// copy from its last repeater, while connected: their way back works
  /// (rule 2). [packetId] is its payload's fingerprint, the same for every
  /// copy of one packet ([payloadFingerprint]).
  void Function(String contactKey, String packetId)? onTheirRoutedArrival;

  /// A MeshTrax try of mine on [PathSelection], told failed at its timeout,
  /// did not arrive: their next version-1 DM leaves it out (dm-rules.md,
  /// section 2, "A try with no ACK"). [number] and [tryNumber] name it, as
  /// [onSendAttemptResult]'s.
  void Function(Contact contact, PathSelection route,
      {int? number, int? tryNumber})? onMeshTraxTryNotArrived;

  /// A routed ACK of mine on [PathSelection] was listened for and neither
  /// copy was heard passed on: not heard, in its first repeater's record.
  void Function(Contact contact, PathSelection route)? onAckNotPassedOn;

  /// Whether repeater code [hop] ([width] bytes) is one the user told
  /// Pathfinder moves: someone's car repeater, or one riding with this
  /// radio. Null while Pathfinder is off.
  bool Function(List<int> hop, int width)? isCarRepeater;

  /// Pathfinder's current distance to a contact in hops, or null when it
  /// has nothing recent (see [estimatedHopsTo]).
  int? Function(Contact contact)? graphDistanceTo;

  /// The last DM ladder to this contact (pubkey hex) ended, [delivered] or
  /// out of attempts.
  void Function(String contactKey, {required bool delivered})?
      onSendLadderEnded;

  /// One message's ladder to this contact (pubkey hex) is over: whether it
  /// was delivered, and whether a repeater was heard echoing a flood of it
  /// (null when no flood of it could have been observed).
  void Function(String contactKey,
      {required bool delivered, required bool? echoHeard})? onSendOutcome;

  /// A flood attempt to [Contact] that went on the air got its ACK, or
  /// its wait ran out (floods never go through [onSendAttemptResult]).
  void Function(Contact, {required bool delivered})? onFloodAttemptEnded;

  /// A DM or room post from [contact] arrived while connected (copies
  /// drained after a reconnect are not passed on): its sender timestamp,
  /// txt_type and text identify the message, so a retry copy repeats them;
  /// [direct] when it came on a route, not a flood. The radio ACKed it
  /// already, on its stored route when [direct].
  void Function(Contact contact, int senderTimestamp, int txtType,
      String text, bool direct)? onContactMessageCopy;

  /// Whether a DM ladder to [contactKey] is running.
  bool isSendingTo(String contactKey) =>
      _retryService?.isSendingTo(contactKey) ?? false;

  /// Attempts one DM gets (the Max Message Retries setting).
  int get messageAttemptBudget => _retryService?.maxRetries ?? 3;

  /// Asks which repeaters hear this radio on the retry service's clock
  /// ([MessageRetryService.askWhoHearsMe]): whether it asked.
  bool askWhoHearsMe() => _retryService?.askWhoHearsMe() ?? false;

  /// Contacts with a DM either way since [since], on this radio.
  Future<Set<String>> contactsWithMessagesSince(DateTime since) =>
      _messageStore.contactsWithMessagesSince(since);

  /// Routes this app wrote into the radio ("width:hex" per contact): a
  /// graph route or a user override. The contact list carries them back
  /// looking like the firmware's own, and they must not be taken as its
  /// word. The width travels with the bytes: the same bytes at another
  /// width are a different route.
  final Map<String, String> _appWrittenPath = {};

  static String _writtenKey(int width, Uint8List path) =>
      '$width:${_hexOf(path)}';

  bool wroteContactPath(Contact contact) =>
      _appWrittenPath[contact.publicKeyHex] ==
      _writtenKey(contact.pathHashSize, contact.path);

  /// Routes the radio learned from each contact (their PATH replies, which
  /// the firmware stores over any route this app wrote), counted, and the
  /// contact refresh each one started.
  final Map<String, int> _routesLearned = {};
  final Map<String, Future<void>> _routeRefreshes = {};

  /// The route [sendOnRoute] put on the radio for the send it is running,
  /// and how many routes the radio had learned from that contact then.
  ({String key, int learned, PathSelection selection})? _routeOnRadio;

  /// Channel sends this app put on air (channel, wire stamp, exact text, and
  /// the row sent from, none for a reaction): only an echo of one of these
  /// is my own echo. Newest last, bounded.
  final List<({int channel, int secs, String text, String? messageId})>
      _ownChannelSends = [];

  void _rememberOwnChannelSend(
    int channel,
    int secs,
    String text, {
    String? messageId,
  }) {
    _ownChannelSends.add(
      (channel: channel, secs: secs, text: text, messageId: messageId),
    );
    if (_ownChannelSends.length > 32) _ownChannelSends.removeAt(0);
    final sentOn = _findChannelByIndex(channel);
    final key = sentOn?.psk;
    final name = _selfName;
    // A Nearby only send reaches no observer server worth asking.
    if (messageId != null &&
        key != null &&
        name != null &&
        !_isNearbyOnly(sentOn!.idKey)) {
      final region = regionService?.regionOf(sentOn.idKey);
      onChannelSendStamped?.call((
        messageId: messageId,
        channelKey: key,
        senderName: name,
        text: text,
        secs: secs,
        region: RegionHelper.isRegionName(region) ? region : null,
      ));
    }
  }

  /// A channel message of mine went on air, first send or resend, with all
  /// that decides its packet's hash: the radio sends `name: text` under
  /// this timestamp, sealed with the channel key (the observer-server hook).
  /// [region] is the channel's own region, which decides which observers
  /// can hear it; null for none.
  void Function(
    ({
      String messageId,
      Uint8List channelKey,
      String senderName,
      String text,
      int secs,
      String? region,
    }) send,
  )? onChannelSendStamped;

  /// A copy of a channel message of mine was heard back, with the hash of
  /// the packet it came in.
  void Function(String messageId, String packetHash)? onOwnChannelEcho;

  /// Whether channel message [messageId] of mine, which only one repeater
  /// carried and no observer heard, may go out once more: observers hear
  /// this radio lately, in that message's region (the observer-server
  /// hook). Null or false: one repeat is enough.
  bool Function(String messageId)? mayResendAfterOneRepeater;

  /// A channel message of mine went out once more after only one repeater
  /// carried it.
  void Function(String messageId)? onResentAfterOneRepeater;

  /// A packet of a group of channel datagrams of mine ([sendChannelPackets])
  /// went out as a flood, first or again, as [blob]: [id] is its send id,
  /// `groupId/n`, and [region] its channel's region if any (the
  /// observer-server hook asks about it, as about a text).
  void Function(
    ({
      String id,
      String groupId,
      int index,
      Uint8List channelKey,
      int dataType,
      Uint8List blob,
      String? region,
    }) packet,
  )? onChannelPacketSent;

  /// Someone else heard this channel message of mine (an observer server
  /// said so). It is on air, so it isn't sent again. Only a repeat my own
  /// radio hears marks it delivered.
  void confirmChannelSendHeard(String messageId) {
    _pendingChannelSentQueue.remove(messageId);
    _channelRepeatTimers.remove(messageId)?.cancel();
    _repeatersHeard.remove(messageId);
    _channelMessageTimers.remove(messageId)?.cancel();
    _channelPackets[messageId]?.settle();
    // The user stopped it: its row stays not sent, though an observer heard
    // a packet that went before the stop (1.13.0 review).
    if (_stoppedGroups.contains(messageId)) return;
    unawaited(() async {
      final (updated, _) = await _channelMessageStore.updateAnyByMessageId(
        messageId,
        (m) => m.isOutgoing &&
                (m.status == ChannelMessageStatus.pending ||
                    m.status == ChannelMessageStatus.failed)
            ? m.copyWith(status: ChannelMessageStatus.sent)
            : m,
      );
      if (updated) notifyListeners();
    }());
    notifyListeners();
  }

  /// A key for the send this echo repeats, or null when it is not mine.
  /// The firmware forwards the app's timestamp unchanged.
  String? _ownChannelSendKey(int channel, int secs, String text) {
    for (final s in _ownChannelSends.reversed) {
      if (s.channel == channel && s.secs == secs && s.text == text) {
        return '$channel:$secs';
      }
    }
    return null;
  }

  /// The row a heard copy of my own message was sent from, matched as
  /// [_ownChannelSendKey] matches, on the copy's decoded text; null when it
  /// is not a copy of a message I sent.
  String? _ownChannelSendRow(int channel, int secs, String decodedText) {
    for (final s in _ownChannelSends.reversed) {
      if (s.messageId != null &&
          s.channel == channel &&
          s.secs == secs &&
          (Smaz.tryDecodePrefixed(s.text) ?? s.text) == decodedText) {
        return s.messageId;
      }
    }
    return null;
  }

  /// First hops already credited per channel packet: copies of one packet
  /// via the same first repeater count once. Insertion-ordered, bounded.
  final Map<String, Set<String>> _channelCopyHops = {};

  bool _firstChannelCopyVia(String packetKey, String firstHop) {
    final hops = _channelCopyHops.putIfAbsent(packetKey, () => <String>{});
    if (_channelCopyHops.length > 128) {
      _channelCopyHops.remove(_channelCopyHops.keys.first);
    }
    return hops.add(firstHop.toUpperCase());
  }

  static String _hexOf(Uint8List bytes) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  /// A channel packet this app decrypted from the radio's raw RX log:
  /// the sender's display name, the path it arrived on and a key that is
  /// the same for every copy of the packet (the path graph hook — a
  /// channel message carries a name, not a pubkey).
  void Function(
    String senderName,
    Uint8List pathBytes,
    int pathHashSize,
    String packetKey,
  )?
  onChannelPacketHeard;

  /// An echo of this radio's own channel message, heard back from the
  /// mesh with the path it travelled. Its first hop is a repeater that
  /// heard this radio directly (the path graph hook).
  void Function(Uint8List pathBytes, int pathHashSize)? onOwnEchoHeard;

  /// A DM or room post the radio decrypted, resolved to a contact: the
  /// frame's raw path_len byte (0xFF = direct) and its signed SNR byte
  /// (null on the pre-V3 frame). The path graph hook — it matches the
  /// message to the raw packet the radio logged a moment earlier.
  void Function(String contactPubkeyHex, int pathLenRaw, int? snrByte)?
      onContactMessageHeard;

  /// A routed DM or room post to this radio that the app opened from a copy
  /// still on its way (see PassingCopy): the contact it came from, the hops
  /// it still had to go at [hopWidth] bytes each, the copy's signed SNR
  /// byte, and its payload as heard, still encrypted (every copy of one send
  /// carries the same bytes; a resend, with its new attempt, does not). The
  /// radio never opened it, and the route it was on never finished, so the
  /// message hooks above don't fire for it. The path graph hook: Pathfinder
  /// decides what, if anything, it proves.
  void Function(
    String contactPubkeyHex,
    List<int> hopsLeft,
    int hopWidth,
    int snrByte,
    Uint8List payload,
  )? onPassingCopyHeard;

  /// The area the radio is in now, as Pathfinder knows it, or null; set by
  /// the path graph service. Only the measurement lines read it, as a
  /// keyed hash ([MeasureLog.area]).
  String? Function()? measureAreaKey;

  /// The measurement lines, written to the debug log while it is on.
  late final MeasureLog _measure = MeasureLog(
    write: (line) => _appDebugLogService?.info(line, tag: 'Measure'),
    areaKey: () => measureAreaKey?.call(),
    salt: _measureSalt,
  );

  static const _measureSaltKey = 'measure_area_salt';

  /// Whether the measurement lines are being written: the debug log is on.
  bool get _measuring => _appDebugLogService?.enabled ?? false;

  /// A copy of a DM or room post to me was opened: which way it came and
  /// how well it was heard.
  void _measureGot(PassingCopy copy, _RawPacket packet, int snrByte) {
    _measure.line('got', {
      'c': MeasureLog.contact(pubKeyToHex(copy.senderKey)),
      'ts': copy.timestamp,
      'n': copy.attempt + 1,
      'room': copy.isRoomPost ? 1 : null,
      'route': packet.isFlood ? 'flood' : 'routed',
      'left': packet.isFlood
          ? null
          : PathHelper.getHopCount(copy.hopsLeft, stride: copy.hopWidth),
      'hops': packet.isFlood ? packet.hopCount : null,
      'r': packet.isFlood
          ? PathHelper.lastHopHex(packet.pathBytes, stride: packet.hashSize)
          : null,
      'w': packet.hashSize,
      'db': snrByte.toSigned(8) / 4,
      'a': _measure.area(),
    });
  }

  /// This phone's secret for the measurement lines' area hashes: made once,
  /// kept in the settings, never written anywhere else. Null without
  /// settings to keep it in, and then no area is written.
  String? _measureSalt() {
    try {
      final prefs = PrefsManager.instance;
      var salt = prefs.getString(_measureSaltKey);
      if (salt == null) {
        final random = math.Random.secure();
        salt = [
          for (var i = 0; i < 16; i++)
            random.nextInt(256).toRadixString(16).padLeft(2, '0'),
        ].join();
        unawaited(prefs.setString(_measureSaltKey, salt));
      }
      return salt;
    } catch (_) {
      return null;
    }
  }

  /// A flooded DM or room post to this radio that the app opened itself
  /// from the copy the radio logged, a sync round-trip before the radio
  /// hands over the decoded message: the contact it came from, the
  /// repeaters that copy crossed at [hopWidth] bytes each (the first one
  /// heard the sender), its signed SNR byte, and its payload as heard.
  /// Raised for the first copy of each send, before the second ACK's route
  /// is chosen. The path graph hook: Pathfinder then ranks the repeater
  /// that just heard them ([onContactMessageHeard] comes too late for that
  /// ACK).
  void Function(
    String contactPubkeyHex,
    Uint8List pathBytes,
    int hopWidth,
    int snrByte,
    Uint8List payload,
  )? onFloodCopyOpened;

  /// The app opened a routed MeshTrax packet from a contact: the first
  /// repeater of [pathBytes], the part of its route it has passed, heard
  /// them. Unlike a flood ([onFloodCopyOpened]) it was addressed to that
  /// repeater alone, so it says nothing of the others near them.
  void Function(
    String contactPubkeyHex,
    Uint8List pathBytes,
    int hopWidth,
    int snrByte,
    Uint8List payload, {
    required bool wholeWay,
  })? onRoutedCopyOpened;

  void _updateMessage(Message message) {
    final contactKey = pubKeyToHex(message.senderKey);
    unawaited(() async {
      final updated = await _messageStore.updateMessage(
        contactKey,
        message.messageId,
        (_) => message,
      );
      if (updated) notifyListeners();

      // A settled reaction send updates the target's reaction status row.
      final reactionInfo = ReactionHelper.parseIncomingReaction(message.text);
      if (reactionInfo != null &&
          (message.status == MessageStatus.delivered ||
              message.status == MessageStatus.failed)) {
        await _setReactionStatus(contactKey, reactionInfo, message.status);
        notifyListeners();
      }
    }());
  }


  Future<void> startScan({
    Duration timeout = const Duration(seconds: 10),
    bool showAll = false,
  }) async {
    if (_state == MeshCoreConnectionState.scanning) return;
    final generation = ++_scanGeneration;

    // Scanning is explicit user intent to pick a device — it outranks any
    // pending auto-reconnect (BLE or TCP), which would otherwise fire
    // mid-scan and yank the connection state out from under the picker.
    _cancelReconnectTimer();

    _scanResults.clear();
    _linuxSystemScanResults.clear();
    _setState(MeshCoreConnectionState.scanning);

    // Ensure any previous scan is fully stopped. Guard with isScanningNow to
    // avoid triggering stale native callbacks when no scan is active.
    if (FlutterBluePlus.isScanningNow) {
      try {
        await FlutterBluePlus.stopScan();
      } catch (e) {
        _appDebugLogService?.warn(
          'stopScan error in startScan (ignored): $e',
          tag: 'BLE Scan',
        );
      }
    }
    await _scanSubscription?.cancel();

    // On iOS/macOS, wait for Bluetooth to be powered on before scanning
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      // Wait for adapter state to be powered on
      final adapterState = await FlutterBluePlus.adapterState.first;
      if (adapterState != BluetoothAdapterState.on) {
        // Wait for the adapter to turn on, with timeout
        await FlutterBluePlus.adapterState
            .firstWhere((state) => state == BluetoothAdapterState.on)
            .timeout(
              const Duration(seconds: 5),
              onTimeout: () {
                _setState(MeshCoreConnectionState.disconnected);
                throw Exception('Bluetooth adapter not available');
              },
            );
      }

      // Add a small delay to allow BLE stack to fully initialize
      await Future.delayed(const Duration(milliseconds: 300));
    }

    if (PlatformInfo.isLinux) {
      await _loadLinuxSystemDevicesForScan(showAll: showAll);
    }

    _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
      _scanResults
        ..clear()
        // The Windows plugin ignores withKeywords and reports every
        // advertiser, so apply the same name filter here.
        ..addAll(
          showAll
              ? radiosFirst(
                  results.where(
                    (result) => _advertisedName(result).isNotEmpty,
                  ),
                )
              : PlatformInfo.isWindows
              ? results.where(_advertisesMeshCoreName)
              : results,
        );
      _mergeLinuxSystemScanResults();
      notifyListeners();
    });

    try {
      await FlutterBluePlus.startScan(
        withKeywords: showAll ? const [] : MeshCoreUuids.deviceNamePrefixes,
        webOptionalServices: [Guid(MeshCoreUuids.service)],
        timeout: timeout,
        androidScanMode: AndroidScanMode.lowLatency,
      );
    } catch (error) {
      _appDebugLogService?.warn('Scan/picker failure: $error', tag: 'BLE Scan');
      _setState(MeshCoreConnectionState.disconnected);
      rethrow;
    }

    await Future.delayed(timeout);
    // A stop-and-rescan inside the timeout owns the scan now; leave it running.
    if (generation == _scanGeneration) await stopScan();
  }

  static String _advertisedName(ScanResult result) =>
      result.advertisementData.advName.isNotEmpty
      ? result.advertisementData.advName
      : result.device.platformName;

  static bool _advertisesMeshCoreName(ScanResult result) {
    final name = _advertisedName(result);
    if (name.isEmpty) return false;
    final lower = name.toLowerCase();
    return MeshCoreUuids.deviceNamePrefixes.any(
      (keyword) => lower.contains(keyword.toLowerCase()),
    );
  }

  /// [results] with the radios first, for the scan that shows every device
  /// (the scanner's filter button): those advertising a known name, then
  /// those advertising the radios' own service under another name, then
  /// the rest. Firmware 1.19 lets the user set the Bluetooth name
  /// (`set ble.name`), and a renamed radio advertises it with no
  /// "MeshCore-" before it: it shows only in this scan (owner, 2026-12-07),
  /// right after the known names, where other gadgets don't push it down.
  @visibleForTesting
  static List<ScanResult> radiosFirst(Iterable<ScanResult> results) {
    final service = Guid(MeshCoreUuids.service);
    final named = <ScanResult>[];
    final renamed = <ScanResult>[];
    final rest = <ScanResult>[];
    for (final result in results) {
      if (_advertisesMeshCoreName(result)) {
        named.add(result);
      } else if (result.advertisementData.serviceUuids.contains(service)) {
        renamed.add(result);
      } else {
        rest.add(result);
      }
    }
    return [...named, ...renamed, ...rest];
  }

  Future<void> _loadLinuxSystemDevicesForScan({required bool showAll}) async {
    try {
      final systemDevices = await FlutterBluePlus.systemDevices([
        Guid(MeshCoreUuids.service),
      ]);
      _linuxSystemScanResults
        ..clear()
        ..addAll(
          systemDevices
              .where(
                (device) =>
                    showAll ||
                    MeshCoreUuids.deviceNamePrefixes.any(
                      device.platformName.startsWith,
                    ),
              )
              .map(
                (device) => ScanResult(
                  device: device,
                  advertisementData: AdvertisementData(
                    advName: device.platformName,
                    txPowerLevel: null,
                    appearance: null,
                    connectable: true,
                    manufacturerData: const <int, List<int>>{},
                    serviceData: const <Guid, List<int>>{},
                    serviceUuids: <Guid>[Guid(MeshCoreUuids.service)],
                  ),
                  rssi: 0,
                  timeStamp: DateTime.now(),
                ),
              ),
        );
      _mergeLinuxSystemScanResults();
      notifyListeners();
    } catch (error) {
      _appDebugLogService?.warn(
        'Failed loading Linux paired/system BLE devices: $error',
        tag: 'BLE Scan',
      );
    }
  }

  void _mergeLinuxSystemScanResults() {
    if (!PlatformInfo.isLinux || _linuxSystemScanResults.isEmpty) {
      return;
    }
    final existingIds = _scanResults
        .map((result) => result.device.remoteId.str)
        .toSet();
    for (final result in _linuxSystemScanResults) {
      if (existingIds.contains(result.device.remoteId.str)) {
        continue;
      }
      _scanResults.add(result);
    }
  }

  Future<void> stopScan() async {
    // Only call FlutterBluePlus.stopScan() when a scan is actually running.
    // Calling it when idle triggers a native BLE completion callback even
    // though no scan was started. After a hot restart Dart has already freed
    // those callback handles, so the callback crashes with
    // "Callback invoked after it has been deleted".
    if (FlutterBluePlus.isScanningNow) {
      try {
        await FlutterBluePlus.stopScan();
      } catch (e) {
        _appDebugLogService?.warn(
          'stopScan error (ignored): $e',
          tag: 'BLE Scan',
        );
      }
    }
    await _scanSubscription?.cancel();
    _scanSubscription = null;

    // A scan started while an attempt ran took the status from it.
    if (_state == MeshCoreConnectionState.scanning) {
      _setState(
        _bleAttempts.running
            ? MeshCoreConnectionState.connecting
            : MeshCoreConnectionState.disconnected,
      );
    }
  }

  Future<List<String>> listUsbPorts() => _usbManager.listPorts();

  void setUsbRequestPortLabel(String label) {
    _usbManager.setRequestPortLabel(label);
  }

  void setUsbFallbackDeviceName(String label) {
    _usbManager.setFallbackDeviceName(label);
  }

  Future<void> connectUsb({
    required String portName,
    int baudRate = 115200,
  }) async {
    if (_state == MeshCoreConnectionState.connecting ||
        _state == MeshCoreConnectionState.connected) {
      _appDebugLogService?.warn(
        'connectUsb ignored: already $_state',
        tag: 'USB',
      );
      return;
    }

    _appDebugLogService?.info(
      'connectUsb: port=$portName baud=$baudRate',
      tag: 'USB',
    );
    _linkTo('usb:$portName');

    await stopScan();
    _cancelReconnectTimer();
    // A service left up by a pending BLE/TCP reconnect has nothing to keep
    // alive now.
    unawaited(_backgroundService?.stop());
    _manualDisconnect = false;
    _usbAccessRefused = false;
    _resetConnectionHandshakeState();
    _activeTransport = MeshCoreTransportType.usb;
    _setState(MeshCoreConnectionState.connecting);

    try {
      await _usbFrameSubscription?.cancel();
      _usbFrameSubscription = null;
      _appDebugLogService?.info('connectUsb: opening serial port…', tag: 'USB');
      await _usbManager.connect(portName: portName, baudRate: baudRate);
      _appDebugLogService?.info(
        'connectUsb: serial port opened, label=${_usbManager.activePortDisplayLabel}',
        tag: 'USB',
      );
      notifyListeners();
      if (PlatformInfo.isWeb) {
        await stopScan();
      }
      // Wait before subscribing so any unsolicited boot output from the device
      // flows through _frameController with no listener and is discarded.
      // This prevents stale/partial frames from confusing the decoder.
      await Future<void>.delayed(const Duration(milliseconds: 2000));
      if (_state != MeshCoreConnectionState.connecting) {
        // Cancelled while the radio settled.
        await _usbManager.disconnect();
        return;
      }
      _usbFrameSubscription = _usbManager.frameStream.listen(
        _handleFrame,
        onError: (error, stackTrace) {
          _appDebugLogService?.error('USB transport error: $error', tag: 'USB');
          unawaited(disconnect(manual: false));
        },
        onDone: () {
          _appDebugLogService?.warn('USB frame stream ended', tag: 'USB');
          unawaited(disconnect(manual: false));
        },
      );

      _setState(MeshCoreConnectionState.connected);
      _pendingInitialChannelSync = true;
      _appDebugLogService?.info(
        'connectUsb: requesting device info…',
        tag: 'USB',
      );
      await _requestDeviceInfo();
      // Cancel the periodic APP_START retry timer. On USB (reliable transport)
      // repeated APP_START commands can interrupt the device's initialization
      // sequence, preventing it from ever completing a SELF_INFO response.
      _selfInfoRetryTimer?.cancel();
      _selfInfoRetryTimer = null;
      _startBatteryPolling();
      _startChannelLoadPolling();
      if (_radioStatsPollRefCount > 0) _startRadioStatsPolling();
      // Wait for SELF_INFO in up to three windows (7s + 7s + 6s = 20s total).
      // Shorter windows with spaced retries are more reliable than one 15s wait:
      // if the device is still booting when the initial APP_START is sent it may
      // miss it, and 15s without a retry means we depend on a single lucky send.
      // Retries are spaced ≥7s apart so we don't spam the device mid-boot.
      var gotSelfInfo = await _waitForSelfInfo(
        timeout: const Duration(seconds: 7),
      );
      if (!gotSelfInfo && isConnected) {
        _appDebugLogService?.warn(
          'connectUsb: no SELF_INFO after 7s, retrying…',
          tag: 'USB',
        );
        await sendFrame(buildAppStartFrame());
        gotSelfInfo = await _waitForSelfInfo(
          timeout: const Duration(seconds: 7),
        );
      }
      if (!gotSelfInfo && isConnected) {
        _appDebugLogService?.warn(
          'connectUsb: no SELF_INFO after 14s, retrying…',
          tag: 'USB',
        );
        await sendFrame(buildAppStartFrame());
        gotSelfInfo = await _waitForSelfInfo(
          timeout: const Duration(seconds: 6),
        );
      }
      if (!gotSelfInfo) {
        throw StateError('Timed out waiting for SELF_INFO during connect');
      }
      _usbSessionEstablished = true;
      unawaited(_persistLastUsbPort(_usbManager.activePortKey ?? portName));

      _appDebugLogService?.info('connectUsb: syncing time…', tag: 'USB');
      await syncTime();
      _appDebugLogService?.info('connectUsb: complete', tag: 'USB');
    } catch (error) {
      _appDebugLogService?.error('USB connection error: $error', tag: 'USB');
      if (!shouldIgnoreLateUsbConnectError(
        state: _state,
        activeTransport: _activeTransport,
      )) {
        await disconnect(manual: false);
      }
      rethrow;
    }
  }

  Future<void> connectTcp({required String host, required int port}) async {
    if (_state == MeshCoreConnectionState.connecting ||
        _state == MeshCoreConnectionState.connected) {
      _appDebugLogService?.warn(
        'connectTcp ignored: already $_state',
        tag: 'TCP',
      );
      return;
    }

    final attempt = ++_tcpConnectAttempt;
    _appDebugLogService?.info('connectTcp: endpoint=$host:$port', tag: 'TCP');
    _linkTo('tcp:$host:$port');

    await stopScan();
    _cancelReconnectTimer();
    _manualDisconnect = false;
    _resetConnectionHandshakeState();
    _activeTransport = MeshCoreTransportType.tcp;
    _setState(MeshCoreConnectionState.connecting);

    try {
      Future<void> handleTcpConnectAbort({required String message}) async {
        _appDebugLogService?.warn(message, tag: 'TCP');
        final shouldResetState = shouldResetStateAfterTcpConnectAbort(
          state: _state,
          activeTransport: _activeTransport,
        );
        if (shouldResetState) {
          await disconnect(manual: false);
          return;
        }
        if (_tcpConnector.isConnected) {
          await _tcpConnector.disconnect();
        }
      }

      await _tcpConnector.cancelFrameSubscription();
      await _tcpConnector.connect(host: host, port: port);
      // Its socket, opened late, was closed already.
      if (attempt != _tcpConnectAttempt) return;
      final isTcpConnectCancelled =
          _activeTransport != MeshCoreTransportType.tcp ||
          _state != MeshCoreConnectionState.connecting ||
          !_tcpConnector.isConnected;
      if (isTcpConnectCancelled) {
        await handleTcpConnectAbort(
          message:
              'connectTcp aborted before handshake: state=$_state transport=$_activeTransport connected=${_tcpConnector.isConnected}',
        );
        return;
      }
      notifyListeners();

      await Future<void>.delayed(const Duration(milliseconds: 200));
      if (attempt != _tcpConnectAttempt) return;
      final isTcpConnectCancelledAfterDelay =
          _activeTransport != MeshCoreTransportType.tcp ||
          _state != MeshCoreConnectionState.connecting ||
          !_tcpConnector.isConnected;
      if (isTcpConnectCancelledAfterDelay) {
        await handleTcpConnectAbort(
          message:
              'connectTcp aborted after connect delay: state=$_state transport=$_activeTransport connected=${_tcpConnector.isConnected}',
        );
        return;
      }
      _tcpConnector.listenFrames(
        onFrame: _handleFrame,
        onError: (error, stackTrace) {
          _appDebugLogService?.error('TCP transport error: $error', tag: 'TCP');
          unawaited(disconnect(manual: false));
        },
        onDone: () {
          _appDebugLogService?.warn('TCP frame stream ended', tag: 'TCP');
          unawaited(disconnect(manual: false));
        },
      );

      _setState(MeshCoreConnectionState.connected);
      // Only once the socket is up: a wrong address must not leave a
      // WiFi-locked foreground service running with nothing connected.
      unawaited(_backgroundService?.start(wifiLock: true));
      // Arm auto-reconnect for this endpoint. Set before the SELF_INFO wait
      // on purpose: on a lossy link the handshake frames are exactly what
      // gets eaten, and a drop there must retry like any other drop.
      _lastTcpHost = host;
      _lastTcpPort = port;
      _tcpSessionEstablished = true;
      unawaited(_persistLastTcpEndpoint(host, port));
      _pendingInitialChannelSync = true;
      await _requestDeviceInfo();
      _startBatteryPolling();
      _startChannelLoadPolling();
      if (_radioStatsPollRefCount > 0) _startRadioStatsPolling();

      var gotSelfInfo = await _waitForSelfInfo(
        timeout: const Duration(seconds: 3),
      );
      if (!gotSelfInfo) {
        await refreshDeviceInfo();
        gotSelfInfo = await _waitForSelfInfo(
          timeout: const Duration(seconds: 3),
        );
      }
      if (!gotSelfInfo) {
        throw StateError('Timed out waiting for SELF_INFO during TCP connect');
      }

      await syncTime();
    } catch (error) {
      _appDebugLogService?.error('TCP connection error: $error', tag: 'TCP');
      if (attempt != _tcpConnectAttempt) return;
      final tcpConnectCancelledBeforeHandshake =
          shouldIgnoreLateTcpConnectError(
            manualDisconnect: _manualDisconnect,
            state: _state,
            activeTransport: _activeTransport,
            tcpManagerConnected: _tcpConnector.isConnected,
          );
      if (tcpConnectCancelledBeforeHandshake) {
        _appDebugLogService?.info(
          'Ignoring late TCP connect error after cancellation/switch: state=$_state transport=$_activeTransport',
          tag: 'TCP',
        );
        return;
      }
      await disconnect(manual: false);
      rethrow;
    }
  }

  @visibleForTesting
  static bool shouldIgnoreLateTcpConnectError({
    required bool manualDisconnect,
    required MeshCoreConnectionState state,
    required MeshCoreTransportType activeTransport,
    required bool tcpManagerConnected,
  }) {
    // Another connection took over (or none is left): this attempt's late
    // error is not its to tear down, as for Bluetooth and USB.
    if (activeTransport != MeshCoreTransportType.tcp) return true;
    return manualDisconnect &&
        (state == MeshCoreConnectionState.disconnected ||
            state == MeshCoreConnectionState.disconnecting) &&
        (activeTransport != MeshCoreTransportType.tcp || !tcpManagerConnected);
  }

  /// A USB connect whose error comes after the link was already torn down
  /// (Cancel, or the cable pulled during the SELF_INFO wait) must not
  /// disconnect again: that second disconnect finds the transport reset to
  /// Bluetooth and starts its reconnect loop.
  @visibleForTesting
  static bool shouldIgnoreLateUsbConnectError({
    required MeshCoreConnectionState state,
    required MeshCoreTransportType activeTransport,
  }) =>
      state == MeshCoreConnectionState.disconnected ||
      state == MeshCoreConnectionState.disconnecting ||
      activeTransport != MeshCoreTransportType.usb;

  @visibleForTesting
  static bool shouldResetStateAfterTcpConnectAbort({
    required MeshCoreConnectionState state,
    required MeshCoreTransportType activeTransport,
  }) {
    return state == MeshCoreConnectionState.connecting &&
        activeTransport == MeshCoreTransportType.tcp;
  }

  /// A BLE connect attempt whose error arrives after the connector has moved
  /// on must not run the dropped-link path: that calls `disconnect(manual:
  /// false)`, which clears [_manualDisconnect] and schedules a reconnect. It
  /// is why tapping Disconnect during the initial sync silently reconnected,
  /// and it would also tear down whatever connection took over. Mirrors
  /// [shouldIgnoreLateTcpConnectError].
  @visibleForTesting
  static bool shouldIgnoreLateBleConnectError({
    required bool manualDisconnect,
    required MeshCoreConnectionState state,
    required MeshCoreTransportType activeTransport,
    required bool supersededByNewerAttempt,
  }) {
    if (supersededByNewerAttempt) return true;
    if (activeTransport != MeshCoreTransportType.bluetooth) return true;
    return manualDisconnect &&
        (state == MeshCoreConnectionState.disconnected ||
            state == MeshCoreConnectionState.disconnecting);
  }

  /// [autoRetry] marks an attempt made by the reconnect timer rather than the
  /// user: it keeps the backoff counter and survives a silent handshake.
  /// A link that opened but stayed silent is, on a retry to a radio we were
  /// already talking to, the radio at the edge of range rather than a pairing
  /// problem: the loop keeps going. Every other failure still stops it, and a
  /// user-initiated attempt always stops so the scanner can show the error.
  @visibleForTesting
  static bool shouldKeepAutoReconnect({
    required bool autoRetry,
    required MeshCoreBleFailure kind,
  }) {
    return autoRetry && kind == MeshCoreBleFailure.handshakeTimeout;
  }

  /// Whether a connection that failed in any other way (no link, a GATT
  /// error) stops, rather than handing over to the reconnect loop. Only a
  /// [userTap] that never got as far as connected stops: the scanner shows
  /// its error, and the next tap is a new attempt. The launch auto-connect
  /// and the reconnect after a drop keep retrying, as in 1.13.0, so a radio
  /// left at home or in the car connects again by itself when it's back
  /// (owner, 2026-12-08), and so does a link that drops just after it
  /// opened. Before, a tap that failed went on retrying silently, and every
  /// tap on that radio was ignored while an attempt ran.
  @visibleForTesting
  static bool stopsAfterFailure({
    required bool userTap,
    required bool reachedConnected,
  }) => userTap && !reachedConnected;

  /// Incremental needs something to merge onto and a cursor to ask from;
  /// the first full download of a radio seeds both.
  @visibleForTesting
  static bool shouldSyncIncrementally({
    required bool enabled,
    required int cachedCount,
    required int cursor,
  }) {
    return enabled && cachedCount > 0 && cursor > 0;
  }

  /// The radio reports 0 when nothing passed its `since` filter; the cursor
  /// only ever moves forward.
  @visibleForTesting
  static int mergeSyncCursor(int stored, int returned) {
    return returned > stored ? returned : stored;
  }

  /// [userTap]: the user tapped the radio in the scanner, which shows a
  /// failure ([stopsAfterFailure]) and, on Android, asks to pair at once.
  /// A request for the radio an attempt is already being made to waits for
  /// that attempt ([BleAttempts]); a tap that does makes it the user's.
  Future<void> connect(
    BluetoothDevice device, {
    String? displayName,
    Future<String?> Function()? linuxPairingPinProvider,
    bool autoRetry = false,
    bool userTap = false,
  }) {
    final id = device.remoteId.toString();
    final joining = _bleAttempts.runningFor(id);
    final attempt = _bleAttempts.run(
      id,
      tap: userTap,
      start: () => _connectBle(
        device,
        displayName: displayName,
        linuxPairingPinProvider: linuxPairingPinProvider,
        autoRetry: autoRetry,
        userTap: userTap,
      ),
    );
    // A tap's own attempt stops the scan; one that joins does it here, and
    // the status goes back to Connecting ([stopScan]).
    if (joining && userTap) unawaited(stopScan());
    return attempt;
  }

  Future<void> _connectBle(
    BluetoothDevice device, {
    String? displayName,
    Future<String?> Function()? linuxPairingPinProvider,
    required bool autoRetry,
    required bool userTap,
  }) async {
    final requestedDeviceId = device.remoteId.toString();
    if (_state == MeshCoreConnectionState.connecting ||
        _state == MeshCoreConnectionState.connected) {
      // Tapping the device we are already busy with is a no-op. Tapping a
      // DIFFERENT one is explicit user intent and must win over the in-flight
      // attempt — usually the launch auto-connect, which used to swallow the
      // tap entirely with no connect, no error and no feedback.
      if (_activeTransport == MeshCoreTransportType.bluetooth &&
          _deviceId == requestedDeviceId) {
        return;
      }
      _appDebugLogService?.info(
        'Aborting in-flight connection to switch to $requestedDeviceId',
        tag: 'BLE Connect',
      );
      await disconnect(manual: true);
    }

    final attemptId = ++_bleConnectAttempt;
    _activeTransport = MeshCoreTransportType.bluetooth;

    await stopScan();

    // Give the Bluetooth stack a moment to settle after scanning stops.
    // This reduces the chance of GATT 133 errors when connecting immediately.
    if (!PlatformInfo.isWeb) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    // Cancelled in that pause (the status already said Connecting, with its
    // Cancel button): going on would undo the cancel and leave "Connecting…"
    // with nothing behind it.
    if (attemptId != _bleConnectAttempt) {
      _appDebugLogService?.info(
        'Connect cancelled before it began',
        tag: 'BLE Connect',
      );
      return;
    }

    _setState(MeshCoreConnectionState.connecting);
    _device = device;
    _deviceId = device.remoteId.toString();
    _linkTo('ble:$_deviceId');
    if (displayName != null && displayName.trim().isNotEmpty) {
      _deviceDisplayName = displayName.trim();
    } else if (device.platformName.isNotEmpty) {
      _deviceDisplayName = device.platformName;
    }
    _lastDevice = device;
    _lastDeviceId = _deviceId;
    _lastDeviceDisplayName = _deviceDisplayName;
    _manualDisconnect = false;
    // An automatic retry keeps the backoff counter. Zeroing it here made the
    // disconnect(manual: false) inside the catch below reschedule at the 1s
    // floor on every failure, so the loop never backed off.
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    if (!autoRetry) _reconnectAttempts = 0;
    _bleInitialSyncStarted = false;
    if (PlatformInfo.isWeb) {
      _resetConnectionHandshakeState();
    }
    unawaited(_backgroundService?.start());
    notifyListeners();

    var reachedConnected = false;
    try {
      final connectLabel = _deviceDisplayName ?? _deviceId;
      _appDebugLogService?.info(
        'Starting connect to $connectLabel',
        tag: 'BLE Connect',
      );
      await _connectionSubscription?.cancel();
      _connectionSubscription = null;
      await _notifySubscription?.cancel();
      _notifySubscription = null;
      _connectionSubscription = device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected && isConnected) {
          _handleDisconnection();
        }
      });

      if (PlatformInfo.isLinux) {
        final remoteId = device.remoteId.str;
        _appDebugLogService?.info(
          'Linux pre-connect BlueZ disconnect for $remoteId',
          tag: 'BLE Connect',
        );
        await _linuxBlePairingService.disconnectDevice(
          remoteId,
          onLog: (message) {
            _appDebugLogService?.info(message, tag: 'BLE Pair');
          },
        );
      }

      if (PlatformInfo.isWindows) {
        await _ensureWindowsBleBond(
          device,
          onRequestPin: linuxPairingPinProvider,
        );
      }

      // A tap on Android waits as long as Android itself does (about 30 s;
      // flutter_blue_plus's default is 35): 15 cut off a first connection to
      // a radio that advertises slowly. The launch auto-connect and the
      // reconnect loop keep 1.13.0's 15 s; a tap during one of their
      // attempts joins it with that time ([BleAttempts]).
      final connectTimeout = PlatformInfo.isLinux
          ? const Duration(seconds: 6)
          : PlatformInfo.isAndroid && userTap
          ? const Duration(seconds: 35)
          : const Duration(seconds: 15);
      _appDebugLogService?.info(
        'device.connect timeout set to ${connectTimeout.inSeconds}s',
        tag: 'BLE Connect',
      );
      if (PlatformInfo.isLinux) {
        Future<void> attemptConnect() {
          return device
              .connect(
                timeout: connectTimeout,
                mtu: null,
                license: License.nonprofit,
              )
              .timeout(
                connectTimeout + const Duration(seconds: 2),
                onTimeout: () {
                  throw TimeoutException(
                    'Linux connect hard-timeout after ${connectTimeout.inSeconds + 2}s',
                  );
                },
              );
        }

        try {
          await attemptConnect();
        } catch (error) {
          _appDebugLogService?.error(
            'device.connect() failure: $error',
            tag: 'BLE Connect',
          );
          final remoteId = device.remoteId.str;
          _appDebugLogService?.warn(
            'Linux immediate retry: forcing BlueZ disconnect before second connect attempt',
            tag: 'BLE Connect',
          );
          await _linuxBlePairingService.disconnectDevice(
            remoteId,
            onLog: (message) {
              _appDebugLogService?.info(message, tag: 'BLE Pair');
            },
          );
          await Future<void>.delayed(const Duration(milliseconds: 700));
          try {
            await attemptConnect();
            _appDebugLogService?.info(
              'Linux immediate retry connect succeeded',
              tag: 'BLE Connect',
            );
          } catch (retryError, retryStackTrace) {
            Object finalConnectError = retryError;
            StackTrace finalConnectStackTrace = retryStackTrace;
            final retryErrorText = retryError.toString().toLowerCase();
            final isAbortByLocal = retryErrorText.contains(
              'le-connection-abort-by-local',
            );
            var recoveredOnThirdAttempt = false;
            if (isAbortByLocal) {
              _appDebugLogService?.warn(
                'Linux immediate retry aborted by local stack; waiting and retrying once more',
                tag: 'BLE Connect',
              );
              await Future<void>.delayed(const Duration(milliseconds: 1200));
              try {
                await attemptConnect();
                _appDebugLogService?.info(
                  'Linux third-attempt connect succeeded after local abort',
                  tag: 'BLE Connect',
                );
                recoveredOnThirdAttempt = true;
              } catch (thirdError, thirdStackTrace) {
                finalConnectError = thirdError;
                finalConnectStackTrace = thirdStackTrace;
                _appDebugLogService?.error(
                  'device.connect() third-attempt failure: $thirdError',
                  tag: 'BLE Connect',
                );
              }
            }
            if (!recoveredOnThirdAttempt) {
              final recoveredByPairing = await _recoverLinuxConnectFailure(
                device,
                attemptConnect: attemptConnect,
                onRequestPin: linuxPairingPinProvider,
              );
              if (recoveredByPairing) {
                _appDebugLogService?.info(
                  'Linux connect succeeded after pairing/trust recovery',
                  tag: 'BLE Connect',
                );
              } else {
                _appDebugLogService?.error(
                  'device.connect() retry failure: $finalConnectError',
                  tag: 'BLE Connect',
                );
                Error.throwWithStackTrace(
                  _wrapLinuxConnectStageError(finalConnectError),
                  finalConnectStackTrace,
                );
              }
            }
          }
        }
      } else {
        final connecting = Stopwatch()..start();
        try {
          await device.connect(
            timeout: connectTimeout,
            autoConnect: false,
            mtu: null,
            license: License.nonprofit,
          );
        } catch (error) {
          // A quick 133 is the stack's hiccup, worth one more try. One after
          // Android's own 30 s window is a radio that isn't there: trying
          // again only doubles the wait (Nordic's Android library does the
          // same).
          final shouldRetry =
              error is FlutterBluePlusException &&
              error.code == 133 &&
              connecting.elapsed < const Duration(seconds: 20);
          
          if (shouldRetry) {
            _appDebugLogService?.warn(
              'device.connect() failed with 133, retrying: $error',
              tag: 'BLE Connect',
            );
            try {
              await device.disconnect();
            } catch (_) {}
            
            if (PlatformInfo.isAndroid) {
              try {
                await device.clearGattCache();
              } catch (e) {
                _appDebugLogService?.warn(
                  'clearGattCache failed: $e',
                  tag: 'BLE Connect',
                );
              }
            }

            await Future<void>.delayed(const Duration(milliseconds: 1500));
            if (attemptId != _bleConnectAttempt) {
              _appDebugLogService?.info(
                'Not retrying a cancelled or superseded connect',
                tag: 'BLE Connect',
              );
              return;
            }
            try {
              await device.connect(
                timeout: connectTimeout,
                autoConnect: false,
                mtu: null,
                license: License.nonprofit,
              );
              _appDebugLogService?.info(
                'device.connect() retry succeeded',
                tag: 'BLE Connect',
              );
            } catch (retryError) {
              _appDebugLogService?.error(
                'device.connect() retry failure: $retryError',
                tag: 'BLE Connect',
              );
              rethrow;
            }
          } else {
            _appDebugLogService?.error(
              'device.connect() failure: $error',
              tag: 'BLE Connect',
            );
            rethrow;
          }
        }
      }

      if (attemptId != _bleConnectAttempt) {
        _appDebugLogService?.info(
          'Discarding superseded connect to $connectLabel',
          tag: 'BLE Connect',
        );
        // Not when a newer attempt is connecting to this same radio: it
        // shares the link (after a cancel, then a tap).
        if (!_bleAttempts.runningFor(requestedDeviceId)) {
          try {
            await device.disconnect(queue: false);
          } catch (_) {}
        }
        return;
      }

      if (PlatformInfo.isLinux) {
        await _ensureLinuxBleBond(
          device,
          onRequestPin: linuxPairingPinProvider,
        );
      }

      // Request larger MTU only where the platform path supports it.
      if (!PlatformInfo.isWeb && !PlatformInfo.isLinux) {
        try {
          final mtu = await device.requestMtu(185);
          _appDebugLogService?.info('MTU set to: $mtu', tag: 'BLE Connect');
        } catch (e) {
          _appDebugLogService?.warn(
            'MTU request failed: $e, using default',
            tag: 'BLE Connect',
          );
        }
      } else if (PlatformInfo.isLinux) {
        _appDebugLogService?.info(
          'Skipping MTU request on Linux; flutter_blue_plus only supports requestMtu on Android',
          tag: 'BLE Connect',
        );
      }

      late final List<BluetoothService> services;
      try {
        services = await device.discoverServices();
      } catch (error) {
        _appDebugLogService?.error(
          'service discovery failure: $error',
          tag: 'BLE Connect',
        );
        if (PlatformInfo.isWeb &&
            error.toString().contains('GATT Server is disconnected')) {
          // Chrome Web Bluetooth intermittently disconnects between connect()
          // and service discovery; retry once to recover that transient state.
          _appDebugLogService?.warn(
            'retrying service discovery after transient web disconnect',
            tag: 'BLE Connect',
          );
          await Future<void>.delayed(const Duration(milliseconds: 300));
          await device.connect(
            timeout: const Duration(seconds: 15),
            mtu: null,
            license: License.nonprofit,
          );
          services = await device.discoverServices();
        } else {
          rethrow;
        }
      }

      BluetoothService? uartService;
      for (var service in services) {
        if (service.uuid.toString().toLowerCase() == MeshCoreUuids.service) {
          uartService = service;
          break;
        }
      }

      if (uartService == null) {
        throw Exception("MeshCore UART service not found");
      }

      for (var characteristic in uartService.characteristics) {
        String uuid = characteristic.uuid.toString().toLowerCase();
        if (uuid == MeshCoreUuids.rxCharacteristic) {
          _rxCharacteristic = characteristic;
        } else if (uuid == MeshCoreUuids.txCharacteristic) {
          _txCharacteristic = characteristic;
        }
      }

      if (_rxCharacteristic == null || _txCharacteristic == null) {
        throw Exception("MeshCore characteristics not found");
      }
      // Once it's known to be a MeshCore radio, so no other device is paired.
      if (PlatformInfo.isAndroid && _bleAttempts.tappedFor(requestedDeviceId)) {
        await _ensureAndroidBleBond(device);
      }

      if (PlatformInfo.isWeb) {
        _appDebugLogService?.info(
          'Starting setNotifyValue(true)',
          tag: 'BLE Connect',
        );
        _appDebugLogService?.info(
          'Web: Calling setNotifyValue(true) without awaiting',
          tag: 'BLE Connect',
        );
        unawaited(() async {
          try {
            await _txCharacteristic!.setNotifyValue(true);
          } catch (error) {
            _appDebugLogService?.warn(
              'notify failure (web, ignored): $error',
              tag: 'BLE Connect',
            );
            _appDebugLogService?.warn(
              'Web setNotifyValue error (ignoring): $error',
              tag: 'BLE Connect',
            );
          }
        }());
        _appDebugLogService?.info(
          'setNotifyValue(true) configuration completed',
          tag: 'BLE Connect',
        );
      } else {
        bool notifySet = false;
        for (int attempt = 0; attempt < 3 && !notifySet; attempt++) {
          try {
            if (attempt > 0) {
              await Future.delayed(Duration(milliseconds: 500 * attempt));
            }
            await _txCharacteristic!.setNotifyValue(true);
            notifySet = true;
          } catch (e) {
            _appDebugLogService?.warn('notify failure: $e', tag: 'BLE Connect');
            _appDebugLogService?.warn(
              'setNotifyValue attempt ${attempt + 1}/3 failed: $e',
              tag: 'BLE Connect',
            );
            if (attempt == 2) rethrow;
          }
        }
      }
      if (attemptId != _bleConnectAttempt) {
        _appDebugLogService?.info(
          'Discarding superseded connect to $connectLabel after discovery',
          tag: 'BLE Connect',
        );
        // Discovery above assigned the characteristics of a device we are
        // abandoning. Drop them unless a successor is already using its own.
        if (_state == MeshCoreConnectionState.disconnected) {
          _rxCharacteristic = null;
          _txCharacteristic = null;
        }
        if (!_bleAttempts.runningFor(requestedDeviceId)) {
          try {
            await device.disconnect(queue: false);
          } catch (_) {}
        }
        return;
      }

      _notifySubscription = _txCharacteristic!.onValueReceived.listen(
        _handleFrame,
      );

      _setState(MeshCoreConnectionState.connected);
      reachedConnected = true;
      unawaited(_persistLastBleDevice());
      if (_shouldGateInitialChannelSync) {
        _hasReceivedDeviceInfo = false;
        _pendingInitialChannelSync = true;
      }
      await _startBleInitialSync();
      // A link that dropped during the sync keeps its backoff growing.
      if (isConnected && attemptId == _bleConnectAttempt) {
        _reconnectAttempts = 0;
      }
    } catch (e) {
      _appDebugLogService?.error('Connection error: $e', tag: 'BLE Connect');
      if (shouldIgnoreLateBleConnectError(
        manualDisconnect: _manualDisconnect,
        state: _state,
        activeTransport: _activeTransport,
        supersededByNewerAttempt: attemptId != _bleConnectAttempt,
      )) {
        _appDebugLogService?.info(
          'Ignoring connect error after disconnect/switch: '
          'state=$_state transport=$_activeTransport',
          tag: 'BLE Connect',
        );
        return;
      }
      if (e is MeshCoreBleFailureException) {
        if (shouldKeepAutoReconnect(
          autoRetry: autoRetry && !_bleAttempts.tappedFor(requestedDeviceId),
          kind: e.kind,
        )) {
          _appDebugLogService?.warn(
            'BLE ${e.kind.name} during auto-reconnect: retrying',
            tag: 'BLE Connect',
          );
          await disconnect(manual: false);
          rethrow;
        }
        _appDebugLogService?.warn(
          'BLE ${e.kind.name}: stopping reconnect until user retries manually',
          tag: 'BLE Connect',
        );
        await disconnect(manual: true);
        rethrow;
      }
      final errorText = e.toString();
      final lowerErrorText = errorText.toLowerCase();
      final isLinuxPairingFailure =
          PlatformInfo.isLinux && isLinuxBlePairingFailureText(errorText);
      final isLikelyPairingTimeout = isLikelyLinuxBlePairingTimeoutText(
        errorText,
      );
      final isConnectFailure = isLinuxBleConnectFailureText(errorText);
      final isConnectTimeoutFailure =
          isConnectFailure && lowerErrorText.contains('timed out');
      final isLinuxConnectFailure = PlatformInfo.isLinux && isConnectFailure;
      // Linux pairing failures should not enter auto-reconnect loops; user
      // needs to retry manually so they can re-enter PIN / resolve pairing.
      if (isLinuxPairingFailure) {
        _appDebugLogService?.warn(
          isLikelyPairingTimeout
              ? 'Linux pairing timed out: stopping reconnect until user retries manually'
              : 'Linux pairing failure: stopping reconnect until user retries manually',
          tag: 'BLE Connect',
        );
        await disconnect(manual: true);
      } else if (isLinuxConnectFailure) {
        _appDebugLogService?.warn(
          isConnectTimeoutFailure
              ? 'Linux connect timeout: issuing BlueZ disconnect before reconnect'
              : 'Linux connect failure: issuing BlueZ disconnect before reconnect',
          tag: 'BLE Connect',
        );
        final remoteId = _device?.remoteId.str;
        if (remoteId != null) {
          await _linuxBlePairingService.disconnectDevice(
            remoteId,
            onLog: (message) {
              _appDebugLogService?.info(message, tag: 'BLE Pair');
            },
          );
        }
        // A connect started meanwhile (a TCP or USB one, say) is not this
        // try's to tear down.
        if (attemptId != _bleConnectAttempt) return;
        await disconnect(manual: false, skipBleDeviceDisconnect: true);
      } else {
        await disconnect(
          manual: stopsAfterFailure(
            userTap: _bleAttempts.tappedFor(requestedDeviceId),
            reachedConnected: reachedConnected,
          ),
        );
      }
      rethrow;
    }
  }

  Future<bool> _recoverLinuxConnectFailure(
    BluetoothDevice device, {
    required Future<void> Function() attemptConnect,
    Future<String?> Function()? onRequestPin,
  }) async {
    if (!PlatformInfo.isLinux ||
        !await _linuxBlePairingService.isBluetoothctlAvailable()) {
      return false;
    }
    final remoteId = device.remoteId.str;
    final pluginBondState = await _getLinuxPluginBondState(device);
    final trustedByBluez = await _linuxBlePairingService.isPairedAndTrusted(
      remoteId,
    );
    final needsBondRecovery =
        (pluginBondState != null &&
            pluginBondState != BmBondStateEnum.bonded) ||
        !trustedByBluez;
    if (!needsBondRecovery) {
      return false;
    }
    _appDebugLogService?.warn(
      pluginBondState == BmBondStateEnum.bonded
          ? 'Linux connect failed with an untrusted bond; attempting trust/pair recovery'
          : 'Linux connect failed before bond completed; attempting pairing fallback',
      tag: 'BLE Connect',
    );
    await _ensureLinuxBleBond(device, onRequestPin: onRequestPin);
    _appDebugLogService?.info(
      'Resetting BlueZ connection after Linux pairing/trust recovery',
      tag: 'BLE Connect',
    );
    await _linuxBlePairingService.disconnectDevice(
      remoteId,
      onLog: (message) {
        _appDebugLogService?.info(message, tag: 'BLE Pair');
      },
    );
    await Future<void>.delayed(const Duration(milliseconds: 700));
    try {
      await attemptConnect();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_wrapLinuxConnectStageError(error), stackTrace);
    }
    return true;
  }

  Object _wrapLinuxConnectStageError(Object error) {
    final errorText = error.toString();
    if (errorText.toLowerCase().contains(linuxConnectStageFailureMarker)) {
      return error;
    }
    return StateError('Linux connect stage failure: $error');
  }

  Future<BmBondStateEnum?> _getLinuxPluginBondState(
    BluetoothDevice device,
  ) async {
    try {
      final response = await FlutterBluePlusPlatform.instance.getBondState(
        BmBondStateRequest(remoteId: device.remoteId),
      );
      return response.bondState;
    } catch (error) {
      _appDebugLogService?.warn(
        'Linux getBondState unavailable for ${device.remoteId.str}: $error',
        tag: 'BLE Connect',
      );
      return null;
    }
  }

  Future<void> _ensureLinuxBleBond(
    BluetoothDevice device, {
    Future<String?> Function()? onRequestPin,
  }) async {
    final remoteId = device.remoteId.str;
    final bluetoothctlAvailable = await _linuxBlePairingService
        .isBluetoothctlAvailable();
    final beforeBondState = await _getLinuxPluginBondState(device);
    if (!bluetoothctlAvailable) {
      if (beforeBondState == BmBondStateEnum.bonded) {
        _appDebugLogService?.warn(
          'bluetoothctl unavailable; continuing with plugin bonded state',
          tag: 'BLE Connect',
        );
      } else if (beforeBondState == null) {
        _appDebugLogService?.warn(
          'bluetoothctl unavailable and plugin bond state is unknown; skipping Linux pairing fallback',
          tag: 'BLE Connect',
        );
      } else {
        _appDebugLogService?.warn(
          'bluetoothctl unavailable and device is not bonded; skipping Linux pairing fallback',
          tag: 'BLE Connect',
        );
      }
      return;
    }

    final trustedByBluez = await _linuxBlePairingService.isPairedAndTrusted(
      remoteId,
    );
    if (trustedByBluez) {
      _appDebugLogService?.info(
        'Linux BLE device already paired/trusted, skipping pairing flow',
        tag: 'BLE Connect',
      );
      return;
    }

    if (beforeBondState == BmBondStateEnum.bonded && !trustedByBluez) {
      _appDebugLogService?.warn(
        'Linux BLE device is bonded but not trusted in BlueZ; repairing trust',
        tag: 'BLE Connect',
      );
      final trustRepaired = await _linuxBlePairingService.trustDevice(
        remoteId,
        onLog: (message) {
          _appDebugLogService?.info(message, tag: 'BLE Pair');
        },
      );
      if (trustRepaired) {
        _appDebugLogService?.info(
          'Linux BLE trust repair succeeded without re-pairing',
          tag: 'BLE Connect',
        );
        return;
      }
      _appDebugLogService?.warn(
        'Linux BLE trust repair did not stick; retrying pairing flow',
        tag: 'BLE Connect',
      );
    }

    _appDebugLogService?.info(
      beforeBondState == BmBondStateEnum.bonded
          ? 'Linux BLE device still untrusted after repair; requesting pair'
          : beforeBondState == null
          ? 'Linux BLE device bond state unknown; requesting pair'
          : 'Linux BLE device not bonded, requesting pair',
      tag: 'BLE Connect',
    );
    final paired = await _linuxBlePairingService.pairAndTrust(
      remoteId: remoteId,
      onLog: (message) {
        _appDebugLogService?.info(message, tag: 'BLE Pair');
      },
      onRequestPin: onRequestPin,
    );
    if (!paired) {
      throw StateError('Linux pairing fallback failed');
    }

    final afterBondState = await _getLinuxPluginBondState(device);
    if (afterBondState != null && afterBondState != BmBondStateEnum.bonded) {
      throw StateError('Linux BLE pairing did not complete');
    } else if (afterBondState == null) {
      _appDebugLogService?.warn(
        'Linux plugin bond state unavailable after pairing; relying on BlueZ trust verification',
        tag: 'BLE Connect',
      );
    }
    final trustedAfter = await _linuxBlePairingService.isPairedAndTrusted(
      remoteId,
    );
    if (!trustedAfter) {
      throw StateError('Linux BLE trust repair did not complete');
    }
  }

  // Android pairs only when something asks: left to the first read the radio
  // protects, its PIN prompt can come as a notification that is easy to
  // miss, since the stack starts it with no app in front (Android's Settings
  // shows a dialog only for an app in the foreground). Asked by the app when
  // the user taps the radio, it comes up as a dialog at once. A radio this
  // phone has paired with is left alone; one already pairing (an RP2040
  // asks as soon as the link opens) is waited for. It is never a new way to
  // fail: if it doesn't pair (a build without a PIN, the dialog cancelled),
  // the connection carries on as in 1.13.0, and what needs pairing fails
  // there or asks again.
  Future<void> _ensureAndroidBleBond(BluetoothDevice device) async {
    try {
      final state = await device.bondState.first;
      if (state == BluetoothBondState.bonded) return;
      _appDebugLogService?.info(
        'Android: radio not paired ($state); asking to pair',
        tag: 'BLE Connect',
      );
      await device.createBond();
    } catch (error) {
      _appDebugLogService?.warn(
        'Android pairing not completed, carrying on: $error',
        tag: 'BLE Connect',
      );
    }
  }

  // Windows opens a GATT link to an unpaired radio without complaint, but the
  // radio refuses to talk until the OS has paired it. MeshCore radios need a
  // passkey, so ask the user for it first and hand it to the (patched)
  // plugin's createBond, which answers Windows' pairing request with it.
  Future<void> _ensureWindowsBleBond(
    BluetoothDevice device, {
    Future<String?> Function()? onRequestPin,
  }) async {
    final platform = FlutterBluePlusPlatform.instance;
    BmBondStateEnum? bondState;
    try {
      final response = await platform.getBondState(
        BmBondStateRequest(remoteId: device.remoteId),
      );
      bondState = response.bondState;
    } catch (error) {
      _appDebugLogService?.warn(
        'Windows getBondState unavailable for ${device.remoteId.str}: $error',
        tag: 'BLE Connect',
      );
      return;
    }
    if (bondState == BmBondStateEnum.bonded) return;

    String? pin;
    if (onRequestPin != null) {
      pin = await onRequestPin();
      if (pin == null) {
        // User dismissed the PIN prompt.
        throw const MeshCoreBleFailureException(
          MeshCoreBleFailure.pairingFailed,
        );
      }
    }
    _appDebugLogService?.info(
      'Windows BLE device not paired; requesting OS pairing '
      '(${pin == null || pin.isEmpty ? 'no PIN' : 'with PIN'})',
      tag: 'BLE Connect',
    );
    bool paired;
    String? detail;
    try {
      paired = await platform.createBond(
        BmCreateBondRequest(
          remoteId: device.remoteId,
          pin: pin == null || pin.isEmpty
              ? null
              : Uint8List.fromList(utf8.encode(pin)),
        ),
      );
    } catch (error) {
      _appDebugLogService?.error(
        'Windows createBond failed: $error',
        tag: 'BLE Connect',
      );
      paired = false;
      detail = error is PlatformException ? error.message : error.toString();
    }
    if (!paired) {
      throw MeshCoreBleFailureException(
        MeshCoreBleFailure.pairingFailed,
        detail: detail,
      );
    }
    _appDebugLogService?.info('Windows BLE pairing completed', tag: 'BLE Connect');
  }

  Future<bool> _waitForSelfInfo({required Duration timeout}) async {
    if (_selfInfoThisLink) return true;
    if (!isConnected) return false;

    final completer = Completer<bool>();
    late final VoidCallback listener;
    listener = () {
      if (_selfInfoThisLink) {
        if (!completer.isCompleted) {
          completer.complete(true);
        }
      } else if (!isConnected) {
        if (!completer.isCompleted) {
          completer.complete(false);
        }
      }
    };
    addListener(listener);

    final timer = Timer(timeout, () {
      if (!completer.isCompleted) {
        completer.complete(false);
      }
    });

    final result = await completer.future;
    timer.cancel();
    removeListener(listener);
    return result;
  }

  Future<void> _startBleInitialSync() async {
    if (_bleInitialSyncStarted ||
        !isConnected ||
        _activeTransport != MeshCoreTransportType.bluetooth) {
      return;
    }
    _bleInitialSyncStarted = true;

    await _requestDeviceInfo();
    _startBatteryPolling();
    _startChannelLoadPolling();
    if (_radioStatsPollRefCount > 0) _startRadioStatsPolling();

    var gotSelfInfo = await _waitForSelfInfo(
      timeout: const Duration(seconds: 3),
    );
    if (!gotSelfInfo) {
      await refreshDeviceInfo();
      gotSelfInfo = await _waitForSelfInfo(
        timeout: const Duration(seconds: 3),
      );
    }
    if (!gotSelfInfo) {
      await refreshDeviceInfo();
      gotSelfInfo = await _waitForSelfInfo(
        timeout: const Duration(seconds: 4),
      );
    }
    // A silent radio must not be shown as connected. Web keeps the old
    // behaviour: its handshake is deliberately throttled and can be slow.
    if (!gotSelfInfo && !PlatformInfo.isWeb && isConnected) {
      throw const MeshCoreBleFailureException(
        MeshCoreBleFailure.handshakeTimeout,
      );
    }

    await syncTime();
    unawaited(getChannels());
  }

  void _resetConnectionHandshakeState() {
    _storeOpenedWaiting();
    _selfPublicKey = null;
    _selfName = null;
    _selfLatitude = null;
    _selfLongitude = null;
    _awaitingSelfInfo = false;
    _selfInfoThisLink = false;
    _webInitialHandshakeRequestSent = false;
    _selfInfoRetryTimer?.cancel();
    _selfInfoRetryTimer = null;
    _hasReceivedDeviceInfo = false;
    _pendingInitialChannelSync = false;
    _pendingInitialContactsSync = false;
    _bleInitialSyncStarted = false;
    _pendingDeferredChannelSyncAfterContacts = false;
    _pendingChannelSyncAfterQueueSync = false;
    _initialSyncComplete = false;
    _channelHealthWarnings.clear();
    _unansweredSettingsReads = 0;
    _pathHashByteWidth = 1;
  }

  bool get _shouldAutoReconnect =>
      !_manualDisconnect &&
      _lastDeviceId != null &&
      _activeTransport == MeshCoreTransportType.bluetooth;

  bool get _shouldAutoReconnectTcp =>
      !_manualDisconnect && _lastTcpHost != null && _lastTcpPort != null;

  /// On Android a radio plugged back in asks the user again for access, so a
  /// refusal stops the retries until the user connects by hand.
  bool get _shouldAutoReconnectUsb =>
      !_manualDisconnect &&
      !_usbAccessRefused &&
      _lastTransport == 'usb' &&
      _lastUsbPort != null &&
      (PlatformInfo.isDesktop || PlatformInfo.isAndroid);

  /// Android's answer when the user says no to "Allow MeshTrax to access …?".
  @visibleForTesting
  static bool isUsbAccessRefused(Object error) =>
      error is PlatformException && error.code == 'usb_permission_denied';

  /// True when a previously connected Bluetooth device is remembered and can be
  /// auto-connected on the next launch.
  bool get hasRememberedBleDevice => _lastDeviceId != null;

  void _restoreLastBleDevice() {
    try {
      final prefs = PrefsManager.instance;
      _lastDeviceId ??= prefs.getString(_lastBleDeviceIdKey);
      _lastDeviceDisplayName ??= prefs.getString(_lastBleDeviceNameKey);
      _lastTransport ??= prefs.getString(_lastTransportKey);
      _lastTcpHost ??= prefs.getString(_lastTcpHostKey);
      _lastTcpPort ??= prefs.getInt(_lastTcpPortKey);
      _lastUsbPort ??= prefs.getString(_lastUsbPortKey);
      _lastUsbHardwareId ??= prefs.getString(_lastUsbHardwareIdKey);
    } catch (_) {
      // Prefs unavailable (e.g. in tests) — nothing to restore.
    }
  }

  Future<void> _persistLastTcpEndpoint(String host, int port) async {
    _lastTransport = 'tcp';
    try {
      final prefs = PrefsManager.instance;
      await prefs.setString(_lastTransportKey, 'tcp');
      await prefs.setString(_lastTcpHostKey, host);
      await prefs.setInt(_lastTcpPortKey, port);
    } catch (_) {
      // Best effort — a failed persist just means no auto-connect next launch.
    }
  }

  Future<void> _persistLastUsbPort(String port) async {
    _lastTransport = 'usb';
    _lastUsbPort = port;
    String? hardwareId;
    try {
      final ports = await _usbManager.listPorts();
      final label = ports
          .where((listed) => normalizeUsbPortName(listed) == port)
          .firstOrNull;
      hardwareId = label == null ? null : usbHardwareId(label);
    } catch (_) {
      // Without ids the radio is found again by its path.
    }
    _lastUsbHardwareId = hardwareId;
    try {
      final prefs = PrefsManager.instance;
      await prefs.setString(_lastTransportKey, 'usb');
      await prefs.setString(_lastUsbPortKey, port);
      if (hardwareId != null) {
        await prefs.setString(_lastUsbHardwareIdKey, hardwareId);
      } else {
        await prefs.remove(_lastUsbHardwareIdKey);
      }
    } catch (_) {
      // Best effort — a failed persist just means no auto-connect next launch.
    }
  }

  Future<void> _persistLastBleDevice() async {
    final id = _lastDeviceId;
    if (id == null) return;
    _lastTransport = 'ble';
    try {
      final prefs = PrefsManager.instance;
      await prefs.setString(_lastTransportKey, 'ble');
      await prefs.setString(_lastBleDeviceIdKey, id);
      final name = _lastDeviceDisplayName;
      if (name != null && name.isNotEmpty) {
        await prefs.setString(_lastBleDeviceNameKey, name);
      } else {
        await prefs.remove(_lastBleDeviceNameKey);
      }
    } catch (_) {
      // Best effort — a failed persist just means no auto-connect next launch.
    }
  }

  /// Attempts a one-shot connection on app launch to whatever the user last
  /// connected to — the last TCP endpoint, the last USB radio (on desktop;
  /// on Android the user plugs in and picks), or the last Bluetooth device.
  /// No-op if the setting is disabled, on web, when nothing is remembered,
  /// or once an attempt has already been made this process. Pass
  /// [includeBluetooth] false while the Bluetooth adapter may still be off:
  /// a Bluetooth device is then left for a later call.
  Future<void> autoConnectToLastDevice({bool includeBluetooth = true}) async {
    if (_launchAutoConnectAttempted) return;
    if (PlatformInfo.isWeb) return;
    if (_appSettingsService?.settings.autoConnectLastDevice != true) return;
    if (_state != MeshCoreConnectionState.disconnected) return;

    if (_lastTransport == 'tcp') {
      final host = _lastTcpHost;
      final port = _lastTcpPort;
      if (host == null || port == null) return;
      _launchAutoConnectAttempted = true;
      _appDebugLogService?.info(
        'Auto-connecting to last TCP endpoint $host:$port',
        tag: 'TCP',
      );
      try {
        await connectTcp(host: host, port: port);
      } catch (e) {
        _appDebugLogService?.info(
          'Auto-connect to last TCP endpoint failed: $e',
          tag: 'TCP',
        );
      }
      return;
    }
    if (_lastTransport == 'usb') {
      _launchAutoConnectAttempted = true;
      if (!PlatformInfo.isDesktop) return;
      final port = await _findLastUsbPort();
      if (port == null) return;
      _appDebugLogService?.info(
        'Auto-connecting to last USB port $port',
        tag: 'USB',
      );
      try {
        await connectUsb(portName: port);
      } catch (e) {
        _appDebugLogService?.info(
          'Auto-connect to last USB port failed: $e',
          tag: 'USB',
        );
      }
      return;
    }

    // 'ble', or no transport recorded (legacy install with a remembered
    // BLE device).
    if (!includeBluetooth) return;
    final id = _lastDeviceId;
    if (id == null) return;
    _launchAutoConnectAttempted = true;
    _appDebugLogService?.info(
      'Auto-connecting to last device $id',
      tag: 'BLE Connect',
    );
    try {
      await connect(
        BluetoothDevice.fromId(id),
        displayName: _lastDeviceDisplayName,
      );
    } catch (e) {
      _appDebugLogService?.info(
        'Auto-connect to last device failed: $e',
        tag: 'BLE Connect',
      );
    }
  }

  bool get _shouldGateInitialChannelSync =>
      _activeTransport == MeshCoreTransportType.usb ||
      _activeTransport == MeshCoreTransportType.tcp ||
      (_activeTransport == MeshCoreTransportType.bluetooth &&
          PlatformInfo.isWeb);

  void _cancelReconnectTimer() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempts = 0;
    _tcpReconnectPending = false;
  }

  /// Explicit user intent to use another transport (Connect on the TCP
  /// screen, a port tapped on the USB one): stop BLE auto-reconnect and
  /// abort any in-flight BLE attempt, so that connect isn't refused or
  /// taken back mid-attempt. Any subsequent connect (any transport)
  /// re-enables auto-reconnect.
  Future<void> suspendBleAutoReconnect() async {
    _cancelReconnectTimer();
    _manualDisconnect = true;
    // Also one a scan has hidden: its status says Scanning.
    if ((_state == MeshCoreConnectionState.connecting ||
            _bleAttempts.running) &&
        _activeTransport == MeshCoreTransportType.bluetooth) {
      _appDebugLogService?.info(
        'Aborting BLE attempt: a TCP or USB connect was asked for',
        tag: 'Connection',
      );
      _bleConnectAttempt++;
      _bleAttempts.forget();
      await disconnect(manual: true);
    }
  }

  /// User cancelled the connection attempt from the scanner. Aborts whatever is
  /// in flight and stops auto-connect for the rest of this process, so the
  /// launch attempt doesn't restart the moment the adapter reports on again.
  Future<void> cancelAutoConnect() async {
    _launchAutoConnectAttempted = true;
    _cancelReconnectTimer();
    _manualDisconnect = true;
    // Invalidating the attempt is what makes the cancel stick. Tearing down
    // alone is not enough: the in-flight connect() is parked on an await, and
    // when it resumes it finishes the handshake against a link we already
    // dropped — reaching `connected` with no _connectionSubscription, so the
    // contact stream stalls part-way and nothing is left to notice the drop.
    _bleConnectAttempt++;
    _bleAttempts.forget();
    // A TCP connect too: its checks after each await see the state change.
    if (_state == MeshCoreConnectionState.connecting ||
        _state == MeshCoreConnectionState.connected) {
      // Only when it is torn down here: a socket left opening is closed by
      // its own abort path otherwise.
      _tcpConnectAttempt++;
      _appDebugLogService?.info(
        'Cancelling connect at user request '
        '(transport=$_activeTransport, state=$_state)',
        tag: 'Connection',
      );
      await disconnect(manual: true);
    }
    notifyListeners();
  }

  int _nextReconnectDelayMs({int maxMs = 30000}) {
    final delayMs = reconnectDelayMs(_reconnectAttempts, maxMs: maxMs);
    _reconnectAttempts += 1;
    return delayMs;
  }

  @visibleForTesting
  static int reconnectDelayMs(int attempt, {int maxMs = 30000}) {
    final delayMs = 1000 * (1 << (attempt < 6 ? attempt : 6));
    return delayMs > maxMs ? maxMs : delayMs;
  }

  void _scheduleReconnect() {
    if (!_shouldAutoReconnect) return;
    if (_reconnectTimer?.isActive == true) return;

    final delayMs = _nextReconnectDelayMs();
    _tcpReconnectPending = false;
    _reconnectTimer = Timer(Duration(milliseconds: delayMs), () async {
      if (!_shouldAutoReconnect) return;
      if (_state == MeshCoreConnectionState.connecting ||
          _state == MeshCoreConnectionState.connected) {
        return;
      }

      final device =
          _lastDevice ??
          (_lastDeviceId == null
              ? null
              : BluetoothDevice.fromId(_lastDeviceId!));
      if (device == null) return;

      try {
        await connect(
          device,
          displayName: _lastDeviceDisplayName,
          autoRetry: true,
        );
        // One that ended without connecting (it joined an attempt that was
        // superseded) still keeps the loop going.
        if (!isConnected) _scheduleReconnect();
      } catch (_) {
        // A failed attempt normally reschedules itself through
        // disconnect(manual: false); this covers one that never got there.
        _scheduleReconnect();
      }
    });
  }

  /// Mirror of [_scheduleReconnect] for the TCP transport. Lossy WiFi links
  /// (ESP32 modem power-save) stall long enough for Windows to kill the
  /// connection after ~20-30s of unACKed retransmits (errno 121) while
  /// Android's kernel silently retries for minutes — this evens that out:
  /// non-manual drops retry the last established endpoint with the shared
  /// backoff (1s doubling to a 30s cap) until reconnected or the user
  /// expresses other intent (manual disconnect, scan, USB, another connect).
  ///
  /// [onResume] replaces a timer that sat out the app's suspension with one
  /// at the 1s floor (a moment for WiFi to reassociate) and leaves the
  /// backoff counter alone, so a radio that is still unreachable keeps
  /// backing off instead of restarting at 1s on every app switch.
  void _scheduleTcpReconnect({bool onResume = false}) {
    if (!_shouldAutoReconnectTcp) return;
    if (!onResume && _reconnectTimer?.isActive == true) return;
    final host = _lastTcpHost;
    final port = _lastTcpPort;
    if (host == null || port == null) return;

    _reconnectTimer?.cancel();
    final delayMs = onResume ? 1000 : _nextReconnectDelayMs();
    _appDebugLogService?.info(
      'Auto-reconnect in ${delayMs}ms endpoint=$host:$port',
      tag: 'TCP',
    );
    _tcpReconnectPending = true;
    _reconnectTimer = Timer(Duration(milliseconds: delayMs), () async {
      if (!_shouldAutoReconnectTcp) return;
      if (_state == MeshCoreConnectionState.connecting ||
          _state == MeshCoreConnectionState.connected) {
        return;
      }

      // connectTcp treats itself as a fresh user attempt and zeroes the
      // backoff counter — remember it so a failed retry keeps backing off
      // instead of hammering at the floor delay.
      final priorAttempts = _reconnectAttempts;
      _tcpRetryInFlight = true;
      try {
        await connectTcp(host: host, port: port);
      } catch (_) {
        // Already logged by connectTcp; rescheduling handled below.
      } finally {
        _tcpRetryInFlight = false;
      }
      if (_state != MeshCoreConnectionState.connected &&
          _reconnectTimer?.isActive != true) {
        _reconnectAttempts = priorAttempts;
        _scheduleTcpReconnect();
        if (_reconnectTimer?.isActive != true) {
          unawaited(_backgroundService?.stop());
        }
      }
    });
  }

  /// Mirror of [_scheduleTcpReconnect] for USB: after a drop the user did
  /// not cause (the radio rebooted, a cable was pulled), wait for the same
  /// radio to show up again, under any port name, and reconnect.
  /// The waits stop growing at 5s, not 30s: looking for the radio only lists
  /// the ports, and a radio that is plugged back in is then found quickly.
  /// On Android the try waits for the app to be on screen, where Android
  /// can ask the user for access to the radio.
  void _scheduleUsbReconnect() {
    if (!_shouldAutoReconnectUsb) return;
    if (_reconnectTimer?.isActive == true) return;

    final delayMs = _nextReconnectDelayMs(maxMs: 5000);
    _appDebugLogService?.info('Auto-reconnect in ${delayMs}ms', tag: 'USB');
    _reconnectTimer = Timer(Duration(milliseconds: delayMs), () async {
      final port = await _findLastUsbPort();
      if (!_shouldAutoReconnectUsb ||
          _state != MeshCoreConnectionState.disconnected) {
        return;
      }
      // connectUsb zeroes the backoff counter as a fresh attempt: keep it, so
      // a radio that is not back yet keeps backing off.
      final priorAttempts = _reconnectAttempts;
      if (port != null && !(PlatformInfo.isAndroid && _appAway)) {
        try {
          await connectUsb(portName: port);
        } catch (error) {
          // Already logged by connectUsb.
          if (isUsbAccessRefused(error)) {
            _usbAccessRefused = true;
            _appDebugLogService?.info(
              'Access to the radio refused: no more reconnects',
              tag: 'USB',
            );
            notifyListeners();
          }
        }
      }
      if (_state != MeshCoreConnectionState.connected &&
          _reconnectTimer?.isActive != true) {
        _reconnectAttempts = priorAttempts;
        _scheduleUsbReconnect();
      }
    });
  }

  Future<String?> _findLastUsbPort() async {
    final path = _lastUsbPort;
    if (path == null) return null;
    try {
      return findLastUsbPort(
        await _usbManager.listPorts(),
        path: path,
        hardwareId: _lastUsbHardwareId,
      );
    } catch (e) {
      _appDebugLogService?.warn('Listing USB ports failed: $e', tag: 'USB');
      return null;
    }
  }

  /// Timers don't run while the OS has the app frozen or suspended, so a
  /// TCP drop in the background surfaces on return either as a reconnect
  /// still waiting out its backoff (up to 30s), or as a socket that looks
  /// open but is dead: iOS tears sockets down on suspend and the stall only
  /// shows once something is written. Both are fixed up here.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _appAway = true;
    }
    if (state != AppLifecycleState.resumed) return;
    _appAway = false;
    if (_activeTransport == MeshCoreTransportType.tcp &&
        _state == MeshCoreConnectionState.connected) {
      unawaited(_probeTcpAfterResume());
      return;
    }
    if (shouldRetryTcpReconnectOnResume(
      state: _state,
      manualDisconnect: _manualDisconnect,
      tcpReconnectPending: _tcpReconnectPending,
    )) {
      _appDebugLogService?.info(
        'App resumed: retrying TCP reconnect now',
        tag: 'TCP',
      );
      _scheduleTcpReconnect(onResume: true);
    }
  }

  /// Only a reconnect that is already pending is brought forward. The last
  /// TCP endpoint is remembered across launches, so "TCP endpoint known and
  /// not manually disconnected" alone would reconnect on every resume of a
  /// session that never connected.
  @visibleForTesting
  static bool shouldRetryTcpReconnectOnResume({
    required MeshCoreConnectionState state,
    required bool manualDisconnect,
    required bool tcpReconnectPending,
  }) {
    return state == MeshCoreConnectionState.disconnected &&
        !manualDisconnect &&
        tcpReconnectPending;
  }

  /// One cheap command, satisfied by any inbound frame. Not a device query:
  /// a SELF_INFO reply re-runs the whole post-handshake pipeline (store
  /// re-pointing, contact and channel resync) and would do so on every
  /// resume of a healthy link. The 5s is generous for a companion-local
  /// command over WiFi; a half-open socket never answers at all.
  Future<void> _probeTcpAfterResume() async {
    if (_tcpResumeProbeInFlight) return;
    _tcpResumeProbeInFlight = true;
    _appDebugLogService?.info('App resumed: probing TCP link', tag: 'TCP');
    try {
      final reply = receivedFrames.first.timeout(const Duration(seconds: 5));
      // A send that throws leaves the wait unread: its timeout is no error.
      unawaited(reply.then((_) {}, onError: (_) {}));
      await requestBatteryStatus(force: true);
      await reply;
    } catch (e) {
      if (_activeTransport == MeshCoreTransportType.tcp && isConnected) {
        _appDebugLogService?.warn(
          'TCP link dead after resume: $e',
          tag: 'TCP',
        );
        await disconnect(manual: false);
      }
    } finally {
      _tcpResumeProbeInFlight = false;
    }
  }

  Future<void> disconnect({
    bool manual = true,
    bool skipBleDeviceDisconnect = false,
  }) async {
    if (_state == MeshCoreConnectionState.disconnecting) return;

    // The app was sending every second ACK: the radio gets its own second
    // ACK back before the link goes. A link that drops can't do this; the
    // radio then sends one until the app is back.
    if (manual && _appSendsSecondAck && isConnected) {
      _appSendsSecondAck = false;
      try {
        await _writeOtherParams().timeout(const Duration(seconds: 2));
      } catch (_) {}
    }

    _discoverTimer?.cancel();
    _discoverWakeTimer?.cancel();
    _isDiscovering = false;
    _pendingDiscoverTag = null;
    _traceTagTimer?.cancel();
    _pendingTraceTag = null;
    for (final timer in _pendingTraceTags.values) {
      timer.cancel();
    }
    _pendingTraceTags.clear();
    _recentTraceTags.clear();
    _forgetFloodedTexts();
    _forgetPassingCopies();
    // What the app opened and kept back for the queue drain goes to the
    // intake now, while this radio and its contacts are still known.
    _storeOpenedWaiting();
    if (manual) _forgetRadioKey();
    _failWaitingPackets();

    final transportAtDisconnect = _activeTransport;
    final tcpSessionWasEstablished = _tcpSessionEstablished;
    _tcpSessionEstablished = false;
    final usbSessionWasEstablished = _usbSessionEstablished;
    _usbSessionEstablished = false;
    final transportLabel = switch (transportAtDisconnect) {
      MeshCoreTransportType.bluetooth => 'BLE',
      MeshCoreTransportType.usb => 'USB',
      MeshCoreTransportType.tcp => 'TCP',
    };

    _appDebugLogService?.info(
      'Starting disconnect transport=$transportLabel manual=$manual',
      tag: 'Connection',
    );

    if (manual) {
      _manualDisconnect = true;
      _cancelReconnectTimer();
    } else {
      _manualDisconnect = false;
    }
    _setState(MeshCoreConnectionState.disconnecting);
    _stopBatteryPolling();
    _stopChannelLoadPolling();
    _stopRadioStatsPolling();

    await _usbFrameSubscription?.cancel();
    _usbFrameSubscription = null;
    await _usbManager.disconnect();
    await _tcpConnector.disconnect();

    await _notifySubscription?.cancel();
    _notifySubscription = null;

    await _connectionSubscription?.cancel();
    _connectionSubscription = null;
    _selfInfoRetryTimer?.cancel();
    _selfInfoRetryTimer = null;
    _queueSyncTimeout?.cancel();
    _queueSyncTimeout = null;
    _queueSyncRetries = 0;
    _stopQueueDrainRetries();
    _channelSyncTimeout?.cancel();
    _channelSyncTimeout = null;
    _channelSyncRetries = 0;

    if (!skipBleDeviceDisconnect) {
      try {
        // Skip queued BLE operations so disconnect doesn't get stuck behind them.
        await _device?.disconnect(queue: false);
      } catch (e) {
        _appDebugLogService?.warn('Disconnect error: $e', tag: 'BLE Connect');
      }
    } else {
      _appDebugLogService?.info(
        'Skipping plugin BLE disconnect and continuing cleanup',
        tag: 'BLE Connect',
      );
    }

    _device = null;
    _rxCharacteristic = null;
    _txCharacteristic = null;
    _deviceDisplayName = null;
    _deviceId = null;
    _giveUpOnAllHeldMessages();
    _flushContactPersist();
    // The contacts stay, as over a drop: away from the radio, after a
    // failed try or a Cancel, the chats and the map still show them. A
    // switch to another radio clears them when its SELF_INFO comes.
    _unconfirmedContactKeys = null;
    _absentSenders.clear();
    _fetchAfterDownload.clear();
    _sharedCopyKeys.clear();
    _roomAdminPasswords.clear();
    _lastRoomLoginEvents.clear();
    _lastMeasuredRoomLogins.clear();
    _roomRouteRelearnAt.clear();
    _roomClockSyncSentAt.clear();
    // Connection-scoped channel state. Pending buffers are KEPT: the radio's
    // queue never redelivers drained messages, flushing requires a fresh
    // CHANNEL_INFO on the next connection, and the node-switch wipe clears
    // them before any different-radio sync.
    _queriedUntrackedChannels.clear();
    _slotsToRequery.clear();
    _channelsVerified = false;
    _failStrandedUnverifiedSends();
    _selfPublicKey = null;
    _selfName = null;
    _selfLatitude = null;
    _selfLongitude = null;
    _selfPositionLive = false;
    // Every way off a radio drops its position: the next radio, or this
    // one after a restart, must earn a live fix again.
    _gpsPollTimer?.cancel();
    _gpsPollTimer = null;
    selfGps.value = null;
    _forgetSelfGpsChanges();
    _clientRepeat = null;
    _rememberedNonRepeatRadioState = null;
    _firmwareVerCode = null;
    _blePin = null;
    _radioDefaultRegion = null;
    _radioDefaultRegionKnown = false;
    _firmwareVersion = null;
    _hasWifi = null;
    _bleName = null;
    _buzzerOn = null;
    _gpsPeriod = null;
    _resetSecondApp();
    _clearSentClaims();
    _autoAddUsers = false;
    _autoAddRepeaters = false;
    _autoAddRoomServers = false;
    _autoAddSensors = false;
    _overwriteOldest = false;
    _autoAddMaxHops = null;
    _manualAddContacts = false;
    _manualAddRaw = 0;
    _batteryMillivolts = null;
    _repeaterBatterySnapshots.clear();
    _batteryRequested = false;
    _awaitingSelfInfo = false;
    _selfInfoThisLink = false;
    _initialSyncComplete = false;
    _channelHealthWarnings.clear();
    _unansweredSettingsReads = 0;
    _hasReceivedDeviceInfo = false;
    _pendingInitialChannelSync = false;
    _pendingInitialContactsSync = false;
    _maxContacts = _defaultMaxContacts;
    _maxChannels = _defaultMaxChannels;
    _isSyncingQueuedMessages = false;
    _queuedMessageSyncInFlight = false;
    _didInitialQueueSync = false;
    _completedFirstQueueDrain = false;
    _drainFloorByIdKey.clear();
    _readingQueueLeftovers = false;
    _queueSyncStartUs = null;
    _pendingQueueSync = false;
    _pendingChannelSyncAfterQueueSync = false;
    // A channel pass cut off by the link going: the list it emptied shows
    // as it was, not half read, until the next pass.
    if (_isSyncingChannels) {
      _channels
        ..clear()
        ..addAll(_previousChannelsCache);
    }
    _pendingQueueSyncAfterChannelSync = false;
    _isSyncingChannels = false;
    _channelSyncInFlight = false;
    _hasLoadedChannels = false;
    // The contact stream only ends on END_OF_CONTACTS, which a disconnect
    // mid-stream never delivers — without this the "Reading contacts (n/total)"
    // banner stays up forever on a stream that stopped.
    _isLoadingContacts = false;
    _isLoadingChannels = false;
    _preserveContactsOnRefresh = false;
    _contactSyncStopwatch = null;
    _contactSyncSince = 0;
    _contactSyncRadioTotal = 0;
    _contactFullResyncPending = false;
    _fullContactSyncAfterStream = false;
    _pendingChannelSentQueue.clear();
    _pendingGenericAckQueue.clear();
    _reactionSendQueueSequence = 0;

    _activeTransport = MeshCoreTransportType.bluetooth;

    _setState(MeshCoreConnectionState.disconnected);
    _appDebugLogService?.info(
      'Disconnect complete transport=$transportLabel manual=$manual',
      tag: 'Connection',
    );
    if (!manual && transportAtDisconnect == MeshCoreTransportType.bluetooth) {
      _scheduleReconnect();
    } else if (shouldScheduleTcpReconnect(
      manual: manual,
      transportAtDisconnect: transportAtDisconnect,
      sessionWasEstablished: tcpSessionWasEstablished,
    )) {
      _scheduleTcpReconnect();
    } else if (shouldScheduleUsbReconnect(
      manual: manual,
      transportAtDisconnect: transportAtDisconnect,
      sessionWasEstablished: usbSessionWasEstablished,
    )) {
      _scheduleUsbReconnect();
    }
    // The service only has a job while a reconnect is pending.
    if (_reconnectTimer?.isActive != true && (manual || !_tcpRetryInFlight)) {
      unawaited(_backgroundService?.stop());
    }
  }

  /// A TCP drop retries only when it killed an established session (the
  /// handshake had completed a connect): a failed first attempt to a wrong
  /// address must not start a retry loop.
  @visibleForTesting
  static bool shouldScheduleTcpReconnect({
    required bool manual,
    required MeshCoreTransportType transportAtDisconnect,
    required bool sessionWasEstablished,
  }) {
    return !manual &&
        transportAtDisconnect == MeshCoreTransportType.tcp &&
        sessionWasEstablished;
  }

  /// A USB drop retries only when it killed a session in which the radio had
  /// answered: a port that opened but held no radio must not start a loop.
  @visibleForTesting
  static bool shouldScheduleUsbReconnect({
    required bool manual,
    required MeshCoreTransportType transportAtDisconnect,
    required bool sessionWasEstablished,
  }) {
    return !manual &&
        transportAtDisconnect == MeshCoreTransportType.usb &&
        sessionWasEstablished;
  }

  /// An ESP32 on its own USB (Espressif's USB Serial/JTAG, no bridge chip),
  /// as on a Heltec V4: the radio [resetEsp32Radio] can restart.
  @visibleForTesting
  static bool isEsp32OwnUsb(String? hardwareId) =>
      hardwareId?.toUpperCase().startsWith('VID:303A PID:1001') ?? false;

  /// The remote bench's ear (dev builds only, DevRemoteService): every
  /// frame as it is written to the radio.
  void Function(Uint8List frame)? devFrameTap;

  /// The remote bench's ear for messages (dev builds only): every DM and
  /// channel message as it is stored, sent or received, with its text.
  void Function(Map<String, Object?> message)? devMessageTap;

  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    if (!isConnected) {
      throw Exception("Not connected to a MeshCore device");
    }
    final air = _airOf(data);
    if (air != null) {
      var turn = _turnGiven;
      _turnGiven = null;
      if (turn == null) {
        turn = await _air.turn(air, data.length);
        if (!isConnected) {
          _air.done(turn);
          throw Exception("Not connected to a MeshCore device");
        }
      }
      try {
        return await _sendFrameNow(data,
            channelSendQueueId: channelSendQueueId,
            expectsGenericAck: expectsGenericAck);
      } finally {
        _ownSendEnd = DateTime.now()
            .add(Duration(milliseconds: estimatePacketAirtimeMs(data.length)));
        _airHeard++;
        _air.done(turn);
      }
    }
    return _sendFrameNow(data,
        channelSendQueueId: channelSendQueueId,
        expectsGenericAck: expectsGenericAck);
  }

  Future<void> _sendFrameNow(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    final reply = _replyTo[data];
    final region = _regionFrameFor(data);
    if (region == null) {
      // Kept out of a send in a region: between its set and clear, anything
      // the radio floods carries that channel's region.
      while (_regionSend != null) {
        await _regionSend;
      }
      // A Nearby only channel goes out zero-hop, as a packet the app built;
      // its OK settles the message as the channel send's OK would.
      final nearby = _nearbyPacketFor(data);
      return _writeFrame(
        nearby ?? data,
        channelSendQueueId: channelSendQueueId,
        expectsGenericAck: expectsGenericAck,
        ackAs: nearby == null || nearby[0] == data[0] ? null : data[0],
        reply: reply,
      );
    }
    while (_regionSend != null) {
      await _regionSend;
    }
    final done = Completer<void>();
    _regionSend = done.future;
    try {
      await _writeFrame(region, expectsGenericAck: true);
      try {
        await _writeFrame(
          data,
          channelSendQueueId: channelSendQueueId,
          expectsGenericAck: expectsGenericAck,
          reply: reply,
        );
      } finally {
        await _writeFrame(buildClearFloodScopeFrame(), expectsGenericAck: true)
            .catchError((Object _) {});
      }
    } finally {
      _regionSend = null;
      done.complete();
    }
  }

  /// Set while a channel send in a region is on its way to the radio.
  Future<void>? _regionSend;

  /// Holds the region store; set at startup.
  RegionService? regionService;

  /// Firmware 8+ takes a region for the next floods (CMD_SET_FLOOD_SCOPE_KEY).
  bool get supportsRegions => (_firmwareVerCode ?? 0) >= 8;

  /// Firmware 12+ can send with no region while a default is set.
  bool get supportsRegionEverywhere => (_firmwareVerCode ?? 0) >= 12;

  /// Firmware 11+ keeps a default region.
  bool get supportsRadioDefaultRegion => (_firmwareVerCode ?? 0) >= 11;

  /// Firmware 13+ sends a packet the app built (CMD_SEND_RAW_PACKET), which
  /// a Nearby only channel needs: the radio has no zero-hop channel send.
  bool get supportsNearbyOnly => (_firmwareVerCode ?? 0) >= 13;

  bool _isNearbyOnly(String idKey) =>
      regionService?.regionOf(idKey) == RegionHelper.nearbyOnly;

  /// The most text bytes my message on [channel] takes: less on a Nearby
  /// only channel, which goes as the app's own zero-hop packet.
  int channelMessageMaxBytes(Channel channel) => maxChannelMessageBytes(
    _selfName,
    nearbyOnly: supportsNearbyOnly && _isNearbyOnly(channel.idKey),
  );

  /// The channel a flooded channel send [data] goes to: a text
  /// ([cmd][type][idx]...), or channel data with no path ([cmd][idx][0xFF]...;
  /// one with a path goes direct and takes no region). Null for any other
  /// frame.
  Channel? _floodChannelOf(Uint8List data) {
    final int index;
    if (data.length >= 3 && data[0] == cmdSendChannelTxtMsg) {
      index = data[2];
    } else if (data.length >= 3 &&
        data[0] == cmdSendChannelData &&
        data[2] == 0xFF) {
      index = data[1];
    } else {
      return null;
    }
    return _channels.where((c) => c.index == index).firstOrNull;
  }

  /// The frame that sends the channel send [data] zero-hop, when its channel
  /// is Nearby only; null otherwise.
  /// - Channel data: the same frame with an empty path, which the radio
  ///   sends DIRECT with no hops (BaseChatMesh::sendGroupData).
  /// - Channel text: the radio has no zero-hop text send, so a raw packet
  ///   the app built (firmware 13+; older firmware floods it as usual).
  Uint8List? _nearbyPacketFor(Uint8List data) {
    final channel = _floodChannelOf(data);
    if (channel == null || !_isNearbyOnly(channel.idKey)) return null;
    if (data[0] == cmdSendChannelData) {
      return Uint8List.fromList(data)..[2] = 0;
    }
    final name = _selfName;
    if (!supportsNearbyOnly || data.length < 7 || name == null) return null;
    final packet = ChannelPacket.zeroHopText(
      channelKey: channel.psk,
      senderName: name,
      text: data.sublist(7),
      timestampSecs: ByteData.sublistView(data, 3, 7).getUint32(0, Endian.little),
    );
    // Priority 0: the radio queues routed packets so (Mesh::sendDirect).
    return Uint8List.fromList([cmdSendRawPacket, 0, ...packet]);
  }

  /// The frame that puts the radio in the region of the channel [data] sends
  /// to; null for any other frame, or a channel with no region of its own.
  Uint8List? _regionFrameFor(Uint8List data) {
    final regions = regionService;
    if (regions == null || !supportsRegions) return null;
    final channel = _floodChannelOf(data);
    final region = channel == null ? null : regions.regionOf(channel.idKey);
    if (region == null || region == RegionHelper.nearbyOnly) return null;
    if (region == RegionHelper.everywhere) {
      return supportsRegionEverywhere ? buildFloodUnscopedFrame() : null;
    }
    return buildSetFloodScopeKeyFrame(RegionHelper.keyFor(region));
  }

  /// [ackAs]: the command code the radio's OK is counted for, when [data]
  /// stands in for another command (a Nearby only channel send).
  Future<void> _writeFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
    int? ackAs,
    Completer<Uint8List>? reply,
  }) async {
    // The radio drops a longer frame without an answer
    // (SerialBLEInterface::onWrite), so it would only wait for an OK.
    if (data.length > maxFrameSize) {
      appLogger.warn(
        'A ${data.length}-byte frame is over the radio\'s $maxFrameSize: '
        'not sent',
        tag: 'Connector',
      );
      if (channelSendQueueId == null) {
        throw Exception('Frame of ${data.length} bytes is too long');
      }
      _failChannelSendNow(channelSendQueueId);
      return;
    }
    _bleDebugLogService?.logFrame(data, outgoing: true);
    devFrameTap?.call(data);

    // Register the pending ack BEFORE writing, with no await in between. On fast
    // transports (USB serial) the device's RESP_CODE_OK can arrive within ~1ms
    // and be dispatched on the event loop during the write/delay below — if the
    // queue entry isn't in place yet, _handleOk sees an empty queue and discards
    // the ack, leaving the message stuck 'pending' until it falsely times out.
    final ackCode = ackAs ?? data[0];
    final seq = ++_writeSeq;
    _trackPendingGenericAck(
      ackAs == null ? data : Uint8List.fromList([ackCode]),
      seq: seq,
      channelSendQueueId: channelSendQueueId,
      expectsGenericAck: expectsGenericAck,
      reply: reply,
    );
    _recordOutgoing(data, seq);

    try {
      await writeToTransport(data);
    } catch (_) {
      if (expectsGenericAck) _forgetPendingAck(ackCode, channelSendQueueId);
      final claim = _sentClaims.indexWhere((c) => c.seq == seq);
      if (claim >= 0) _endSentClaim(_sentClaims.removeAt(claim), null);
      rethrow;
    }
  }

  @visibleForTesting
  Future<void> writeToTransport(Uint8List data) async {
    if (_activeTransport == MeshCoreTransportType.usb) {
      await _usbManager.write(data);
      // Brief pause so the device firmware can process each frame before the
      // next arrives. Without this, rapid-fire frames over USB can cause the
      // device to miss responses (especially on reconnect).
      await Future<void>.delayed(const Duration(milliseconds: 10));
    } else if (_activeTransport == MeshCoreTransportType.tcp) {
      await _tcpConnector.write(data);
    } else {
      if (_rxCharacteristic == null) {
        throw Exception("MeshCore RX characteristic not available");
      }
      // Prefer write without response when supported; fall back to write with response.
      final properties = _rxCharacteristic!.properties;
      final canWriteWithoutResponse = properties.writeWithoutResponse;
      final canWriteWithResponse = properties.write;
      if (!canWriteWithoutResponse && !canWriteWithResponse) {
        throw Exception("MeshCore RX characteristic does not support write");
      }
      await _rxCharacteristic!.write(
        data.toList(),
        withoutResponse: canWriteWithoutResponse,
      );
    }
  }

  Future<bool> _sendAndWaitForAck(
    Uint8List data, {
    Duration timeout = const Duration(seconds: 2),
    bool expectsGenericAck = false,
  }) async =>
      (await _sendAndWaitForReply(
        data,
        timeout: timeout,
        expectsGenericAck: expectsGenericAck,
      ))?[0] ==
      respCodeOk;

  /// Files a photo as a channel message, so it shows in the chat, the chat
  /// list and notifications like any message. A received photo whose
  /// [packetHash] says what it holds is matched by that: one filed already,
  /// from the same sender under the same id, takes this as a copy, whenever
  /// it came. Any other row filed here is matched by its [text], which must
  /// differ between them ("📷 Photo 3a incomplete: 2 of 4 packets"): the
  /// echo match merges same-text messages from one sender within five
  /// minutes. Returns the message id the photo store keys the photo by, or
  /// null when the channel slot is unknown or a photo was filed already
  /// (nothing new to keep). [notify] false files it quietly, with no
  /// notification.
  /// [hops], of a received photo: the fewest repeaters any of its packets
  /// came through, 0 when this radio heard the sender's own (Direct, as for
  /// a message); null when unknown. [messageId], of a photo of mine: the id
  /// made before its packets went, which observers were asked under.
  Future<String?> ingestPhotoMessage({
    required int channelIndex,
    required String senderName,
    required String text,
    required bool isOutgoing,
    required String packetHash,
    int? hops,
    bool notify = true,
    String? messageId,
  }) async {
    final message = ChannelMessage(
      messageId: messageId,
      senderName: senderName,
      text: text,
      timestamp: DateTime.now(),
      isOutgoing: isOutgoing,
      status: ChannelMessageStatus.sent,
      pathLength: isOutgoing ? 0 : hops,
      pathHashSize: isOutgoing ? _pathHashByteWidth : 1,
      heardDirect: !isOutgoing && hops == 0,
      channelIndex: channelIndex,
      packetHash: packetHash,
    );
    final channel = _findChannelByIndex(channelIndex);
    if (channel == null) return null;
    final isNew = (await _ingestChannelMessage(channelIndex, message)).isNew;
    if (isNew && !isOutgoing && notify) {
      _maybeNotifyChannelMessage(message, channelName: channel.displayName);
    }
    if (!isNew && ReactionHelper.photoHashOf(packetHash) != null) return null;
    return message.messageId;
  }

  /// Takes the line filed under [packetHash] out of its chat: a photo's
  /// "incomplete" line, once the rest came and the photo took its place.
  Future<void> removePhotoLine({
    required int channelIndex,
    required String packetHash,
  }) async {
    final channel = _findChannelByIndex(channelIndex);
    if (channel == null) return;
    await _channelMessageStore.deleteByPacketHash(channel.idKey, packetHash);
    notifyListeners();
  }

  /// Who sent a photo or a Trex: the one place their names come from.
  late final senderNames = SenderNames(this);

  /// Renames received photos and Trex filed under a stand-in name
  /// ([ChannelMessageStore.renameUnknownSenders]).
  Future<int> renameUnknownSenders(
    Iterable<String> likes,
    String? Function(int prefix, String filedAs) rename,
  ) => _channelMessageStore.renameUnknownSenders(likes, rename);

  /// Whether the user blocked [senderName].
  bool isSenderBlocked(String senderName) =>
      _appSettingsService?.isSenderBlocked(senderName) ?? false;

  /// One packet's airtime, in ms, for [bytes] on air with the radio's
  /// current settings.
  int estimatePacketAirtimeMs(int bytes) => _estimateAirtimeMs(bytes);

  /// Sends [data] and returns the radio's OK or ERR frame, tracked in the
  /// generic ack queue like any command.
  Future<Uint8List?> sendAndAwaitReply(
    Uint8List data, {
    Duration timeout = const Duration(seconds: 5),
  }) =>
      _sendAndWaitForReply(data, timeout: timeout, expectsGenericAck: true);

  /// The radio's OK or ERR frame for [data]; null when none came in time.
  Future<Uint8List?> _sendAndWaitForReply(
    Uint8List data, {
    Duration timeout = const Duration(seconds: 2),
    bool expectsGenericAck = false,
  }) async {
    if (!isConnected) return null;
    // A tracked command gets the reply that pops its own entry: a send in a
    // region writes a region frame before it, whose OK comes first.
    final own = expectsGenericAck ? Completer<Uint8List>() : null;
    if (own != null) _replyTo[data] = own;
    final completer = Completer<Uint8List?>();
    final subscription = receivedFrames.listen((rxFrame) {
      if (rxFrame.isEmpty) return;
      if (rxFrame[0] == respCodeOk || rxFrame[0] == respCodeErr) {
        if (!completer.isCompleted) completer.complete(rxFrame);
      }
    });

    try {
      await sendFrame(data, expectsGenericAck: expectsGenericAck);
      // Untracked (a test's own sendFrame): the first reply, as before.
      final tracked = own != null &&
          (own.isCompleted ||
              _pendingGenericAckQueue.any((a) => a.reply == own));
      return await (tracked ? own.future : completer.future).timeout(timeout);
    } on TimeoutException {
      // The radio answers these in order, so a late reply must still find this
      // entry: taken by the next command, an ERR would fail that send. Only one
      // that stays unanswered is dropped, see _dropLostAcks.
      final index = _pendingGenericAckQueue.lastIndexWhere(
        (a) => a.reply == own && a.commandCode == data[0],
      );
      if (expectsGenericAck && index >= 0) {
        _pendingGenericAckQueue[index].givenUpAt = DateTime.now();
      }
      return null;
    } catch (_) {
      return null;
    } finally {
      await subscription.cancel();
    }
  }

  /// The reply slot [_sendAndWaitForReply] hangs on the very frame it sends,
  /// for [sendFrame] to hand to that frame's pending-ack entry.
  final Expando<Completer<Uint8List>> _replyTo = Expando();

  @visibleForTesting
  Future<Uint8List?> sendAndWaitForReplyForTest(
    Uint8List data, {
    Duration timeout = const Duration(seconds: 2),
  }) =>
      _sendAndWaitForReply(data, timeout: timeout, expectsGenericAck: true);

  Future<void> requestBatteryStatus({bool force = false}) async {
    if (!isConnected) return;
    if (_batteryRequested && !force) return;
    _batteryRequested = true;
    await sendFrame(buildGetBattAndStorageFrame());
  }

  void _startBatteryPolling() {
    _batteryPollTimer?.cancel();
    _batteryPollTimer = Timer.periodic(_batteryPollInterval, (timer) {
      if (!isConnected) {
        timer.cancel();
        return;
      }
      unawaited(requestBatteryStatus(force: true));
      if (_activeTransport == MeshCoreTransportType.usb &&
          PlatformInfo.isDesktop) {
        _expectUsbRadioAnswer();
      }
    });
  }

  void _stopBatteryPolling() {
    _batteryPollTimer?.cancel();
    _batteryPollTimer = null;
    _usbSilenceTimer?.cancel();
    _usbSilenceTimer = null;
  }

  /// A radio on USB can stop answering while its port still looks open: a
  /// Heltec V4 locks up so under MeshCore's USB bug (#569), and only a
  /// restart of its chip brings it back. Nothing at all from the radio
  /// within 20 s of the battery ask means it has stopped. An ESP32 on its own
  /// USB is restarted, as its RST button would; then the link is dropped, and
  /// the usual USB reconnect finds the radio again.
  void _expectUsbRadioAnswer() {
    final askedAt = DateTime.now();
    _usbSilenceTimer?.cancel();
    _usbSilenceTimer = Timer(_usbSilenceLimit, () {
      _usbSilenceTimer = null;
      final last = _lastRadioFrameAt;
      if (!isConnected ||
          _activeTransport != MeshCoreTransportType.usb ||
          (last != null && !last.isBefore(askedAt))) {
        return;
      }
      unawaited(_restartSilentUsbRadio());
    });
  }

  Future<void> _restartSilentUsbRadio() async {
    _appDebugLogService?.warn(
      'The radio answered nothing for ${_usbSilenceLimit.inSeconds}s: '
      'reconnecting',
      tag: 'USB',
    );
    if (isEsp32OwnUsb(_lastUsbHardwareId) &&
        await _usbManager.resetEsp32Radio()) {
      // The port gives no word on whether the lines changed.
      _appDebugLogService?.warn('Sent the radio a restart pulse', tag: 'USB');
    }
    // A Disconnect, or the cable pulled, during the pulse took the link down
    // already; dropping it again would start the Bluetooth reconnect after
    // the user's own Disconnect.
    if (!isConnected || _activeTransport != MeshCoreTransportType.usb) return;
    await disconnect(manual: false);
  }

  @visibleForTesting
  Future<void> restartSilentUsbRadioForTest() => _restartSilentUsbRadio();

  void _startChannelLoadPolling() {
    _channelLoadPollTimer?.cancel();
    _channelLoadPollTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (!isConnected) {
        timer.cancel();
        return;
      }
      unawaited(_readChannelLoad());
    });
  }

  void _stopChannelLoadPolling() {
    _channelLoadPollTimer?.cancel();
    _channelLoadPollTimer = null;
  }

  @visibleForTesting
  Future<void> readChannelLoadForTest() => _readChannelLoad();

  Future<void> _readChannelLoad() async {
    if (!supportsCompanionRadioStats) return;
    Future<Uint8List?> stats(int type) => _sendAndWaitForFrame(
      buildGetStatsFrame(type),
      (f) => f.length >= 2 && f[0] == respCodeStats && f[1] == type,
    );
    final core = await stats(statsTypeCore);
    if (core == null) return;
    final radio = await stats(statsTypeRadio);
    if (radio == null) return;
    final packets = await stats(statsTypePackets);
    if (packets == null) return;
    final reading = ChannelLoadReading.tryParse(core, radio, packets);
    if (reading != null) channelLoad.add(reading);
  }

  /// A radio with its GPS on can move: ask for its position every 60 s, or
  /// every 10 s while a screen shows it ([addSelfPositionViewer]). The
  /// position comes in 0.0001° steps (about 11 m), and walking crosses one
  /// in about 8 s, so asking faster adds little; a car crosses one in under
  /// a second, so every 3 s while its speed shows ([addSpeedViewer]). The
  /// radio refreshes it from the GPS every `gps_interval` seconds (1 s
  /// unless set). Firmware 1.19's GPS report comes with it ([radioGps]).
  void _updateGpsPolling() {
    _gpsPollTimer?.cancel();
    _gpsPollTimer = null;
    if (!isConnected || !gpsOn) return;
    final every = Duration(
      seconds: _speedViewers > 0
          ? 3
          : _selfPositionViewers > 0
          ? 10
          : 60,
    );
    _gpsPollTimer = Timer.periodic(every, (timer) {
      if (!isConnected) {
        timer.cancel();
        return;
      }
      unawaited(requestSelfPosition());
      askRadioGps();
    });
  }

  /// A screen showing the radio's position opened (the Node Map, the GPS
  /// dialog): ask now, then every 10 s until the last one closes.
  void addSelfPositionViewer() {
    _selfPositionViewers++;
    unawaited(requestSelfPosition());
    if (gpsOn) askRadioGps();
    _updateGpsPolling();
  }

  void removeSelfPositionViewer() {
    if (_selfPositionViewers == 0) return;
    _selfPositionViewers--;
    _updateGpsPolling();
  }

  /// The My location sheet opened: as [addSelfPositionViewer], and the
  /// radio's GPS report comes with the receiver's details.
  void addGpsDetailViewer() {
    _gpsDetailViewers++;
    addSelfPositionViewer();
    if (gpsOn) askRadioGps(now: true);
  }

  void removeGpsDetailViewer() {
    if (_gpsDetailViewers > 0) _gpsDetailViewers--;
    removeSelfPositionViewer();
  }

  /// A screen showing how fast the radio goes opened (the map's speed
  /// card): ask now, then every 3 s until the last one closes.
  void addSpeedViewer() {
    _speedViewers++;
    unawaited(requestSelfPosition());
    _updateGpsPolling();
  }

  void removeSpeedViewer() {
    if (_speedViewers == 0) return;
    _speedViewers--;
    _updateGpsPolling();
  }

  /// Turns the radio's GPS on or off; only off saves power. On also sets the
  /// radio's default refresh, every second: earlier versions of the app set
  /// 15 minutes.
  Future<void> setGps(bool on) async {
    await setCustomVar('gps:${on ? 1 : 0}');
    if (on) await setCustomVar('gps_interval:0');
  }

  void setPollingInterval(int i) {
    _pollingInterval = i.clamp(1, 60);
    if (isConnected) {
      _startRadioStatsPolling();
    }
  }

  void _startRadioStatsPolling() {
    _radioStatsPollTimer?.cancel();
    _radioStatsPollTimer = Timer.periodic(Duration(seconds: _pollingInterval), (
      _,
    ) {
      if (!isConnected) {
        _stopRadioStatsPolling();
        return;
      }
      unawaited(requestRadioStats());
    });
  }

  void _stopRadioStatsPolling() {
    _radioStatsPollTimer?.cancel();
    _radioStatsPollTimer = null;
  }

  void acquireRadioStatsPolling() {
    _radioStatsPollRefCount++;
    if (_radioStatsPollRefCount == 1 && isConnected) {
      _startRadioStatsPolling();
    }
  }

  void releaseRadioStatsPolling() {
    _radioStatsPollRefCount = (_radioStatsPollRefCount - 1).clamp(0, 999);
    if (_radioStatsPollRefCount == 0) {
      _stopRadioStatsPolling();
    }
  }

  Future<void> requestRadioStats() async {
    if (!isConnected) return;
    if (!supportsCompanionRadioStats) return;
    try {
      await sendFrame(buildGetStatsFrame(statsTypeRadio));
    } catch (_) {}
  }

  Future<void> setPathHashMode(int mode) async {
    if (!isConnected) return;
    await sendFrame(
      buildSetPathHashModeFrame(mode.clamp(0, 2)),
      expectsGenericAck: true,
    );
    _pathHashByteWidth = mode.clamp(0, 2) + 1;
    notifyListeners();
  }

  /// Waits for this connection's sync to finish. False if the radio drops, or
  /// is still busy after [timeout].
  Future<bool> waitUntilSynced({
    Duration timeout = const Duration(seconds: 90),
  }) async {
    const step = Duration(milliseconds: 250);
    for (var waited = Duration.zero; isConnected && !isSynced; waited += step) {
      if (waited >= timeout) return false;
      await Future<void>.delayed(step);
    }
    return isConnected;
  }

  Future<bool> _askRadio(
    Uint8List frame,
    int replyCode, {
    Duration timeout = const Duration(seconds: 3),
  }) async {
    if (!isConnected) return false;
    final replied = Completer<bool>();
    final subscription = receivedFrames.listen((reply) {
      if (reply.isNotEmpty && reply[0] == replyCode && !replied.isCompleted) {
        replied.complete(true);
      }
    });
    try {
      await sendFrame(frame);
      return await replied.future.timeout(timeout, onTimeout: () => false);
    } catch (_) {
      return false;
    } finally {
      await subscription.cancel();
    }
  }

  /// Waits until the radio has handled everything sent so far. It handles
  /// frames in order, and a settings write finishes its flash save first. An
  /// ESP32 BLE radio holds only four frames and silently drops the rest, so
  /// settings writes in a row need this between them.
  Future<bool> waitForRadio({Duration timeout = const Duration(seconds: 3)}) =>
      _askRadio(
        buildGetBattAndStorageFrame(),
        respCodeBattAndStorage,
        timeout: timeout,
      );

  /// Reads the radio's current settings and leaves everything else alone: no
  /// contact download, and no change to the contact or channel lists.
  ///
  /// Waits for the sync first, because CMD_APP_START stops a running contact
  /// stream (companion_radio MyMesh.cpp). Asks for one thing at a time, for the
  /// same reason as [waitForRadio].
  ///
  /// False when the radio was still busy or did not answer. The last known
  /// values then stay in place.
  Future<bool> readRadioSettings({
    Duration syncTimeout = const Duration(seconds: 90),
    Duration replyTimeout = const Duration(seconds: 3),
  }) async {
    if (!await waitUntilSynced(timeout: syncTimeout)) return false;
    var answered = await _askRadio(
      buildDeviceQueryFrame(),
      respCodeDeviceInfo,
      timeout: replyTimeout,
    );
    _unansweredSettingsReads++;
    answered =
        await _askRadio(
          buildAppStartFrame(),
          respCodeSelfInfo,
          timeout: replyTimeout,
        ) &&
        answered;
    answered = await waitForRadio(timeout: replyTimeout) && answered;
    if (firmwareSupports(
      RadioSetting.autoAdd,
      _firmwareVerCode,
      _firmwareVersion,
    )) {
      answered =
          await _askRadio(
            buildGetAutoAddFlagsFrame(),
            respCodeAutoAddConfig,
            timeout: replyTimeout,
          ) &&
          answered;
    }
    final skew = await _readDeviceClockSkew(timeout: replyTimeout);
    if (skew == null) return false;
    _lastDeviceClockSkew = skew;
    _deviceClockStuckAhead =
        decideDeviceClockAction(skew) == DeviceClockAction.stuckAhead;
    notifyListeners();
    return answered;
  }

  /// After a settings save, shows what the radio now holds. Not awaited by
  /// the screens: it waits for a running sync, however long a big table takes.
  Future<void> refreshRadioSettings() async {
    if (!await readRadioSettings(syncTimeout: const Duration(minutes: 10))) {
      return;
    }
    await _askRadio(buildGetCustomVarsFrame(), respCodeCustomVars);
  }

  /// What the radio was just told. The read that confirms it can wait for a
  /// sync, and until then a reopened dialog would write the old values back.
  void noteRadioSettingsSaved({
    required int freqKhz,
    required int bwHz,
    required int sf,
    required int cr,
    required int txPower,
    bool? clientRepeat,
  }) {
    // Repeaters heard on the old settings can't hear this radio now.
    if (freqKhz != _currentFreqHz ||
        bwHz != _currentBwHz ||
        sf != _currentSf ||
        cr != _currentCr) {
      _directRepeaters.clear();
      _discoverStartedAt = null;
    }
    _currentFreqHz = freqKhz;
    _currentBwHz = bwHz;
    _currentSf = sf;
    _currentCr = cr;
    _currentTxPower = txPower;
    _clientRepeat = clientRepeat ?? _clientRepeat;
    notifyListeners();
  }

  /// Writes frequency, bandwidth, SF and CR, and says whether the radio took
  /// them. With repeat on, firmware refuses the whole frame unless the
  /// frequency is one it allows (MyMesh.cpp CMD_SET_RADIO_PARAMS). A frame
  /// without the repeat byte turns repeat off, so a radio known to repeat
  /// (TRAX mode) keeps it unless [clientRepeat] says otherwise.
  Future<bool> setRadioParams(
    int freqKhz,
    int bwHz,
    int sf,
    int cr, {
    bool? clientRepeat,
  }) => _sendAndWaitForAck(
    buildSetRadioParamsFrame(
      freqKhz,
      bwHz,
      sf,
      cr,
      clientRepeat: clientRepeat ?? (_clientRepeat == true ? true : null),
    ),
    timeout: const Duration(seconds: 10),
    expectsGenericAck: true,
  );

  /// Packets waiting in the radio's send queue, and the floods it has
  /// finished sending since it started (CMD_GET_STATS core and packets,
  /// firmware ver code 8+). Null when it does not answer.
  Future<({int queued, int floodsSent})?> readSendCounters() async {
    final core = await _sendAndWaitForFrame(
      buildGetStatsFrame(statsTypeCore),
      (f) => f.length >= 11 && f[0] == respCodeStats && f[1] == statsTypeCore,
    );
    if (core == null) return null;
    final packets = await _sendAndWaitForFrame(
      buildGetStatsFrame(statsTypePackets),
      (f) =>
          f.length >= 14 && f[0] == respCodeStats && f[1] == statsTypePackets,
    );
    if (packets == null) return null;
    final floods = ByteData.sublistView(packets, 10, 14).getUint32(0, Endian.little);
    return (queued: core[10], floodsSent: floods);
  }

  /// The frequency ranges, in kHz, this radio allows repeat on; null when it
  /// does not answer (CMD_GET_ALLOWED_REPEAT_FREQ, firmware ver code 9+).
  Future<List<({int lowerKhz, int upperKhz})>?>
  getAllowedRepeatFrequencies() async {
    final frame = await _sendAndWaitForFrame(
      buildGetAllowedRepeatFreqFrame(),
      (f) => f[0] == respCodeAllowedRepeatFreq || f[0] == respCodeErr,
    );
    if (frame == null || frame[0] != respCodeAllowedRepeatFreq) return null;
    return parseAllowedRepeatFreqFrame(frame);
  }

  Future<void> refreshDeviceInfo() async {
    if (!isConnected) return;
    if (PlatformInfo.isWeb &&
        _activeTransport == MeshCoreTransportType.bluetooth &&
        _webInitialHandshakeRequestSent &&
        _selfPublicKey == null) {
      return;
    }
    _awaitingSelfInfo = true;
    if (PlatformInfo.isWeb &&
        _activeTransport == MeshCoreTransportType.bluetooth &&
        _selfPublicKey == null) {
      _webInitialHandshakeRequestSent = true;
    }
    await sendFrame(buildDeviceQueryFrame());
    await sendFrame(buildAppStartFrame());
    await requestBatteryStatus(force: true);
    await sendFrame(buildGetCustomVarsFrame());
    await sendFrame(buildGetAutoAddFlagsFrame());

    _scheduleSelfInfoRetry();
  }

  Future<void> _requestDeviceInfo() async {
    if (!isConnected || _awaitingSelfInfo) return;
    if (PlatformInfo.isWeb &&
        _activeTransport == MeshCoreTransportType.bluetooth &&
        _webInitialHandshakeRequestSent &&
        _selfPublicKey == null) {
      return;
    }
    _awaitingSelfInfo = true;
    if (PlatformInfo.isWeb &&
        _activeTransport == MeshCoreTransportType.bluetooth &&
        _selfPublicKey == null) {
      _webInitialHandshakeRequestSent = true;
    }
    await sendFrame(buildDeviceQueryFrame());
    await sendFrame(buildAppStartFrame());
    await sendFrame(buildGetCustomVarsFrame());
    await requestBatteryStatus();
    await sendFrame(buildGetAutoAddFlagsFrame());
    _scheduleSelfInfoRetry();
  }

  void _scheduleSelfInfoRetry() {
    _selfInfoRetryTimer?.cancel();
    if (PlatformInfo.isWeb &&
        _activeTransport == MeshCoreTransportType.bluetooth) {
      var attempts = 0;
      const maxAttempts = 3;
      _selfInfoRetryTimer = Timer.periodic(const Duration(seconds: 10), (
        timer,
      ) {
        if (!isConnected || !_awaitingSelfInfo) {
          timer.cancel();
          return;
        }
        if (_isLoadingContacts || _isSyncingChannels || _channelSyncInFlight) {
          return;
        }
        attempts += 1;
        unawaited(sendFrame(buildAppStartFrame()));
        if (attempts >= maxAttempts) {
          timer.cancel();
        }
      });
      return;
    }
    _selfInfoRetryTimer = Timer.periodic(const Duration(milliseconds: 3500), (
      timer,
    ) {
      if (!isConnected) {
        timer.cancel();
        return;
      }
      if (!_awaitingSelfInfo) {
        timer.cancel();
        return;
      }
      unawaited(sendFrame(buildAppStartFrame()));
    });
  }

  /// Fills in a contact frame from the radio. The frame's own coordinates win:
  /// a saved contact's discovered row stops updating, so it can be far out of
  /// date. Frames carry no inbound path, so that comes from the live list, or
  /// from the row when the live copy has none.
  Contact getFromDiscovered(Contact contact) {
    final key = contact.publicKeyHex;
    final row = _discoveredContacts.firstWhere(
      (c) => c.publicKeyHex == key,
      orElse: () => contact,
    );
    final live = _contacts.where((c) => c.publicKeyHex == key).firstOrNull;
    final inbound = live?.inboundHopCount != null ? live! : row;
    return contact.copyWith(
      rawPacket: row.rawPacket,
      latitude: contact.latitude ?? live?.latitude ?? row.latitude,
      longitude: contact.longitude ?? live?.longitude ?? row.longitude,
      inboundPath: inbound.inboundPath,
      inboundHopCount: inbound.inboundHopCount,
      inboundPathHashSize: inbound.inboundPathHashSize,
    );
  }

  /// After SELF_INFO: the radio's key first ([_preparePassingCopies]), so a
  /// DM that comes during the rest of the sync is opened as it comes, then
  /// the contact download. The firmware answers the key read from memory
  /// at any time (companion_radio MyMesh.cpp, CMD_EXPORT_PRIVATE_KEY).
  Future<void> _keyThenContacts() async {
    final link = _linksGone;
    try {
      await _preparePassingCopies();
    } catch (e) {
      appLogger.warn('Reading the radio key failed: $e', tag: 'Connector');
    }
    // The link went meanwhile: the next link's SELF_INFO starts its own.
    if (link != _linksGone) return;
    await _syncContactsAfterSelfInfo();
  }

  /// Contact download after SELF_INFO. With the bench toggle on, a cached list
  /// and a stored cursor for this radio, ask only for contacts changed since
  /// the cursor and merge onto the cache; otherwise the full download.
  Future<void> _syncContactsAfterSelfInfo() async {
    final cursor = _contactStore.loadSyncCursor();
    if (shouldSyncIncrementally(
      enabled: _appSettingsService?.settings.incrementalContactSync == true,
      cachedCount: _contacts.length,
      cursor: cursor,
    )) {
      await getContacts(since: cursor, preserveExisting: true);
    } else {
      await getContacts();
    }
  }

  Future<void> getContacts({int? since, bool preserveExisting = false}) async {
    if (!isConnected) return;
    // The radio streams one contact list at a time and refuses a second
    // request mid-stream (ERR_CODE_BAD_STATE) while the first keeps coming.
    // A full download already streaming covers this call; during a partial
    // one, a full request runs when it ends.
    if (_isLoadingContacts) {
      if (!preserveExisting && _preserveContactsOnRefresh) {
        _fullContactSyncAfterStream = true;
      }
      return;
    }

    _isLoadingContacts = true;
    _contactDownloadCut = false;
    _contactStreamStarted = false;
    _downloadDoubt = null;
    _downloadedContactKeys.clear();
    _preserveContactsOnRefresh = preserveExisting;
    // A full download covers any full one asked for before it, and brings
    // the radio's record of every advert it has taken.
    if (since == null && !preserveExisting) {
      _fullContactSyncAfterStream = false;
      _newestAdvertSecs.clear();
      _inboundPathSecs.clear();
    }
    _contactSyncSince = since ?? 0;
    _contactSyncStopwatch = Stopwatch()..start();
    _watchContactDownload();
    try {
      await sendFrame(buildGetContactsFrame(since: since));
    } catch (_) {
      // Nothing is coming: leave the sync state as END_OF_CONTACTS would, or
      // the sync banner stays stuck for the session.
      _isLoadingContacts = false;
      _preserveContactsOnRefresh = false;
      _contactSyncStopwatch = null;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> refreshContacts() async {
    await getContacts(preserveExisting: true);
  }

  Future<void> refreshContactsSinceLastmod() async {
    await getContacts(since: _latestContactLastmod(), preserveExisting: true);
  }

  Future<void> getContactByKey(Uint8List pubKey) async {
    if (!isConnected) return;
    await sendFrame(buildGetContactByKeyFrame(pubKey));
  }

  Future<void> sendMessage(
    Contact contact,
    String text, {
    bool floodFirst = false,
  }) async {
    if (!isConnected || text.isEmpty) return;

    // Check if this is a reaction - apply locally with pending status and route through retry service
    final reactionInfo = ReactionHelper.parseIncomingReaction(text);
    if (reactionInfo != null) {
      // Apply to the target row; watched queries update the UI. A room
      // searches recent arrivals first; the user tapped a message on
      // screen, so a miss means an older one — search it all once.
      final sw = Stopwatch()..start();
      var rows = await _contactReactionRows(contact.publicKeyHex);
      if (!await _processOutgoingContactReaction(rows, reactionInfo, contact) &&
          contact.type == advTypeRoom) {
        rows = await _messageStore.loadMessages(contact.publicKeyHex);
        await _processOutgoingContactReaction(rows, reactionInfo, contact);
      }
      appLogger.perf('outgoing DM reaction over ${rows.length} rows', sw);
      await _setReactionStatus(
        contact.publicKeyHex,
        reactionInfo,
        MessageStatus.pending,
        rows,
      );
      notifyListeners();

      // Route through retry service (same as normal messages)
      // Don't use auto-rotation for reactions — just send directly
      if (_retryService != null) {
        _retryService!.sendMessageWithRetry(contact: contact, text: text);
      } else {
        final outboundText = prepareContactOutboundText(contact, text);
        await sendFrame(buildSendTextMsgFrame(contact.publicKey, outboundText));
      }
      return;
    }

    if (contact.type == advTypeRoom &&
        !hasSendsInFlight &&
        (graphRoomNeedsRelearn?.call(contact) ?? false)) {
      appLogger.info(
        'I have moved since ${contact.name} last got a packet of mine: '
        'logging in by flood first so it learns the way back',
        tag: 'Routing',
      );
      // Bounded: a room that never answers must not hold the post hostage.
      await relearnRoomRoute(contact, force: true)
          .timeout(const Duration(seconds: 12), onTimeout: () {});
    }

    if (_retryService != null) {
      await _retryService!.sendMessageWithRetry(
        contact: contact,
        text: text,
        floodFirst: floodFirst,
      );
    } else {
      // Fallback to old behavior if retry service not initialized
      final resolved =
          resolvePathSelection(contact, radioWidth: _pathHashByteWidth);
      final message = Message.outgoing(
        contact.publicKey,
        text,
        pathLength: resolved.useFlood ? -1 : resolved.hopCount,
        pathBytes: Uint8List.fromList(resolved.pathBytes),
        pathHashSize: resolved.hashSize,
      );
      _addMessage(contact.publicKeyHex, message);
      notifyListeners();
      final outboundText = prepareContactOutboundText(contact, text);
      await sendFrame(buildSendTextMsgFrame(contact.publicKey, outboundText));
    }
  }

  /// Writes [customPath] as the contact's route on the radio. [hashSize] is
  /// the width the bytes are grouped at; omitted, the radio's current width.
  Future<void> setContactPath(
    Contact contact,
    Uint8List customPath,
    int hopCount, {
    int? hashSize,
  }) async {
    final width = hashSize ?? _pathHashByteWidth;
    await withPathLock(() async {
      if (!isConnected) return;
      if (!_isSavedContact(contact)) {
        // Field, 2026-12-18: tries to a contact went out as floods though
        // routed, with nothing in the log to say why.
        _appDebugLogService?.info(
          'Route to ${contact.name} not written: not a saved contact',
          tag: 'Connector',
        );
        return;
      }

      // Marked before the write: a PATH_UPDATED snapshot fetched while the
      // write is in flight must already read as the app's route.
      final previousMark = _appWrittenPath[contact.publicKeyHex];
      _appWrittenPath[contact.publicKeyHex] = _writtenKey(width, customPath);
      // Everything but the route comes from the live row: a caller's copy
      // can predate a permission change, and writing its flags would undo it.
      final live = _contacts
              .where((c) => c.publicKeyHex == contact.publicKeyHex)
              .firstOrNull ??
          contact;
      try {
        await sendFrame(
          buildUpdateContactPathFrame(
            live.publicKey,
            customPath,
            hopCount,
            width,
            type: live.type,
            flags: live.flags,
            name: live.name,
            lat: live.latitude,
            lon: live.longitude,
            lastModified: _stampRadioWrite(live.publicKeyHex),
            lastAdvertEpochSeconds: live.lastAdvertSecs ?? 0,
          ),
          expectsGenericAck: true,
        );
        _appDebugLogService?.info(
          'Route to ${contact.name} written to the radio: '
          '${PathHelper.formatPathHex(customPath, stride: width)}',
          tag: 'Connector',
        );
      } catch (_) {
        if (previousMark == null) {
          _appWrittenPath.remove(contact.publicKeyHex);
        } else {
          _appWrittenPath[contact.publicKeyHex] = previousMark;
        }
        rethrow;
      }
      // USB writes return instantly (no BLE flow control), so give the firmware
      // time to persist the path change before subsequent commands.
      if (_activeTransport == MeshCoreTransportType.usb) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      final idx = _contacts.indexWhere(
        (c) => c.publicKeyHex == contact.publicKeyHex,
      );
      if (idx != -1) {
        _contacts[idx] = _contacts[idx].copyWith(
          pathLength: hopCount,
          path: customPath,
          pathHashSize: width,
        );
        notifyListeners();
        unawaited(_persistContacts());
      }
    });
  }

  /// The lastmod for a contact write. The radio evicts the lowest lastmod from a
  /// full table, so a write sends the time now, or a contact in use could look
  /// oldest. Remembered so the next sync does not read it as hearing the contact.
  DateTime _stampRadioWrite(String keyHex) {
    final now = DateTime.now();
    final index = _contacts.indexWhere((c) => c.publicKeyHex == keyHex);
    if (index >= 0) {
      _contacts[index] = _contacts[index].copyWith(
        appLastmodSecs: now.millisecondsSinceEpoch ~/ 1000,
      );
      _persistContactsSoon();
    }
    return now;
  }

  /// Runs [body] with no other route write in between. Re-entrant: a route
  /// write inside [body] runs at once instead of waiting on itself. Inside
  /// means in the zone of the hold running now, not one that has ended: a
  /// timer set in a body runs in its zone after the body is over, and must
  /// wait its turn (review, 2026-12-12: a retry's timer skipped the lock
  /// while another contact's send held it, and the end of that send put
  /// back the route the retry's DM needed, so it went as a standard DM).
  Future<T> withPathLock<T>(Future<T> Function() body) async {
    final held = _pathLockHolder;
    if (held != null && identical(Zone.current[_pathLockZoneKey], held)) {
      return body();
    }
    final prev = _pathOpLock;
    final completer = Completer<void>();
    _pathOpLock = completer.future;
    if (_pathLockUsers++ > 0) await prev;
    final token = Object();
    _pathLockHolder = token;
    try {
      return await runZoned(body, zoneValues: {_pathLockZoneKey: token});
    } finally {
      if (identical(_pathLockHolder, token)) _pathLockHolder = null;
      _pathLockUsers--;
      completer.complete();
    }
  }

  /// Puts [selection] on the radio as [contact]'s route and runs [send],
  /// with no other route write in between, so the packet goes out on the
  /// route chosen for it: a flood clears the stored route, a Pathfinder or
  /// user route is written (unless this app already wrote exactly it), and
  /// the radio's own route is left as it is.
  Future<void> sendOnRoute(
    Contact contact,
    PathSelection selection,
    Future<void> Function() send,
  ) =>
      withPathLock(() async {
        await _putRoute(contact, selection);
        final outer = _routeOnRadio;
        final key = contact.publicKeyHex;
        _routeOnRadio = (
          key: key,
          learned: _routesLearned[key] ?? 0,
          selection: selection,
        );
        try {
          await send();
        } finally {
          _routeOnRadio = outer;
        }
      });

  Future<void> _putRoute(Contact contact, PathSelection selection) async {
    final live = _contacts.cast<Contact?>().firstWhere(
              (c) => c!.publicKeyHex == contact.publicKeyHex,
              orElse: () => null,
            ) ??
        contact;
    if (selection.useFlood) {
      // A flood the ladder chose clears the stored route even where the
      // contact list shows none: the list can lag the radio (a route learned
      // while its read-back timed out), and the radio would send the flood
      // on that route. The radio's route where the list shows none leaves a
      // route only the radio knows alone.
      if (selection.source != RouteSource.firmware || live.pathLength >= 0) {
        await clearContactPath(contact);
      }
    } else if (selection.source != RouteSource.firmware) {
      final bytes = Uint8List.fromList(selection.pathBytes);
      final written = _appWrittenPath[contact.publicKeyHex] ==
          _writtenKey(selection.hashSize, bytes);
      if (!written || !wroteContactPath(live)) {
        await setContactPath(contact, bytes, selection.hopCount,
            hashSize: selection.hashSize);
      } else {
        _appDebugLogService?.info(
          'Route to ${contact.name} already on the radio: '
          '${PathHelper.formatPathHex(bytes, stride: selection.hashSize)}',
          tag: 'Connector',
        );
      }
    }
  }

  /// The radio learned a route from [contact] while this DM waited for a
  /// quiet radio, and stored it over the one [sendOnRoute] wrote: the DM
  /// would go out on it, and its outcome would be credited to the route
  /// chosen before. The ladder chooses this attempt's route again from what
  /// is known now, and that route is written and recorded.
  Future<void> _rechooseIfRouteChanged(
      Contact contact, int timestampSeconds, String text) async {
    final onRadio = _routeOnRadio;
    final key = contact.publicKeyHex;
    if (onRadio == null ||
        onRadio.key != key ||
        (_routesLearned[key] ?? 0) == onRadio.learned) {
      return;
    }
    // The radio's new route reaches the contact list and Pathfinder only
    // once the contact is read back.
    await _routeRefreshes[key]
        ?.timeout(const Duration(seconds: 4), onTimeout: () {});
    final live =
        _contacts.where((c) => c.publicKeyHex == key).firstOrNull ?? contact;
    final next = _retryService?.rechooseRoute(live, timestampSeconds, text) ??
        onRadio.selection;
    final radios = next.source == RouteSource.firmware;
    final how = next.useFlood
        ? radios
            ? "on the radio's route, as a flood if it has none"
            : 'as a flood'
        : '${next.hopCount == 0 ? 'direct' : 'on ${PathHelper.formatPathHex(next.pathBytes, stride: next.hashSize)}'}'
            '${radios ? " (the radio's route)" : ''}';
    appLogger.info(
      "${contact.name}'s route changed while the DM waited: it goes $how",
      tag: 'AckHash',
    );
    await _putRoute(contact, next);
    // A MeshTrax DM is built from this, where a firmware DM leaves on
    // whatever the radio holds: it must name the route just chosen.
    _routeOnRadio =
        (key: key, learned: _routesLearned[key] ?? 0, selection: next);
  }

  /// The route each of [attempts] tries of a one-shot request (login,
  /// repeater command, status, telemetry) goes out on: the DM ladder's own
  /// rule ([planAttempts]). With Pathfinder able to route and no user
  /// override, Pathfinder's routes best first; otherwise the contact's
  /// route; then floods either way. [floodOnly]: every try floods, as where
  /// no repeater was heard lately a route can't get through.
  List<PathSelection> planRequestAttempts(
    Contact contact,
    int attempts, {
    bool floodOnly = false,
  }) {
    final width = _pathHashByteWidth;
    final budget = attempts < 1 ? 1 : attempts;
    if (floodOnly) return List.filled(budget, PathSelection.flood(width));
    final routes = contact.pathOverride == null
        ? graphRouteCandidates?.call(contact)
        : null;
    // A route learned through a repeater at home never gets through where
    // there is none, so the ladder ends in floods, as a message's does.
    final plan = planAttempts(contact,
        radioWidth: width, budget: budget, graphRoutes: routes);
    if (contact.type != advTypeRepeater && contact.type != advTypeRoom) {
      return plan;
    }
    // A repeater or a room: its route, the same route once more, then a
    // flood (with two tries, the route then a flood), never Pathfinder's longer ways, which end far from it (owner,
    // 2026-12-18: logins to AA77 went A277, then A277,BEEF,A477 and
    // A277,BEEF,5B98,1000, 38 s, before the flood that got in in 3 s). A
    // routed request is answered by the way back the repeater keeps, stale
    // or not; only a flood gives it a new one (simple_repeater MyMesh.cpp
    // onAnonDataRecv).
    final first = plan.first;
    if (first.useFlood) return plan;
    return [
      first,
      if (budget >= 3) first,
      if (budget >= 2) PathSelection.flood(width),
    ];
  }

  /// The radio's add-or-update command adds a key it doesn't hold, so a path
  /// or flag write for a deleted contact (a screen still open on it) would
  /// put it back on the radio.
  bool _isSavedContact(Contact contact) =>
      contacts.any((c) => c.publicKeyHex == contact.publicKeyHex);

  Future<void> setContactFlags(
    Contact contact, {
    bool? isFavorite,
    bool? teleBase,
    bool? teleLoc,
    bool? teleEnv,
    bool? remoteCli,
  }) async {
    if (!isConnected || !_isSavedContact(contact)) return;
    int changed(int flags) {
      int set(int flags, bool? on, int bit) =>
          on == null ? flags : (on ? flags | bit : flags & ~bit);
      flags = set(flags, isFavorite, contactFlagFavorite);
      flags = set(flags, teleBase, contactFlagTeleBase);
      flags = set(flags, teleLoc, contactFlagTeleLoc);
      flags = set(flags, teleEnv, contactFlagTeleEnv);
      return set(flags, remoteCli, contactFlagRemoteCli);
    }

    void keep(Contact Function(Contact row) update) {
      final index = _contacts.indexWhere(
        (c) => c.publicKeyHex == contact.publicKeyHex,
      );
      if (index < 0) return;
      _contacts[index] = update(_contacts[index]);
      notifyListeners();
      unawaited(_persistContacts());
    }

    // Shown at once; the write may wait for a DM going out on its route.
    final before = _contacts
        .where((c) => c.publicKeyHex == contact.publicKeyHex)
        .firstOrNull
        ?.flags;
    keep((row) => row.copyWith(flags: changed(row.flags)));
    // Read and written under the route lock: a DM's route written between
    // the read and the write would be undone by the read's older route.
    try {
      await withPathLock(() async {
        final latest =
            await _fetchContactSnapshotFromDevice(contact.publicKey) ?? contact;
        final flags = changed(latest.flags);
        await sendFrame(
          buildUpdateContactPathFrame(
            latest.publicKey,
            latest.path,
            latest.pathLength,
            latest.pathHashSize,
            type: latest.type,
            flags: flags,
            name: latest.name,
            lat: latest.latitude,
            lon: latest.longitude,
            lastModified: _stampRadioWrite(latest.publicKeyHex),
            lastAdvertEpochSeconds: latest.lastAdvertSecs ?? 0,
          ),
          expectsGenericAck: true,
        );
        keep(
          (row) => row.copyWith(
            type: latest.type,
            name: latest.name,
            pathLength: latest.pathLength,
            path: latest.path,
            pathHashSize: latest.pathHashSize,
            flags: flags,
          ),
        );
      });
    } catch (_) {
      if (before != null) keep((row) => row.copyWith(flags: before));
      rethrow;
    }
  }

  Future<Contact?> _fetchContactSnapshotFromDevice(
    Uint8List pubKey, {
    Duration timeout = const Duration(seconds: 3),
  }) async {
    if (!isConnected) return null;
    final expectedKeyHex = pubKeyToHex(pubKey);
    final completer = Completer<Contact?>();

    void finish(Contact? result) {
      if (!completer.isCompleted) {
        completer.complete(result);
      }
    }

    final subscription = receivedFrames.listen((frame) {
      if (frame.isEmpty || frame[0] != respCodeContact) return;
      final parsed = Contact.fromFrame(frame);
      if (parsed == null || parsed.publicKeyHex != expectedKeyHex) return;
      finish(parsed);
    });

    final timer = Timer(timeout, () => finish(null));
    try {
      await getContactByKey(pubKey);
      return await completer.future;
    } finally {
      timer.cancel();
      await subscription.cancel();
    }
  }

  /// Set path override for a contact (persists across contact refreshes)
  /// pathLen: -1 = force flood, null = auto (use device path), >= 0 = specific path
  Future<void> setPathOverride(
    Contact contact, {
    int? pathLen,
    Uint8List? pathBytes,
  }) async {
    // Automatically calculate path length if bytes are provided but length is missing
    if (pathLen == null && pathBytes != null && pathBytes.isNotEmpty) {
      pathLen = PathHelper.getHopCount(pathBytes, stride: _pathHashByteWidth);
    }

    appLogger.info(
      'setPathOverride called for ${contact.name}: pathLen=$pathLen, bytesLen=${pathBytes?.length ?? 0}',
      tag: 'Connector',
    );

    final index = _contacts.indexWhere(
      (c) => c.publicKeyHex == contact.publicKeyHex,
    );
    final updated = (index == -1 ? contact : _contacts[index]).copyWith(
      pathOverride: pathLen,
      pathOverrideBytes: pathBytes,
      pathOverrideHashSize: pathBytes != null ? _pathHashByteWidth : null,
      clearPathOverride: pathLen == null, // Clear if pathLen is null
    );

    if (index == -1) {
      appLogger.warn(
        'setPathOverride: Contact not found in list: ${contact.name}',
        tag: 'Connector',
      );
      return;
    }
    _contacts[index] = updated;

    appLogger.info(
      'Override for ${contact.name}: ${updated.pathOverride}, '
      'bytesLen: ${updated.pathOverrideBytes?.length}',
      tag: 'Connector',
    );

    await _persistContacts();

    // Update any in-flight retries so they use the new path override
    _retryService?.updatePendingContact(updated);

    // If setting a specific path (not flood, not auto), also sync with device
    if (pathLen != null && pathLen >= 0 && pathBytes != null) {
      appLogger.info('Sending path to device...', tag: 'Connector');
      await setContactPath(contact, pathBytes, pathLen);
      appLogger.info('Path sent to device', tag: 'Connector');
    }

    debugPrint(
      'Set path override for ${contact.name}: pathLen=$pathLen, bytes=${pathBytes?.length ?? 0}',
    );
    notifyListeners();
  }

  void trackRepeaterAck({
    required Contact contact,
    required PathSelection selection,
    required String text,
    required int timestampSeconds,
    int attempt = 0,
  }) {
    final selfKey = _selfPublicKey;
    if (selfKey == null) return;
    // Use transformed text to match device's ACK hash computation
    final outboundText = prepareContactOutboundText(contact, text);
    final ackHash = MessageRetryService.computeExpectedAckHash(
      timestampSeconds,
      attempt,
      outboundText,
      selfKey,
    );
    final ackHashHex = ackHashToHex(ackHash);
    final messageBytes = utf8.encode(outboundText).length;
    _pendingRepeaterAcks[ackHashHex]?.timeout?.cancel();
    _pendingRepeaterAcks[ackHashHex] = _RepeaterAckContext(
      contactKeyHex: contact.publicKeyHex,
      selection: selection,
      pathLength: selection.useFlood ? -1 : selection.hopCount,
      messageBytes: messageBytes,
    );
  }

  Future<bool> verifyContactPathOnDevice(
    Contact contact,
    Uint8List expectedPath, {
    Duration timeout = const Duration(seconds: 3),
  }) async {
    if (!isConnected) return false;

    final expectedHopCount = PathHelper.getHopCount(expectedPath, stride: _pathHashByteWidth);
    final completer = Completer<bool>();

    void finish(bool result) {
      if (!completer.isCompleted) {
        completer.complete(result);
      }
    }

    final subscription = receivedFrames.listen((frame) {
      if (frame.isEmpty || frame[0] != respCodeContact) return;
      final updated = Contact.fromFrame(frame);
      if (updated == null) return;
      if (updated.publicKeyHex != contact.publicKeyHex) return;
      final matchesLength = updated.pathLength == expectedHopCount;
      final matchesBytes = _pathsEqual(updated.path, expectedPath);
      if (matchesLength && matchesBytes) {
        finish(true);
      }
    });

    final timer = Timer(timeout, () => finish(false));
    try {
      await getContactByKey(contact.publicKey);
      return await completer.future;
    } finally {
      await subscription.cancel();
      timer.cancel();
    }
  }

  Future<void> _failQueuedSend(String idKey, String messageId) async {
    await _channelMessageStore.updateMessage(
      idKey,
      messageId,
      (m) => m.copyWith(status: ChannelMessageStatus.failed),
    );
    notifyListeners();
  }

  /// Sends queued while the map was unverified cannot survive the connection
  /// they were typed in: fail their rows so the user sees and can retry.
  void _failStrandedUnverifiedSends() {
    _channelSyncRetryTimer?.cancel();
    if (_pendingUnverifiedSends.isEmpty) return;
    final stranded = List.of(_pendingUnverifiedSends);
    _pendingUnverifiedSends.clear();
    for (final send in stranded) {
      final messageId = send.messageId;
      if (messageId == null) continue; // reactions: nothing filed to fail
      _cancelUnverifiedSendWatchdog(messageId);
      unawaited(_failQueuedSend(send.idKey, messageId));
    }
  }

  /// Fails a queued send that no sync pass ever came to transmit — a silently
  /// pending row is indistinguishable from one in flight, so it must settle.
  void _armUnverifiedSendWatchdog(String idKey, String messageId) {
    _unverifiedSendTimers[messageId]?.cancel();
    _unverifiedSendTimers[messageId] = Timer(_unverifiedSendMaxWait, () {
      _unverifiedSendTimers.remove(messageId);
      _pendingUnverifiedSends.removeWhere((s) => s.messageId == messageId);
      appLogger.warn(
        'Queued send $messageId never transmitted — failing it',
        tag: 'Connector',
      );
      unawaited(_failQueuedSend(idKey, messageId));
    });
  }

  void _cancelUnverifiedSendWatchdog(String messageId) {
    _unverifiedSendTimers.remove(messageId)?.cancel();
  }

  /// The id of the row the message is filed under, or null when nothing
  /// was filed (not connected, a reaction, no such channel on the radio).
  Future<String?> sendChannelMessage(
    Channel channel,
    String text, {
    ChannelMessage? replyTarget,
  }) async {
    if (!isConnected || text.isEmpty) return null;

    // The caller's Channel may be stale (screen opened before a resync).
    // Resolve the LIVE slot for this identity — sending by a stale index
    // would encrypt with whatever key now occupies that slot.
    final live = _liveChannelByIdKey(channel.idKey);
    // A pass reading the channels again (a forced resync) empties the list
    // as it goes: until it ends, as untrusted as after a reconnect.
    final syncing = _isSyncingChannels;
    if (live == null && _channelsVerified && !syncing) {
      // Verified map, identity simply not on the radio (channel deleted
      // from another device). Nothing to encrypt with.
      appLogger.warn(
        'Refusing channel send: ${channel.displayName} not on radio',
        tag: 'Connector',
      );
      return null;
    }
    if (!_channelsVerified || syncing) {
      // Same rule as the receive path: after a reconnect the slot map is
      // untrusted until re-verified — sending would encrypt with whatever
      // key now owns the slot. Never DISCARD the user's text though: file
      // it by trusted identity and transmit when a sync pass completes.
      if (ReactionHelper.parseIncomingReaction(text) != null) {
        _pendingUnverifiedSends.add(
          (idKey: channel.idKey, messageId: null, text: text),
        );
        return null;
      }
      final message = ChannelMessage.outgoing(
        text,
        _selfName ?? 'Me',
        channel.index,
        pathHashSize: pathHashByteWidth,
      );
      await _ingestChannelMessage(
        channel.index,
        message,
        replyTarget: replyTarget,
        identity: channel,
      );
      _pendingUnverifiedSends.add(
        (idKey: channel.idKey, messageId: message.messageId, text: text),
      );
      _armUnverifiedSendWatchdog(channel.idKey, message.messageId);
      appLogger.warn(
        'Channel map unverified — queued send for ${channel.displayName}',
        tag: 'Connector',
      );
      notifyListeners();
      return message.messageId;
    }
    channel = live!;

    // Check if this is a reaction - if so, process it immediately instead of adding as a message
    final reactionInfo = ReactionHelper.parseIncomingReaction(text);
    if (reactionInfo != null) {
      // Check if we've already processed this reaction. Keyed by reactor too:
      // two people reacting with the same emoji are two reactions, not a
      // duplicate of one.
      final reactorName = _selfName ?? 'Me';
      _processedChannelReactions.putIfAbsent(channel.idKey, () => {});
      final reactionIdentifier =
          '${reactionInfo.targetHash}_${reactionInfo.emoji}_$reactorName';

      if (_processedChannelReactions[channel.idKey]!.contains(
        reactionIdentifier,
      )) {
        // Already processed, don't process again
        return null;
      }

      // Apply to the target row; watched queries update the UI. The user
      // tapped a message on screen, so a miss in the window means an older
      // one: search the whole history once rather than lose the chip.
      final sw = Stopwatch()..start();
      var rows = await _channelMessageStore.loadChannelMessagesArrivedSince(
        channel.idKey,
        _reactionWindowStart(),
      );
      if (!await _processReaction(
        channel.idKey,
        rows,
        reactionInfo,
        reactorName,
      )) {
        rows = await _channelMessageStore.loadChannelMessages(channel.idKey);
        await _processReaction(
          channel.idKey,
          rows,
          reactionInfo,
          reactorName,
          anyAge: true,
        );
      }
      appLogger.perf(
        'outgoing channel reaction over ${rows.length} rows',
        sw,
      );

      // Mark this reaction as processed
      _remember(_processedChannelReactions[channel.idKey]!, reactionIdentifier);

      notifyListeners();

      // Send the reaction to the device (don't add as a visible message)
      final reactionQueueId = _nextReactionSendQueueId();
      _pendingChannelSentQueue.add(reactionQueueId);
      final airTurn = await _airTurn(Air.message, _channelTextBytes(text));
      final reactionSecs = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      _rememberOwnChannelSend(channel.index, reactionSecs, text);
      await sendFrame(
        buildSendChannelTextMsgFrame(channel.index, text,
            timestampSecs: reactionSecs),
        channelSendQueueId: reactionQueueId,
        expectsGenericAck: true,
      );
      _dropTurn(airTurn);
      return null;
    }

    final message = ChannelMessage.outgoing(
      text,
      _selfName ?? 'Me',
      channel.index,
      pathHashSize: pathHashByteWidth,
    );
    await _ingestChannelMessage(channel.index, message,
        replyTarget: replyTarget);
    _pendingChannelSentQueue.add(message.messageId);
    _channelMessageRetries[message.messageId] = 0;
    
    _channelMessageTimers[message.messageId] = Timer(const Duration(seconds: 30), () {
      _handleChannelMessageTimeout(channel.index, message.messageId);
    });
    
    notifyListeners();

    final outboundText = prepareChannelOutboundText(channel.index, text);
    final airTurn = await _airTurn(Air.message, _channelTextBytes(outboundText));
    // A link drop during the wait already failed this row and cleared its
    // timer; transmitting now would use a slot map nobody has re-verified.
    if (!_channelMessageTimers.containsKey(message.messageId)) {
      _dropTurn(airTurn);
      return message.messageId;
    }
    // Stamp here (the same instant the builder used to) and remember it:
    // radio-quiet waits can push the wire clock seconds past the row's
    // construction clock, and MeshCore One reaction hashes are computed
    // over the wire value. Transmitted bytes are unchanged.
    final wireSecs = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    _rememberOwnChannelSend(
      channel.index,
      wireSecs,
      outboundText,
      messageId: message.messageId,
    );
    await sendFrame(
      buildSendChannelTextMsgFrame(
        channel.index,
        outboundText,
        timestampSecs: wireSecs,
      ),
      channelSendQueueId: message.messageId,
      expectsGenericAck: true,
    );
    _dropTurn(airTurn);
    await _recordSentWireSecs(channel.idKey, message.messageId, wireSecs);
    return message.messageId;
  }

  /// Sends the row [messageId] again with [text] (an SOS with its latest
  /// position), stamped anew, from the same row: the sender's chat keeps
  /// one card, and receivers fold the copy into theirs. No retry of its
  /// own: the next repeat follows anyway. False when it could not go out
  /// now (not connected, the channel map not verified yet, no such row).
  Future<bool> repeatChannelMessage(
    Channel channel,
    String messageId,
    String text,
  ) async {
    if (!isConnected || !_channelsVerified || _isSyncingChannels) {
      return false;
    }
    final live = _liveChannelByIdKey(channel.idKey);
    if (live == null) return false;
    final updated = await _channelMessageStore.updatePayload(
      live.idKey,
      messageId,
      (m) => m.copyWith(text: text, status: ChannelMessageStatus.pending),
    );
    if (!updated) return false;
    notifyListeners();
    _channelMessageRetries[messageId] =
        _appSettingsService?.settings.maxChannelMessageRetries ?? 1;
    _pendingChannelSentQueue.remove(messageId);
    _pendingChannelSentQueue.add(messageId);
    _channelRepeatTimers.remove(messageId)?.cancel();
    _repeatersHeard.remove(messageId);
    _channelMessageTimers.remove(messageId)?.cancel();
    _channelMessageTimers[messageId] = Timer(const Duration(seconds: 30), () {
      _handleChannelMessageTimeout(live.index, messageId);
    });
    final outboundText = prepareChannelOutboundText(live.index, text);
    final airTurn = await _airTurn(Air.message, _channelTextBytes(outboundText));
    if (!_channelMessageTimers.containsKey(messageId)) {
      _dropTurn(airTurn);
      return false;
    }
    final wireSecs = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    _rememberOwnChannelSend(
      live.index,
      wireSecs,
      outboundText,
      messageId: messageId,
    );
    await sendFrame(
      buildSendChannelTextMsgFrame(
        live.index,
        outboundText,
        timestampSecs: wireSecs,
      ),
      channelSendQueueId: messageId,
      expectsGenericAck: true,
    );
    _dropTurn(airTurn);
    await _recordSentWireSecs(live.idKey, messageId, wireSecs);
    return true;
  }

  /// Marks my own SOS row [messageId] in [channel] cancelled, as the
  /// cancel is sent.
  Future<void> markSosCancelled(Channel channel, String messageId) async {
    await _channelMessageStore.updatePayload(
      channel.idKey,
      messageId,
      (m) => m.sosCancelledAt != null
          ? null
          : m.copyWith(sosCancelledAt: DateTime.now()),
    );
    notifyListeners();
  }

  /// Appends a transmitted wire timestamp to the row's [sentWireSecs] so
  /// incoming MeshCore One reactions can hash-match every stamp this
  /// message ever carried on the air.
  Future<void> _recordSentWireSecs(
    String idKey,
    String messageId,
    int secs,
  ) {
    return _channelMessageStore.updateMessage(
      idKey,
      messageId,
      (m) => m.sentWireSecs.contains(secs)
          ? m
          : m.copyWith(sentWireSecs: [...m.sentWireSecs, secs]),
    );
  }

  /// The exact on-air text a stored outgoing row is (re)sent with — replies
  /// rebuild their `@[Name]\n><snippet>..\n<body>` wire markup from metadata
  /// (the row's text only stores the stripped body); everything else goes
  /// out as stored.
  String _rebuildOutboundWireText(int channelIndex, ChannelMessage message) {
    if (message.replyToSenderName == null) return message.text;
    final channel = _findChannelByIndex(channelIndex);
    final maxBytes = channel == null
        ? maxChannelMessageBytes(_selfName)
        : channelMessageMaxBytes(channel);
    return ChannelMessage.buildReplyWireText(
          targetName: message.replyToSenderName!,
          quoteText: message.replyToText ?? '',
          body: message.text,
          fits: (candidate) =>
              utf8
                  .encode(prepareChannelOutboundText(channelIndex, candidate))
                  .length <=
              maxBytes,
        ) ??
        message.text;
  }

  /// Sends my channel message [messageId] again, stamped anew. With
  /// [keepStatus] it is the one more send after only one repeater carried
  /// it: the row stays delivered, and the send gets no retries of its own.
  Future<void> resendChannelMessageById(
    int channelIndex,
    String messageId, {
    bool keepStatus = false,
  }) async {
    // Same live-slot rule as sendChannelMessage: retrying with a slot index
    // whose key changed (mid-sync, or slot reshuffled) would encrypt the
    // text for the wrong channel. A settled live slot plus the message
    // still being in its bucket proves index and identity agree —
    // _adoptSlotIdentity replaces the bucket whenever the identity changes.
    final live = _channels.cast<Channel?>().firstWhere(
      (c) => c?.index == channelIndex,
      orElse: () => null,
    );
    if (live == null || _isSyncingChannels || !_channelsVerified) {
      markChannelMessageFailed(channelIndex, messageId);
      return;
    }
    final message = await _channelMessageStore.findByMessageId(
      live.idKey,
      messageId,
    );
    if (message == null) return;
    if (!keepStatus) {
      final retries = _channelMessageRetries[messageId] ?? 0;
      await _channelMessageStore.updateMessage(
        live.idKey,
        messageId,
        (m) => m.copyWith(
          sendRetryCount: retries,
          status: ChannelMessageStatus.pending,
        ),
      );
      notifyListeners();

      appLogger.info('Retrying channel message $messageId (attempt ${_channelMessageRetries[messageId]})', tag: 'Connector');

      _pendingChannelSentQueue.add(messageId);
      _channelMessageTimers[messageId] = Timer(const Duration(seconds: 30), () {
        _handleChannelMessageTimeout(channelIndex, messageId);
      });
    }

    final outboundText = prepareChannelOutboundText(
      channelIndex,
      _rebuildOutboundWireText(channelIndex, message),
    );
    final airTurn = await _airTurn(Air.message, _channelTextBytes(outboundText));
    // Same as sendChannelMessage: a link drop (or a repeat of the earlier
    // attempt) during the wait settled this row already.
    if (keepStatus
        ? !isConnected
        : !_channelMessageTimers.containsKey(messageId)) {
      _dropTurn(airTurn);
      return;
    }
    // Retries re-stamp on purpose (an identical payload would be dropped by
    // mesh dedup); record this stamp too so reactions to the retry copy
    // still hash-match our row.
    final wireSecs = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    _rememberOwnChannelSend(
      channelIndex,
      wireSecs,
      outboundText,
      messageId: messageId,
    );
    await sendFrame(
      buildSendChannelTextMsgFrame(
        channelIndex,
        outboundText,
        timestampSecs: wireSecs,
      ),
      channelSendQueueId: messageId,
      expectsGenericAck: true,
    );
    _dropTurn(airTurn);
    await _recordSentWireSecs(live.idKey, messageId, wireSecs);
  }

  /// Whether the radio saves a contact of [type] by itself when it hears an
  /// advert (MyMesh::shouldAutoAddContactType), so a deleted one comes back.
  bool radioAutoAdds(int type) {
    if (_manualAddRaw & 0x01 == 0) return true;
    return switch (type) {
      advTypeChat => _autoAddUsers == true,
      advTypeRepeater => _autoAddRepeaters == true,
      advTypeRoom => _autoAddRoomServers == true,
      advTypeSensor => _autoAddSensors == true,
      _ => false,
    };
  }

  /// False when the radio did not answer: the contact is kept, as the next
  /// download would bring it back. ERR means the radio doesn't hold it.
  Future<bool> removeContact(Contact contact) async {
    if (!isConnected) return false;

    final reply =
        await _sendAndWaitForReply(
          buildRemoveContactFrame(contact.publicKey),
          expectsGenericAck: true,
        );
    if (reply == null) return false;
    _contacts.removeWhere((c) => c.publicKeyHex == contact.publicKeyHex);
    _discoveredContacts.removeWhere((c) => c.publicKeyHex == contact.publicKeyHex);
    _localDiscoveredTimes.remove(contact.publicKeyHex);
    _newestAdvertSecs.remove(contact.publicKeyHex);
    _knownContactKeys.remove(contact.publicKeyHex);
    _messageStore.clearMessages(contact.publicKeyHex);
    _noteHistoryClear('contact', contact.publicKeyHex, 'clear');
    notifyListeners();
    unawaited(_persistContacts());
    unawaited(_discoveryContactStore.removeContacts([contact.publicKeyHex]));
    return true;
  }

  /// Removes all contacts that are not favorites (or all contacts if [includesFavorites] is true).
  Future<void> purgeContacts({bool includesFavorites = false}) async {
    if (!isConnected) return;
    final toRemove = _contacts
        .where((c) => includesFavorites || !c.isFavorite)
        .toList();
    // As removeContact: only a contact the radio answered for goes, with its
    // history. A drop mid-run leaves the rest.
    final removed = <String>{};
    for (final contact in toRemove) {
      if (!isConnected) break;
      final reply = await _sendAndWaitForReply(
        buildRemoveContactFrame(contact.publicKey),
        expectsGenericAck: true,
      );
      if (reply != null) removed.add(contact.publicKeyHex);
    }
    if (removed.isEmpty) return;
    _contacts.removeWhere((c) => removed.contains(c.publicKeyHex));
    _discoveredContacts.removeWhere((c) => removed.contains(c.publicKeyHex));
    for (final key in removed) {
      _localDiscoveredTimes.remove(key);
      _newestAdvertSecs.remove(key);
      _knownContactKeys.remove(key);

      _messageStore.clearMessages(key);
      _noteHistoryClear('contact', key, 'clear');
    }
    notifyListeners();
    unawaited(_persistContacts());
    unawaited(_discoveryContactStore.removeContacts(removed));
  }

  Future<void> updateKnownDiscovered() async {
    if (!isConnected) return;
    for (int i = 0; i < _discoveredContacts.length; i++) {
      _discoveredContacts[i] = _discoveredContacts[i].copyWith(
        isActive: _knownContactKeys.contains(
          _discoveredContacts[i].publicKeyHex,
        ),
      );
    }
    unawaited(
      _discoveryContactStore.upsertContacts(List.of(_discoveredContacts)),
    );
    notifyListeners();
  }

  Future<void> removeDiscoveredContact(Contact contact) async {
    if (!isConnected) return;
    _discoveredContacts.removeWhere(
      (c) => c.publicKeyHex == contact.publicKeyHex,
    );
    unawaited(_discoveryContactStore.removeContacts([contact.publicKeyHex]));
    notifyListeners();
  }

  /// Resets the radio's room-post sync cursor by deleting and re-adding the
  /// contact on the RADIO only — the app keeps its stored messages, and the
  /// database dedups whatever the server pushes again. The companion has no
  /// command to write sync_since directly; a freshly added contact starts
  /// at zero, and the next PASSWORD login (a blank one is ignored by stock
  /// servers) makes the room re-push its whole backlog, up to 32 posts.
  Future<bool> resetRoomSyncCursor(Contact room) async {
    if (!isConnected) return false;
    // Read, removed and added again under the route lock: a login's route
    // written in between would be undone by the read's older one.
    return withPathLock(() => _resetRoomSyncCursor(room));
  }

  Future<bool> _resetRoomSyncCursor(Contact room) async {
    // Re-add from the radio's own copy: the cached route may be stale, and a
    // stale "no route" written back would wipe one the radio has learned.
    final live = await _fetchContactSnapshotFromDevice(room.publicKey) ?? room;
    final removed =
        await _sendAndWaitForAck(
          buildRemoveContactFrame(room.publicKey),
          expectsGenericAck: true,
        );
    if (!removed) return false;
    final readded = await _sendAndWaitForAck(
      buildUpdateContactPathFrame(
        room.publicKey,
        live.path,
        live.pathLength,
        live.pathHashSize,
        type: live.type,
        flags: live.flags,
        name: live.name,
        lat: live.latitude,
        lon: live.longitude,
        lastModified: _stampRadioWrite(live.publicKeyHex),
        lastAdvertEpochSeconds: live.lastAdvertSecs ?? 0,
      ),
      expectsGenericAck: true,
    );
    if (!readded) {
      appLogger.error(
        'Room ${room.name} removed but re-add failed during history reload',
        tag: 'Connector',
      );
    }
    return readded;
  }

  /// The radio overwrote this contact, as far as this connection knows: it has
  /// an unsaved row and no saved entry. Not being in [contacts] alone proves
  /// nothing: the list is empty for a moment on every reconnect, and rows load
  /// only after it, so during that moment this is false.
  bool wasDroppedByRadio(Contact contact) =>
      !_contacts.any((c) => c.publicKeyHex == contact.publicKeyHex) &&
      _discoveredContacts.any(
        (c) => c.publicKeyHex == contact.publicKeyHex && !c.isActive,
      );

  /// [lastAdvertEpochSeconds] is the advert time the radio records (default:
  /// the heard advert's own, else 0); it drops any later advert that is not
  /// newer.
  Future<bool> importDiscoveredContact(
    Contact contact, {
    int? lastAdvertEpochSeconds,
  }) async {
    if (!isConnected) return false;

    final success = await _sendAndWaitForAck(
      buildUpdateContactPathFrame(
        contact.publicKey,
        contact.path,
        contact.pathLength,
        contact.pathHashSize,
        type: contact.type,
        flags: contact.flags,
        name: contact.name,
        lat: contact.latitude,
        lon: contact.longitude,
        // Added now, however long ago it was heard: the radio keeps this as
        // lastmod, and a full table evicts the oldest.
        lastModified: DateTime.now(),
        lastAdvertEpochSeconds:
            lastAdvertEpochSeconds ?? contact.lastAdvertSecs ?? 0,
      ),
      expectsGenericAck: true,
    );

    if (!success) {
      appLogger.error('Failed to import contact ${contact.name}', tag: 'Connector');
      return false;
    }
    // The radio's record of its adverts starts again from the one written.
    _newestAdvertSecs.remove(contact.publicKeyHex);

    // Update the discovered contact to mark it as active (imported)
    final discoveredIndex = _discoveredContacts.indexWhere(
      (c) => c.publicKeyHex == contact.publicKeyHex,
    );
    if (discoveredIndex >= 0) {
      _discoveredContacts[discoveredIndex] =
          _discoveredContacts[discoveredIndex].copyWith(isActive: true);
    }

    _handleContactAdvert(
      Contact(
        publicKey: contact.publicKey,
        name: contact.name,
        type: contact.type,
        pathLength: contact.pathLength,
        path: contact.path,
        pathHashSize: contact.pathHashSize, // preserve hash size
        inboundPath: contact.inboundPath,
        inboundHopCount: contact.inboundHopCount,
        inboundPathHashSize: contact.inboundPathHashSize,
        latitude: contact.latitude,
        longitude: contact.longitude,
        lastSeen: DateTime.now(),
        flags: contact.flags,
        pathOverride: contact.pathOverride,
        pathOverrideBytes: contact.pathOverrideBytes,
        pathOverrideHashSize: contact.pathOverrideHashSize,
      ),
    );

    // Persist now; during a full download this defers to END_OF_CONTACTS.
    await _persistContacts();
    notifyListeners();
    return true;
  }

  Future<void> clearContactPath(Contact contact) async {
    await withPathLock(() async {
      if (!isConnected) return;

      await sendFrame(
        buildResetPathFrame(contact.publicKey),
        expectsGenericAck: true,
      );
      if (_activeTransport == MeshCoreTransportType.usb) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      _appWrittenPath.remove(contact.publicKeyHex);
      final existingIndex = _contacts.indexWhere(
        (c) => c.publicKeyHex == contact.publicKeyHex,
      );
      if (existingIndex >= 0) {
        final existing = _contacts[existingIndex];
        // Preserve pathOverride and pathOverrideBytes — only reset device path
        _contacts[existingIndex] = existing.copyWith(
          pathLength: -1,
          path: Uint8List(0),
          pathHashSize: _pathHashByteWidth,
        );
        notifyListeners();
        unawaited(_persistContacts());
      }
    });
  }


  /// Forgets every stored route on the radio so the next send to each
  /// contact floods and relearns it at the radio's current hash width. A
  /// stored route keeps the width it was learned at, and the firmware never
  /// re-stamps it on a width change. Returns how many routes were forgotten.
  Future<int> forgetAllRoutes() async {
    var done = 0;
    for (final c in List.of(_contacts)) {
      if (c.pathLength <= 0) continue;
      // A drop mid-run empties the list; stop, and never persist that.
      if (!isConnected) return done;
      // One contact at a time under the same lock as the retry service's
      // route writes, so the two cannot interleave on a contact.
      final ok = await withPathLock(() async {
        final ok = await _sendAndWaitForAck(
          buildResetPathFrame(c.publicKey),
          timeout: const Duration(seconds: 10),
          expectsGenericAck: true,
        );
        if (!ok) return false;
        _appWrittenPath.remove(c.publicKeyHex);
        final i =
            _contacts.indexWhere((x) => x.publicKeyHex == c.publicKeyHex);
        if (i >= 0) {
          _contacts[i] = _contacts[i].copyWith(
            pathLength: -1,
            path: Uint8List(0),
            pathHashSize: _pathHashByteWidth,
          );
          _retryService?.updatePendingContact(_contacts[i]);
        }
        return true;
      });
      if (ok) done++;
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    if (done > 0 && isConnected) {
      notifyListeners();
      await _persistContacts();
    }
    return done;
  }

  /// How far the radio's clock sat from the phone's at the last check
  /// (positive = radio ahead). Null until a connection checks it.
  Duration? get deviceClockSkew => _lastDeviceClockSkew;
  Duration? _lastDeviceClockSkew;

  /// True when the radio's clock is wrong and this app cannot fix it, because
  /// the firmware refuses to wind a clock backwards. Every message the radio
  /// transmits carries a future timestamp until it is corrected another way.
  bool get deviceClockStuckAhead => _deviceClockStuckAhead;
  bool _deviceClockStuckAhead = false;

  /// A radio clock is only worth correcting once it is off by more than this;
  /// the set/read round-trip itself costs tens of milliseconds.
  static const Duration deviceClockTolerance = Duration(seconds: 5);

  /// The time a DM to [contact] carries on the air, for one this phone
  /// stamped [timestampSeconds].
  ///
  /// A room keeps the newest time it has had from each member and drops a
  /// post stamped earlier as a replay: no ACK, not stored. The firmware
  /// stamps a login and CLI commands with the radio's own clock
  /// (CMD_SEND_TXT_MSG in companion_radio's MyMesh.cpp), so with that clock
  /// ahead of the phone's, every post stamped with the phone's time was
  /// dropped. A post to a room goes on the radio's clock; any other DM keeps
  /// the phone's time, which its receiver shows.
  int wireTimestampFor(Contact contact, int timestampSeconds) {
    final skew = _lastDeviceClockSkew;
    if (contact.type != advTypeRoom || skew == null || skew <= Duration.zero) {
      return timestampSeconds;
    }
    return timestampSeconds + (skew.inMilliseconds / 1000).ceil();
  }

  /// What to do about a radio whose clock differs from ours by [skew]
  /// (positive = radio ahead of us).
  ///
  /// The firmware only accepts a time at or after its current one
  /// (CMD_SET_DEVICE_TIME in MyMesh.cpp rejects anything earlier with
  /// ERR_CODE_ILLEGAL_ARG), so a radio running AHEAD cannot be corrected from
  /// here at all — it can only be reported.
  @visibleForTesting
  static DeviceClockAction decideDeviceClockAction(Duration skew) {
    if (skew.abs() <= deviceClockTolerance) return DeviceClockAction.ok;
    return skew.isNegative
        ? DeviceClockAction.windForward
        : DeviceClockAction.stuckAhead;
  }

  /// Sets the radio's clock from the phone, then reads it back to confirm it
  /// actually took.
  ///
  /// This used to be a single fire-and-forget SET with no reply check, so a
  /// dropped frame — or the firmware's refusal to wind a clock backwards —
  /// left the radio stamping every message it sent with the wrong time, with
  /// nothing logged and no way to find out after the fact.
  Future<void> syncTime() async {
    if (!isConnected) return;

    final before = await _readDeviceClockSkew();
    if (before == null) {
      // No reply. Set anyway (the old behaviour) rather than skip the sync.
      appLogger.warn(
        'Radio clock unreadable; setting it blind',
        tag: 'Connector',
      );
      await sendFrame(
        buildSetDeviceTimeFrame(DateTime.now().millisecondsSinceEpoch ~/ 1000),
        expectsGenericAck: true,
      );
      return;
    }

    _lastDeviceClockSkew = before;
    switch (decideDeviceClockAction(before)) {
      case DeviceClockAction.ok:
        _deviceClockStuckAhead = false;
        appLogger.info(
          'Radio clock within ${_describeSkew(before)} of this device',
          tag: 'Connector',
        );
        return;
      case DeviceClockAction.stuckAhead:
        // The firmware will reject this, but attempt it so the refusal is
        // visible in the frame log rather than assumed.
        await sendFrame(
          buildSetDeviceTimeFrame(DateTime.now().millisecondsSinceEpoch ~/ 1000),
          expectsGenericAck: true,
        );
        _deviceClockStuckAhead = true;
        appLogger.error(
          'Radio clock is ${_describeSkew(before)} AHEAD of this device and '
          'the firmware refuses to wind a clock backwards, so it cannot be '
          'corrected from here. Every message this radio sends will carry a '
          'future timestamp until its clock is reset on the device itself.',
          tag: 'Connector',
        );
        return;
      case DeviceClockAction.windForward:
        await sendFrame(
          buildSetDeviceTimeFrame(DateTime.now().millisecondsSinceEpoch ~/ 1000),
          expectsGenericAck: true,
        );
        final after = await _readDeviceClockSkew();
        _lastDeviceClockSkew = after ?? before;
        if (after != null &&
            decideDeviceClockAction(after) == DeviceClockAction.ok) {
          _deviceClockStuckAhead = false;
          appLogger.info(
            'Radio clock was ${_describeSkew(before)} behind; corrected',
            tag: 'Connector',
          );
        } else {
          appLogger.error(
            'Radio clock was ${_describeSkew(before)} behind and did not take '
            'the correction'
            '${after == null ? ' (no reply on re-read)' : ' (still ${_describeSkew(after)})'}',
            tag: 'Connector',
          );
        }
        return;
    }
  }

  static String _describeSkew(Duration skew) {
    final s = skew.abs();
    if (s.inMinutes < 1) return '${s.inSeconds}s';
    if (s.inHours < 1) return '${s.inMinutes}m ${s.inSeconds % 60}s';
    return '${s.inHours}h ${s.inMinutes % 60}m';
  }

  /// Asks the radio for its clock and returns how far it sits from ours
  /// (positive = radio ahead), or null when it does not answer.
  Future<Duration?> _readDeviceClockSkew({
    Duration timeout = const Duration(seconds: 3),
  }) async {
    if (!isConnected) return null;
    final completer = Completer<Duration?>();
    final subscription = receivedFrames.listen((frame) {
      if (frame.length < 5 || frame[0] != respCodeCurrTime) return;
      final deviceSecs = ByteData.sublistView(
        frame,
        1,
        5,
      ).getUint32(0, Endian.little);
      if (completer.isCompleted) return;
      completer.complete(
        DateTime.fromMillisecondsSinceEpoch(deviceSecs * 1000)
            .difference(DateTime.now()),
      );
    });
    try {
      await sendFrame(buildGetDeviceTimeFrame());
      return await completer.future.timeout(timeout, onTimeout: () => null);
    } catch (e) {
      appLogger.warn('Radio clock read failed: $e', tag: 'Connector');
      return null;
    } finally {
      await subscription.cancel();
    }
  }

  Future<void> syncQueuedMessages({bool force = false}) async {
    if (!isConnected) return;
    if (!force && _isSyncingQueuedMessages) return;
    if (_awaitingSelfInfo || _isLoadingContacts) {
      _pendingQueueSync = true;
      return;
    }
    // Queue messages are slot-indexed: drain only against a verified channel
    // map. Channels load first, queue after — never concurrently (the radio
    // can't serve two sequential-request protocols at once).
    if (!_channelsVerified || _isSyncingChannels) {
      _pendingQueueSyncAfterChannelSync = true;
      return;
    }
    await _startQueueSyncNow();
  }

  /// Bypasses the verified-map gate: used by the channel-sync completion and
  /// failure paths, where re-checking the gate would re-defer forever. On the
  /// failure path unverified filing is safe — unknown slots buffer.
  Future<void> _startQueueSyncNow() async {
    if (!isConnected) return;
    _queueSyncStartUs ??= ArrivalClock.next();
    _isSyncingQueuedMessages = true;
    _queuedMessagesRead = 0;
    notifyListeners();
    await _requestNextQueuedMessage();
  }

  Future<void> _requestNextQueuedMessage() async {
    if (!isConnected) {
      _isSyncingQueuedMessages = false;
      _queuedMessageSyncInFlight = false;
      _queueSyncRetries = 0;
      return;
    }
    if (_queuedMessageSyncInFlight) return;
    _queuedMessageSyncInFlight = true;

    // Cancel any existing timeout
    _queueSyncTimeout?.cancel();

    // Set up timeout for this request
    _queueSyncTimeout = Timer(Duration(milliseconds: _queueSyncTimeoutMs), () {
      _handleQueueSyncTimeout();
    });

    debugPrint(
      '[QueueSync] Requesting next message (retry: $_queueSyncRetries/$_maxQueueSyncRetries)',
    );

    try {
      await sendFrame(buildSyncNextMessageFrame());
    } catch (e) {
      debugPrint('[QueueSync] Error sending sync request: $e');
      _queuedMessageSyncInFlight = false;
      _isSyncingQueuedMessages = false;
      notifyListeners();
      _queueSyncTimeout?.cancel();
      _queueSyncRetries = 0;
    }
  }

  void _handleQueueSyncTimeout() {
    debugPrint(
      '[QueueSync] Timeout waiting for message (retry: $_queueSyncRetries/$_maxQueueSyncRetries)',
    );

    if (_queueSyncRetries < _maxQueueSyncRetries) {
      // Retry
      _queueSyncRetries++;
      _queuedMessageSyncInFlight = false;
      _requestNextQueuedMessage();
    } else {
      // Max retries reached, give up
      _queuedMessageSyncInFlight = false;
      _isSyncingQueuedMessages = false;
      // A radio that never answers the first drain must not leave the sync
      // banner armed for the whole session.
      _completedFirstQueueDrain = true;
      // Heard live during the sync: no leftovers.
      _storeOpenedWaiting();
      _readingQueueLeftovers = true;
      notifyListeners();
      _queueSyncRetries = 0;
      _scheduleQueueDrainRetry();
    }
  }

  /// The radio pushes MSG_WAITING only when it queues a new message, so what
  /// a drain that gave up left behind, DMs and SOS included, would wait for
  /// the next one: on a quiet trip, for hours.
  void _scheduleQueueDrainRetry() {
    final gaveUp =
        'Queue drain gave up: the radio did not answer '
        '${_maxQueueSyncRetries + 1} requests';
    if (!isConnected) {
      appLogger.warn(gaveUp, tag: 'Connector');
      return;
    }
    final step = math.min(_queueDrainGiveUps, _queueDrainRetrySecs.length - 1);
    final secs = _queueDrainRetrySecs[step];
    _queueDrainGiveUps++;
    appLogger.warn('$gaveUp. Trying again in $secs s', tag: 'Connector');
    _queueDrainRetryTimer?.cancel();
    _queueDrainRetryTimer = Timer(Duration(seconds: secs), () {
      _queueDrainRetryTimer = null;
      // A drain already running ends in its own NO_MORE_MESSAGES or give-up.
      if (_isSyncingQueuedMessages) return;
      appLogger.info(
        'Queue drain: retry $_queueDrainGiveUps',
        tag: 'Connector',
      );
      unawaited(syncQueuedMessages(force: true));
    });
  }

  void _stopQueueDrainRetries() {
    _queueDrainRetryTimer?.cancel();
    _queueDrainRetryTimer = null;
    _queueDrainGiveUps = 0;
  }

  /// Fires the pending request's 5 s timeout now, so a test can make the
  /// drain give up without waiting for each of its 4 requests.
  @visibleForTesting
  void fireQueueSyncTimeoutForTest() {
    if (_queueSyncTimeout?.isActive != true) return;
    _queueSyncTimeout!.cancel();
    _handleQueueSyncTimeout();
  }

  Future<void> sendCliCommand(String command) async {
    if (!isConnected) return;

    // CLI commands are sent as UTF-8 text with a special prefix
    final commandBytes = utf8.encode(command);
    final bytes = Uint8List.fromList([0x01, ...commandBytes, 0x00]);
    _lastSentWasCliCommand = true;
    await sendFrame(bytes);
  }

  Future<void> setNodeName(String name) async {
    if (!isConnected) return;
    await sendFrame(buildSetAdvertNameFrame(name), expectsGenericAck: true);
    _selfName = name;
    notifyListeners();
  }

  Future<void> setNodeLocation({
    required double lat,
    required double lon,
  }) async {
    if (!isConnected) return;
    await sendFrame(
      buildSetAdvertLatLonFrame(lat, lon),
      expectsGenericAck: true,
    );
    _selfLatitude = lat;
    _selfLongitude = lon;
    _selfPositionLive = false;
    // A typed position is no fix, and the radio may report it next: that
    // change must not count as one either.
    _forgetSelfGpsChanges();
    _selfGpsCheck = GpsReadingCheck();
    notifyListeners();
  }

  /// Asks a radio with its GPS on for its position, answered in
  /// [_handleSelfTelemetry]. The radio answers this "self telemetry" request
  /// itself, with nothing sent over the air. APP_START would also return the
  /// position, but its SELF_INFO reloads the contacts and starts a sync.
  /// Self telemetry came in companion v1.7.0, still firmware ver code 5, so
  /// ver code 6 is the first that surely has it.
  Future<void> requestSelfPosition() async {
    if (!canAskSelfPosition) return;
    await sendFrame(buildSendTelemetryReq(null));
  }

  /// Whether [requestSelfPosition] can be answered: a radio with its GPS on
  /// and firmware that answers it.
  bool get canAskSelfPosition =>
      isConnected && gpsOn && (_firmwareVerCode ?? 0) >= 6;

  /// The radio's own telemetry carries its key prefix; a contact's is
  /// matched by its awaiting request instead.
  void _handleSelfTelemetry(Uint8List frame) {
    final self = _selfPublicKey;
    if (self == null ||
        frame.length < 8 ||
        !listEquals(frame.sublist(2, 8), self.sublist(0, 6))) {
      return;
    }
    for (final reading in CayenneLpp.parse(frame.sublist(8))) {
      if (reading['type'] != CayenneLpp.lppGps) continue;
      final gps = reading['value'] as Map;
      final lat = gps['latitude'] as double;
      final lon = gps['longitude'] as double;
      final alt = gps['altitude'] as double;
      if (!_selfGpsCanBeTrue(lat, lon, alt)) return;
      selfGps.value = (
        latitude: lat,
        longitude: lon,
        altitude: alt,
        at: DateTime.now(),
      );
      _noteSelfGpsReading(lat, lon, alt);
      // LPP carries 0.0001° (about 11 m), coarser than SELF_INFO: a radio
      // standing still keeps SELF_INFO's figure.
      if (!hasValidLocation(lat, lon) ||
          ((lat - (_selfLatitude ?? 0)).abs() < 1e-4 &&
              (lon - (_selfLongitude ?? 0)).abs() < 1e-4)) {
        return;
      }
      _selfLatitude = lat;
      _selfLongitude = lon;
      _selfPositionLive = true;
      notifyListeners();
      return;
    }
  }

  /// A GPS reading that differs at all from the one before it this
  /// connection is a fix; a repeat only ages the last one.
  void _noteSelfGpsReading(double lat, double lon, double alt) {
    final last = _selfGpsLast;
    final reading = (latitude: lat, longitude: lon, altitude: alt);
    _selfGpsLast = reading;
    // The radio's own report knows better ([_noteRadioGps]).
    if (_radioGps != null) return;
    final now = DateTime.now();
    if (last != null && last != reading && hasValidLocation(lat, lon)) {
      final wasFresh = selfGpsIsFresh;
      _selfGpsChangedAt = now;
      _selfGpsFreshTimer?.cancel();
      _selfGpsFreshTimer = Timer(selfGpsFreshFor, notifyListeners);
      if (!wasFresh) notifyListeners();
    } else if (selfGpsIsFresh &&
        now.difference(_selfGpsChangedAt!) >= selfGpsFreshFor) {
      // A sleeping phone's clock for timers stops, so the timer can be
      // late: a repeat that comes after the time ends it.
      _selfGpsFreshTimer!.cancel();
      notifyListeners();
    }
  }

  /// Whether the radio's GPS reading can be true ([GpsReadingCheck]). One
  /// that cannot is noted in the log, and the GPS chip's power goes off and
  /// on: its false run of 2026-11-30 never ended by itself. The log tells
  /// whether that cures it.
  bool _selfGpsCanBeTrue(double lat, double lon, double alt) {
    // No position yet is nothing to check, or to measure the next from.
    if (!hasValidLocation(lat, lon)) return true;
    final now = DateTime.now();
    final refusedBefore = _selfGpsCheck.refused;
    final fault = _selfGpsCheck.fault(lat, lon, alt, now);
    final restarted = _gpsRestartedAt;
    if (fault == null) {
      if (refusedBefore > 0) {
        appLogger.info(
          'GPS readings taken again after $refusedBefore refused'
          '${restarted == null ? '' : ', ${now.difference(restarted).inMinutes} min after GPS off and on number $_gpsRestarts'}',
          tag: 'GPS',
        );
      }
      _gpsRestartWait = gpsRestartWait;
      _gpsRestarts = 0;
      return true;
    }
    if (selfGpsIsFresh) {
      // No fix from now, not after the 3 minutes.
      _selfGpsFreshTimer!.cancel();
      notifyListeners();
    }
    if (refusedBefore == 0) {
      appLogger.warn('GPS reading refused: $fault', tag: 'GPS');
    } else if ((refusedBefore + 1) % 10 == 0) {
      appLogger.warn(
        'GPS readings still refused, ${refusedBefore + 1} so far: $fault',
        tag: 'GPS',
      );
    }
    if (restarted == null || now.difference(restarted) >= _gpsRestartWait) {
      if (_gpsRestarts > 0) {
        final doubled = _gpsRestartWait * 2;
        _gpsRestartWait = doubled > gpsRestartWaitMax
            ? gpsRestartWaitMax
            : doubled;
      }
      _gpsRestartedAt = now;
      _gpsRestarts++;
      appLogger.warn(
        'GPS off and on number $_gpsRestarts; '
        'the next after ${_gpsRestartWait.inMinutes} min if still refused',
        tag: 'GPS',
      );
      unawaited(_restartGps());
    }
    return false;
  }

  /// Off and on at the radio only: the app's own GPS setting stays on, so
  /// the screen does not flicker and the position is still asked for.
  Future<void> _restartGps() async {
    final off = (radio: selfPublicKeyHex, link: _linksGone);
    try {
      await sendFrame(buildSetCustomVarFrame('gps:0'), expectsGenericAck: true);
    } catch (e) {
      appLogger.warn('GPS off and on not sent: $e', tag: 'GPS');
      return;
    }
    _gpsOffFor = off;
    await Future<void>.delayed(gpsRestartOffFor);
    await _gpsOnAgain();
  }

  /// The radio whose GPS [_restartGps] turned off, and the link it was
  /// turned off on ([_linksGone]), until it is on again.
  ({String radio, int link})? _gpsOffFor;

  /// The second half of [_restartGps]. A link that went while the GPS was
  /// off turns it on when that radio next reports its settings
  /// ([_handleCustomVars]); a GPS setting the user made since is left.
  Future<void> _gpsOnAgain() async {
    if (_gpsOffFor?.radio != selfPublicKeyHex) return;
    if (!isConnected) {
      appLogger.warn(
        'Radio gone while its GPS was off: it goes on again at the next '
        'connect',
        tag: 'GPS',
      );
      return;
    }
    try {
      await sendFrame(buildSetCustomVarFrame('gps:1'), expectsGenericAck: true);
    } catch (e) {
      appLogger.warn('GPS on again not sent: $e', tag: 'GPS');
      return;
    }
    _gpsOffFor = null;
    appLogger.info('GPS is on again', tag: 'GPS');
  }

  void _forgetSelfGpsChanges() {
    _selfGpsLast = null;
    _selfGpsChangedAt = null;
    _selfGpsFreshTimer?.cancel();
    _selfGpsFreshTimer = null;
    _radioGps = null;
    _radioGpsExpiry?.cancel();
    _radioGpsAsked?.cancel();
  }

  Future<void> setCustomVar(String value) async {
    if (!isConnected) return;
    if (value.startsWith('gps:')) _gpsOffFor = null;
    await sendFrame(buildSetCustomVarFrame(value), expectsGenericAck: true);
    // The radio reports no change, and never reports gps_interval at all:
    // keep what the app knows, so GPS on starts the position refresh.
    final sep = value.indexOf(':');
    if (sep > 0) {
      _currentCustomVars = {
        ...?_currentCustomVars,
        value.substring(0, sep): value.substring(sep + 1),
      };
      _updateGpsPolling();
      notifyListeners();
    }
  }

  /// [trax]: TRAX's, on its own frequency: it goes straight out, with no
  /// turn on the mesh's air ([_straightOut]).
  Future<void> sendSelfAdvert({bool flood = true, bool trax = false}) async {
    if (!isConnected) return;
    final frame = buildSendSelfAdvertFrame(flood: flood);
    if (trax) _straightOut[frame] = true;
    await sendFrame(frame, expectsGenericAck: true);
  }

  /// A Discover waiting for its turn on the air.
  bool _askWaiting = false;

  /// Asks which repeaters hear this radio: every Discover call goes out
  /// here. [automatic]: Pathfinder or a waiting message asked, not the
  /// user (the Nearby Repeaters dialog says so).
  Future<void> sendRepeaterDiscovery({bool automatic = false}) async {
    // One ask waiting for its turn on the air ([AirQueue]) is enough; it
    // is made when its turn comes, so an answer finds its own tag.
    if (!isConnected || _askWaiting) return;
    _askWaiting = true;
    final Object airTurn;
    try {
      airTurn = await _airTurn(Air.waiting, 9);
    } finally {
      _askWaiting = false;
    }
    if (!isConnected) return _dropTurn(airTurn);
    // A fresh position for the area the answers are filed under (one frame
    // to the radio, no RF).
    unawaited(requestSelfPosition());

    final rand = math.Random();
    final tag = rand.nextInt(0xFFFFFFFF);
    final previousScan = (_discoverScan, _discoverStartedAt);
    _pendingDiscoverTag = tag;
    _lastDiscoverAutomatic = automatic;
    _discoverScan++;
    _discoverStartedAt = DateTime.now();
    // The user's call is on the tries' one clock too; an automatic one
    // came through it.
    if (!automatic) _retryService?.noteDiscoverSent();
    _isDiscovering = true;
    notifyListeners();

    _discoverTimer?.cancel();
    // Repeater firmware answers with a randomized anti-collision delay
    // (sendZeroHop with getRetransmitDelay x4, simple_repeater/MyMesh.cpp) —
    // a 10s window dropped legitimate late responses on the bench.
    final scan = _discoverScan;
    _discoverTimer = Timer(discoverWindow, () {
      _isDiscovering = false;
      _pendingDiscoverTag = null;
      notifyListeners();
      if (!automatic) {
        onManualDiscoverDone?.call([
          for (final r in _directRepeaters)
            if (r.answeredScan == scan && r.publicKey != null) r.publicKey!,
        ]);
      }
    });

final frame = buildRepeaterDiscoveryFrame(tag);

    try {
      // The radio answers the request itself with OK; registered, so that
      // OK is not taken for a queued channel message's.
      await sendFrame(frame, expectsGenericAck: true);
      appLogger.info('Sent repeater discovery query with tag 0x${tag.toRadixString(16).padLeft(8, "0")}');
    } catch (e) {
      appLogger.error('Failed to send repeater discovery frame: $e');
      _discoverTimer?.cancel();
      _isDiscovering = false;
      _pendingDiscoverTag = null;
      _discoverScan = previousScan.$1;
      _discoverStartedAt = previousScan.$2;
      notifyListeners();
    } finally {
      _dropTurn(airTurn);
    }
  }

  Future<void> rebootDevice() async {
    if (!isConnected) return;
    await sendFrame(buildRebootFrame());
  }

  /// Writes who may ask this radio for what, and its advert position
  /// policy. The frame carries the radio's extra-ACK setting too, which no
  /// caller chooses: it is what [_applyAckMode] decided. Firmware that
  /// ignores that byte keeps the value it reported.
  Future<void> setTelemetryModeBase(
    int base,
    int location,
    int env,
    int advert,
  ) async {
    // Before SELF_INFO the other values in this frame, and the manual-add byte,
    // are only defaults.
    if (!isConnected || _selfPublicKey == null) return;
    _telemetryModeBase = base.clamp(teleModeDeny, teleModeAllowAll).toInt();
    _telemetryModeLoc = location.clamp(teleModeDeny, teleModeAllowAll).toInt();
    _telemetryModeEnv = env.clamp(teleModeDeny, teleModeAllowAll).toInt();
    _advertLocPolicy = advert.clamp(0, 1).toInt();
    if (_radioHasExtraAcks) _multiAcks = _radioExtraAcks;
    await sendFrame(_otherParamsFrame(), expectsGenericAck: true);
    notifyListeners();
  }

  /// CMD_SET_OTHER_PARAMS with the values the app holds.
  Uint8List _otherParamsFrame() => buildSetOtherParamsFrame(
    (_telemetryModeEnv << 4) | (_telemetryModeLoc << 2) | _telemetryModeBase,
    _advertLocPolicy,
    _multiAcks,
    // Firmware without per-type auto-add has only this on/off switch, so
    // it keeps what it has.
    manualAdd:
        firmwareSupports(
          RadioSetting.autoAdd,
          _firmwareVerCode,
          _firmwareVersion,
        )
        ? 0x01
        : _manualAddRaw,
  );

  /// A loaded map that is no longer VERIFIED is not loaded for our purposes:
  /// every disconnect invalidates the slot->identity map, and the reconnect
  /// path fetches without force. Skipping there left the map permanently
  /// unverified, which gates every channel send for the rest of the session.
  @visibleForTesting
  static bool shouldSkipChannelFetch({
    required bool hasLoadedChannels,
    required bool channelsVerified,
    required bool force,
  }) => hasLoadedChannels && channelsVerified && !force;

  Future<void> getChannels({int? maxChannels, bool force = false}) async {
    if (!isConnected) return;
    if (_isSyncingChannels) {
      if (force) {
        // The in-flight pass may already be past the slot that just
        // changed — dropping the request would leave the change invisible
        // until some unrelated later sync.
        _pendingForceChannelResync = true;
        debugPrint('[ChannelSync] Sync in flight — queued follow-up resync');
      } else {
        debugPrint('[ChannelSync] Already syncing channels, ignoring request');
      }
      return;
    }

    // Skip fetching if already loaded and not forced
    if (shouldSkipChannelFetch(
      hasLoadedChannels: _hasLoadedChannels,
      channelsVerified: _channelsVerified,
      force: force,
    )) {
      debugPrint(
        '[ChannelSync] Channels already loaded, skipping fetch (use force=true to reload)',
      );
      return;
    }

    _isLoadingChannels = true;
    _isSyncingChannels = true;
    _previousChannelsCache = List<Channel>.from(_channels);
    _channels.clear();
    _nextChannelIndexToRequest = 0;
    _totalChannelsToRequest = maxChannels ?? _maxChannels;
    _channelSyncRetries = 0;
    _slotsToRequery.clear();
    _queriedUntrackedChannels.clear();
    notifyListeners();

    debugPrint(
      '[ChannelSync] Starting sync for $_totalChannelsToRequest channels',
    );

    // Start sequential sync
    await _requestNextChannel();
  }

  Future<void> _requestNextChannel() async {
    if (!isConnected) {
      _cleanupChannelSync(completed: false);
      return;
    }

    if (_channelSyncInFlight) return;

    // Check if we've requested all channels
    if (_nextChannelIndexToRequest >= _totalChannelsToRequest) {
      _completeChannelSync();
      return;
    }

    _channelSyncInFlight = true;
    final channelIndex = _nextChannelIndexToRequest;

    // Cancel any existing timeout
    _channelSyncTimeout?.cancel();

    // Set up timeout for this channel request
    _channelSyncTimeout = Timer(
      Duration(milliseconds: _channelSyncTimeoutMs),
      () => _handleChannelSyncTimeout(channelIndex),
    );

    debugPrint(
      '[ChannelSync] Requesting channel $channelIndex/$_totalChannelsToRequest (retry: $_channelSyncRetries/$_maxChannelSyncRetries)',
    );

    try {
      await sendFrame(buildGetChannelFrame(channelIndex));
    } catch (e) {
      debugPrint('[ChannelSync] Error sending channel request: $e');
      _channelSyncInFlight = false;
      _cleanupChannelSync(completed: false);
    }
  }

  void _handleChannelSyncTimeout(int channelIndex) {
    debugPrint(
      '[ChannelSync] Timeout waiting for channel $channelIndex (retry: $_channelSyncRetries/$_maxChannelSyncRetries)',
    );

    if (_channelSyncRetries < _maxChannelSyncRetries) {
      // Retry the same channel
      _channelSyncRetries++;
      _channelSyncInFlight = false;
      unawaited(_requestNextChannel());
    } else {
      // Max retries reached. Do NOT resurrect the slot's identity from a
      // previous session's cache — gluing a stale channel onto a slot files
      // messages into the wrong conversation. Re-query the slot after the
      // sync pass finishes instead.
      debugPrint(
        '[ChannelSync] Max retries reached for channel $channelIndex, will re-query after sync',
      );
      _slotsToRequery.add(channelIndex);

      // Move to next channel
      _nextChannelIndexToRequest++;
      _channelSyncRetries = 0;
      _channelSyncInFlight = false;
      unawaited(_requestNextChannel());
    }
  }

  void _completeChannelSync() {
    _channelSyncTimeout?.cancel();

    debugPrint(
      '[ChannelSync] Sync complete: received ${_channels.length}/$_totalChannelsToRequest channels',
    );

    _cleanupChannelSync(completed: true);
    _channelsVerified = true;

    // Drain messages that buffered for already-confirmed slots while the
    // rest of the sync was still running — nothing else flushes them.
    for (final channel in List<Channel>.from(_channels)) {
      _flushPendingForSlot(channel);
    }
    // Buffers for slots with no live channel (their sync attempt timed out)
    // would otherwise strand until disconnect: solicit their CHANNEL_INFO
    // directly, bypassing the query-once set.
    for (final idx in _pendingUntrackedChannelMessages.keys.toList()) {
      unawaited(sendFrame(buildGetChannelFrame(idx)));
    }
    _heldDatagrams
      ..forEach(_emitDatagram)
      ..clear();

    // A slot changed while this pass ran: the map is valid but already
    // stale. Rerun now — a deferred queue drain stays deferred so it always
    // drains against the freshest map.
    if (_pendingForceChannelResync) {
      _pendingForceChannelResync = false;
      unawaited(getChannels(force: true));
      return;
    }

    // Map verified — now the deferred queue drain may run.
    if (_pendingQueueSyncAfterChannelSync) {
      _pendingQueueSyncAfterChannelSync = false;
      unawaited(_startQueueSyncNow());
    }

    // Transmit sends that queued while the map was unverified. Rows are
    // already filed (pending); the resend path rebuilds reply wire text.
    _channelSyncRetryTimer?.cancel();
    if (_pendingUnverifiedSends.isNotEmpty) {
      final queued = List.of(_pendingUnverifiedSends);
      _pendingUnverifiedSends.clear();
      for (final send in queued) {
        final target = _liveChannelByIdKey(send.idKey);
        final messageId = send.messageId;
        if (messageId != null) _cancelUnverifiedSendWatchdog(messageId);
        if (target == null) {
          appLogger.warn(
            'Queued send dropped: channel identity no longer on radio',
            tag: 'Connector',
          );
          if (messageId != null) {
            unawaited(_failQueuedSend(send.idKey, messageId));
          }
          continue;
        }
        if (messageId == null) {
          unawaited(sendChannelMessage(target, send.text));
        } else {
          unawaited(resendChannelMessageById(target.index, messageId));
        }
      }
    }

    _runChannelHealthCheck();

    // Cache channels for offline use. Retain prior cached entries for slots
    // that merely TIMED OUT this pass — dropping them stranded the slot from
    // both lists, silently no-oping every persist for its bucket.
    final retained = _cachedChannels.where(
      (c) =>
          _slotsToRequery.contains(c.index) &&
          !_channels.any((l) => l.index == c.index),
    );
    _cachedChannels = [..._channels, ...retained];
    unawaited(_channelStore.saveChannels(_channels));

    // Migrate legacy name-keyed mutes to identity keys while the names
    // still match — a lingering name entry would silently mute any FUTURE
    // channel that happens to share the name.
    final settingsService = _appSettingsService;
    if (settingsService != null) {
      for (final c in _channels) {
        if (settingsService.isChannelMuted(c.idKey)) continue;
        if (settingsService.isChannelMuted(c.name) ||
            settingsService.isChannelMuted(c.displayName)) {
          unawaited(settingsService.muteChannel(c.idKey));
          unawaited(settingsService.unmuteChannel(c.name));
          unawaited(settingsService.unmuteChannel(c.displayName));
        }
      }
    }

    // Retry slots that timed out during the pass; their CHANNEL_INFO replies
    // arrive as unsolicited updates.
    for (final idx in _slotsToRequery) {
      unawaited(sendFrame(buildGetChannelFrame(idx)));
    }
    _slotsToRequery.clear();

    // Apply ordering and notify UI
    _applyChannelOrder();
    notifyListeners();
  }

  void _handleChannelMessageTimeout(int channelIndex, String messageId) {
    _channelMessageTimers.remove(messageId);
    _pendingChannelSentQueue.remove(messageId);
    _pendingGenericAckQueue.removeWhere((ack) => ack.channelSendQueueId == messageId);

    final retries = _channelMessageRetries[messageId] ?? 0;
    final maxRetries = _appSettingsService?.settings.maxChannelMessageRetries ?? 1;
    // A Nearby only send isn't retried: nothing would carry it further.
    final idKey = _findChannelByIndex(channelIndex)?.idKey;
    if (retries < maxRetries && (idKey == null || !_isNearbyOnly(idKey))) {
      _channelMessageRetries[messageId] = retries + 1;
      _resendChannelSend(channelIndex, messageId);
      return;
    }

    final packet = _channelPackets[messageId];
    if (packet != null) {
      _failChannelPacket(packet, ChannelPacketsFailed(connected: isConnected));
      return;
    }
    markChannelMessageFailed(channelIndex, messageId);
  }

  /// Sends my channel send [messageId] again: a text stamped anew, a packet
  /// of a [sendChannelPackets] group as its group makes it again. With
  /// [keepStatus] it is the one more send after only one repeater carried
  /// it. A packet doesn't go again past its group's time.
  void _resendChannelSend(
    int channelIndex,
    String messageId, {
    bool keepStatus = false,
  }) {
    final packet = _channelPackets[messageId];
    if (packet == null) {
      unawaited(
        resendChannelMessageById(
          channelIndex,
          messageId,
          keepStatus: keepStatus,
        ),
      );
      return;
    }
    final deadline = packet.group.againDeadline;
    if (deadline != null && DateTime.now().isAfter(deadline)) {
      appLogger.info(
        '$messageId would reach its receivers too late: not sent again',
        tag: 'Connector',
      );
      packet.settle();
      return;
    }
    unawaited(_sendChannelPacket(packet, oneMore: keepStatus));
  }

  void markChannelMessageFailed(int channelIndex, String messageId) {
    final channel = _findChannelByIndex(channelIndex);
    if (channel == null) return;
    unawaited(() async {
      final updated = await _channelMessageStore.updateMessage(
        channel.idKey,
        messageId,
        (m) => m.status == ChannelMessageStatus.pending
            ? m.copyWith(status: ChannelMessageStatus.failed)
            : m,
      );
      if (updated) notifyListeners();
    }());
  }

  void _failPendingChannelSends(List<String> messageIds) {
    for (final messageId in messageIds) {
      unawaited(() async {
        final (updated, _) = await _channelMessageStore.updateAnyByMessageId(
          messageId,
          (m) => m.status == ChannelMessageStatus.pending
              ? m.copyWith(status: ChannelMessageStatus.failed)
              : m,
        );
        if (updated) notifyListeners();
      }());
    }
  }

  Future<void> _failPendingSendsFromEarlierRuns() async {
    final failed = await _channelMessageStore.failPendingSendsBefore(_startedAt);
    final failedDms = await _messageStore.failPendingSendsBefore(_startedAt);
    if (failed == 0 && failedDms == 0) return;
    appLogger.info(
      'Failed $failed channel send(s) and $failedDms direct message(s) '
      'left in flight by an earlier run',
      tag: 'Connector',
    );
    notifyListeners();
  }

  void _startWaitForRepeatTimer(int channelIndex, String messageId) {
    _channelRepeatTimers[messageId]?.cancel();
    _repeatersHeard.remove(messageId);
    _channelRepeatTimers[messageId] = Timer(channelRepeatWait, () {
      _channelRepeatTimers.remove(messageId);
      final repeaters = _repeatersHeard.remove(messageId);
      if (repeaters != null) {
        _resendAfterOneRepeater(channelIndex, messageId, repeaters);
        return;
      }
      final retries = _channelMessageRetries[messageId] ?? 0;
      final maxRetries = _appSettingsService?.settings.maxChannelMessageRetries ?? 1;
      if (retries < maxRetries) {
        appLogger.info('No repeat heard for $messageId, retrying (attempt ${retries + 1})', tag: 'Connector');
        _channelMessageRetries[messageId] = retries + 1;
        _resendChannelSend(channelIndex, messageId);
      } else {
        final packet = _channelPackets[messageId];
        if (packet != null && maxRetries > 0 && !packet.waitedForHearer) {
          _waitForHearer(packet);
        } else {
          packet?.settle();
        }
        notifyListeners();
      }
    });
  }

  /// [packet] went every time its tries allow, and no repeater passed it on
  /// and no observer heard it: most likely no repeater hears this radio
  /// (field, 2026-12-02: a photo went out 24 times in 12 minutes while the
  /// radio, on the move, heard repeaters that never heard it). It waits, and
  /// the rest of its group behind it, for a repeater heard hearing this
  /// radio ([_resumeWaitingPackets]), as a waiting DM does; this radio asks
  /// which repeaters hear it at once. A repeater's copy of it heard late, or
  /// an observer that heard it, settles it. The group fails when its time to
  /// go again is over: its receivers no longer keep what went before.
  ///
  /// A packet waits once. Unheard again after a repeater was heard hearing
  /// this radio, the repeaters hear it but this packet didn't get through:
  /// it is done with, as a text's last try is, and the next goes.
  void _waitForHearer(_ChannelPacket packet) {
    packet.waitedForHearer = true;
    final left = packet.group.againDeadline?.difference(DateTime.now());
    if (left != null && left <= Duration.zero) {
      _failChannelPacket(packet, const ChannelPacketsFailed(unheard: true));
      return;
    }
    packet.waitingForHearer = true;
    if (left != null) {
      packet.hearerWaitEnd = Timer(left, () {
        appLogger.info(
          'No repeater heard this radio while ${packet.id} could still go: '
          'the rest of it does not go',
          tag: 'Connector',
        );
        _failChannelPacket(packet, const ChannelPacketsFailed(unheard: true));
      });
    }
    appLogger.info(
      'No repeater or observer heard ${packet.id}: it and the rest of it wait '
      'for a repeater that hears this radio',
      tag: 'Connector',
    );
    packet.group.onPacket?.call(
      packet.index,
      ChannelPacketStep.waitingForHearer,
    );
    _retryService?.askWhoHearsMe();
  }

  /// A repeater was heard hearing this radio: every packet waiting for one
  /// ([_waitForHearer]) goes again as a new copy, its tries counted afresh.
  void _resumeWaitingPackets() {
    for (final packet in [..._channelPackets.values]) {
      if (!packet.waitingForHearer || packet.done.isCompleted) continue;
      packet.waitingForHearer = false;
      packet.hearerWaitEnd?.cancel();
      packet.hearerWaitEnd = null;
      final live = _liveChannelByIdKey(packet.group.idKey);
      if (live == null) {
        _failChannelPacket(packet, ChannelPacketsFailed(connected: isConnected));
        continue;
      }
      appLogger.info(
        'A repeater hears this radio: ${packet.id} goes again',
        tag: 'Connector',
      );
      _channelMessageRetries[packet.id] = 0;
      _resendChannelSend(live.index, packet.id);
    }
  }

  /// Whether a packet waits for a repeater that hears this radio.
  bool get _packetsWaitForHearer =>
      _channelPackets.values.any((p) => p.waitingForHearer);

  /// The link to the radio is gone: a packet waiting for a repeater that
  /// hears this radio fails as one handed over now would.
  void _failWaitingPackets() {
    for (final packet in [..._channelPackets.values]) {
      if (packet.waitingForHearer) {
        _failChannelPacket(packet, const ChannelPacketsFailed(connected: false));
      }
    }
  }

  /// What the observer server knows channel send [messageId] by: a packet
  /// of a [sendChannelPackets] group by its group, a text by itself.
  String _observedAs(String messageId) =>
      _channelPackets[messageId]?.group.id ?? messageId;

  /// One more send for a channel message only one repeater carried: never
  /// with channel retries set to 0, and only while observers hear this
  /// radio (traxheard's README).
  bool _oneRepeaterResendAllowed(String messageId) =>
      (_appSettingsService?.settings.maxChannelMessageRetries ?? 1) > 0 &&
      mayResendAfterOneRepeater?.call(_observedAs(messageId)) == true;

  /// Whether my channel send [messageId], just heard back through [path]
  /// in [width]-byte codes, keeps waiting for a second repeater. Repeaters
  /// count by their codes over all the copies, and a car repeater doesn't
  /// count.
  bool _waitForSecondRepeater(String messageId, Uint8List path, int width) {
    if (!_channelRepeatTimers.containsKey(messageId) ||
        !_oneRepeaterResendAllowed(messageId)) {
      return false;
    }
    final heard = _repeatersHeard.putIfAbsent(messageId, () => <String>{});
    for (final hop in PathHelper.getHops(path, stride: width)) {
      if (isCarRepeater?.call(hop, width) != true) {
        heard.add(PathHelper.hopHex(hop));
      }
    }
    return heard.length < 2;
  }

  /// Only [repeaters] (one at most) carried my channel send [messageId], and
  /// no observer heard it: it goes out once more, still delivered.
  void _resendAfterOneRepeater(
    int channelIndex,
    String messageId,
    Set<String> repeaters,
  ) {
    if (!_oneRepeaterResendAllowed(messageId)) {
      _channelPackets[messageId]?.settle();
      return;
    }
    final by = repeaters.isEmpty ? 'car repeaters' : repeaters.join(', ');
    appLogger.info(
      'Only $by carried $messageId and no observer heard it: sending it '
      'once more',
      tag: 'Connector',
    );
    onResentAfterOneRepeater?.call(_observedAs(messageId));
    _resendChannelSend(channelIndex, messageId, keepStatus: true);
  }

  void _cleanupChannelSync({required bool completed}) {
    if (!completed) {
      // A failed pass leaves _channels partially rebuilt — the map is not
      // trustworthy for filing or sending until a pass completes.
      _channelsVerified = false;
      // A queued follow-up resync dies with the failed pass; reconnect
      // always starts with a fresh full sync anyway.
      _pendingForceChannelResync = false;
      // Never leave a partial table on display: restore the last settled
      // list. verified=false keeps filing and sending gated regardless.
      _channels
        ..clear()
        ..addAll(_previousChannelsCache);
      // Don't strand a deferred queue drain behind the failed pass: run it
      // anyway. Unverified filing is safe — unknown slots buffer.
      if (_pendingQueueSyncAfterChannelSync) {
        _pendingQueueSyncAfterChannelSync = false;
        unawaited(_startQueueSyncNow());
      }
      // A dead pass with the connection still up must retry: verified stays
      // false otherwise and every channel send is gated until reconnect.
      if (isConnected) {
        _channelSyncRetryTimer?.cancel();
        _channelSyncRetryTimer = Timer(const Duration(seconds: 3), () {
          if (isConnected && !_channelsVerified && !_isSyncingChannels) {
            appLogger.warn(
              'Channel sync pass failed — retrying',
              tag: 'Connector',
            );
            unawaited(getChannels(force: true));
          }
        });
      }
    }
    _isSyncingChannels = false;
    _channelSyncInFlight = false;
    _isLoadingChannels = false;
    _channelSyncTimeout?.cancel();
    _channelSyncRetries = 0;
    _nextChannelIndexToRequest = 0;
    _totalChannelsToRequest = 0;

    if (completed) {
      _hasLoadedChannels = true;
      _previousChannelsCache.clear();
    }

    // Fallback: if contact sync was deferred waiting for channel 0 but
    // channel sync finished without triggering it, start contacts now.
    if (_pendingInitialContactsSync && isConnected) {
      _pendingInitialContactsSync = false;
      unawaited(getContacts());
    }

    // Keep cache on failure/disconnection for future attempts
  }

  /// Resolves the live channel holding [psk], waiting out the slot resync
  /// [setChannel] kicks off.
  ///
  /// [setChannel] returns as soon as the resync is *requested*: slots arrive
  /// one CHANNEL_INFO at a time, and [channels] serves the pre-sync cache
  /// until the pass completes. A caller that has just written a channel and
  /// wants to act on it has to wait for the radio's own entry — the slot it
  /// asked for is a request, not an answer.
  ///
  /// Null means the radio never reported it: refused, dropped, or the link
  /// went away.
  Future<Channel?> awaitChannelByPsk(
    Uint8List psk, {
    Duration timeout = const Duration(seconds: 20),
    Duration poll = const Duration(milliseconds: 200),
    int maxResyncs = 2,
  }) async {
    final idKey = Channel.formatPskHex(psk);
    final existing = _liveChannelByIdKey(idKey);
    if (existing != null) return existing;
    if (!isConnected) return null;
    // Nothing pending on entry: the map is settled and has no such identity,
    // so there is nothing to wait for. Only sound before the wait starts —
    // measured on hardware, a pass can settle mid-write and still be one
    // pass short of reporting the new slot.
    if (_channelsVerified && !_isSyncingChannels) return null;

    final deadline = DateTime.now().add(timeout);
    var resyncsLeft = maxResyncs;
    while (true) {
      await Future<void>.delayed(poll);
      final match = _liveChannelByIdKey(idKey);
      if (match != null) return match;
      if (!isConnected) return null;
      if (DateTime.now().isAfter(deadline)) return null;

      // A pass that reached the slot before the radio committed the write
      // reports it empty, and nothing re-reads it afterwards. Measured on
      // hardware the same write lands in pass 1 or pass 2 depending on
      // timing, so a settled-but-absent map earns one more look.
      if (!_isSyncingChannels) {
        if (resyncsLeft == 0) return null;
        resyncsLeft--;
        unawaited(getChannels(force: true));
      }
    }
  }

  Future<void> setChannel(int index, String name, Uint8List psk) async {
    if (!isConnected) return;

    // One identity, one slot: a second slot with the same PSK collapses
    // into one history bucket and renders as twin channels.
    final duplicate = _liveChannelByIdKey(Channel.formatPskHex(psk));
    if (duplicate != null && duplicate.index != index) {
      appLogger.warn(
        'Refusing setChannel($index): PSK already lives in slot ${duplicate.index}',
        tag: 'Connector',
      );
      return;
    }

    final existingChannel = channels.firstWhere(
      (c) => c.index == index,
      orElse: () => Channel.empty(index),
    );
    final isNewChannel = existingChannel.name != name ||
        !listEquals(existingChannel.psk, psk);

    await sendFrame(
      buildSetChannelFrame(index, name, psk),
      expectsGenericAck: true,
    );

    if (isNewChannel) {
      // Storage is identity-keyed: the new identity's history is naturally
      // fresh (or restores itself if the same channel is re-added).
      notifyListeners();
    }

    // Refresh channels after setting
    await getChannels(force: true);
  }

  Future<void> deleteChannel(int index) async {
    if (!isConnected) throw StateError('No radio to delete channel $index');

    // Resolve the slot's identity before zeroing it so the right history
    // is deleted with it.
    final channel = _findChannelByIndex(index);
    // Delete by setting empty name and zero PSK. Its history goes only once
    // the radio has said OK: a write that did not land leaves the channel.
    final deleted = await _sendAndWaitForAck(
      buildSetChannelFrame(index, '', Uint8List(16)),
      timeout: const Duration(seconds: 10),
      expectsGenericAck: true,
    );
    if (deleted && channel != null) {
      await _channelMessageStore.clearChannelMessages(channel.idKey);
      _noteHistoryClear('channel', channel.idKey, 'channel_deleted');
    }
    // Refresh channels after deleting, and after a delete with no answer:
    // the radio may still have done it.
    await getChannels(force: true);
    if (!deleted) throw StateError('The radio did not delete channel $index');
  }

  /// Feeds one radio frame through the normal dispatch, for tests that
  /// drive the contact handlers without a transport.
  @visibleForTesting
  void handleFrameForTest(List<int> data) => _handleFrame(data);

  /// What reads the radio's key to open passing copies and decides who
  /// sends the second ACK.
  @visibleForTesting
  Future<void> preparePassingCopiesForTest() => _preparePassingCopies();

  /// How long the app holds its ACKs for a passing copy of [packetBytes]
  /// with [hopsLeft] hops still to go, at this radio's settings.
  @visibleForTesting
  int passingCopyHoldMsForTest(int packetBytes, int hopsLeft) =>
      TimeoutHelper.passingCopyAckDelayMs(
          _estimateAirtimeMs(packetBytes), hopsLeft);

  void _handleFrame(List<int> data) {
    // Synchronous, so this is pure UI-thread time per radio frame.
    final sw = Stopwatch()..start();
    _handleFrameInner(data);
    if (data.isNotEmpty) {
      appLogger.perf('radio frame 0x${data[0].toRadixString(16)}', sw);
    }
  }

  void _handleFrameInner(List<int> data) {
    if (data.isEmpty) return;
    _lastRadioFrameAt = DateTime.now();

    final frame = Uint8List.fromList(data);
    _receivedFramesController.add(frame);
    _bleDebugLogService?.logFrame(frame, outgoing: false);

    if (_secondAppDetector.isForeign(frame) ||
        (frame[0] == respCodeCliReply && !companionCli.isOwnReply(frame))) {
      _noteSecondApp(frame[0]);
    }

    final code = frame[0];
    // debugPrint('RX frame: code=$code len=${frame.length}');

    switch (code) {
      case respCodeOk:
        _handleOk(frame);
        break;
      case respCodeDeviceInfo:
        _handleDeviceInfo(frame);
        break;
      case respCodeSelfInfo:
        debugPrint('Got SELF_INFO');
        _handleSelfInfo(frame);
        break;
      case respCodeContactsStart:
        debugPrint('Got CONTACTS_START');
        // This app asks only while loading, so this list is another app's (a
        // BLE+WiFi radio writes every reply to every app), maybe of changes
        // alone. It is merged and proves nothing, and a full download asked
        // for meanwhile runs after it.
        if (!_isLoadingContacts) _preserveContactsOnRefresh = true;
        _contactStreamStarted = true;
        // The list stays on screen while the radio re-sends it; END_OF_CONTACTS
        // removes what the radio did not. A contact added meanwhile is not on
        // trial.
        _unconfirmedContactKeys = _preserveContactsOnRefresh
            ? null
            : {for (final c in _contacts) c.publicKeyHex};
        if (frame.length >= 5) {
          final reader = BufferReader(frame);
          reader.skipBytes(1);
          _contactSyncRadioTotal = reader.readUInt32LE();
        } else {
          _contactSyncRadioTotal = 0;
        }
        // The radio sends its total even when `since` filters the stream, so
        // an incremental pass shows the banner without a misleading n/total.
        _expectedContactsCount =
            _contactSyncSince > 0 ? 0 : _contactSyncRadioTotal;
        _loadedContactsCount = 0;
        _downloadedContactKeys.clear();
        _isLoadingContacts = true;
        _watchContactDownload();
        notifyListeners();
        break;
      case pushCodeAdvert:
        // Just a pub key. The radio sends this for any advert it AUTO-ADDED
        // to its own contact table (the full record only rides
        // PUSH_CODE_NEW_ADVERT when the radio does NOT add it). So for a
        // pubkey we don't hold, the contact exists on the radio but the app
        // would never learn it until some future full sync — the
        // coffee-shop flow: "send me an advert" and nothing appears. Fetch
        // the record surgically instead; the RESP_CODE_CONTACT reply lands
        // it in the contact list within a moment of the advert.
        final pubKey = frame.sublist(1, 33);
        final pubKeyHex = pubKeyToHex(pubKey);
        // The radio took a neighbour's shared copy. That is no hearing, but its
        // record changed, advert time included, and route writes send that back.
        final sharedCopy = _lastSharedAdvert?.key == pubKeyHex;
        if (sharedCopy) {
          _sharedCopyKeys.add(pubKeyHex);
          _lastSharedAdvert = null;
        } else {
          _localDiscoveredTimes[pubKeyHex] = DateTime.now();
        }
        // Only the saved list counts: a discovered row is no record of what the
        // radio holds. A running download may be past this contact's slot.
        final known = _contacts.any((c) => c.publicKeyHex == pubKeyHex) &&
            !(_unconfirmedContactKeys?.contains(pubKeyHex) ?? false);
        if (!known || sharedCopy) {
          if (_isLoadingContacts) {
            // The radio may have saved this contact over the total the list
            // began with, if its table had room. A full one only overwrites a
            // row in place, and a push before the list began is in its total.
            // (A max the radio never reported stays at its default.)
            if (_contactStreamStarted &&
                (_contactSyncRadioTotal < _maxContacts ||
                    _maxContacts == _defaultMaxContacts) &&
                !_downloadedContactKeys.contains(pubKeyHex)) {
              _downloadDoubt ??= 'the radio added a contact while it streamed';
            }
            _fetchAfterDownload[pubKeyHex] = pubKey;
          } else {
            appLogger.info(
              sharedCopy
                  ? 'Radio took a shared copy of $pubKeyHex — fetching record'
                  : 'Advert from unknown contact $pubKeyHex — fetching record',
              tag: 'Connector',
            );
            unawaited(getContactByKey(pubKey));
          }
        }
        notifyListeners();
        break;
      case pushCodeNewAdvert:
        debugPrint('Got New CONTACT');
        // It's the same format as respCodeContact, so we can reuse the handler
        _handleContact(frame, isContact: false);
        break;
      case respCodeContact:
        debugPrint('Got CONTACT');
        _handleContact(frame);
        break;
      case respCodeEndOfContacts:
        debugPrint('Got END_OF_CONTACTS');
        // Whatever the radio did not re-send no longer exists there: it was
        // overwritten, or deleted, while no app was connected. The app keeps
        // it as a discovered row, as it does when the radio says so live.
        final unconfirmed = _unconfirmedContactKeys
          ?..removeAll(_fetchAfterDownload.keys);
        _unconfirmedContactKeys = null;
        if (unconfirmed != null) {
          for (final key in _droppedWhileAway(unconfirmed)) {
            _moveSavedToDiscovered(key, atDownloadEnd: true);
          }
        }
        final syncElapsedMs = _contactSyncStopwatch?.elapsedMilliseconds;
        _contactSyncStopwatch = null;
        final syncSince = _contactSyncSince;
        _contactSyncSince = 0;
        // Bytes 1..4: newest lastmod the radio streamed, our next `since`.
        final newestLastmod = frame.length >= 5
            ? (BufferReader(frame)..skipBytes(1)).readUInt32LE()
            : 0;
        if (newestLastmod > 0) {
          unawaited(
            _contactStore.saveSyncCursor(
              mergeSyncCursor(_contactStore.loadSyncCursor(), newestLastmod),
            ),
          );
        }
        _appDebugLogService?.info(
          'Contact sync: received $_loadedContactsCount '
          '(radio total $_contactSyncRadioTotal) in ${syncElapsedMs ?? -1} ms, '
          'mode=${syncSince > 0 ? 'since $syncSince' : 'full'}',
          tag: 'Connector',
        );
        // `since` cannot report contacts deleted on the radio; a count that
        // disagrees after the merge is the tell. The full pass runs once the
        // initial sync is done — the radio serves one request protocol at a
        // time and the queue drain is about to start.
        if (syncSince > 0 && _contacts.length != _contactSyncRadioTotal) {
          _contactFullResyncPending = true;
          _appDebugLogService?.warn(
            'Contact sync: have ${_contacts.length}, radio has '
            '$_contactSyncRadioTotal; full sync after initial sync',
            tag: 'Connector',
          );
        }
        // A full download checked the list. A contact the radio overwrote while
        // no app was connected is gone, and no push ever said so. Still counted
        // as known, its row would stay hidden and its next advert ignored.
        if (!_preserveContactsOnRefresh) {
          _knownContactKeys
            ..clear()
            ..addAll(_contacts.map((c) => c.publicKeyHex));
        }
        _contactDownloadOver(wholeList: syncSince == 0);
        break;
      case respCodeContactMsgRecv:
      case respCodeContactMsgRecvV3:
        _handleIncomingMessage(frame);
        break;
      case respCodeChannelMsgRecv:
      case respCodeChannelMsgRecvV3:
        _handleIncomingChannelMessage(frame);
        break;
      // The radio queues every channel datagram it can read, from any app
      // (MyMesh.cpp onChannelDataRecv). Each is a queued message: left
      // uncounted, it holds the drain for its timeout.
      case respCodeChannelDataRecv:
        _handleChannelDatagram(frame);
        _handleQueuedMessageReceived();
        break;
      case respCodeSent:
        _handleMessageSent(frame);
        break;
      case respCodeNoMoreMessages:
        _handleNoMoreMessages();
        break;
      case pushCodeMsgWaiting:
        unawaited(syncQueuedMessages(force: true));
        break;
      case pushCodeContactsFull:
        _contactTableFullController.add(null);
        break;
      case pushCodeSendConfirmed:
        _handleSendConfirmed(frame);
        break;
      case pushCodePathUpdated:
        _handlePathUpdated(frame);
        break;
      case pushCodeLoginSuccess:
      case pushCodeLoginFail:
        _handleRoomLoginPush(frame);
        break;
      case pushCodeStatusResponse:
        break;
      case pushCodeLogRxData:
        _lastRadioRxTime = DateTime.now();
        _airHeard++;
        _handleRxData(frame);
        _handleLogRxData(frame);
        break;
      case pushCodeControlData:
        _handleControlData(frame);
        break;
      case pushCodeTelemetryResponse:
        _handleSelfTelemetry(frame);
        break;
      // Replies to our own requests are matched by their awaiting listeners;
      // a sensor's telemetry push is told apart by its tag.
      case pushCodeBinaryResponse:
        final push = parseSensorPush(frame);
        if (push != null && isSensorPushTag(push.pushTag)) {
          _sensorPushController.add(push);
        }
        break;
      case respCodeChannelInfo:
        _handleChannelInfo(frame);
        break;
      case respCodeAutoAddConfig:
        _handleAutoAddConfig(frame);
        _checkManualAddContacts();
        break;
      case respCodeBattAndStorage:
        _handleBatteryAndStorage(frame);
        break;
      case respCodeStats:
        _handleStatsFrame(frame);
        break;
      case respCodeCustomVars:
        _handleCustomVars(frame);
        break;
      // Consumed by awaiting listeners on receivedFrames (backup/restore,
      // CompanionCliService).
      case respCodePrivateKey:
      case respCodeDisabled:
      case respCodeExportContact:
      case respCodeTuningParams:
      case respCodeDefaultFloodScope:
      case respCodeAllowedRepeatFreq:
      case respCodeCliReply:
        break;
      // RESP_CODE_ERR is a defined firmware response (code 1), not an unknown frame.
      case respCodeErr:
        _handleErrorFrame(frame);
        break;
      case pushCodeContactDeleted:
        _handleContactDeleted(frame);
        break;
      default:
        debugPrint('Unknown frame code: $code');
    }
  }

  /// The radio overwrote this contact to make room for a new one. It is gone
  /// from the radio, so it moves to the discovered list, where it can be added
  /// back. Its messages stay for when it is.
  void _handleContactDeleted(Uint8List frame) {
    if (frame.length < 1 + pubKeySize) return;
    _moveSavedToDiscovered(pubKeyToHex(frame.sublist(1, 1 + pubKeySize)));
    notifyListeners();
    unawaited(_persistContacts());
  }

  /// Of the saved contacts a full download did not send ([unconfirmed]), the
  /// ones the radio no longer has: all of them when the radio sent exactly
  /// as many contacts as it said it holds and nothing changed the list while
  /// it streamed. A list short of that proves nothing on its own: a frame may
  /// have been lost, or it may be another app's list of changes (a BLE+WiFi
  /// radio writes every reply to every app). But rows the radio counts and
  /// never sends usefully (lastmod 0, a damaged row) keep every download
  /// short by the same few: a contact missing from two of those in a row is
  /// gone.
  Set<String> _droppedWhileAway(Set<String> unconfirmed) {
    final sent = _downloadedContactKeys.length;
    final total = _contactSyncRadioTotal;
    final shortBy = total - sent;
    final doubt =
        _downloadDoubt ??
        switch (shortBy) {
          < 0 => 'the radio sent $sent of $total',
          0 => null,
          _ when _secondAppSeen => 'another app is connected',
          // Too short for rows a radio never sends: in field logs every full
          // download came whole, and every list of changes missed 38% or more.
          _ when shortBy * 10 > total => 'the radio sent only $sent of $total',
          _ => null,
        };
    // A list that proves nothing leaves the last short one standing.
    if (doubt != null) {
      if (unconfirmed.isNotEmpty) {
        _appDebugLogService?.warn(
          'Contact sync: ${unconfirmed.length} not re-sent, but $doubt; kept',
          tag: 'Connector',
        );
      }
      return const {};
    }
    if (shortBy == 0) {
      unawaited(_contactStore.saveShortList(null));
      return unconfirmed;
    }
    final last = _contactStore.loadShortList();
    unawaited(
      _contactStore.saveShortList((shortBy: shortBy, missing: unconfirmed)),
    );
    final gone = last != null && last.shortBy == shortBy
        ? unconfirmed.intersection(last.missing)
        : const <String>{};
    if (gone.isNotEmpty) {
      _appDebugLogService?.info(
        'Contact sync: ${gone.length} missing from two downloads in a row, '
        'each short by $shortBy; moved to discovered',
        tag: 'Connector',
      );
    }
    if (unconfirmed.length > gone.length) {
      _appDebugLogService?.warn(
        'Contact sync: ${unconfirmed.length - gone.length} not re-sent, but '
        'the radio sent $sent of $total; kept until a download comes as '
        'short again',
        tag: 'Connector',
      );
    }
    return gone;
  }

  /// [atDownloadEnd]: one of many, and the download's end saves and notifies.
  void _moveSavedToDiscovered(String key, {bool atDownloadEnd = false}) {
    final removed = _contacts.where((c) => c.publicKeyHex == key).firstOrNull;
    final row = _discoveredContacts
        .where((c) => c.publicKeyHex == key)
        .firstOrNull;
    _knownContactKeys.remove(key);
    _contacts.removeWhere((c) => c.publicKeyHex == key);
    // The saved copy has the current name, position and permissions; a row is
    // only a snapshot from when the contact was first heard.
    final listed = removed ?? row;
    if (listed != null) {
      _handleDiscovery(
        listed,
        row?.rawPacket ?? Uint8List(0),
        noNotify: true,
        rebuild: !atDownloadEnd,
      );
    }
    if (removed != null && !atDownloadEnd) unawaited(_persistContacts());
  }

  /// How long a contact download may go with nothing from the radio: its
  /// request or its END_OF_CONTACTS lost, or the request refused.
  @visibleForTesting
  static Duration contactDownloadQuietLimit = const Duration(seconds: 15);
  Timer? _contactDownloadWatch;

  /// Whether the last contact download went quiet instead of ending with the
  /// radio's END_OF_CONTACTS.
  bool _contactDownloadCut = false;

  void _watchContactDownload() {
    _contactDownloadWatch?.cancel();
    _contactDownloadWatch = Timer(
      contactDownloadQuietLimit,
      _contactDownloadWentQuiet,
    );
  }

  /// A download the radio went quiet on ends here, as END_OF_CONTACTS would
  /// end it, but no contact it did not send is taken as gone. Left loading,
  /// it held the message queue and every contact fetch for the whole link.
  void _contactDownloadWentQuiet() {
    _contactDownloadWatch = null;
    if (!_isLoadingContacts || !isConnected) return;
    _contactDownloadCut = true;
    appLogger.warn(
      'Contact download: nothing from the radio for '
      '${contactDownloadQuietLimit.inSeconds} s; ended with '
      '$_loadedContactsCount received',
      tag: 'Connector',
    );
    _unconfirmedContactKeys = null;
    _contactSyncStopwatch = null;
    _contactSyncSince = 0;
    _contactDownloadOver(wholeList: false);
  }

  /// What follows a contact download, ended by the radio or given up
  /// ([_contactDownloadWentQuiet]).
  void _contactDownloadOver({required bool wholeList}) {
    _contactDownloadWatch?.cancel();
    _contactDownloadWatch = null;
    _isLoadingContacts = false;
    _preserveContactsOnRefresh = false;
    _settleHeldContactMessages(wholeList: wholeList);
    for (final pubKey in _fetchAfterDownload.values) {
      unawaited(getContactByKey(pubKey));
    }
    _fetchAfterDownload.clear();
    if (_fullContactSyncAfterStream) {
      _fullContactSyncAfterStream = false;
      unawaited(getContacts());
    }
    unawaited(updateKnownDiscovered());
    notifyListeners();
    unawaited(_persistContacts());
    if (PlatformInfo.isWeb &&
        _activeTransport == MeshCoreTransportType.bluetooth &&
        _isSyncingChannels &&
        !_channelSyncInFlight) {
      unawaited(_requestNextChannel());
    }
    if (!_didInitialQueueSync || _pendingQueueSync) {
      _didInitialQueueSync = true;
      _pendingQueueSync = false;
      if (_pendingDeferredChannelSyncAfterContacts &&
          (_activeTransport == MeshCoreTransportType.bluetooth ||
              _activeTransport == MeshCoreTransportType.usb ||
              _activeTransport == MeshCoreTransportType.tcp)) {
        // Channels FIRST, queue after (still strictly sequential — the
        // device can't serve two request protocols at once). The queue's
        // messages are slot-indexed; draining them before the channel
        // map loaded was the root of every unverified-window bug.
        // force: a reconnect must always re-verify the map.
        _pendingDeferredChannelSyncAfterContacts = false;
        _pendingInitialChannelSync = false;
        _pendingQueueSyncAfterChannelSync = true;
        unawaited(getChannels(force: true));
      } else {
        unawaited(syncQueuedMessages(force: true));
      }
    } else if (_pendingDeferredChannelSyncAfterContacts &&
        (_activeTransport == MeshCoreTransportType.bluetooth ||
            _activeTransport == MeshCoreTransportType.usb ||
            _activeTransport == MeshCoreTransportType.tcp)) {
      _pendingDeferredChannelSyncAfterContacts = false;
      _pendingInitialChannelSync = false;
      unawaited(getChannels());
    }
  }

  void _handleErrorFrame(Uint8List frame) {
    final errCode = frame.length > 1 ? frame[1] : -1;
    _appDebugLogService?.warn(
      'Firmware responded with error code: $errCode',
      tag: 'Protocol',
    );
    _errorStreamController.add(errCode);
    if (errCode == errCodeTableFull && contactTableFull && !_shareReplyPending) {
      _contactTableFullController.add(null);
    }
    if (errCode == errCodeBadState && _isLoadingContacts) {
      _downloadDoubt ??= 'the radio said it was busy';
    }

    _dropLostAcks();
    if (_takeRefusedSentClaim(frame)) return;
    if (_pendingGenericAckQueue.isEmpty) {
      return;
    }

    final failedAck = _pendingGenericAckQueue.removeAt(0);
    failedAck.complete(frame);
    final packet = failedAck.commandCode == cmdSendChannelData
        ? _channelPackets[failedAck.channelSendQueueId]
        : null;
    if (packet != null) {
      _failChannelPacket(packet, ChannelPacketsFailed(errorCode: errCode));
      return;
    }
    if (failedAck.commandCode != cmdSendChannelTxtMsg ||
        failedAck.channelSendQueueId == null) {
      return;
    }
    _pendingChannelSentQueue.remove(failedAck.channelSendQueueId);
  }

  void _handlePathUpdated(Uint8List frame) {
    // Frame format: [0]=code, [1-32]=pub_key
    if (frame.length >= 33) {
      final pubKey = Uint8List.fromList(frame.sublist(1, 33));
      final known = _contacts.any((c) => listEquals(c.publicKey, pubKey));

      if (known) {
        // Refresh just this specific contact instead of all contacts.
        // This avoids race conditions with _preserveContactsOnRefresh flag
        // that can occur when using refreshContactsSinceLastmod(). The
        // reply is the route the firmware just learned — Pathfinder's one
        // true source of firmware proof.
        final key = pubKeyToHex(pubKey);
        _routesLearned[key] = (_routesLearned[key] ?? 0) + 1;
        final refresh =
            _fetchContactSnapshotFromDevice(pubKey).then((snapshot) {
          if (snapshot != null) onFirmwarePathLearned?.call(snapshot);
        });
        _routeRefreshes[key] = refresh;
        unawaited(refresh.whenComplete(() {
          if (_routeRefreshes[key] == refresh) _routeRefreshes.remove(key);
        }));
      }
    }
  }

  void _handleSelfInfo(Uint8List frame) {
    // SELF_INFO format:
    // [0] = RESP_CODE_SELF_INFO
    // [1] = ADV_TYPE
    // [2] = tx_power_dbm
    // [3] = MAX_LORA_TX_POWER
    // [4-35] = pub_key (32 bytes)
    // [36-39] = lat (int32 LE)
    // [40-43] = lon (int32 LE)
    // [44] = multi_acks
    // [45] = advert_loc_policy
    // [46] = telemetry modes
    // [47] = manual_add_contacts
    // [48-51] = freq (uint32 LE, in kHz)
    // [52-55] = bw (uint32 LE, in Hz)
    // [56] = sf
    // [57] = cr
    // [58+] = node_name
    final wasAwaitingSelfInfo = _awaitingSelfInfo;
    final wasPositionLive = _selfPositionLive;
    final reader = BufferReader(frame);
    try {
      reader.skipBytes(2);
      _currentTxPower = reader.readInt8();
      _maxTxPower = reader.readInt8();
      final selfKey = reader.readBytes(pubKeySize);
      // The key and what was answered with it are this radio's: kept over a
      // dropped link, not for another radio. Dropped while the other
      // radio's key is still in place: what waited was opened with it.
      if (_selfPublicKey != null && !listEquals(_selfPublicKey, selfKey)) {
        _storeOpenedWaiting();
      }
      final opener = _passingCopyOpener;
      if (opener != null && !listEquals(opener.selfKey, selfKey)) {
        _forgetRadioKey();
      }
      _selfPublicKey = selfKey;
      _selfInfoThisLink = true;
      // Opened by an earlier run and not yet stored: held again here. One
      // still held over a dropped link is in memory already.
      if (_openedWaiting.isEmpty) _restoreOpenedWaiting();
      _forgetNearbyOfOtherRadio(pubKeyToHex(_selfPublicKey!));
      // My tries are this radio's: kept over a dropped link, not for
      // another radio.
      if (_myTriesRadio != selfPublicKeyHex) {
        _myTries.clear();
        _myTriesRadio = selfPublicKeyHex;
      }
      _selfLatitude = reader.readInt32LE() / 1000000.0;
      _selfLongitude = reader.readInt32LE() / 1000000.0;
      if (_selfGpsCheckKey != selfPublicKeyHex) {
        _selfGpsCheckKey = selfPublicKeyHex;
        _selfGpsCheck = GpsReadingCheck();
      } else if (_selfGpsCheck.refused > 0) {
        // The position here is the refused one, or may be.
        final taken = _selfGpsCheck.taken;
        _selfLatitude = taken?.latitude;
        _selfLongitude = taken?.longitude;
      }
      _selfPositionLive = false;
      _multiAcks = reader.readByte();
      // The radio sends both ACKs itself (a write of one lost with a link,
      // or another app set it): the app sends none until _applyAckMode has
      // set it to one again.
      if (_multiAcks != 0) _appSendsSecondAck = false;
      _advertLocPolicy = reader.readByte();
      // Firmware packs (env << 4) | (loc << 2) | base
      final telemetryFlag = reader.readByte();
      _telemetryModeBase = telemetryFlag & 0x03;
      _telemetryModeLoc = telemetryFlag >> 2 & 0x03;
      _telemetryModeEnv = telemetryFlag >> 4 & 0x03;

      _manualAddRaw = reader.readByte();
      _manualAddContacts = _manualAddRaw & 0x01 == 0x00;

      _currentFreqHz = reader.readUInt32LE();
      _currentBwHz = reader.readUInt32LE();
      _currentSf = reader.readByte();
      _currentCr = reader.readByte();

      _selfName = reader.readCString();
    } catch (e) {
      _appDebugLogService?.error(
        'Error parsing SELF_INFO frame: $e',
        tag: 'Connector',
      );
    }
    final selfName = _selfName?.trim();
    if (_activeTransport == MeshCoreTransportType.usb &&
        selfName != null &&
        selfName.isNotEmpty) {
      _usbManager.updateConnectedLabel(selfName);
    }
    if (_activeTransport == MeshCoreTransportType.bluetooth &&
        selfName != null &&
        selfName.isNotEmpty &&
        selfName != _lastDeviceDisplayName) {
      // The radio's own name is authoritative; adopt it as the remembered name
      // so the next launch's auto-connect banner doesn't show a pre-rename one.
      _deviceDisplayName = selfName;
      _lastDeviceDisplayName = selfName;
      unawaited(_persistLastBleDevice());
    }
    _noteCompanion(selfName ?? '');

    // CMD_APP_START stops the radio's contact stream, and END_OF_CONTACTS only
    // comes from that stream. Replies arrive in order, so a SELF_INFO after
    // CONTACTS_START means the stream is over. Left set, the flag stops the
    // download below from asking again and parks the message queue behind it
    // for the rest of the connection.
    final streamStopped = _isLoadingContacts && _contactStreamStarted;
    if (streamStopped) {
      _unconfirmedContactKeys = null;
      _isLoadingContacts = false;
      _preserveContactsOnRefresh = false;
      _contactSyncStopwatch = null;
    }
    // readRadioSettings only wants the values above. A contact download from
    // here would clear the list, and a DM from a sender not yet back in it is
    // dropped for good.
    final settingsOnly =
        _unansweredSettingsReads > 0 &&
        !wasAwaitingSelfInfo &&
        !streamStopped &&
        _lastLoadedNodeKey == selfPublicKeyHex;
    if (_unansweredSettingsReads > 0) _unansweredSettingsReads--;
    if (settingsOnly) {
      // The radio has not restarted, so a position that was live still is,
      // and its freshness goes on as it was.
      _selfPositionLive = wasPositionLive;
      notifyListeners();
      return;
    }
    _forgetSelfGpsChanges();

    // Armed for the radio before: it must not fire into this radio's scope.
    // For this radio it is saved now, before the list reloads from the cache.
    if (_lastLoadedNodeKey != selfPublicKeyHex) {
      _contactPersistTimer?.cancel();
      _contactPersistTimer = null;
    } else {
      _flushContactPersist();
    }

    //set all the stores' public key so they can load the correct data
    _channelMessageStore.setPublicKeyHex = selfPublicKeyHex;
    _messageStore.setPublicKeyHex = selfPublicKeyHex;
    _channelOrderStore.setPublicKeyHex = selfPublicKeyHex;
    _channelSettingsStore.setPublicKeyHex = selfPublicKeyHex;
    _contactSettingsStore.setPublicKeyHex = selfPublicKeyHex;
    _contactStore.setPublicKeyHex = selfPublicKeyHex;
    // Connecting to a DIFFERENT node: none of the previous node's channel
    // state may survive, or its messages merge into this node's stores
    // (shared-PSK channels like Public are the everyday trigger).
    if (_lastLoadedNodeKey != null && _lastLoadedNodeKey != selfPublicKeyHex) {
      _contacts.clear();
      _discoveredContacts.clear();
      _channels.clear();
      _cachedChannels = [];
      _pendingUntrackedChannelMessages.clear();
      _heldDatagrams.clear();
      _queriedUntrackedChannels.clear();
      _slotsToRequery.clear();
      _processedChannelReactions.clear();
      _newestAdvertSecs.clear();
      _inboundPathSecs.clear();
      _channelSmazEnabled.clear();
      // Orphan caches point at rows in the previous node's stores.
      _channelOrphanRows.clear();
      _channelOrphansScanned.clear();
      _contactOrphanRows.clear();
      _contactOrphansScanned.clear();
      // The other node's latest-map must not serve as this node's causality
      // floor while the scoped subscription re-emits.
      _channelLatestByIdKey = const {};
      _drainFloorByIdKey.clear();
    }
    _lastLoadedNodeKey = selfPublicKeyHex;
    unawaited(_failPendingSendsFromEarlierRuns());

    _channelStore.setPublicKeyHex = selfPublicKeyHex;
    _resubscribeChannelUnreadWatch();

    // Now that we have self info, we can load all the persisted data for this node
    _loadChannelOrder();
    // Awaited by the contact kick-off below: un-awaited, this clear-and-refill
    // raced the first CONTACT frames of the download it precedes.
    final cacheLoaded = loadContactCache();
    // Settings and messages are keyed by channel identity, so the cached
    // channel list must be in place first.
    loadCachedChannels().then((_) async {
      await loadChannelSettings();
    });
    _loadDiscoveredContactCache(cacheLoaded);

    _awaitingSelfInfo = false;
    _selfInfoRetryTimer?.cancel();
    _selfInfoRetryTimer = null;
    notifyListeners();

    if (PlatformInfo.isWeb &&
        _activeTransport == MeshCoreTransportType.bluetooth &&
        !wasAwaitingSelfInfo) {
      return;
    }

    // Auto-fetch contacts after getting self info. On web BLE, defer this
    // until after channel 0 so startup writes stay serialized.
    if (PlatformInfo.isWeb &&
        _activeTransport == MeshCoreTransportType.bluetooth) {
      _pendingInitialContactsSync = true;
    } else if (_activeTransport == MeshCoreTransportType.usb ||
        _activeTransport == MeshCoreTransportType.tcp) {
      _pendingDeferredChannelSyncAfterContacts = true;
      unawaited(cacheLoaded.then((_) => _keyThenContacts()));
    } else {
      unawaited(cacheLoaded.then((_) => _keyThenContacts()));
    }
    if (_shouldGateInitialChannelSync &&
        _activeTransport != MeshCoreTransportType.usb &&
        _activeTransport != MeshCoreTransportType.tcp) {
      _maybeStartInitialChannelSync();
    }
  }

  void _handleDeviceInfo(Uint8List frame) {
    if (frame.length < 4) return;
    // Every transport sends DEVICE_QUERY. Setting this only under the
    // channel-sync gate left native BLE with _initialSyncComplete never
    // true, so every later queue drain and refetch painted a sync banner.
    _hasReceivedDeviceInfo = true;
    _firmwareVerCode = frame[1];
    if (frame.length >= 8) {
      _blePin = ByteData.sublistView(frame, 4, 8).getUint32(0, Endian.little);
    }

    if (frame.length >= 80) {
      final chars = <int>[];
      for (int i = 60; i < 80; i++) {
        if (frame[i] == 0) break;
        chars.add(frame[i]);
      }
      _firmwareVersion = String.fromCharCodes(chars);
    }

    // Parse client_repeat from firmware v9+ (byte 80)
    if (frame.length >= 81) {
      _clientRepeat = frame[80] != 0;
    }
    // Path hash mode v10+ (byte 81): width = mode + 1 byte(s) per hop
    if (frame.length >= 82) {
      final mode = (frame[81] & 0xFF).clamp(0, 2);
      _pathHashByteWidth = mode + 1;
      debugPrint("MeshCore INFO: Device info parsed, frame.length=${frame.length}, byte 81=${frame[81]}, pathHashByteWidth set to $_pathHashByteWidth");
    } else {
      _pathHashByteWidth = 1;
      debugPrint("MeshCore INFO: Device info parsed, frame.length=${frame.length} (< 82), pathHashByteWidth forced to 1");
    }

    // Firmware reports MAX_CONTACTS / 2 for v3+ device info.
    final reportedContacts = frame[2];
    final reportedChannels = frame[3];
    final nextMaxContacts = reportedContacts > 0
        ? reportedContacts * 2
        : _maxContacts;
    final nextMaxChannels = reportedChannels > 0
        ? reportedChannels
        : _maxChannels;
    final previousMaxChannels = _maxChannels;
    if (nextMaxContacts != _maxContacts || nextMaxChannels != _maxChannels) {
      _maxContacts = nextMaxContacts;
      _maxChannels = nextMaxChannels;
      if (nextMaxChannels > previousMaxChannels) {
        unawaited(loadChannelSettings(maxChannels: nextMaxChannels));
        if (isConnected &&
            _selfPublicKey != null &&
            (!_shouldGateInitialChannelSync || !_pendingInitialChannelSync)) {
          unawaited(getChannels(maxChannels: nextMaxChannels));
        }
      }
    }
    notifyListeners();
    if (_shouldGateInitialChannelSync) {
      _maybeStartInitialChannelSync();
    }
  }

  void _maybeStartInitialChannelSync() {
    if (!_pendingInitialChannelSync || !isConnected) {
      return;
    }
    if (_selfPublicKey == null || !_hasReceivedDeviceInfo) {
      return;
    }

    _pendingInitialChannelSync = false;
    unawaited(getChannels(maxChannels: _maxChannels));
  }

  void _handleNoMoreMessages() {
    debugPrint('[QueueSync] No more messages, sync complete');
    _queueSyncTimeout?.cancel();
    if (_queueDrainGiveUps > 0) {
      appLogger.info(
        'Queue drain reached the end; no more retries',
        tag: 'Connector',
      );
    }
    _stopQueueDrainRetries();
    _completedFirstQueueDrain = true;
    _readingQueueLeftovers = false;
    _storeOpenedWaiting();
    // The drain is over; the next one snapshots fresh floors.
    _drainFloorByIdKey.clear();
    _isSyncingQueuedMessages = false;
    notifyListeners();
    _queuedMessageSyncInFlight = false;
    _queueSyncRetries = 0;
    if (_pendingChannelSyncAfterQueueSync) {
      _pendingChannelSyncAfterQueueSync = false;
      unawaited(getChannels());
    }
  }

  /// Frame 27: `[27][snr×4][0][0][slot][path_len][type lo][type hi]
  /// [length][payload]`.
  void _handleChannelDatagram(Uint8List frame) {
    if (frame.length < 9 || frame.length < 9 + frame[8]) return;
    final datagram = (
      slot: frame[4],
      dataType: frame[6] | frame[7] << 8,
      payload: Uint8List.fromList(frame.sublist(9, 9 + frame[8])),
      receivedAt: DateTime.now(),
      fromBacklog: _isSyncingQueuedMessages && !_completedFirstQueueDrain,
      pathLen: frame[5],
    );
    // Held while a pass reads the channels again too: the list it empties
    // as it goes would match none of a photo's or voice note's packets.
    if (_channelsVerified && !_isSyncingChannels) {
      _emitDatagram(datagram);
    } else {
      // The radio's queue holds at most 256.
      if (_heldDatagrams.length >= 256) _heldDatagrams.removeAt(0);
      _heldDatagrams.add(datagram);
    }
  }

  void _emitDatagram(_HeldDatagram d) {
    for (final channel in _channels) {
      if (channel.index != d.slot) continue;
      _channelDatagramsController.add(
        ChannelDatagram(
          channel: channel,
          dataType: d.dataType,
          payload: d.payload,
          receivedAt: d.receivedAt,
          fromBacklog: d.fromBacklog,
          pathLen: d.pathLen,
        ),
      );
      return;
    }
  }

  /// Floods [payload] to [channel] as a datagram of [dataType]. True once
  /// the radio took it; nothing says whether anyone heard it.
  Future<bool> sendChannelData(
    Channel channel,
    int dataType,
    Uint8List payload,
  ) async {
    if (!isConnected || !_channelsVerified || !supportsChannelData) {
      return false;
    }
    final live = _liveChannelByIdKey(channel.idKey);
    if (live == null) return false;
    final frame = buildSendChannelDataFrame(live.index, dataType, payload);
    _straightOut[frame] = true;
    return _sendAndWaitForAck(frame, expectsGenericAck: true);
  }

  /// Groups of [sendChannelPackets] go one after the other.
  Future<void> _packetGroups = Future<void>.value();

  /// The packets of [sendChannelPackets] groups going or listened for, by
  /// their send id.
  final Map<String, _ChannelPacket> _channelPackets = {};

  /// The [sendChannelPackets] groups going or waiting their turn, by id.
  final Map<String, _ChannelPacketGroup> _packetGroupsById = {};

  /// Sends [packets], datagrams of [dataType] on [channel], one at a time, in
  /// their turn after any group still going. Each follows a channel text's
  /// rules before the next goes: it waits [channelRepeatWait] for a repeat.
  /// No repeater passed it on and no observer heard it: again, within the
  /// channel retries. Only one repeater (or car repeaters): once more, where
  /// observers hear this radio lately. Two or more, or an observer heard it:
  /// done. Texts sent meanwhile go between them.
  ///
  /// Each packet goes as [again] of it and how many times it went before, 0
  /// the first time, made just before it goes: the receivers' format makes a
  /// packet sent again a new packet on the air. Null: no copy would be new,
  /// so it goes no more and is done with. A packet goes again only
  /// within [againWithin] of the group's first packet, or until [againUntil]
  /// for a group whose receivers' clock started before it (answers to Ask
  /// for the rest, which may wait their turn behind other groups), while
  /// the receivers still keep the rest. A copy a repeater passes on is one [same] as the
  /// packet sent. [gap]: the least time from one packet to the next.
  /// [zeroHop]: to the radios in range only; nothing waits or goes again.
  /// [groupId] names the group, and packet n's send id is `groupId/n`, n
  /// from 1, as the observer server is asked about it.
  ///
  /// [onPacket] says what each packet does; [onCopy] hands over every copy a
  /// repeater passed on, with its path, until a message's repeat wait after
  /// the last packet is done with, when the returned future completes. It
  /// throws [ChannelPacketsFailed] when the radio didn't take a packet: the
  /// rest don't go.
  ///
  /// With [once], each packet goes once and is done with when the radio has
  /// it: no wait for a repeat, nothing sent again, observers not asked. With
  /// [ahead], the group goes at once, as a text does, not after the groups
  /// still going. [stopChannelPackets] stops it: it throws
  /// [ChannelPacketsStopped].
  Future<void> sendChannelPackets({
    required Channel channel,
    required String groupId,
    required int dataType,
    required List<Uint8List> packets,
    Uint8List? Function(Uint8List packet, int sendsBefore)? again,
    bool Function(Uint8List copy, Uint8List sent)? same,
    Duration gap = Duration.zero,
    bool zeroHop = false,
    bool once = false,
    bool ahead = false,
    Duration? againWithin,
    DateTime? againUntil,
    void Function(int index, ChannelPacketStep step)? onPacket,
    void Function(int index, Uint8List path, int pathHashSize)? onCopy,
  }) {
    final group = _ChannelPacketGroup(
      id: groupId,
      idKey: channel.idKey,
      dataType: dataType,
      again: again ?? (packet, _) => packet,
      same: same ?? listEquals,
      zeroHop: zeroHop,
      once: once,
      againWithin: againWithin,
      againUntil: againUntil,
      onPacket: onPacket,
      onCopy: onCopy,
    );
    _packetGroupsById[groupId] = group;
    final job = ahead
        ? _sendPacketGroup(group, packets, gap)
        : _packetGroups.then((_) => _sendPacketGroup(group, packets, gap));
    if (!ahead) _packetGroups = job.then((_) {}, onError: (Object _) {});
    return job.whenComplete(() {
      if (_packetGroupsById[groupId] == group) _packetGroupsById.remove(groupId);
    });
  }

  /// Groups the user stopped ([stopChannelPackets]), the latest last: an
  /// observer's word that one of their packets was heard leaves their row
  /// not sent ([confirmChannelSendHeard]).
  final Set<String> _stoppedGroups = <String>{};

  /// Stops [sendChannelPackets] group [groupId], going or waiting its turn:
  /// the packet going is done with, and no more go. False when no such group
  /// is going.
  bool stopChannelPackets(String groupId) {
    final group = _packetGroupsById.remove(groupId);
    if (group == null || group.stopped.isCompleted) return false;
    group.stopped.complete();
    _stoppedGroups.remove(groupId);
    _stoppedGroups.add(groupId);
    while (_stoppedGroups.length > 100) {
      _stoppedGroups.remove(_stoppedGroups.first);
    }
    for (final packet in [..._channelPackets.values]) {
      if (packet.group != group) continue;
      _channelMessageTimers.remove(packet.id)?.cancel();
      _channelRepeatTimers.remove(packet.id)?.cancel();
      _repeatersHeard.remove(packet.id);
      packet.settle();
    }
    return true;
  }

  Future<void> _sendPacketGroup(
    _ChannelPacketGroup group,
    List<Uint8List> blobs,
    Duration gap,
  ) async {
    final packets = <_ChannelPacket>[];
    try {
      final stopped = group.stopped.future;
      DateTime? last;
      for (var i = 0; i < blobs.length; i++) {
        final wait = last?.add(gap).difference(DateTime.now());
        if (wait != null && wait > Duration.zero) {
          await Future.any([Future<void>.delayed(wait), stopped]);
        }
        if (group.stopped.isCompleted) throw const ChannelPacketsStopped();
        final packet = _ChannelPacket(group, i, blobs[i]);
        _channelPackets[packet.id] = packet;
        _channelMessageRetries[packet.id] = 0;
        packets.add(packet);
        await _sendChannelPacket(packet);
        await packet.done.future;
        if (group.stopped.isCompleted) throw const ChannelPacketsStopped();
        final failure = packet.failure;
        if (failure != null) throw failure;
        last = packet.lastHandedOver;
        group.onPacket?.call(i, ChannelPacketStep.done);
      }
      // Copies can still come back, as a text's echo can.
      if (!group.zeroHop && !group.once) {
        await Future.any([Future<void>.delayed(channelRepeatWait), stopped]);
      }
    } finally {
      for (final packet in packets) {
        _channelPackets.remove(packet.id);
        _channelMessageRetries.remove(packet.id);
        _channelMessageTimers.remove(packet.id)?.cancel();
        _channelRepeatTimers.remove(packet.id)?.cancel();
        _repeatersHeard.remove(packet.id);
      }
    }
  }

  /// Hands [packet] to the radio, first or again, as a text is: it waits
  /// for the radio to go quiet, and for the radio's OK
  /// ([_handleChannelMessageTimeout]). With [oneMore] it is the one more send
  /// after one repeater, done with once the radio has it.
  Future<void> _sendChannelPacket(
    _ChannelPacket packet, {
    bool oneMore = false,
  }) async {
    final group = packet.group;
    final live = _liveChannelByIdKey(group.idKey);
    if (!isConnected ||
        live == null ||
        !_channelsVerified ||
        _isSyncingChannels) {
      _failChannelPacket(packet, ChannelPacketsFailed(connected: isConnected));
      return;
    }
    packet.oneMore = oneMore;
    // The radio's OK is due 30 s after the packet is handed over, not from
    // when it began to wait for its turn on the air (QUICKFIX, 2026-12-18).
    // The timer is there meanwhile too: a link that drops clears it.
    void wait(Duration d) {
      _channelMessageTimers[packet.id]?.cancel();
      _channelMessageTimers[packet.id] =
          Timer(d, () => _handleChannelMessageTimeout(live.index, packet.id));
    }

    if (!oneMore) wait(const Duration(minutes: 5));
    final airTurn = await _airTurn(
        Air.bulk, _channelPacketBytes(3 + packet.blob.length));
    // Heard, or the link dropped, during the wait: it doesn't go again.
    if (packet.done.isCompleted ||
        (!oneMore && !_channelMessageTimers.containsKey(packet.id))) {
      _dropTurn(airTurn);
      return;
    }
    final sendsBefore = packet.sends;
    final blob = group.again(packet.blob, sendsBefore);
    if (blob == null) {
      _dropTurn(airTurn);
      _channelMessageTimers.remove(packet.id)?.cancel();
      packet.settle();
      return;
    }
    if (!oneMore) {
      wait(const Duration(seconds: 30));
    } else {
      // Done with once the radio takes it, and all the same should its OK
      // be lost.
      _channelMessageTimers[packet.id]?.cancel();
      _channelMessageTimers[packet.id] = Timer(const Duration(seconds: 30), () {
        _channelMessageTimers.remove(packet.id);
        packet.settle();
      });
    }
    packet.sends++;
    packet.sent.add(blob);
    packet.lastHandedOver = DateTime.now();
    group.startedAt ??= packet.lastHandedOver;
    group.onPacket?.call(
      packet.index,
      sendsBefore == 0 ? ChannelPacketStep.sending : ChannelPacketStep.again,
    );
    if (!group.zeroHop && !group.once && !_isNearbyOnly(live.idKey)) {
      final region = regionService?.regionOf(live.idKey);
      onChannelPacketSent?.call((
        id: packet.id,
        groupId: group.id,
        index: packet.index,
        channelKey: live.psk,
        dataType: group.dataType,
        blob: blob,
        region: RegionHelper.isRegionName(region) ? region : null,
      ));
    }
    try {
      await sendFrame(
        buildSendChannelDataFrame(
          live.index,
          group.dataType,
          blob,
          zeroHop: group.zeroHop,
        ),
        channelSendQueueId: packet.id,
        expectsGenericAck: true,
      );
      _dropTurn(airTurn);
    } catch (_) {
      _failChannelPacket(packet, ChannelPacketsFailed(connected: isConnected));
    }
  }

  /// The radio took packet [id] of a [sendChannelPackets] group: it waits
  /// for a repeat, as a text does once the radio has it. Zero hop, or the
  /// one more send after one repeater, it is done with.
  void _channelPacketTaken(String id) {
    final packet = _channelPackets[id];
    if (packet == null) return;
    _channelMessageTimers.remove(id)?.cancel();
    final live = _liveChannelByIdKey(packet.group.idKey);
    if (packet.oneMore ||
        packet.group.zeroHop ||
        packet.group.once ||
        live == null ||
        _isNearbyOnly(live.idKey)) {
      packet.settle();
      return;
    }
    _startWaitForRepeatTimer(live.index, id);
  }

  /// My channel send [messageId] can't go: failed now, not when its timer
  /// runs out.
  void _failChannelSendNow(String messageId) {
    final packet = _channelPackets[messageId];
    if (packet != null) {
      _failChannelPacket(packet, ChannelPacketsFailed(connected: isConnected));
      return;
    }
    _channelMessageTimers.remove(messageId)?.cancel();
    _pendingChannelSentQueue.remove(messageId);
    _failPendingChannelSends([messageId]);
  }

  void _failChannelPacket(_ChannelPacket packet, ChannelPacketsFailed why) {
    _channelMessageTimers.remove(packet.id)?.cancel();
    _channelRepeatTimers.remove(packet.id)?.cancel();
    _repeatersHeard.remove(packet.id);
    packet.failure ??= why;
    packet.settle();
  }

  void _handleQueuedMessageReceived() {
    if (!_isSyncingQueuedMessages) return;
    debugPrint('[QueueSync] Message received, requesting next');
    _queueSyncTimeout?.cancel(); // Cancel timeout - message arrived
    _queuedMessageSyncInFlight = false;
    _queueSyncRetries = 0; // Reset retry counter on successful message
    _queuedMessagesRead++;
    notifyListeners();
    unawaited(_requestNextQueuedMessage());
  }

  void _handleStatsFrame(Uint8List frame) {
    final stats = CompanionRadioStats.tryParse(frame);
    if (stats == null) return;
    final total = stats.txAirSecs + stats.rxAirSecs;
    if (total > _prevTotalAirSecs) {
      (_airtimeBumpStopwatch ??= Stopwatch()).reset();
      _airtimeBumpStopwatch!.start();
    }
    _prevTotalAirSecs = total;
    _latestRadioStats = stats;
    radioStatsNotifier.value = stats;
  }

  void _handleBatteryAndStorage(Uint8List frame) {
    // Frame format from C++:
    // [0] = RESP_CODE_BATT_AND_STORAGE
    // [1-2] = battery_mv (uint16 LE)
    // [3-6] = storage_used_kb (uint32 LE)
    // [7-10] = storage_total_kb (uint32 LE)
    try {
      final reader = BufferReader(frame);
      reader.skipBytes(1);
      _batteryMillivolts = reader.readUInt16LE();
      _storageUsedKb = reader.readUInt32LE();
      _storageTotalKb = reader.readUInt32LE();
      final volts = (_batteryMillivolts! / 1000.0).toStringAsFixed(2);
      _appDebugLogService?.info(
        'Pulled battery: $volts V ($_batteryMillivolts mV)',
        tag: 'Battery',
      );
      notifyListeners();
    } catch (e) {
      _appDebugLogService?.error(
        'Error parsing battery and storage frame: $e',
        tag: 'Connector',
      );
    }
  }

  void _checkManualAddContacts() async {
    // This bit clear means the radio auto-adds everything it hears. That is the
    // factory state, but also any radio whose owner never chose otherwise in
    // another app. Only a radio nobody has named is moved to the values the
    // health check recommends (lib/health/health_rules.dart); keep the two in
    // step, or a new user is flagged for our own defaults. A used radio keeps
    // what it does today, and the check offers the rest with a confirm.
    if (_manualAddContacts) {
      final fresh = hasFactoryName;
      _autoAddUsers = true;
      _autoAddRepeaters = !fresh;
      _autoAddRoomServers = !fresh;
      _autoAddSensors = !fresh;
      if (fresh) {
        _overwriteOldest = true;
        _multiAcks = 1;
      }
      await sendFrame(
        buildSetAutoAddConfigFrame(
          autoAddChat: _autoAddUsers,
          autoAddRepeater: _autoAddRepeaters,
          autoAddRoomServer: _autoAddRoomServers,
          autoAddSensor: _autoAddSensors,
          overwriteOldest: _overwriteOldest,
        ),
        expectsGenericAck: true,
      );
      await sendFrame(
        buildSetOtherParamsFrame(
          (_telemetryModeEnv << 4) |
              (_telemetryModeLoc << 2) |
              (_telemetryModeBase),
          _advertLocPolicy,
          _multiAcks,
        ),
        expectsGenericAck: true,
      );
      if (fresh && (_firmwareVerCode ?? 0) >= 10) {
        _pathHashByteWidth = 2;
        await setPathHashMode(1);
      }
      _manualAddContacts = false;
      _manualAddRaw = 1;
    }
  }

  /// Estimate single-packet airtime in ms from radio settings, or a fallback.
  int _estimateAirtimeMs(int messageBytes) {
    if (_currentFreqHz != null &&
        _currentBwHz != null &&
        _currentSf != null &&
        _currentCr != null) {
      final cr = _currentCr! <= 4 ? _currentCr! : _currentCr! - 4;
      return calculateLoRaAirtime(
        payloadBytes: messageBytes,
        spreadingFactor: _currentSf!,
        bandwidthHz: _currentBwHz!,
        codingRate: cr,
      );
    }
    return 50; // fallback: ~SF7/BW125 for 100 bytes
  }

  /// Companion firmware budget for a direct send; see TimeoutHelper.
  int _directTimeoutMs(int hops, int airtime) =>
      TimeoutHelper.sendLegMs(airtime, hops);

  /// Hops assumed for a flood to a contact whose distance is unknown.
  static const int defaultFloodHops = TimeoutHelper.defaultFloodHops;
  static const int _minFloodTimeoutMs = TimeoutHelper.minFloodMs;
  static const int _maxTimeoutMs = TimeoutHelper.maxMs;

  /// Best known distance to [contact] in hops: what Pathfinder saw last
  /// (the route their PATH reply named, the hops their last flood took),
  /// else the firmware's route, else how far the contact's last advert
  /// travelled, else null. Sizes the wait for a flood's ACK: the default
  /// 8 hops waited ~50–60 s while every ACK on the 2026-10-17 drive came
  /// back in 15 s or less.
  int? estimatedHopsTo(Contact contact) =>
      graphDistanceTo?.call(contact) ??
      (contact.pathLength >= 0 ? contact.pathLength : contact.inboundHopCount);

  /// Timeout for one send attempt.
  ///
  /// Direct sends use the firmware's own formula. A flood needs a distance:
  /// the firmware's flood formula (500 + 16 × airtime) has no hop term, so on
  /// a multi-hop mesh it expires long before the reply can return. The reply
  /// to a flood is itself a flood and every repeater adds a random delay, so
  /// the direct budget over the estimated distance is doubled.
  int calculateTimeout({
    required int pathLength,
    int messageBytes = 100,
    Contact? contact,
  }) {
    final airtime = _estimateAirtimeMs(messageBytes);
    if (pathLength >= 0) {
      return _directTimeoutMs(pathLength, airtime).clamp(0, _maxTimeoutMs);
    }
    final hops =
        (contact == null ? null : estimatedHopsTo(contact)) ?? defaultFloodHops;
    return (_directTimeoutMs(hops, airtime) * 2).clamp(
      _minFloodTimeoutMs,
      _maxTimeoutMs,
    );
  }

  /// Realistic round-trip budget for a ONE-SHOT request (no retry ladder
  /// behind it): out legs + the repeater's reply delay + return legs + one
  /// CAD stall. Floods double it, since the reply is itself a flood and
  /// every repeater adds a random delay.
  int calculateRoundTripTimeout({
    required int pathLength,
    int messageBytes = 100,
    Contact? contact,
  }) {
    final airtime = _estimateAirtimeMs(messageBytes);
    if (pathLength >= 0) {
      return TimeoutHelper.roundTripMs(airtime, pathLength)
          .clamp(0, _maxTimeoutMs);
    }
    final hops =
        (contact == null ? null : estimatedHopsTo(contact)) ?? defaultFloodHops;
    return (TimeoutHelper.roundTripMs(airtime, hops) * 2).clamp(
      _minFloodTimeoutMs,
      _maxTimeoutMs,
    );
  }

  void _handleContact(Uint8List frame, {bool isContact = true}) {
    final contactTmp = Contact.fromFrame(frame);
    if (contactTmp != null) {
      if (isContact) {
        _loadedContactsCount++;
        _unconfirmedContactKeys?.remove(contactTmp.publicKeyHex);
        if (_isLoadingContacts) {
          _downloadedContactKeys.add(contactTmp.publicKeyHex);
          _watchContactDownload();
        }
      }
      if (listEquals(contactTmp.publicKey, _selfPublicKey)) {
        appLogger.info(
          'Ignoring contact with self public key: ${contactTmp.name}',
          tag: 'Connector',
        );
        removeContact(contactTmp);
        return;
      }
      // The shared copy, as the radio passes it on with its clock as lastmod.
      if (!isContact &&
          _lastSharedAdvert?.key == contactTmp.publicKeyHex &&
          _lastSharedAdvert?.secs == contactTmp.lastAdvertSecs) {
        return;
      }
      final contact = getFromDiscovered(contactTmp);
      if (!isContact) {
        // The radio says it did not save this node (firmware onDiscoveredContact:
        // a node it holds gets key-only ADVERT). If the list says otherwise, the
        // radio overwrote it while no app was connected.
        _moveSavedToDiscovered(contact.publicKeyHex);
        _handleDiscovery(contact, contact.rawPacket ?? frame, noNotify: true);
        notifyListeners();
        return;
      }
      _fetchAfterDownload.remove(contact.publicKeyHex);
      final sharedCopy = _sharedCopyKeys.remove(contact.publicKeyHex);
      final heardRow = _discoveredContacts
          .where((c) => c.publicKeyHex == contact.publicKeyHex)
          .firstOrNull;

      // Check if this is a new contact
      final isNewContact = !_knownContactKeys.contains(contact.publicKeyHex);
      final existingIndex = _contacts.indexWhere(
        (c) => c.publicKeyHex == contact.publicKeyHex,
      );

      if (existingIndex >= 0) {
        final existing = _contacts[existingIndex];
        // A lastmod this app caused says nothing about hearing the contact. An
        // older one is a frame sent before the write, or a write that did not
        // land; anything the radio hears after a write is newer than it.
        final appStamp = existing.appLastmodSecs;
        final notHeard = sharedCopy ||
            (appStamp != null &&
                contact.radioLastmodSecs != null &&
                contact.radioLastmodSecs! <= appStamp);
        // The frame's lastMessageAt is its lastmod too.
        final mergedLastMessageAt =
            notHeard || existing.lastMessageAt.isAfter(contact.lastMessageAt)
            ? existing.lastMessageAt
            : contact.lastMessageAt;

        // Preserve user-selected path settings and previously known GPS when
        // refreshed frames omit coordinates (lat/lon encoded as 0,0).
        _contacts[existingIndex] = contact.copyWith(
          // An older advert heard now is seen now by our clock; the radio's
          // lastmod doesn't move for it.
          lastSeen:
              notHeard ||
                  (existing.clockCorrected &&
                      existing.lastSeen.isAfter(contact.lastSeen))
              ? existing.lastSeen
              : null,
          appLastmodSecs:
              sharedCopy ? contact.radioLastmodSecs : existing.appLastmodSecs,
          lastMessageAt: mergedLastMessageAt,
          pathOverride: existing.pathOverride, // Preserve user's path choice
          pathOverrideBytes: existing.pathOverrideBytes,
          pathOverrideHashSize: existing.pathOverrideHashSize,
          latitude: contact.latitude ?? existing.latitude,
          longitude: contact.longitude ?? existing.longitude,
          // Device DB rows can be legitimately old, so skew is only assessed
          // on live adverts; carry the last assessment through syncs.
          clockCorrected: existing.clockCorrected,
        );
      } else {
        _contacts.add(
          sharedCopy
              ? contact.copyWith(
                  lastSeen: heardRow?.lastSeen,
                  lastMessageAt: heardRow?.lastSeen,
                  appLastmodSecs: contact.radioLastmodSecs,
                )
              : contact,
        );
        appLogger.info(
          'Added new contact ${contact.name}: pathLen=${contact.pathLength}',
          tag: 'Connector',
        );
      }
      _knownContactKeys.add(contact.publicKeyHex);
      // Fetched on its own, a saved contact's row goes active here, or
      // allContacts lists it twice. A download does them all at its end.
      if (!_isLoadingContacts) {
        final row = _discoveredContacts.indexWhere(
          (c) => c.publicKeyHex == contact.publicKeyHex,
        );
        if (row >= 0 && !_discoveredContacts[row].isActive) {
          _discoveredContacts[row] = _discoveredContacts[row].copyWith(
            isActive: true,
          );
        }
      }
      _loadMessagesForContact(contact.publicKeyHex);

      notifyListeners();

      // Show notification for new contact (advertisement). Its heard row
      // already gave one if it has a row.
      if (isNewContact && heardRow == null && _appSettingsService != null) {
        final settings = _appSettingsService!.settings;
        if (settings.notificationsEnabled && settings.notifyOnNewAdvert) {
          _notificationService.showAdvertNotification(
            contactName: contact.name,
            contactType: contact.typeLabel,
            contactId: contact.publicKeyHex,
          );
        }
      }

      if (!_isLoadingContacts) {
        _persistContactsSoon();
        _replayHeldContactMessages();
      }
    }
  }

  void _handleContactAdvert(Contact contact) {
    if (listEquals(contact.publicKey, _selfPublicKey)) {
      return;
    }

    if (contact.type == advTypeRepeater) {
    }
    // Check if this is a new contact
    final isNewContact = !_knownContactKeys.contains(contact.publicKeyHex);
    final existingIndex = _contacts.indexWhere(
      (c) => c.publicKeyHex == contact.publicKeyHex,
    );

    if (existingIndex >= 0) {
      final existing = _contacts[existingIndex];
      final mergedLastMessageAt =
          existing.lastMessageAt.isAfter(contact.lastMessageAt)
          ? existing.lastMessageAt
          : contact.lastMessageAt;

      // CRITICAL: Preserve user's path override when contact is refreshed from device
      _contacts[existingIndex] = contact.copyWith(
        lastMessageAt: mergedLastMessageAt,
        pathOverride: existing.pathOverride, // Preserve user's path choice
        pathOverrideBytes: existing.pathOverrideBytes,
        pathOverrideHashSize: existing.pathOverrideHashSize,
        inboundPath: contact.inboundHopCount == null
            ? existing.inboundPath
            : contact.inboundPath,
        inboundHopCount: contact.inboundHopCount ?? existing.inboundHopCount,
        inboundPathHashSize:
            contact.inboundPathHashSize ?? existing.inboundPathHashSize,
      );
    } else {
      _contacts.add(contact);
      appLogger.info(
        'Added new contact ${contact.name}: pathLen=${contact.pathLength}',
        tag: 'Connector',
      );
    }
    _knownContactKeys.add(contact.publicKeyHex);
    _unconfirmedContactKeys?.remove(contact.publicKeyHex);
    _loadMessagesForContact(contact.publicKeyHex);

    notifyListeners();

    // Show notification for new contact (advertisement)
    if (isNewContact && _appSettingsService != null) {
      final settings = _appSettingsService!.settings;
      if (settings.notificationsEnabled && settings.notifyOnNewAdvert) {
        _notificationService.showAdvertNotification(
          contactName: contact.name,
          contactType: contact.typeLabel,
          contactId: contact.publicKeyHex,
        );
      }
    }

    if (!_isLoadingContacts) {
      _persistContactsSoon();
    }
  }

  /// A busy mesh brings many adverts a minute, and each save rewrites the whole
  /// contact table.
  void _persistContactsSoon() {
    _contactPersistTimer ??= Timer(const Duration(seconds: 10), () {
      _contactPersistTimer = null;
      unawaited(_persistContacts());
    });
  }

  void _flushContactPersist() {
    if (_contactPersistTimer == null) return;
    _contactPersistTimer!.cancel();
    _contactPersistTimer = null;
    unawaited(_persistContacts());
  }

  Future<void> _persistContacts() async {
    // A copy: the store reads it after an await, and a disconnect can empty the
    // list right after this call.
    await _contactStore.saveContacts(List.of(_contacts));
  }

  // Discovered contacts have no radio backstop, so the store is append-only
  // per key: upserts and targeted removes, never a whole-list rewrite. A
  // stale or still-loading in-memory list can therefore never erase rows.

  int _latestContactLastmod() {
    if (_contacts.isEmpty) return 0;
    var latest = 0;
    for (final contact in _contacts) {
      final seconds = contact.lastSeen.millisecondsSinceEpoch ~/ 1000;
      if (seconds > latest) {
        latest = seconds;
      }
    }
    return latest;
  }

  bool _setContactLastMessageAt(int index, DateTime timestamp) {
    final contact = _contacts[index];
    if (contact.type != advTypeChat) return false;
    if (!timestamp.isAfter(contact.lastMessageAt)) return false;
    _contacts[index] = contact.copyWith(lastMessageAt: timestamp);
    return true;
  }

  void _updateContactLastMessageAt(
    String contactKeyHex,
    DateTime timestamp, {
    bool notify = false,
  }) {
    final index = _contacts.indexWhere((c) => c.publicKeyHex == contactKeyHex);
    if (index < 0) return;
    if (!_setContactLastMessageAt(index, timestamp)) return;
    _persistContactsSoon();
    if (notify) {
      notifyListeners();
    }
  }

  void _updateContactLastMessageAtByName(
    String senderName,
    DateTime timestamp, {
    Uint8List? pathBytes,
    int? pathHashSize,
    bool notify = false,
  }) {
    final normalized = senderName.trim().toLowerCase();
    final hasName = normalized.isNotEmpty && normalized != 'unknown';
    var updated = false;
    var matchedByName = false;

    if (hasName) {
      for (var i = 0; i < _contacts.length; i++) {
        final contact = _contacts[i];
        if (contact.type != advTypeChat) continue;
        if (contact.name.trim().toLowerCase() == normalized) {
          matchedByName = true;
          updated = _setContactLastMessageAt(i, timestamp) || updated;
        }
      }
    }

    if (!matchedByName && pathBytes != null && pathBytes.isNotEmpty) {
      final matches = <int>[];
      for (var i = 0; i < _contacts.length; i++) {
        final contact = _contacts[i];
        if (contact.type != advTypeChat) continue;
        if (_pathMatchesContact(
          pathBytes,
          contact.publicKey,
          stride: pathHashSize ?? _pathHashByteWidth,
        )) {
          matches.add(i);
        }
      }
      if (matches.length == 1) {
        updated = _setContactLastMessageAt(matches.first, timestamp) || updated;
      }
    }

    if (updated) {
      _persistContactsSoon();
      if (notify) {
        notifyListeners();
      }
    }
  }

  bool _pathMatchesContact(
    Uint8List pathBytes,
    Uint8List publicKey, {
    required int stride,
  }) {
    if (publicKey.length < stride) return false;
    return PathHelper.getHops(pathBytes, stride: stride)
        .any((hop) => _matchesPrefix(publicKey, hop));
  }

  void _handleIncomingMessage(
    Uint8List frame, {
    bool replay = false,
    Contact? unlisted,
    String? passingCopyHopsLeft,
    Uint8List? meshTraxPath,
  }) {
    // A MeshTrax DM, which the app read from the radio's log itself: the
    // repeaters its flood passed (none for a routed one) are [meshTraxPath].
    final meshTrax = meshTraxPath != null;
    if (_selfPublicKey == null) return;

    // A replayed frame was already counted when it first came off the queue.
    void nextQueued() {
      if (!replay) _handleQueuedMessageReceived();
    }

    final layout = parseContactMsgLayout(frame);
    if (layout != null && layout.txtType == txtTypeCliCommand) {
      _reportBlockedCliCommand(layout.senderPrefix, layout.text);
      nextQueued();
      return;
    }

    var message = _parseContactMessage(frame, unlisted: unlisted);
    if (message != null && passingCopyHopsLeft != null) {
      message = message.copyWith(passingCopyHopsLeft: passingCopyHopsLeft);
    }

    if (message == null && unlisted == null && !_senderIsListed(frame)) {
      if (_absentSenders.contains(_senderPrefixHex(frame))) {
        _giveUpOnHeldMessage(frame);
        nextQueued();
      } else {
        _holdContactMessage(frame);
      }
      return;
    }

    if (message != null) {
      // A flood is still being passed on; a routed message has arrived.
      if (!message.isOutgoing && (message.pathLength ?? -1) >= 0) {
        _lastContactMsgRxTime = DateTime.now();
        _airHeard++;
        _noteFloodHopsFrom(message.senderKeyHex, message.pathLength!);
      }
      // Ignore messages from self (device hearing its own broadcast)
      // BUT allow repeated messages (pathLength indicates it went through repeater)
      if (_selfPublicKey != null &&
          message.senderKeyHex == pubKeyToHex(_selfPublicKey!) &&
          (message.pathLength == null || message.pathLength == 0)) {
        debugPrint('Ignoring direct message from self');
        return;
      }

      // CLI responses are consumed by the management screens straight off the
      // frame stream; storing them would render them as chat bubbles in room
      // conversations ("00|OK - clock set: ...").
      if (message.isCli) {
        // Its logged copy is used up all the same, or it would stand in for
        // the sender's next message (a room floods its reply, then the post).
        final sender = _contacts
            .where((c) => c.publicKeyHex == message!.senderKeyHex)
            .firstOrNull;
        final layout = parseContactMsgLayout(frame);
        if (sender != null && layout != null) {
          _takeFloodedTextPath(
            sender,
            layout.pathLen,
            frame[0] == respCodeContactMsgRecvV3 ? frame[1].toSigned(8) : null,
          );
        }
        nextQueued();
        return;
      }

      final contact = _contacts.cast<Contact?>().firstWhere(
        (c) => c?.publicKeyHex == message!.senderKeyHex,
        orElse: () => unlisted,
      );
      // A passing copy goes to Pathfinder on its own hook
      // (onPassingCopyHeard), never as a delivered message: the route it
      // was on never finished, and the SNR is of a hop before its last.
      if (contact != null && passingCopyHopsLeft == null) {
        final layout = parseContactMsgLayout(frame);
        if (layout != null) {
          final snrByte =
              frame[0] == respCodeContactMsgRecvV3 ? frame[1].toSigned(8) : null;
          // Pathfinder was told of a MeshTrax DM as its packet was opened
          // ([_meshTraxHeardFrom]); here it would look for a logged
          // standard DM to match, and could take another one's.
          if (!meshTrax) {
            onContactMessageHeard?.call(
              contact.publicKeyHex,
              layout.pathLen,
              snrByte,
            );
          }
          // Not a MeshTrax DM: the radio never opens or ACKs one, so its
          // stored route is not in play, and every copy heard comes here
          // (field, 2026-11-28: one DM heard four times had the stored
          // route written three times in two seconds).
          if (_completedFirstQueueDrain && !meshTrax) {
            onContactMessageCopy?.call(contact, layout.timestampRaw,
                layout.txtType, layout.text, layout.pathLen == 0xFF);
          }
          // The frame says only how many hops the packet took; which
          // repeaters is in the copy the radio logged. Never our route to
          // the contact: that is a different way, the other way round.
          // A MeshTrax DM brings its own: the logged standard DMs are not
          // searched, and none is used up for it.
          final path = meshTrax
              ? (meshTraxPath.isEmpty ? null : meshTraxPath)
              : _takeFloodedTextPath(contact, layout.pathLen, snrByte);
          if (path != null) {
            message = message.copyWith(
              pathBytes: path,
              pathHashSize: PathHelper.pathLenWidth(layout.pathLen),
              pathFromPacket: true,
            );
          }
        }
      }
      if (contact != null) {
        _updateContactLastMessageAt(contact.publicKeyHex, message.timestamp);
      }
      // A room server only pushes posts to logged-in clients, so an incoming
      // post proves the session even when the LOGIN_OK frame was lost.
      if (contact?.type == advTypeRoom && !message.isOutgoing) {
        _recordRoomLoginEvent(RoomLoginEvent(
          roomKeyHex: contact!.publicKeyHex,
          success: true,
          isAdmin: null,
          implied: true,
          at: DateTime.now(),
        ));
      }
      // Dedup is the database's unique constraint; unread eligibility is
      // decided inside the ingest. Captured non-null: promotion of the
      // outer nullable doesn't survive into the closure.
      final incoming = message;
      final leftover = _readingQueueLeftovers;
      unawaited(() async {
        final isNew = await _ingestContactMessage(
          incoming.senderKeyHex,
          incoming,
          leftover: leftover,
        );
        // A sender that missed our ACK retries the SAME message; the DB
        // dedups the row, and the notification must dedup with it — one
        // message, one notification, however many copies the air delivers.
        if (!isNew) return;
        if (!incoming.isOutgoing &&
            !incoming.isCli &&
            _appSettingsService != null) {
          final settings = _appSettingsService!.settings;
          final sos = StructuredMessage.parse(incoming.text);
          final sender = contact?.name ?? 'Unknown';
          if (contact?.type == advTypeChat &&
              SosMessage.isCancel(incoming.text)) {
            _sosAlarmDue(
              incoming.senderKeyHex,
              sender,
              anyName: false,
              cancel: true,
            );
          }
          if (settings.notificationsEnabled) {
            // An SOS always alerts, whatever the message switch says.
            if (contact?.type == advTypeChat && sos is SosMessage) {
              _notificationService.showSosNotification(
                chatKey: incoming.senderKeyHex,
                senderName: sender,
                where: '',
                text: sos.text,
                payload: incoming.senderKeyHex,
                quiet: !_sosAlarmDue(
                  incoming.senderKeyHex,
                  sender,
                  anyName: false,
                ),
              );
            } else if (contact?.type == advTypeChat &&
                settings.notifyOnNewMessage &&
                // A cancel, a test and a weather report never notify.
                sos?.notifies != false) {
              _notificationService.showMessageNotification(
                contactName: contact?.name ?? 'Unknown',
                message:
                    StructuredMessage.parse(incoming.text)?.summary ??
                        incoming.text,
                contactId: incoming.senderKeyHex,
                badgeCount: getTotalUnreadCount(),
              );
            } else if (contact?.type == advTypeRoom) {
              _maybeNotifyRoomMessage(contact!, incoming);
            }
          }
        }
      }());
      notifyListeners();
      nextQueued();
    } else if (_isSyncingQueuedMessages) {
      nextQueued();
    }
  }

  String _senderPrefixHex(Uint8List frame) {
    final prefix = _extractSenderPrefix(frame);
    return prefix == null ? '?' : pubKeyToHex(prefix);
  }

  bool _senderIsListed(Uint8List frame) {
    final prefix = _extractSenderPrefix(frame);
    return prefix == null ||
        _contacts.any((c) => _matchesPrefix(c.publicKey, prefix));
  }

  /// The radio has already taken this message off its queue, and it usually
  /// still holds the sender, so the record is there to fetch. The queue drain
  /// waits behind the download, then carries on.
  void _holdContactMessage(Uint8List frame) {
    if (_heldContactMessages.length >= _heldContactMessageCap) {
      _giveUpOnHeldMessage(_heldContactMessages.removeAt(0));
    }
    _heldContactMessages.add(frame);
    if (_isSyncingQueuedMessages) {
      _queueSyncTimeout?.cancel();
      _queuedMessageSyncInFlight = false;
      _isSyncingQueuedMessages = false;
      _pendingQueueSync = true;
      notifyListeners();
    }
    if (!_isLoadingContacts) unawaited(_fetchWholeContactList());
  }

  /// With `since` a sender whose lastmod is older would not come back.
  Future<void> _fetchWholeContactList() async {
    try {
      await refreshContacts();
    } catch (e) {
      _appDebugLogService?.warn(
        'Contact fetch for a held message failed: $e',
        tag: 'Connector',
      );
      // No END_OF_CONTACTS is coming to restart the drain.
      if (_pendingQueueSync) {
        _pendingQueueSync = false;
        unawaited(syncQueuedMessages(force: true));
      }
    }
  }

  void _replayHeldContactMessages() {
    if (_heldContactMessages.isEmpty) return;
    final frames = List.of(_heldContactMessages);
    _heldContactMessages.clear();
    for (final frame in frames) {
      if (_senderIsListed(frame)) {
        _handleIncomingMessage(frame, replay: true);
      } else {
        _heldContactMessages.add(frame);
      }
    }
  }

  /// At the end of a download. [wholeList] false: a `since` pass can leave out
  /// the sender, so ask once more for everything before giving up.
  void _settleHeldContactMessages({required bool wholeList}) {
    _replayHeldContactMessages();
    // A record on its way may be the sender's; its frame replays them.
    final waiting = _heldContactMessages
        .where(
          (f) => _fetchAfterDownload.keys.any(
            (k) => k.startsWith(_senderPrefixHex(f)),
          ),
        )
        .toList();
    if (_heldContactMessages.length == waiting.length) return;
    if (!wholeList) {
      unawaited(_fetchWholeContactList());
      return;
    }
    final frames = List.of(_heldContactMessages);
    _heldContactMessages
      ..clear()
      ..addAll(waiting);
    for (final frame in frames.where((f) => !waiting.contains(f))) {
      _absentSenders.add(_senderPrefixHex(frame));
      _giveUpOnHeldMessage(frame);
    }
  }

  void _giveUpOnAllHeldMessages() {
    final frames = List.of(_heldContactMessages);
    _heldContactMessages.clear();
    frames.forEach(_giveUpOnHeldMessage);
  }

  /// The radio queued this and then lost the sender, say by overwriting it.
  /// With a heard row the message can still be filed; without one it is gone.
  void _giveUpOnHeldMessage(Uint8List frame) {
    final prefix = _extractSenderPrefix(frame);
    final row = prefix == null
        ? null
        : _discoveredContacts
              .where((c) => _matchesPrefix(c.publicKey, prefix))
              .firstOrNull;
    if (row != null) {
      _handleIncomingMessage(frame, replay: true, unlisted: row);
      return;
    }
    _dropHeldContactMessage(frame);
  }

  void _dropHeldContactMessage(Uint8List frame) {
    _appDebugLogService?.warn(
      'Dropped a message from a sender the radio did not send: '
      '${_senderPrefixHex(frame)}',
      tag: 'Connector',
    );
  }

  /// Firmware 1.18 queues a CLI command a contact tried to run on our radio
  /// without the remote-CLI permission. It did not run, so it is reported,
  /// never shown as a chat message.
  void _reportBlockedCliCommand(Uint8List senderPrefix, String command) {
    final contact = _contacts.cast<Contact?>().firstWhere(
      (c) => _matchesPrefix(c!.publicKey, senderPrefix),
      orElse: () => null,
    );
    final name = contact?.name ?? pubKeyToHex(senderPrefix);
    _appDebugLogService?.warn(
      'Blocked a command line request from $name: "$command"',
      tag: 'Connector',
    );
    _blockedCliCommandsController.add(BlockedCliCommand(
      contactName: name,
      contactKeyHex: contact?.publicKeyHex,
      command: command,
    ));
    if (_appSettingsService?.settings.notificationsEnabled ?? false) {
      _notificationService.showBlockedCliNotification(
        contactName: name,
        command: command,
        contactId: contact?.publicKeyHex,
      );
    }
  }

  /// Parses the byte layout of a CONTACT_MSG_RECV / _V3 frame:
  /// [code][snr][reserved][reserved][prefix x6][path_len][txt_type][timestamp x4][author prefix x4 if signed][text...]
  /// (the snr/reserved bytes only exist in the V3 frame). Signed messages are
  /// room server posts; their [authorPrefix] holds the first 4 bytes of the
  /// original author's pubkey. Returns null for a non-message code.
  @visibleForTesting
  static ({
    Uint8List senderPrefix,
    int pathLen,
    int txtType,
    int timestampRaw,
    Uint8List? authorPrefix,
    String text,
  })?
  parseContactMsgLayout(Uint8List frame) {
    final reader = BufferReader(frame);
    final code = reader.readByte();
    if (code != respCodeContactMsgRecv && code != respCodeContactMsgRecvV3) {
      return null;
    }
    if (code == respCodeContactMsgRecvV3) {
      reader.skipBytes(3); // Skip SNR byte and reserved bytes
    }
    final senderPrefix = reader.readBytes(6);
    final pathLen = reader.readByte();
    final txtType = reader.readByte();
    final timestampRaw = reader.readUInt32LE();
    Uint8List? authorPrefix;
    if (txtType == txtTypeSigned) {
      authorPrefix = reader.readBytes(4);
    }
    return (
      senderPrefix: senderPrefix,
      pathLen: pathLen,
      txtType: txtType,
      timestampRaw: timestampRaw,
      authorPrefix: authorPrefix,
      text: reader.readCString(),
    );
  }

  Message? _parseContactMessage(Uint8List frame, {Contact? unlisted}) {
    if (frame.isEmpty) {
      appLogger.warn('Received empty frame, ignoring');
      return null;
    }

    try {
      final layout = parseContactMsgLayout(frame);
      if (layout == null) {
        appLogger.warn(
          'Unexpected message code: ${frame[0]}, expected contact message receive codes',
        );
        return null;
      }

      final txtType = layout.txtType;
      final isPlain = txtType == txtTypePlain;
      final isCli = txtType == txtTypeCliData;
      final isSigned = txtType == txtTypeSigned;
      if (!isPlain && !isCli && !isSigned) {
        appLogger.warn(
          'Unknown message type received: txtType=$txtType',
        );
        return null;
      }

      final msgText = layout.text;
      if (msgText.isEmpty) {
        appLogger.warn('Received message with empty text, ignoring');
        return null;
      }
      final decodedText = isCli
          ? msgText
          : (Smaz.tryDecodePrefixed(msgText) ?? msgText);

      final senderPrefix = layout.senderPrefix;
      final contact = _contacts.cast<Contact?>().firstWhere(
        (c) => c != null && _matchesPrefix(c.publicKey, senderPrefix),
        orElse: () => unlisted,
      );
      if (contact == null) {
        appLogger.warn(
          'Received message from unknown contact with prefix: ${senderPrefix.map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase()).join('')}',
        );
        return null;
      }

      return Message(
        senderKey: contact.publicKey,
        text: decodedText,
        timestamp: DateTime.fromMillisecondsSinceEpoch(
          layout.timestampRaw * 1000,
        ),
        isOutgoing: false,
        isCli: isCli,
        status: MessageStatus.delivered,
        pathLength: PathHelper.pathLenHops(layout.pathLen),
        pathHashSize: PathHelper.pathLenWidth(layout.pathLen),
        pathBytes: Uint8List(0),
        fourByteRoomContactKey: layout.authorPrefix,
      );
    } catch (e) {
      appLogger.warn('Error parsing contact direct message: $e');
      return null;
    }
  }

  bool _matchesPrefix(Uint8List fullKey, Uint8List prefix) {
    // An empty prefix must never match: it made room reactions with no
    // author byte "resolve" to whatever contact happened to be listed first.
    if (prefix.isEmpty) return false;
    if (fullKey.length < prefix.length) return false;
    for (int i = 0; i < prefix.length; i++) {
      if (fullKey[i] != prefix[i]) return false;
    }
    return true;
  }

  Uint8List? _extractSenderPrefix(Uint8List frame) {
    if (frame.isEmpty) return null;
    final code = frame[0];
    if (code != respCodeContactMsgRecv && code != respCodeContactMsgRecvV3) {
      return null;
    }

    final prefixOffset = code == respCodeContactMsgRecvV3 ? 4 : 1;
    const prefixLen = 6;

    if (frame.length < prefixOffset + prefixLen) return null;

    return frame.sublist(prefixOffset, prefixOffset + prefixLen);
  }

  void _ensureContactSmazSettingLoaded(String contactKeyHex) {
    if (_contactSmazEnabled.containsKey(contactKeyHex)) return;
    _contactSettingsStore.loadSmazEnabled(contactKeyHex).then((enabled) {
      if (_contactSmazEnabled[contactKeyHex] == enabled) return;
      _contactSmazEnabled[contactKeyHex] = enabled;
      notifyListeners();
    });
  }

  /// Prepares contact outbound text by applying SMAZ encoding if enabled.
  /// This should be used to transform text before computing ACK hashes.
  String prepareContactOutboundText(Contact contact, String text) {
    final trimmed = text.trim();
    final isStructuredPayload =
        GifHelper.parseGif(trimmed) != null ||
        StructuredMessage.hasPrefix(trimmed) ||
        trimmed.startsWith('V1|');
    if (!isStructuredPayload && isContactSmazEnabled(contact.publicKeyHex)) {
      return Smaz.encodeIfSmaller(text);
    }
    return text;
  }

  String prepareChannelOutboundText(int channelIndex, String text) {
    final trimmed = text.trim();
    final isStructuredPayload =
        GifHelper.parseGif(trimmed) != null ||
        StructuredMessage.hasPrefix(trimmed);
    if (!isStructuredPayload && isChannelSmazEnabled(channelIndex)) {
      return Smaz.encodeIfSmaller(text);
    }
    return text;
  }

  String _channelDisplayName(int channelIndex) {
    for (final channel in _channels) {
      if (channel.index != channelIndex) continue;
      return channel.displayName;
    }
    for (final channel in _cachedChannels) {
      if (channel.index != channelIndex) continue;
      return channel.displayName;
    }
    return 'Channel $channelIndex';
  }

  /// True when a channel message was authored by the connected node itself —
  /// e.g. our own send echoed back after the original left the in-memory
  /// window. Own messages must never count as unread or notify.
  bool _isFromSelf(ChannelMessage message) {
    final sender = message.senderKey;
    final self = _selfPublicKey;
    if (sender == null || self == null) return false;
    final n = math.min(sender.length, self.length);
    if (n == 0) return false;
    for (var i = 0; i < n; i++) {
      if (sender[i] != self[i]) return false;
    }
    return true;
  }

  /// [repliesToMine]: the message replies to a message of mine, which makes
  /// it a mention whatever name it gives me.
  void _maybeNotifyChannelMessage(
    ChannelMessage message, {
    String? channelName,
    bool fromBacklog = false,
    bool repliesToMine = false,
  }) {
    if (message.isOutgoing || _isFromSelf(message)) return;
    final channelIndex = message.channelIndex;
    if (channelIndex == null) return;
    _channelMessagesInController.add(
      (message: message, fromBacklog: fromBacklog),
    );
    if (_appSettingsService == null) return;

    // A reaction we could not place is still a reaction. Notifying here would
    // make the SAME event behave two different ways: a reaction whose target
    // we hold is applied as a chip and never reaches this function at all
    // (_ingestChannelMessage returns false), while an unplaced one would
    // alarm — and worse, its "{emoji}@[target]" text contains the reacted-to
    // person's name, so mentionsUser() reads it as a mention and mentions
    // deliberately cut through a muted channel. Someone reacting to your
    // message must not be able to pierce a mute you set.
    if (ReactionHelper.parseMeshCoreOneReaction(message.text) != null) return;

    final settings = _appSettingsService!.settings;
    if (!settings.notificationsEnabled) return;

    // message.text is the raw on-wire form; a reply carries quote markup
    // ("@[Name]\n><snippet>..\n<body>", or "re:" from older senders) that the
    // chat screen parses away. Show only the body so the notification doesn't
    // leak the mention, the quote prefix, or the snippet's trailing dots.
    final replyInfo = ChannelMessage.parseReply(message.text);
    final replyBody = replyInfo?.actualMessage ?? message.text;
    final structured = StructuredMessage.parse(replyBody);
    // A cancel, a test and a weather report never notify.
    if (structured?.notifies == false) return;

    // A mention or reply-to-me outranks the channel-message toggle and the
    // channel's mute — cutting through a muted channel is the entire point.
    // One notification per message: when both would apply, mention wins.
    // Mentioning MYSELF is not a mention (nor is a same-named sender —
    // names aren't unique on the mesh, and the two are indistinguishable).
    // A reply to a message of mine is one (Martin, 2026-11-27: "A reply is
    // also a mention"), even when it names me otherwise, as after a rename.
    // An SOS outranks both: it always alerts, on its own category.
    final isSos = structured is SosMessage;
    final isMention = settings.notifyOnMention &&
        message.senderName != _selfName &&
        (repliesToMine || ChannelMessage.mentionsUser(message.text, _selfName));
    if (!isSos && !isMention && !settings.notifyOnNewChannelMessage) return;

    // Blocked senders previously only had their rows hidden in the open
    // channel screen — notifications still fired. Blocked stays absolute:
    // a mention from a blocked sender is still blocked.
    if (_appSettingsService!.isSenderBlocked(message.senderName)) return;

    // The radio decrypts and queues messages for any slot it has keyed,
    // including channels this app never configured. Don't notify for a chat
    // the user can't see; query the slot instead so the channel surfaces in
    // the channel list where it can be muted or deleted.
    if (channelName == null && _findChannelByIndex(channelIndex) == null) {
      appLogger.info(
        'Suppressed notification for untracked channel $channelIndex; querying device for its info',
        tag: 'Connector',
      );
      _queryUntrackedChannel(channelIndex);
      return;
    }

    final label = channelName ?? _channelDisplayName(channelIndex);
    // Mute is keyed by channel identity (pskHex); also honor entries stored
    // under the raw or display name by older versions ('#tag' vs 'tag' —
    // the mismatch that made hashtag mutes silently fail).
    final channel = _findChannelByIndex(channelIndex);
    final settingsService = _appSettingsService!;
    final isMuted = channel != null
        ? (settingsService.isChannelMuted(channel.idKey) ||
              settingsService.isChannelMuted(channel.name) ||
              settingsService.isChannelMuted(channel.displayName))
        : settingsService.isChannelMuted(label);
    if (isMuted && !isMention && !isSos) return;

    if (structured is SosMessage) {
      _notifySos(
        channelIndex: channelIndex,
        chatKey: channel?.idKey ?? label,
        where: label,
        sos: message,
        text: structured.text,
        anyName: !(channel?.isPrivate ?? false),
      );
      return;
    }
    final notificationText = structured?.summary ?? replyBody;

    _notificationService.showChannelMessageNotification(
      channelName: label,
      senderName: message.senderName,
      message: notificationText,
      channelIndex: channelIndex,
      badgeCount: getTotalUnreadCount(),
      mentionMessageId: isMention ? message.messageId : null,
      traxAction: traxActionFor?.call(message, fromBacklog: fromBacklog),
    );
  }

  /// Asked before a repeat of an SOS alerts again: whether the user
  /// dismissed its pin in that chat (keyed as the pinned bar keys it).
  /// Wired by the app to its view state.
  bool Function(String chatId, String messageId)? isPinDismissed;

  /// At most one loud SOS alert per sender in a chat in this time; their
  /// others come as quiet updates. Their first after a cancel is loud.
  static const _sosAlarmGap = Duration(minutes: 10);

  /// In a Public or hashtag channel, where anyone can post under any name,
  /// at most this many loud SOS alerts in [_sosAlarmGap], whoever sends
  /// them: one sender's SOS never quiets another's below it.
  static const _sosLoudPerOpenChat = 3;

  /// When the last loud SOS alert went, by chat and sender.
  final Map<String, DateTime> _sosAlarmAt = {};

  /// When the loud SOS alerts in each Public or hashtag channel went.
  final Map<String, List<DateTime>> _sosLoudIn = {};

  /// Whether an SOS alert from [sender] in [chatKey] sounds the alarm under
  /// [_sosAlarmGap]; one that does starts the sender's gap again. [anyName]:
  /// Public and hashtag channels, also held to [_sosLoudPerOpenChat].
  /// [cancel]: that sender's cancel, which ends their gap (and sounds
  /// nothing).
  bool _sosAlarmDue(
    String chatKey,
    String sender, {
    required bool anyName,
    bool cancel = false,
  }) {
    final key = '$chatKey\n$sender';
    if (cancel) {
      _sosAlarmAt.remove(key);
      return false;
    }
    final now = DateTime.now();
    _sosAlarmAt.removeWhere((_, t) => now.difference(t) >= _sosAlarmGap);
    final last = _sosAlarmAt[key];
    if (last != null && now.difference(last) < _sosAlarmGap) return false;
    if (anyName) {
      final loud = (_sosLoudIn[chatKey] ??= [])
        ..removeWhere((t) => now.difference(t) >= _sosAlarmGap);
      if (loud.length >= _sosLoudPerOpenChat) return false;
      loud.add(now);
    }
    _sosAlarmAt[key] = now;
    return true;
  }

  /// [anyName]: a channel whose key is public or comes from its name
  /// (Public, hashtag channels).
  void _notifySos({
    required int channelIndex,
    required String chatKey,
    required String where,
    required ChannelMessage sos,
    required String text,
    required bool anyName,
    bool cancelled = false,
  }) {
    _notificationService.showSosNotification(
      chatKey: chatKey,
      senderName: sos.senderName,
      where: where,
      text: text,
      payload: 'mention:$channelIndex:${sos.messageId}',
      cancelled: cancelled,
      quiet: !cancelled &&
          !_sosAlarmDue(chatKey, sos.senderName, anyName: anyName),
    );
  }

  /// A repeat or a cancel of an SOS card already here: it alerts again
  /// until the user has seen to the card (the chat open in front, its pin
  /// dismissed, or a reply sent to it). A cancel never sounds.
  void _maybeNotifySosUpdate(
    Channel channel,
    ChannelMessage card,
    List<ChannelMessage> rows, {
    required String text,
    bool cancelled = false,
  }) {
    final settingsService = _appSettingsService;
    if (settingsService == null ||
        !settingsService.settings.notificationsEnabled ||
        settingsService.isSenderBlocked(card.senderName)) {
      return;
    }
    if (isPinDismissed?.call(channel.idKey, card.messageId) ?? false) return;
    if (!cancelled) {
      final viewing = !_appAway && _activeChannelIndex == channel.index;
      final answered = rows.any(
        (m) => m.isOutgoing && m.replyToMessageId == card.messageId,
      );
      if (viewing || answered) return;
    }
    _notifySos(
      channelIndex: channel.index,
      chatKey: channel.idKey,
      where: channel.displayName,
      sos: card,
      text: text,
      anyName: !channel.isPrivate,
      cancelled: cancelled,
    );
  }

  void _handleIncomingChannelMessage(Uint8List frame) {
    final parsed = ChannelMessage.fromFrame(frame);
    if (parsed != null && parsed.channelIndex != null) {
      if (_shouldDropSelfChannelMessage(parsed.senderName, parsed.pathBytes)) {
        // Dropping the message is right, but the drain still needs telling.
        // Every channel frame is a destructive pop from the radio's offline
        // queue, and this early return never acknowledged one — so a self-echo
        // in the backlog stalled the drain until its 5s watchdog fired, and
        // enough of them in a row aborted it outright.
        _handleQueuedMessageReceived();
        return;
      }
      _lastChannelMsgRxTime = DateTime.now();
      _airHeard++;
      // Captured at receive time: only this connection's FIRST queue drain
      // delivers messages the radio heard while we were away. Everything
      // after is live, where old sender stamps are broken clocks.
      final fromBacklog =
          _isSyncingQueuedMessages && !_completedFirstQueueDrain;
      final leftover = _readingQueueLeftovers;
      final contentHash = _computeContentHash(
        parsed.channelIndex!,
        parsed.timestamp.millisecondsSinceEpoch ~/ 1000,
        '${parsed.senderName}: ${parsed.text}',
      );
      final message = parsed.copyWith(packetHash: contentHash);
      _updateContactLastMessageAtByName(
        message.senderName,
        message.timestamp,
        pathBytes: message.pathBytes,
        pathHashSize: message.pathHashSize,
      );

      // Never file a message under a slot whose identity is unknown — the
      // wrong channel could be living there. LIVE list only: the cached
      // fallback of _findChannelByIndex carries a previous session's slot
      // layout, which is exactly what must not decide filing. Hold the
      // message until CHANNEL_INFO reveals the slot's channel.
      final channelIndex = message.channelIndex!;
      final liveChannel = _channels.cast<Channel?>().firstWhere(
        (c) => c?.index == channelIndex,
        orElse: () => null,
      );
      // Buffer when the slot is unknown OR the map hasn't been re-verified
      // on this connection — after a BLE reconnect the radio's slots may
      // have been rearranged externally while the old map lived on.
      if (liveChannel == null || !_channelsVerified) {
        _pendingUntrackedChannelMessages
            .putIfAbsent(channelIndex, () => [])
            .add((
          message: message,
          fromBacklog: fromBacklog,
          leftover: leftover,
          receivedAt: DateTime.now(),
        ));
        _queryUntrackedChannel(channelIndex);
        _handleQueuedMessageReceived();
        return;
      }

      unawaited(() async {
        final ingested = await _ingestChannelMessage(
          channelIndex,
          message,
          fromBacklog: fromBacklog,
          leftover: leftover,
        );
        if (ingested.isNew) {
          _maybeNotifyChannelMessage(
            message,
            fromBacklog: fromBacklog,
            repliesToMine: ingested.repliesToMine,
          );
        }
        _handleQueuedMessageReceived();
      }());
    } else if (_isSyncingQueuedMessages) {
      _handleQueuedMessageReceived();
    }
  }

  /// Raw copies of flooded DMs and room posts to me, for [_takeFloodedTextPath].
  final List<_FloodedText> _floodedTexts = [];

  /// Payloads whose decoded message already took its path. Every copy of
  /// one flood carries the same payload (only the path differs), so later
  /// copies, heard through other repeaters, are not kept for another message.
  final List<({DateTime at, Uint8List payload})> _takenFloodedPayloads = [];
  static const _floodedTextWindow = Duration(seconds: 60);
  static const _floodedTextCap = 32;

  void _forgetFloodedTexts() {
    _floodedTexts.clear();
    _takenFloodedPayloads.clear();
  }

  void _rememberFloodedText(_RawPacket packet, int snrByte) {
    final now = DateTime.now();
    _floodedTexts
        .removeWhere((t) => now.difference(t.at) > _floodedTextWindow);
    _takenFloodedPayloads
        .removeWhere((t) => now.difference(t.at) > _floodedTextWindow);
    if (_takenFloodedPayloads.any((t) => listEquals(t.payload, packet.payload))) {
      return;
    }
    _floodedTexts.add(_FloodedText(
      at: now,
      srcByte: packet.payload[1],
      snrByte: snrByte,
      pathLenRaw: packet.pathLenRaw,
      pathBytes: Uint8List.fromList(packet.pathBytes),
      payload: Uint8List.fromList(packet.payload),
    ));
    if (_floodedTexts.length > _floodedTextCap) _floodedTexts.removeAt(0);
  }

  /// The repeaters the decoded message from [contact] passed, read from its
  /// logged copy, or null. The radio decrypts DMs itself and reports only
  /// the hop count, so the copy is found the way Pathfinder finds it: the
  /// sender's first key byte, the same path_len (hops and width) and, on a
  /// V3 frame, the same signal byte. Every matching copy must agree on the
  /// whole path, or none is shown. For display only; Pathfinder reads its
  /// own copies.
  Uint8List? _takeFloodedTextPath(
    Contact contact,
    int pathLenRaw,
    int? snrByte,
  ) {
    // Zero hops: no repeater to show. 0xFF: a direct route, no path kept.
    if (PathHelper.pathLenHops(pathLenRaw) <= 0) return null;
    if (contact.publicKey.isEmpty) return null;
    final now = DateTime.now();
    _floodedTexts.removeWhere((t) => now.difference(t.at) > _floodedTextWindow);
    final matches = _floodedTexts
        .where((t) =>
            t.srcByte == contact.publicKey[0] &&
            t.pathLenRaw == pathLenRaw &&
            (snrByte == null || t.snrByte == snrByte))
        .toList();
    if (matches.isEmpty) return null;
    // Every copy of the matched packets is used up, heard or still to come.
    final payloads = [for (final m in matches) m.payload];
    _takenFloodedPayloads.addAll([for (final p in payloads) (at: now, payload: p)]);
    _floodedTexts.removeWhere(
        (t) => payloads.any((p) => listEquals(p, t.payload)));
    final path = matches.first.pathBytes;
    if (matches.any((t) => !listEquals(t.pathBytes, path))) return null;
    return path;
  }

  /// Whether [payload], a DM or room post read off the air, is one this
  /// radio sent: its MAC opens with a contact's key and this radio's. Null
  /// when this radio cannot tell (built without key export): one byte of
  /// each key is all there is (rule audit, 2026-12-12: a stranger sharing
  /// this radio's first byte reads the same).
  bool? isOwnDm(List<int> payload) {
    final opener = _passingCopyOpener;
    final me = _selfPublicKey;
    if (opener == null || me == null || !listEquals(opener.selfKey, me)) {
      return null;
    }
    return opener.isOwn(
        payload: payload, contactKeys: _contacts.map((c) => c.publicKey));
  }

  /// The radio's private key, so the app can open the routed DMs and room
  /// posts the firmware drops while they still have hops to go (see
  /// PassingCopy), and the default flood scope for the ACKs it then sends;
  /// then who sends the second ACK ([_applyAckMode]). Run as the radio
  /// identifies itself ([_keyThenContacts]), and after the first full sync
  /// for a link where that did not run (web Bluetooth). A key kept from a
  /// link that dropped is not read again; the scope is, once a link. A
  /// radio built without key export leaves this off.
  Future<void> _preparePassingCopies() async {
    final self = _selfPublicKey;
    if (self == null) return _applyAckMode();
    // The link this read is for. If it goes while a read waits, the next
    // link's own run does all that follows.
    final link = _linksGone;
    Uint8List? key;
    if (_passingCopyOpener == null) {
      key = await exportPrivateKey();
      if (link != _linksGone) return;
      if (key == null || !isConnected || !listEquals(_selfPublicKey, self)) {
        return _applyAckMode();
      }
    }
    // Once a link, the key kept or not: the radio's default may have been
    // changed while the app was away.
    if (_floodScopeReadOn != link &&
        firmwareSupports(
          RadioSetting.floodScope,
          _firmwareVerCode,
          _firmwareVersion,
        )) {
      _floodScopeReadOn = link;
      ({String name, Uint8List key})? scope;
      var answered = false;
      try {
        scope = await getDefaultFloodScope();
        answered = true;
      } on StateError {
        // No answer: the scope known before stays.
      }
      if (link != _linksGone) return;
      if (answered) _passingCopyScopeKey = scope?.key;
    }
    if (key != null) {
      _passingCopyOpener = PassingCopyOpener(privateKey: key, selfKey: self);
      _radioKeyLink = _thisLink;
    }
    await _applyAckMode();
  }

  /// Disconnect, or another radio: the radio's key goes, and the record of
  /// which of their DMs were answered with it (_passingCopyAcked,
  /// _secondAckSent, _ackRoutesTried, _meshTraxAcked, _meshTraxTriesArrived).
  /// A link that drops keeps them: an ACK that reached the radio is not
  /// undone by the link going.
  void _forgetRadioKey() {
    // What waited was opened with this radio's key: to the intake before
    // the key goes.
    _storeOpenedWaiting();
    _passingCopyOpener = null;
    _radioKeyLink = null;
    _passingCopyScopeKey = null;
    _floodScopeReadOn = null;
    _appSendsSecondAck = false;
    _passingCopyAcked.clear();
    _secondAckSent.clear();
    _ackRoutesTried.clear();
    _secondAckUnsent.clear();
    _meshTraxAcked.clear();
    _meshTraxTriesArrived.clear();
  }

  /// A link to [link] (a Bluetooth device, a TCP endpoint, a USB port)
  /// begins. A key read over a link to another device may be another
  /// radio's: it goes before anything is heard, not at that radio's
  /// SELF_INFO.
  void _linkTo(String link) {
    _thisLink = link;
    if (_passingCopyOpener != null && _radioKeyLink != link) {
      _forgetRadioKey();
    }
  }

  @visibleForTesting
  void linkToForTest(String link) => _linkTo(link);

  /// The link went. What was heard and sent on it goes; the radio's key
  /// and who sends the second ACK stay for the link coming back
  /// ([_forgetRadioKey]): the radio is still set as the app left it.
  void _forgetPassingCopies() {
    _linksGone++;
    _meshTraxAckWays.clear();
    _meshTraxAckSilentWay.clear();
    _meshTraxAckRoute.clear();
    _meshTraxAckRouteByTry.clear();
    _meshTraxAckPassedOn.clear();
    _meshTraxTravelledTold.clear();
    _meshTraxTailTold.clear();
    // ACKs still held go nowhere: the link they were meant for is gone, and
    // the answers they carried were not given.
    for (final t in _rawPacketTimers) {
      if (t.isActive) _unsentAnswers[t]?.call();
      t.cancel();
    }
    _rawPacketTimers.clear();
    _unsentAnswers.clear();
    _floodCopyBest.clear();
    for (final s in _acksSent.values) {
      s.watch?.cancel();
    }
    _acksSent.clear();
    _meshTraxHelloPending.clear();
    _standInAcks.clear();
    _heardFrom.clear();
  }

  bool get _pathfinderOn =>
      (_appSettingsService?.settings.pathGraphEnabled ?? false) &&
      graphRouteCandidates != null;

  void _onAppSettingsChanged() {
    final on = _appSettingsService?.settings.pathGraphEnabled;
    if (on == _pathfinderWasOn) return;
    _pathfinderWasOn = on;
    unawaited(_applyAckMode());
  }

  /// Two ACKs go back for a DM that arrives on a route, always: there is no
  /// switch (owner, 2026-11-24; a stored choice could end up off by itself,
  /// and three ACKs are one too many). The radio always sends one. With
  /// Pathfinder on, the radio's key read and firmware 1.16 or later, the app
  /// sends the second on another of Pathfinder's routes, and the radio is
  /// set to send no extra one (owner, 2026-11-19). Otherwise the radio sends
  /// both, on its stored route. Only this decides the radio's setting
  /// (every CMD_SET_OTHER_PARAMS carries it, [_otherParamsFrame]).
  Future<void> _applyAckMode() async {
    if (!isConnected || _selfPublicKey == null) return;
    if (!_radioHasExtraAcks) return;
    final app = _pathfinderOn &&
        _passingCopyOpener != null &&
        (_firmwareVerCode ?? 0) >= 13;
    final changed = app != _appSendsSecondAck;
    _appSendsSecondAck = app;
    if (!changed && _multiAcks == _radioExtraAcks) return;
    appLogger.info(
      app
          ? 'Second ACK: MeshTrax sends it, on another route; the radio is '
              'set to send one ACK'
          : 'Second ACK: the radio sends both ACKs',
      tag: 'Connector',
    );
    if (_multiAcks == _radioExtraAcks) return;
    _multiAcks = _radioExtraAcks;
    notifyListeners();
    // Not waited for: what follows (the contact download) needs only the
    // decision above. Its answer is not read: an ERR names no command, and
    // the radio refusing a clock set backwards answers the same way. What
    // the radio really has comes in the next link's SELF_INFO, which turns
    // the app's second ACK off if it is not 0.
    unawaited(_sendAndWaitForReply(
      _otherParamsFrame(),
      expectsGenericAck: true,
    ));
  }

  bool get _radioHasExtraAcks => firmwareSupports(
    RadioSetting.multiAcks,
    _firmwareVerCode,
    _firmwareVersion,
  );

  /// The radio's extra-ACK setting as it should be: none while the app sends
  /// the second ACK, one otherwise.
  int get _radioExtraAcks => _appSendsSecondAck ? 0 : 1;

  Future<void> _writeOtherParams() => setTelemetryModeBase(
    _telemetryModeBase,
    _telemetryModeLoc,
    _telemetryModeEnv,
    _advertLocPolicy,
  );

  /// A routed DM or room post to this radio that still has hops to go. The
  /// firmware drops that copy unopened and opens only the last repeater's
  /// (Mesh.cpp onRecvPacket), so the app opens it and hands it to the usual
  /// intake the way the radio hands over one it opened (queueMessage: a V3
  /// frame, path_len 0xFF for routed). The radio's own copy, if it still
  /// comes, is then the same message and is dropped as a repeat.
  void _openPassingCopy(PassingCopy copy, _RawPacket packet, int snrByte) {
    onPassingCopyHeard?.call(
      pubKeyToHex(copy.senderKey),
      copy.hopsLeft,
      copy.hopWidth,
      snrByte.toSigned(8),
      Uint8List.fromList(packet.payload),
    );
    final ts = copy.timestamp;
    final head = <int>[
      respCodeContactMsgRecvV3,
      snrByte & 0xFF,
      0,
      0,
      ...copy.senderKey.sublist(0, 6),
      0xFF,
      copy.isRoomPost ? txtTypeSigned : txtTypePlain,
      ts & 0xFF,
      (ts >> 8) & 0xFF,
      (ts >> 16) & 0xFF,
      (ts >> 24) & 0xFF,
      ...?copy.authorPrefix,
    ];
    // queueMessage cuts the text to fit the frame the same way.
    final room = math.max(0, maxFrameSize - head.length);
    final text = copy.textBytes.length > room
        ? copy.textBytes.sublist(0, room)
        : copy.textBytes;
    _handOpened(
      Uint8List.fromList([...head, ...text]),
      from: pubKeyToHex(copy.senderKey),
      passingCopyHopsLeft: copy.hopsLeftHex,
    );
    _sendPassingCopyAck(
      copy,
      2 + packet.pathBytes.length + packet.payload.length,
    );
  }

  /// Hands a DM or room post the app opened itself ([frame], as the radio
  /// would have queued it) to the usual intake. Until this link's first
  /// queue drain ends it waits ([_openedWaiting]): what the radio queued
  /// while the app was away is older, and is stored and notified first;
  /// the radio's own copy of this one then makes it a repeat. Its answers
  /// went as it came, and so does the wake of my DMs waiting for [from]
  /// ([MessageRetryService.noteHeardFrom]).
  void _handOpened(
    Uint8List frame, {
    required String from,
    String? passingCopyHopsLeft,
    Uint8List? meshTraxPath,
  }) {
    if (_completedFirstQueueDrain) {
      _handleIncomingMessage(
        frame,
        replay: true,
        passingCopyHopsLeft: passingCopyHopsLeft,
        meshTraxPath: meshTraxPath,
      );
      return;
    }
    Timer.run(() => _retryService?.noteHeardFrom(from));
    if (_openedWaiting.length >= _maxOpenedWaiting) {
      final oldest = _openedWaiting.removeAt(0);
      _handleIncomingMessage(
        oldest.frame,
        replay: true,
        passingCopyHopsLeft: oldest.passingCopyHopsLeft,
        meshTraxPath: oldest.meshTraxPath,
      );
    }
    _openedWaiting.add((
      frame: frame,
      passingCopyHopsLeft: passingCopyHopsLeft,
      meshTraxPath: meshTraxPath,
    ));
    _saveOpenedWaiting();
  }

  String? get _openedWaitingKey => switch (_selfPublicKey) {
    final key? => 'opened_waiting_${pubKeyToHex(key)}',
    null => null,
  };

  /// [_openedWaiting] as it stands, saved under the radio's key.
  void _saveOpenedWaiting() {
    final prefsKey = _openedWaitingKey;
    if (prefsKey == null) return;
    final prefs = PrefsManager.instance;
    if (_openedWaiting.isEmpty) {
      unawaited(prefs.remove(prefsKey));
      return;
    }
    unawaited(
      prefs.setString(
        prefsKey,
        jsonEncode([
          for (final w in _openedWaiting)
            {
              'f': base64Encode(w.frame),
              'h': w.passingCopyHopsLeft,
              if (w.meshTraxPath case final p?) 'p': base64Encode(p),
            },
        ]),
      ),
    );
  }

  /// What an earlier run of the app saved for this radio, held again for
  /// this link's drain, ahead of anything opened since.
  void _restoreOpenedWaiting() {
    final prefsKey = _openedWaitingKey;
    if (prefsKey == null) return;
    final raw = PrefsManager.instance.getString(prefsKey);
    if (raw == null) return;
    try {
      _openedWaiting.insertAll(0, [
        for (final e in jsonDecode(raw) as List)
          (
            frame: base64Decode((e as Map)['f'] as String),
            passingCopyHopsLeft: e['h'] as String?,
            meshTraxPath: switch (e['p']) {
              final String p => base64Decode(p),
              _ => null,
            },
          ),
      ]);
    } catch (_) {
      unawaited(PrefsManager.instance.remove(prefsKey));
      return;
    }
    if (_completedFirstQueueDrain) _storeOpenedWaiting();
  }

  /// What waits in [_openedWaiting], to the intake in the order it came:
  /// as the first queue drain ends, and before the radio's key goes.
  void _storeOpenedWaiting() {
    if (_openedWaiting.isEmpty) return;
    final waiting = List.of(_openedWaiting);
    _openedWaiting.clear();
    _saveOpenedWaiting();
    for (final w in waiting) {
      _handleIncomingMessage(
        w.frame,
        replay: true,
        passingCopyHopsLeft: w.passingCopyHopsLeft,
        meshTraxPath: w.meshTraxPath,
      );
    }
  }

  /// Contacts whose phone has sent this radio a MeshTrax DM or a MeshTrax
  /// ACK (one for a standard DM included), by key: their MeshTrax opens the
  /// DMs it is sent. Only a packet to me,
  /// sealed with the secret the two of us share, adds one; a photo or TRAX
  /// packet on a channel names its sender by two bytes of a key, which
  /// another key can share (owner, 2026-11-28). Kept between runs of the
  /// app; nothing takes a contact off ([_meshTraxStandard]).
  late final Set<String> _meshTraxContacts = () {
    final kept = {
      ...?PrefsManager.instance.getStringList(_meshTraxContactsPref),
    };
    // VERSION 0: the contacts on MeshTrax as this build first loads them,
    // before any is added, which [_meshTraxKnowsMe] starts from.
    if (PrefsManager.instance.getStringList(_meshTraxKnowsMePref) == null) {
      _meshTraxKnowsMeSeed = {...kept};
    }
    return kept;
  }();
  static const _meshTraxContactsPref = 'meshtrax_contacts';
  bool runsMeshTrax(String contactKeyHex) =>
      _meshTraxContacts.contains(contactKeyHex);

  /// The contacts on MeshTrax the user has chosen to send standard DMs to
  /// (owner, 2026-11-28: "Once we have someone on MeshTrax they stay there
  /// until the user presses a button ... it sticks in MeshTrax mode and
  /// only leaves when the user says so"). The app used to leave by itself
  /// after two tries with no MeshTrax ACK, and one lost ACK on a drive put
  /// two phones on standard DMs for an hour. Now only the button leaves,
  /// and a MeshTrax DM or ACK from them, or the button, comes back.
  late final Set<String> _meshTraxStandard = {
    ...?PrefsManager.instance.getStringList(_meshTraxStandardPref),
  };
  static const _meshTraxStandardPref = 'meshtrax_standard_by_user';

  /// Whether the user chose standard DMs for this contact on MeshTrax.
  bool meshTraxStandardByUser(String contactKeyHex) =>
      _meshTraxStandard.contains(contactKeyHex);

  /// Contacts on MeshTrax whose radio answered the standard DM that was the
  /// last try of a message, when their phone had answered none of its
  /// MeshTrax DMs: their radio is on and their MeshTrax is not running
  /// (field, 2026-12-02: three DMs to such a contact took a minute each,
  /// four or five MeshTrax tries unanswered, then the standard DM answered
  /// in under a second). DMs to them go as standard DMs from the first try
  /// until their phone sends a MeshTrax DM or ACK, as 1.12.2 does for a
  /// standard DM of mine when it runs again, the user taps the button, or
  /// [meshTraxNotAnsweringFor] has passed. The message box shows
  /// "Standard", as for the user's own choice. By key, when it was set;
  /// kept between runs of the app.
  late final Map<String, int> _meshTraxNotAnswering = {
    for (final entry
        in PrefsManager.instance.getStringList(_meshTraxNotAnsweringPref) ??
            const <String>[])
      if (entry.split(':') case [final key, final at]
          when int.tryParse(at) != null)
        key: int.parse(at),
  };
  static const _meshTraxNotAnsweringPref = 'meshtrax_not_answering';

  /// How long DMs to a contact whose MeshTrax did not answer go standard
  /// at most. VERSION 0: 1.12.1 sends no MeshTrax ACK for a standard DM
  /// from a phone it knows, so nothing of theirs would end it when their
  /// MeshTrax runs again; after this, a message tries MeshTrax once more.
  static const Duration meshTraxNotAnsweringFor = Duration(hours: 1);

  /// Whether DMs to this contact go standard while their MeshTrax does not
  /// answer ([_meshTraxNotAnswering]).
  bool meshTraxNotAnswering(String contactKeyHex) {
    final at = _meshTraxNotAnswering[contactKeyHex];
    if (at == null) return false;
    final since = DateTime.now().millisecondsSinceEpoch - at;
    return since >= 0 && since < meshTraxNotAnsweringFor.inMilliseconds;
  }

  void _setNotAnswering(String contactKeyHex, bool notAnswering) {
    if (notAnswering) {
      _meshTraxNotAnswering[contactKeyHex] =
          DateTime.now().millisecondsSinceEpoch;
    } else if (_meshTraxNotAnswering.remove(contactKeyHex) == null) {
      return;
    }
    unawaited(PrefsManager.instance.setStringList(_meshTraxNotAnsweringPref, [
      for (final MapEntry(:key, :value) in _meshTraxNotAnswering.entries)
        '$key:$value',
    ]));
    notifyListeners();
  }

  /// Whether a DM to this contact goes as MeshTrax's own packet. To a
  /// contact that reads version 1, only while Pathfinder runs here: a
  /// version-1 DM carries no route, only the repeaters this phone hears
  /// best, which Pathfinder keeps; without them it says nothing of where I
  /// am, and a standard DM goes, whose ACKs the radios send (owner,
  /// 2026-12-01: "use standard DM. Let the companion do the dual acks").
  bool sendsMeshTrax(String contactKeyHex) =>
      runsMeshTrax(contactKeyHex) &&
      !meshTraxStandardByUser(contactKeyHex) &&
      !meshTraxNotAnswering(contactKeyHex) &&
      (!readsMeshTraxVersion1(contactKeyHex) || meshTraxBest != null);

  /// Contacts whose phone reads version 1 of MeshTrax's DM and ACK
  /// (1.12.2): their last MeshTrax packet was version 1, or version 0 with
  /// [directReadsVersion1]. Every other contact on MeshTrax gets version 0,
  /// the only one 1.12.1 reads (docs/technical/dm-rules.md, "Two
  /// versions"). Kept between runs of the app.
  ///
  /// VERSION 0: when every phone reads version 1, this goes.
  late final Set<String> _meshTraxV1Contacts = {
    ...?PrefsManager.instance.getStringList(_meshTraxV1ContactsPref),
  };
  static const _meshTraxV1ContactsPref = 'meshtrax_v1_contacts';
  bool readsMeshTraxVersion1(String contactKeyHex) =>
      _meshTraxV1Contacts.contains(contactKeyHex);

  void _setReadsVersion1(String contactKeyHex, bool reads, String why) {
    final changed = reads
        ? _meshTraxV1Contacts.add(contactKeyHex)
        : _meshTraxV1Contacts.remove(contactKeyHex);
    if (!changed) return;
    _appDebugLogService?.info(
      '${_contacts.where((c) => c.publicKeyHex == contactKeyHex).firstOrNull?.name ?? contactKeyHex.substring(0, 8)} '
      '${reads ? "reads MeshTrax version 1" : "gets MeshTrax version 0 again"}: '
      '$why',
      tag: 'Connector',
    );
    unawaited(PrefsManager.instance.setStringList(
        _meshTraxV1ContactsPref, _meshTraxV1Contacts.toList()));
    notifyListeners();
  }

  /// Contacts whose phone knows this one runs MeshTrax: it has sent me a
  /// MeshTrax DM, or a MeshTrax ACK that answers a DM of mine. 1.12.1 takes
  /// any MeshTrax ACK as "MeshTrax again" and clears its user's Standard
  /// button, so such a contact on version 0 gets none for a standard DM of
  /// theirs ([_meshTraxHelloDue]). A contact already on MeshTrax when this
  /// list was first made counts as one: 1.12.1 itself answers no contact
  /// it knows.
  ///
  /// VERSION 0: only a version-0 contact needs it.
  late final Set<String> _meshTraxKnowsMe = () {
    // Loaded first: it keeps the contacts as they were before any was added.
    final contacts = _meshTraxContacts;
    final kept = PrefsManager.instance.getStringList(_meshTraxKnowsMePref);
    if (kept != null) return {...kept};
    final seeded = {...(_meshTraxKnowsMeSeed ?? contacts)};
    unawaited(PrefsManager.instance
        .setStringList(_meshTraxKnowsMePref, seeded.toList()));
    return seeded;
  }();
  Set<String>? _meshTraxKnowsMeSeed;
  static const _meshTraxKnowsMePref = 'meshtrax_knows_me';

  void _setKnowsMe(String contactKeyHex) {
    if (!_meshTraxKnowsMe.add(contactKeyHex)) return;
    unawaited(PrefsManager.instance
        .setStringList(_meshTraxKnowsMePref, _meshTraxKnowsMe.toList()));
  }

  /// Whether this radio can send a MeshTrax DM at all ([_sendMeshTraxDm]).
  /// Without it every DM is a standard one, and the message box is the
  /// standard box: a text only a MeshTrax DM holds would never be sent.
  bool get canSendMeshTraxDms {
    final opener = _passingCopyOpener;
    final me = _selfPublicKey;
    return _meshTraxPacketsAllowed &&
        opener != null &&
        me != null &&
        listEquals(opener.selfKey, me);
  }

  /// The button in the message box: standard DMs to this contact, or
  /// MeshTrax's again.
  void setMeshTraxStandard(String contactKeyHex, bool standard) {
    if (!standard) _setNotAnswering(contactKeyHex, false);
    final changed = standard
        ? _meshTraxStandard.add(contactKeyHex)
        : _meshTraxStandard.remove(contactKeyHex);
    if (!changed) return;
    unawaited(PrefsManager.instance
        .setStringList(_meshTraxStandardPref, _meshTraxStandard.toList()));
    notifyListeners();
  }

  /// [toMe]: a DM or an ACK of theirs to this radio, which also ends the
  /// user's choice of standard DMs for them.
  void _setRunsMeshTrax(String contactKeyHex, bool runs, {bool toMe = false}) {
    if (toMe) setMeshTraxStandard(contactKeyHex, false);
    // Any MeshTrax packet of theirs: their MeshTrax runs, and a standard
    // DM of mine still waiting for their radio's ACK says nothing against
    // it.
    if (runs) {
      _setNotAnswering(contactKeyHex, false);
      _meshTraxStandardLastTries.removeWhere((_, v) => v.key == contactKeyHex);
    }
    final changed = runs
        ? _meshTraxContacts.add(contactKeyHex)
        : _meshTraxContacts.remove(contactKeyHex);
    if (!changed) return;
    unawaited(PrefsManager.instance
        .setStringList(_meshTraxContactsPref, _meshTraxContacts.toList()));
    notifyListeners();
  }

  /// A MeshTrax ACK from [contact] was opened.
  void Function(Contact contact, DirectAck ack)? onMeshTraxAckHeard;

  /// The repeaters this radio hears best where it is now, from Pathfinder,
  /// for every MeshTrax DM and ACK it sends: each its code ([width] bytes)
  /// then one byte, the level in whole dB plus 128, or 0 when the level is
  /// not known (meshtrax.proto). Null while Pathfinder does not run; empty
  /// when it knows none. The repeaters that hear this radio go in no packet:
  /// each phone keeps those itself (owner, 2026-12-01: "We keep track of the
  /// repeaters that hear us, we don't want anyone telling us that").
  Uint8List Function(int width)? meshTraxBest;

  /// The repeaters [contact]'s phone said it hears, the best first, and, from
  /// 1.12.1 only, the repeaters that hear it: [width] bytes a code.
  void Function(Contact contact, Uint8List hears, Uint8List heardBy, int width)?
      onMeshTraxEnds;

  /// What MeshTrax's DM and ACK say that the firmware's never do, for
  /// Pathfinder.
  ///
  /// A try of a DM of mine sent on [route] and given up as failed did
  /// arrive: their ACK of a later try lists it, or their DM names it. Its
  /// own ACK was lost. [number] and [tryNumber] name it, as
  /// [onSendAttemptResult]'s.
  void Function(Contact contact, PathSelection route,
      {int? number, int? tryNumber})? onMeshTraxTryArrived;

  /// A try of a DM of mine (any DM) on [route], told failed at its
  /// timeout, was acked after all: its ACK came late. [hopsHeard]: as the
  /// failure was told. [showsEnd], [number] and [tryNumber] as
  /// [onSendAttemptResult]'s.
  void Function(Contact contact, PathSelection route, int? hopsHeard,
      {bool showsEnd, int? number, int? tryNumber})? onSendArrivedAfterAll;

  /// A flooded ACK of mine, of any kind (a MeshTrax ACK, the radio's own
  /// ACK or path reply, a second ACK), heard as a repeater passed it on
  /// along [pathBytes]: its first repeater heard me, and is proved; it is
  /// not heard, only the last repeater on the path is. [ack] tells one ACK
  /// from another.
  void Function(String ack, Uint8List pathBytes, int stride)? onOwnAckEcho;

  /// An ACK of mine sent on [route] did not arrive in time: they sent the
  /// message again. It answered try [tryNumber] of their message [number].
  void Function(Contact contact, PathSelection route,
      {required int number, required int tryNumber})? onMeshTraxAckLost;

  /// A flood of mine reached them by [path], their ACK says: what a path
  /// reply says of a firmware DM, which the radio never sends for one of
  /// MeshTrax's.
  void Function(Contact contact, Uint8List path, int width)?
      onMeshTraxFloodPath;

  /// A flooded MeshTrax DM of mine to [contact], heard as a repeater passed
  /// it on along [pathBytes]: its first repeater heard me.
  void Function(Contact contact, Uint8List pathBytes, int stride)?
      onOwnMeshTraxFloodEcho;

  /// A flood of mine reached them, too far for their ACK to name every
  /// repeater it passed: the [first] heard me, the [last] reached them.
  void Function(Contact contact, Uint8List first, Uint8List last, int width)?
      onMeshTraxFloodEnds;

  /// An ACK of mine sent on [route] reached them: their next DM says so.
  /// It answered try [tryNumber] of their message [number]. [passedOn]:
  /// its first repeater was heard passing it on (true), was listened for
  /// and passed neither copy on (false), or could not be listened for
  /// (null).
  void Function(Contact contact, PathSelection route,
      {required int number,
      required int tryNumber,
      bool? passedOn})? onMeshTraxAckArrived;

  /// A routed DM or ACK of theirs was heard after it had passed the
  /// repeaters [travelled], in that order, [width] bytes a code: each link
  /// between them carried it. (A flood's path is in the open and is read
  /// from the raw feed; a routed packet's is only inside it.)
  void Function(Uint8List travelled, int width)? onMeshTraxRouteTravelled;

  // The tries of a MeshTrax DM that have arrived, by sender and message
  // number, and the tries already answered.
  final Map<String, int> _meshTraxTriesArrived = {};
  final Set<String> _meshTraxAcked = {};

  // MeshTrax DMs of theirs handed to the message intake, by payload.
  final Set<String> _meshTraxHandedOver = {};

  // The ways the ACKs of one MeshTrax DM have gone, in order, by sender and
  // message number ([_sendMeshTraxAck]).
  final Map<String, List<PathSelection?>> _meshTraxAckWays = {};
  // By message, the way an ACK of it went whose first repeater, heard here
  // lately, passed neither copy on.
  final Map<String, String> _meshTraxAckSilentWay = {};

  // The route the last ACK of each of those messages went on, and the
  // route of each ACK by its try, until their next DM says which reached
  // them.
  final Map<String, ({PathSelection route, int tryNumber})>
      _meshTraxAckRoute = {};
  final Map<String, PathSelection> _meshTraxAckRouteByTry = {};
  // By message and try: whether the first repeater of that ACK's route was
  // heard passing it on (false: listened for, neither copy heard).
  final Map<String, bool> _meshTraxAckPassedOn = {};

  // By contact: the newest ACK of theirs that answered a try of mine, told
  // back to them in my next DM (DirectMessage.ack_heard).
  final Map<String, ({int number, int tryNumber})> _meshTraxAckHeardLast = {};

  // By contact: the newest DM of theirs that arrived here, and when, told
  // back to them in my next DMs (DirectMessage.got) for as long as a late
  // ACK still counts with them ([TimeoutHelper.lateAckWindow]).
  final Map<String, ({int number, DateTime at})> _meshTraxGotLast = {};

  // Routed packets of theirs already told to Pathfinder
  // ([onMeshTraxRouteTravelled]), by payload: how many repeaters of the
  // route were told.
  final Map<String, int> _meshTraxTravelledTold = {};
  final Set<String> _meshTraxTailTold = {};

  // Contacts told, since the app started, that this phone runs MeshTrax
  // ([_meshTraxHello]): how many times, when last, and the time of the
  // standard DM of theirs it answered last.
  final Map<String, ({int count, DateTime last, int dm})> _meshTraxHelloSent =
      {};

  /// How long after hello number [count] a contact still not known to run
  /// MeshTrax may be told again: ten minutes after the first, an hour
  /// after each one since. A hello that was lost left two phones on
  /// standard DMs (field, 2026-11-28), so it is said again; but nobody
  /// answers one, and most contacts run a stock app and never will, so not
  /// often (owner, 2026-11-28).
  @visibleForTesting
  static Duration meshTraxHelloGap(int count) =>
      count <= 1 ? const Duration(minutes: 10) : const Duration(hours: 1);

  // My own MeshTrax DMs. A message's number, by contact, time and text: it
  // starts from the clock, so a restarted app never reuses one the other
  // phone has answered. The tries of a message that went as MeshTrax's
  // packet; and for each try sent, the ACK code the retry ladder waits on,
  // its message, and the packet every copy of it is.
  // From the clock, so a number is not used again after a restart. A phone
  // whose clock is set before 2026 would start below zero, which no
  // MeshTrax reads; it starts at a number drawn anew, not at 1, which the
  // other phone would remember from the run before.
  int _nextMeshTraxNumber = () {
    final fromClock =
        DateTime.now().millisecondsSinceEpoch ~/ 1000 - 1767225600;
    return fromClock > 0 ? fromClock : 1 + math.Random().nextInt(1 << 30);
  }();
  final Map<String, int> _meshTraxNumbers = {};
  final Map<String, Set<int>> _meshTraxTried = {};
  // The standard DMs sent as the last try of a message none of whose
  // MeshTrax tries got a MeshTrax ACK, by ACK code.
  final Map<String, ({String key, String message})>
      _meshTraxStandardLastTries = {};
  final Map<
      String,
      ({
        int code,
        String message,
        PathSelection route,
        int width,
        Uint8List packet,
      })> _meshTraxSent = {};

  /// A flood must still be heard after this many repeaters have added
  /// their codes to it ([MeshTraxPacket.roomFor]), when the contact is not
  /// known to be farther.
  static const int _meshTraxFloodHops = 8;

  /// Repeaters allowed for beyond a contact's known distance: a flood's
  /// copies do not all take the shortest way.
  static const int _meshTraxFloodMargin = 2;

  /// Whether [text] to [contact] can go as a standard DM at all. Packed, a
  /// MeshTrax DM holds more typed text than the firmware's own message.
  bool _fitsStandardDm(Contact contact, String text) =>
      utf8.encode(prepareContactOutboundText(contact, text)).length <=
      maxContactMessageBytes();

  /// How many repeaters a flood to [contact] must still be heard after
  /// (owner, 2026-11-28: "people in San Francisco ... are many times more
  /// than 8 hops away"). MeshTrax's packets are read by the app from the
  /// radio's RX log, which leaves out any packet over 173 bytes, and a flood
  /// grows by a code at every repeater: sized for 8, a full DM was never
  /// seen by a phone 9 repeaters away. Their best known distance
  /// ([estimatedHopsTo]) and a margin, never under 8, and never more than a
  /// path can hold.
  int _meshTraxFloodHopsTo(Contact contact) => math.min(
        maxPathSize ~/ _pathHashByteWidth,
        math.max(
          _meshTraxFloodHops,
          (_knownHopsTo(contact) ?? 0) + _meshTraxFloodMargin,
        ),
      );

  // By contact: the most repeaters a flood of theirs has arrived by, and
  // the day (since 1970) it did. Kept across restarts.
  late final Map<String, ({int hops, int day})> _farthestFloodHops = {
    for (final row
        in PrefsManager.instance.getStringList(_floodHopsPref) ?? const [])
      if (row.split(':') case [final key, final hops, final day])
        if (int.tryParse(hops) != null && int.tryParse(day) != null)
          key: (hops: int.parse(hops), day: int.parse(day)),
  };
  // Not "meshtrax_flood_hops": what builds 263 to 267 saved there was the
  // longest copy heard of each flood, not the first to arrive.
  static const _floodHopsPref = 'meshtrax_flood_distance';

  /// A longer distance replaces a shorter at once; a shorter replaces a
  /// longer only when that one is this many days old: they may have moved
  /// nearer, and one flood by a short way is not that.
  static const int _floodHopsKeepDays = 30;

  /// A flood from the contact [keyHex] arrived by [hops] repeaters (owner's
  /// review, 2026-11-28). Their best known distance is otherwise trusted
  /// for an hour, an advert stops after 8 repeaters by default
  /// (simple_repeater MyMesh.cpp, flood_max_advert), and a flood sized for
  /// 8 is not seen by a phone farther away: what their own floods showed is
  /// remembered.
  void _noteFloodHopsFrom(String keyHex, int hops) {
    if (hops <= 0) return;
    final today = DateTime.now().millisecondsSinceEpoch ~/ 86400000;
    final known = _farthestFloodHops[keyHex];
    if (known != null &&
        hops <= known.hops &&
        today - known.day <= _floodHopsKeepDays) {
      return;
    }
    _farthestFloodHops.remove(keyHex);
    _farthestFloodHops[keyHex] = (hops: hops, day: today);
    while (_farthestFloodHops.length > 500) {
      _farthestFloodHops.remove(_farthestFloodHops.keys.first);
    }
    unawaited(PrefsManager.instance.setStringList(_floodHopsPref, [
      for (final e in _farthestFloodHops.entries)
        '${e.key}:${e.value.hops}:${e.value.day}',
    ]));
  }

  /// The most packed bytes of text ([MeshTraxDmText.pack]) a MeshTrax DM to
  /// [contact] carries on any try, a flood or a route: what the message box
  /// counts against, since the way is not chosen until the message is sent
  /// (owner, 2026-11-28: "let's start with the one we know will go MeshTrax
  /// DM"). A flood leaves room for the codes its repeaters add; a routed
  /// try starts with its whole route on it and carries the route's ends
  /// inside, and beyond four repeaters holds less than the flood. 124 to a
  /// contact with at most one repeater between, about 112 to most, less to
  /// one far away. Worked out from the packet as a later try builds it; a
  /// try on a route longer than allowed for here goes the firmware's way
  /// ([_sendMeshTraxDm]).
  ///
  /// To a contact that reads version 1 no route goes inside, and room is
  /// kept for the one repeater I hear best that every version-1 DM carries.
  int meshTraxDmTextRoomFor(Contact contact) {
    final width = _pathHashByteWidth;
    final lean = readsMeshTraxVersion1(contact.publicKeyHex);
    int left(int pathBytes, bool scoped, {List<int>? route, int hops = 0}) =>
        MeshTraxPacket.roomFor(pathBytes: pathBytes, scoped: scoped) -
        frameDirect(
          DirectMessage(
            number: _nextMeshTraxNumber,
            // Any try after the first carries its number: two bytes.
            tryNumber: 1,
            time: 0xFFFFFFFF,
            codeBytes: width == 2 ? 0 : width,
            packing: textSmaz,
            route: lean ? null : route,
            routeHops: lean ? 0 : hops,
            hears: lean ? Uint8List(width + 1) : null,
          ).encode(),
          senderSortsAbove: false,
        ).length -
        // The text's own tag and length: one byte each up to 127 bytes.
        2;
    final flood = left(
      _meshTraxFloodHopsTo(contact) * width,
      _passingCopyScopeKey != null,
    );
    // A route as long as they are known to be away, and the margin; their
    // distance not known, as for a flood.
    final routeHops = math.min(
      maxPathSize ~/ width,
      (_knownHopsTo(contact) ?? _meshTraxFloodHops) + _meshTraxFloodMargin,
    );
    final inside =
        MeshTraxRouteEnds.of(Uint8List(routeHops * width), width);
    final routed = left(
      routeHops * width,
      false,
      route: inside.bytes,
      hops: inside.hops,
    );
    return math.min(flood, routed);
  }

  /// How many repeaters away [contact] is known to be: the most of their
  /// best known distance and what their own floods showed. Null: not known.
  int? _knownHopsTo(Contact contact) {
    final best = math.max(
      estimatedHopsTo(contact) ?? -1,
      _farthestFloodHops[contact.publicKeyHex]?.hops ?? -1,
    );
    return best < 0 ? null : best;
  }

  /// Whether this radio sends MeshTrax's own DM, ACK and hello: its
  /// firmware can send a packet the app built, and it writes repeater codes
  /// of two bytes or more (owner, 2026-11-28: "We do not use our MeshTrax DM
  /// on 1-byte. Just standard DM"). A 1-byte code is shared by several
  /// repeaters, and neither end's Pathfinder can use a path written in
  /// them. A MeshTrax DM that arrives is still shown, with no ACK of ours;
  /// such a radio sends none of these packets, so nobody marks its user.
  bool get _meshTraxPacketsAllowed =>
      (_firmwareVerCode ?? 0) >= 13 && _pathHashByteWidth >= 2;

  static void _cap(Map<String, Object?> map) {
    while (map.length > 64) {
      map.remove(map.keys.first);
    }
  }

  /// A packet of MeshTrax's own from the radio's RX log ([MeshTraxPacket]):
  /// a DM or its ACK between this radio and a contact, opened from whichever
  /// copy was heard, routed or flooded, with hops to go or none. The radio
  /// knows no channel for it and leaves it alone. True when the packet is
  /// one of these, whatever was done with it.
  bool _openMeshTraxPacket(_RawPacket packet, int snrByte) {
    final opener = _passingCopyOpener;
    final me = _selfPublicKey;
    final p = packet.payload;
    if (opener == null ||
        me == null ||
        !listEquals(opener.selfKey, me) ||
        p.length < 4) {
      return false;
    }
    for (final contact in _contacts) {
      final key = contact.publicKey;
      if (key.length != pubKeySize) continue;
      final toMe = p[0] == me[0] && p[1] == key[0];
      final fromMe = p[1] == me[0] && p[0] == key[0];
      if (!toMe && !fromMe) continue;
      final secret = opener.sharedSecret(key);
      if (secret == null) continue;
      final opened = MeshTraxPacket.open(secret, p);
      if (opened == null) continue;
      final framed = unframeDirect(opened.blob);
      // A later version's body is not read.
      if (framed == null) return true;
      if (framed.senderSortsAbove != _keySortsAbove(key, me)) {
        // A packet of my own, heard as a repeater passes it on.
        if (opened.dataType == dataTypeMeshTraxDm) {
          final dm = DirectMessage.decode(framed.message);
          if (dm != null) _ownMeshTraxDmHeard(contact, dm, packet);
        } else if (opened.dataType == dataTypeMeshTraxAck) {
          _ownMeshTraxAckHeard(packet);
        }
        return true;
      }
      final carriesWay = framed.version == directVersion0;
      if (opened.dataType == dataTypeMeshTraxDm) {
        final dm = DirectMessage.decode(framed.message);
        if (dm == null) return true;
        _noteMeshTraxVersion(contact, framed.readsVersion1);
        _meshTraxDmHeard(contact, secret, dm, packet, snrByte,
            carriesWay: carriesWay);
      } else if (opened.dataType == dataTypeMeshTraxAck) {
        final ack = DirectAck.decode(framed.message);
        if (ack == null) return true;
        _noteMeshTraxVersion(contact, framed.readsVersion1);
        _meshTraxAckHeard(contact, ack, packet, snrByte,
            carriesWay: carriesWay);
      }
      return true;
    }
    return false;
  }

  /// A MeshTrax packet from [contact] says which version they read: version
  /// 1, or version 0 with [directReadsVersion1], is 1.12.2 or later; version
  /// 0 without it, 1.12.1. The newest packet decides.
  ///
  /// VERSION 0: goes with version 0.
  void _noteMeshTraxVersion(Contact contact, bool readsVersion1) =>
      _setReadsVersion1(
        contact.publicKeyHex,
        readsVersion1,
        readsVersion1
            ? 'its packet says so'
            : 'its packet is version 0 without the bit (1.12.1)',
      );

  /// The repeaters a MeshTrax packet from a contact had passed when this
  /// copy was heard, first one first ([start]): a flood's path, or the route
  /// the packet says it was sent on ([carried]) less the hops this copy
  /// still had to go. Null when the two do not fit together.
  ///
  /// A long route is carried as its ends only ([MeshTraxRouteEnds];
  /// [carriedHops] is then the whole route's count): [start] is as much of
  /// its first two repeaters as the copy had passed, and [end] its last two
  /// once it has passed them all. The middle is not known from the packet.
  static ({Uint8List start, Uint8List? end})? _meshTraxTravelled(
    _RawPacket packet,
    Uint8List carried,
    int carriedHops,
    int width,
  ) {
    if (packet.isFlood) {
      return (start: Uint8List.fromList(packet.pathBytes), end: null);
    }
    if (!MeshTraxRouteEnds.isEnds(carried, carriedHops, width)) {
      final passed = carried.length - packet.pathBytes.length;
      if (passed < 0 ||
          !listEquals<int>(carried.sublist(passed), packet.pathBytes)) {
        return null;
      }
      return (start: carried.sublist(0, passed), end: null);
    }
    final left = packet.pathBytes.length ~/ width;
    final passed = carriedHops - left;
    if (passed < 0) return null;
    // What is still to go ends as the route does.
    const kept = MeshTraxRouteEnds.kept;
    final tail = carried.sublist(kept * width);
    final same = math.min(left, kept) * width;
    if (!listEquals<int>(
      packet.pathBytes.sublist(packet.pathBytes.length - same),
      tail.sublist(tail.length - same),
    )) {
      return null;
    }
    return (
      start: carried.sublist(0, math.min(passed, kept) * width),
      end: left == 0 ? tail : null,
    );
  }

  /// Pathfinder is told what a MeshTrax packet from [contact] shows: the
  /// first repeater on [travelled] heard them, and with none on it they
  /// reached this radio with no repeater between. A flood as a flooded DM
  /// the app opened ([onFloodCopyOpened]); a routed packet on its own hook
  /// ([onRoutedCopyOpened]), since only its first repeater was asked.
  ///
  /// A routed packet's repeaters are written inside it, [carriedWidth]
  /// bytes a code, and Pathfinder is told of the links between them too
  /// ([onMeshTraxRouteTravelled]), once for each, however many copies of
  /// the packet are heard along its way. Of a route carried as its ends
  /// only, the links inside each end, and none across the middle.
  void _meshTraxHeardFrom(
    Contact contact,
    ({Uint8List start, Uint8List? end})? travelled,
    _RawPacket packet,
    int snrByte,
    int carriedWidth, {
    required bool wholeWay,
  }) {
    if (travelled == null) return;
    final width = packet.isFlood ? packet.hashSize : carriedWidth;
    if (packet.isFlood) {
      onFloodCopyOpened?.call(contact.publicKeyHex, travelled.start, width,
          snrByte.toSigned(8), Uint8List.fromList(packet.payload));
    } else {
      onRoutedCopyOpened?.call(contact.publicKeyHex, travelled.start, width,
          snrByte.toSigned(8), Uint8List.fromList(packet.payload),
          wholeWay: wholeWay);
    }
    if (packet.isFlood) return;
    final fingerprint = String.fromCharCodes(packet.payload);
    final end = travelled.end;
    if (end != null &&
        end.length >= 2 * width &&
        _remember(_meshTraxTailTold, fingerprint)) {
      onMeshTraxRouteTravelled?.call(end, width);
    }
    final start = travelled.start;
    final hops = start.length ~/ width;
    final told = _meshTraxTravelledTold[fingerprint] ?? 0;
    if (hops < 2 || hops <= told) return;
    _meshTraxTravelledTold[fingerprint] = hops;
    _cap(_meshTraxTravelledTold);
    // From the last repeater told of, so the link to the next is counted.
    onMeshTraxRouteTravelled?.call(
      start.sublist((told == 0 ? 0 : told - 1) * width),
      width,
    );
  }

  static bool _keySortsAbove(Uint8List a, Uint8List b) {
    for (var i = 0; i < a.length && i < b.length; i++) {
      if (a[i] != b[i]) return a[i] > b[i];
    }
    return false;
  }

  /// A MeshTrax DM from [contact]: handed to the usual intake as the radio
  /// hands over a DM it opened (the tries of one message carry one time and
  /// one text, so they are one message there), and answered with MeshTrax's
  /// ACK, once for each try, on this phone's own best route to them.
  ///
  /// [carriesWay]: a version-0 DM, which carries the route it was sent on.
  /// A routed version-1 DM carries none, and says nothing of the repeaters
  /// it passed: a copy with no hops left is not taken as one with no
  /// repeater between.
  void _meshTraxDmHeard(
    Contact contact,
    Uint8List secret,
    DirectMessage dm,
    _RawPacket packet,
    int snrByte, {
    required bool carriesWay,
  }) {
    final text = MeshTraxDmText.unpack(dm.packing, dm.text);
    final me = _selfPublicKey;
    if (text == null || me == null) return;
    _setRunsMeshTrax(contact.publicKeyHex, true, toMe: true);
    _setKnowsMe(contact.publicKeyHex);
    // Before the ACK's route is chosen: it then goes by the repeater that
    // just heard them.
    final codeBytes = dm.codeBytes == 0 ? 2 : dm.codeBytes;
    final travelled = carriesWay || packet.isFlood
        ? _meshTraxTravelled(packet, dm.route, dm.routeHops, codeBytes)
        : null;
    _meshTraxHeardFrom(contact, travelled, packet, snrByte, codeBytes,
        wholeWay: packet.isFlood ||
            !MeshTraxRouteEnds.isEnds(dm.route, dm.routeHops, codeBytes));
    if (dm.hears.isNotEmpty || dm.heardBy.isNotEmpty) {
      onMeshTraxEnds?.call(contact, dm.hears, dm.heardBy, codeBytes);
    }
    final head = <int>[
      respCodeContactMsgRecvV3,
      snrByte & 0xFF,
      0,
      0,
      ...contact.publicKey.sublist(0, 6),
      packet.isFlood ? packet.pathLenRaw : 0xFF,
      txtTypePlain,
      dm.time & 0xFF,
      (dm.time >> 8) & 0xFF,
      (dm.time >> 16) & 0xFF,
      (dm.time >> 24) & 0xFF,
    ];
    // Once for each packet, on its first copy, as the radio hands over a
    // DM it opened: a later copy came a longer way, and would be taken
    // for how far away they are ([_noteFloodHopsFrom]). The next try is
    // another packet.
    if (_remember(_meshTraxHandedOver, String.fromCharCodes(packet.payload))) {
      _handOpened(
        Uint8List.fromList([...head, ...utf8.encode(text)]),
        from: contact.publicKeyHex,
        meshTraxPath: packet.isFlood ? packet.pathBytes : Uint8List(0),
      );
    }

    if (!_meshTraxPacketsAllowed) return;
    // An ACK of mine that reached them: the way it went works.
    final heard = dm.ackHeardOf;
    final arrivedOn = heard == null
        ? null
        : _meshTraxAckRouteByTry.remove(
            '${contact.publicKeyHex}:${heard.number}:${heard.tryNumber}');
    if (arrivedOn != null) {
      // Not also the ACK a later try is taken to have lost.
      final answered = '${contact.publicKeyHex}:${heard!.number}';
      if (_meshTraxAckRoute[answered]?.tryNumber == heard.tryNumber) {
        _meshTraxAckRoute.remove(answered);
      }
      onMeshTraxAckArrived?.call(contact, arrivedOn,
          number: heard.number,
          tryNumber: heard.tryNumber,
          passedOn: _meshTraxAckPassedOn
              .remove('$answered:${heard.tryNumber}'));
    }
    if (dm.got != 0) _meshTraxGotHeard(contact, dm.got, dm.gotTries);
    // VERSION 0 names no DM of mine.
    if (!carriesWay) _meshTraxTriesNotArrived(contact, dm.got, dm.gotTries);
    final message = '${contact.publicKeyHex}:${dm.number}';
    // A try of 32 or more has no bit of its own: it sets none
    // ([bitNamesTry]).
    final arrived = (_meshTraxTriesArrived.remove(message) ?? 0) |
        (dm.tryNumber < 32 ? 1 << dm.tryNumber : 0);
    _meshTraxTriesArrived[message] = arrived;
    if (_meshTraxTriesArrived.length > 64) {
      _meshTraxTriesArrived.remove(_meshTraxTriesArrived.keys.first);
    }
    _meshTraxGotLast[contact.publicKeyHex] =
        (number: dm.number, at: DateTime.now());
    _cap(_meshTraxGotLast);
    // A flooded try comes as several copies. Its ACK waits a moment
    // ([meshTraxFloodAnswerWaitMs]), so as not to flood among them, and
    // says the way of the copy heard best ([DirectAck.cameBy]): the first
    // copy came the shortest way, often over the weakest link.
    final tryKey = '$message:${dm.tryNumber}';
    // Which copy this phone opened, and the fewest hops still to go of any
    // copy heard before its ACK went, for the log: no packet carries it
    // (which-copy study, 2026-12-17: logged first, decided after a drive).
    final left = packet.isFlood ? null : packet.hopCount;
    final seen = _meshTraxCopiesHeard[tryKey];
    if (seen == null) {
      _meshTraxCopiesHeard[tryKey] = (opened: _copyText(packet), fewest: left);
      _cap(_meshTraxCopiesHeard);
    } else if (left != null && left < (seen.fewest ?? left + 1)) {
      _meshTraxCopiesHeard[tryKey] = (opened: seen.opened, fewest: left);
    }
    // A routed try heard first straight from them: its repeater's copy has
    // fewer hops ahead. Heard, the repeat is over and the ACK goes now.
    final passOn = _meshTraxPassOnWaits[tryKey];
    if (passOn != null) {
      if (!packet.isFlood &&
          packet.pathBytes.length < passOn.copy.packet.pathBytes.length) {
        passOn.timer.cancel();
        _meshTraxPassOnWaits.remove(tryKey);
        passOn.answer(heard: true);
      }
      return;
    }
    final waiting = _meshTraxFloodCopies[tryKey];
    if (waiting != null) {
      if (packet.isFlood && snrByte.toSigned(8) > waiting.snrByte.toSigned(8)) {
        waiting
          ..packet = packet
          ..travelled = travelled
          ..snrByte = snrByte;
      }
      return;
    }
    if (!_remember(_meshTraxAcked, tryKey)) return;
    // They sent it again: the ACK of the try before did not reach them in
    // time. Said before this ACK's route is chosen.
    final lost = _meshTraxAckRoute.remove(message);
    if (lost != null) {
      final way = lost.route;
      _appDebugLogService?.info(
        'MeshTrax DM ${dm.number} from ${contact.name} sent again: the ACK '
        'on ${PathHelper.formatPathHex(way.pathBytes, stride: way.hashSize)} '
        'did not reach them',
        tag: 'Connector',
      );
      onMeshTraxAckLost?.call(contact, way,
          number: dm.number, tryNumber: lost.tryNumber);
    }

    void answer(
      _RawPacket packet,
      ({Uint8List start, Uint8List? end})? travelled,
      int snrByte,
    ) {
      final ack = DirectAck(
        number: dm.number,
        tryNumber: dm.tryNumber,
        triesArrived: _meshTraxTriesArrived[message] ?? arrived,
        // In version 1, only for a flood: no path reply tells its sender
        // the way it took (owner, 2026-12-01: kept for floods).
        cameBy: packet.isFlood ||
                !readsMeshTraxVersion1(contact.publicKeyHex)
            ? travelled?.start
            : null,
        level: (snrByte.toSigned(8) / 4).round(),
      );
      final way = _sendMeshTraxAck(
        contact,
        secret,
        ack,
        TimeoutHelper.ackDelayMs,
        message: message,
        // A flooded message is answered by flood, as MeshCore answers its
        // own flooded DMs. A routed ACK back along the flood's way needs
        // every link of it (field, 2026-11-30: 2 of 16 arrived; route
        // study, 2026-12-04: a DM's first flood, answered so, delivered 3
        // of 48, answered by flood 32 of 53).
        byFlood: packet.isFlood,
        cameByWidth: packet.isFlood ? packet.hashSize : codeBytes,
        ifUnsent: () => _meshTraxAcked.remove(tryKey),
      );
      final ackRoute = _meshTraxAckRoute[message];
      if (ackRoute != null) {
        _meshTraxAckRouteByTry[tryKey] = ackRoute.route;
        _cap(_meshTraxAckRouteByTry);
      }
      _appDebugLogService?.info(
        'MeshTrax DM ${dm.number} from ${contact.name}, try ${dm.tryNumber}: '
        'its ACK goes $way',
        tag: 'Connector',
      );
      final copies = _meshTraxCopiesHeard.remove(tryKey);
      if (copies != null) {
        _appDebugLogService?.info(
          'MeshTrax DM ${dm.number} from ${contact.name}, try '
          '${dm.tryNumber}: opened its copy ${copies.opened}; fewest hops '
          'still to go heard before its ACK: '
          '${copies.fewest ?? 'none routed'}; '
          'its ACK says it hears ${_hearsText(ack.hears, ack.codeBytes)}',
          tag: 'Connector',
        );
      }
    }

    // Routed, and heard before its repeater passed it on: an ACK sent now
    // lands on that repeat and both are lost at the sender (field
    // 2026-12-01: answered 200 ms after the copy straight from them, lost,
    // the DM delivered 79 s later; 2 of 2 on 11-29). It waits for the
    // repeat to be heard, [meshTraxPassOnWaitMs] at most, then goes as it
    // would have (owner, 2026-12-01: "wait for the pass-on").
    if (!packet.isFlood &&
        packet.pathBytes.isNotEmpty &&
        meshTraxPassOnWaitMs > 0) {
      final copy = _MeshTraxFloodCopy(packet, travelled, snrByte);
      void go({required bool heard}) {
        // The link went: not answered, so a copy heard next is.
        if (!isConnected || _selfPublicKey == null) {
          _meshTraxAcked.remove(tryKey);
          return;
        }
        appLogger.info(
          'MeshTrax DM from ${contact.name} heard before its repeater passed '
          'it on: answered ${heard ? 'after the pass-on' : 'after ${meshTraxPassOnWaitMs ~/ 1000} s, pass-on not heard'}',
          tag: 'Connector',
        );
        answer(copy.packet, copy.travelled, copy.snrByte);
      }
      _meshTraxPassOnWaits[tryKey] = (
        copy: copy,
        answer: go,
        timer: Timer(Duration(milliseconds: meshTraxPassOnWaitMs), () {
          if (_meshTraxPassOnWaits.remove(tryKey) != null) go(heard: false);
        }),
      );
      return;
    }
    if (!packet.isFlood || meshTraxFloodAnswerWaitMs <= 0) {
      answer(packet, travelled, snrByte);
      return;
    }
    final copy = _MeshTraxFloodCopy(packet, travelled, snrByte);
    _meshTraxFloodCopies[tryKey] = copy;
    Timer(Duration(milliseconds: meshTraxFloodAnswerWaitMs), () {
      _meshTraxFloodCopies.remove(tryKey);
      // The link went: not answered, so a copy heard next is.
      if (!isConnected || _selfPublicKey == null) {
        _meshTraxAcked.remove(tryKey);
        return;
      }
      appLogger.info(
        'MeshTrax DM from ${contact.name} came as a flood: answered by '
        'flood, the copy heard best at ${copy.snrByte.toSigned(8) / 4} dB',
        tag: 'Connector',
      );
      answer(copy.packet, copy.travelled, copy.snrByte);
    });
  }

  // By try of a DM of theirs: the copy this phone opened, and the fewest
  // hops still to go of a routed copy heard since (null: none).
  final Map<String, ({String opened, int? fewest})> _meshTraxCopiesHeard = {};

  /// Which copy of a packet [packet] is, for the log: the hops it still had
  /// to go, or the flood's first repeater.
  static String _copyText(_RawPacket packet) {
    final width = packet.hashSize;
    final hops = PathHelper.formatPathHex(packet.pathBytes, stride: width);
    if (!packet.isFlood) {
      return 'with ${packet.hopCount} hops still to go'
          '${packet.hopCount > 0 ? ' ($hops)' : ''}';
    }
    return packet.hopCount > 0
        ? 'by flood, first heard by '
            '${PathHelper.firstHopHex(packet.pathBytes, stride: width)} '
            '($hops)'
        : 'by flood, straight from them';
  }

  /// The repeaters a MeshTrax packet says its sender hears best
  /// ([DirectAck.hears]), for the log: each its code and level.
  static String _hearsText(Uint8List hears, int codeBytes) {
    final said = [
      for (final r in repeaterLevels(hears, codeBytes))
        '${PathHelper.hopHex(r.code)} ${r.level == null ? '?' : '${r.level} dB'}',
    ].join(', ');
    return said.isEmpty ? 'none' : said;
  }

  /// How long the ACK of a flooded MeshTrax DM waits for the flood's other
  /// copies. 0, in a test: answered at once on the first copy.
  @visibleForTesting
  int meshTraxFloodAnswerWaitMs = TimeoutHelper.floodAnswerWaitMs;
  final _meshTraxFloodCopies = <String, _MeshTraxFloodCopy>{};

  /// How long the ACK of a routed MeshTrax DM, heard before its repeater
  /// passed it on, waits for that pass-on. 0, in a test: answered at once.
  @visibleForTesting
  int meshTraxPassOnWaitMs = TimeoutHelper.passOnAnswerWaitMs;
  final _meshTraxPassOnWaits = <String,
      ({
        _MeshTraxFloodCopy copy,
        void Function({required bool heard}) answer,
        Timer timer,
      })>{};

  /// Sends [ack] to [contact] on this phone's own way to them, written
  /// into the ACK. Returns how it went, for the log.
  ///
  /// With Pathfinder running the way is Pathfinder's, chosen as a DM's is
  /// (DM rules, section 1), and never the route the radio holds: that one
  /// was learned where the contact was, and after they move it leads to
  /// where they are no longer, with nothing to say so (owner, 2026-11-27:
  /// "if we do not know the way back, we send an ACK flood"). The tries of
  /// one [message] are answered on different ways, so a way that lost one
  /// ACK is not given the next: Pathfinder's first, then its next for each
  /// further try, then by flood. [byFlood]: a flooded DM's, with Pathfinder
  /// running.
  ///
  /// The way their packet came tells Pathfinder who heard them and which
  /// links carry, before this is called ([_meshTraxHeardFrom]): where they
  /// are now (owner, 2026-11-29: "my DM was the new MeshTrax one and it
  /// says where I came from"). It never says where this route starts: only
  /// a repeater that proved it hears this radio does (owner, 2026-12-12:
  /// "Why on earth would I try and send a message starting at a repeater I
  /// can hear but it can not hear me."). This keeps no way of its own.
  ///
  /// A route the user pinned, or Pathfinder not running: the route the
  /// radio holds is all there is, else a flood.
  ///
  /// Version 1 to a contact that reads it, else version 0 with
  /// [directReadsVersion1]; [forStandardDm] (number 0) always version 0,
  /// which both read: their radio may be in use from a 1.12.1 app.
  /// [cameByWidth]: the codes of [DirectAck.cameBy].
  String _sendMeshTraxAck(
    Contact contact,
    Uint8List secret,
    DirectAck ack,
    int delayMs, {
    String? message,
    bool byFlood = false,
    bool forStandardDm = false,
    int? cameByWidth,
    void Function()? ifUnsent,
  }) {
    final me = _selfPublicKey!;
    final pathfinder =
        contact.pathOverride != null ? null : _ackRoutes(contact);
    PathSelection? route;
    // Only with Pathfinder running: a route the user pinned, or the one
    // the radio holds with Pathfinder off, is all there is.
    if (byFlood && pathfinder != null) {
      if (message != null) _meshTraxAckRoute.remove(message);
    } else if (pathfinder == null) {
      route = _storedRoute(contact);
    } else {
      final tried = message == null
          ? <PathSelection?>[]
          : _meshTraxAckWays[message] ??= <PathSelection?>[];
      _cap(_meshTraxAckWays);
      final triedKeys = {for (final r in tried) _ackRouteKey(r)};
      final untried =
          pathfinder.where((r) => !triedKeys.contains(_ackRouteKey(r)));
      // The first way gets a second go before the next, as a DM's best
      // route does: a miss there is most often a collision (review,
      // 2026-12-12: of the ACKs one phone sent, the best way's arrived 10
      // times in 15, the next ways' 1 time in 6). Not when its first
      // repeater, heard here, passed neither copy on: the ACK never left
      // this radio (third review, 2026-12-12); and only while that
      // repeater may still start a route (DM rules, section 3, "They send
      // it again").
      final first = tried.length == 1 ? tried.first : null;
      final again = first != null &&
              _meshTraxAckSilentWay[message] != _ackRouteKey(first) &&
              (first.hopCount == 0 ||
                  (graphStartsRoutesNow?.call(PathHelper.firstHopHex(
                          first.pathBytes,
                          stride: first.hashSize)!) ??
                      true))
          ? first
          : null;
      route = again ?? untried.firstOrNull;
      tried.add(route);
      if (message != null) {
        _meshTraxAckRoute.remove(message);
        if (route != null && route.hopCount > 0) {
          _meshTraxAckRoute[message] = (route: route, tryNumber: ack.tryNumber);
          _cap(_meshTraxAckRoute);
        }
      }
    }
    final routeBytes = route == null
        ? const <int>[]
        : route.pathBytes.sublist(0, route.hopCount * route.hashSize);
    final width = route?.hashSize ?? _pathHashByteWidth;
    final v1 =
        !forStandardDm && readsMeshTraxVersion1(contact.publicKeyHex);
    final best = meshTraxBest?.call(width) ?? Uint8List(0);
    final flood = cameByWidth ?? width;
    ack
      ..hears = best
      ..heardBy = Uint8List(0)
      ..codeBytes = width == 2 ? 0 : width;
    if (v1) {
      // No route of its own; the way their flood came, its ends when long
      // (owner, 2026-12-01: "2 on each side and let Pathfinder do the
      // middle").
      final cut = MeshTraxRouteEnds.of(ack.cameBy, flood);
      ack
        ..route = Uint8List(0)
        ..routeHops = 0
        ..cameBy = cut.bytes
        ..cameByHops = cut.hops;
    } else {
      ack.route = Uint8List.fromList(routeBytes);
    }
    final room = MeshTraxPacket.roomFor(
      pathBytes: route == null
          ? _meshTraxFloodHopsTo(contact) * _pathHashByteWidth
          : routeBytes.length,
      scoped: route == null && _passingCopyScopeKey != null,
    );
    Uint8List framed() => frameDirect(
          ack.encode(),
          senderSortsAbove: _keySortsAbove(me, contact.publicKey),
          version: v1 ? directVersion1 : directVersion0,
          readsVersion1: !v1,
        );
    var blob = framed();
    if (v1) {
      // While it can still be heard: their best repeater alone, then none,
      // then not the way their flood came.
      if (blob.length > room && best.length > width + 1) {
        ack.hears = best.sublist(0, width + 1);
        blob = framed();
      }
      if (blob.length > room) {
        ack.hears = Uint8List(0);
        blob = framed();
      }
      if (blob.length > room) {
        ack
          ..cameBy = Uint8List(0)
          ..cameByHops = 0;
        blob = framed();
      }
    } else {
      // VERSION 0. An ACK says all it can (owner, 2026-11-28), while it can
      // still be heard: to a contact far away the list goes first, then the
      // path the DM came by is cut to its ends, then the ACK's own route.
      if (blob.length > room) {
        ack.hears = Uint8List(0);
        blob = framed();
      }
      if (blob.length > room) {
        final cut = MeshTraxRouteEnds.of(ack.cameBy, flood);
        ack
          ..cameBy = cut.bytes
          ..cameByHops = cut.hops;
        blob = framed();
      }
      if (blob.length > room) {
        final cut = MeshTraxRouteEnds.of(ack.route, width);
        ack
          ..route = cut.bytes
          ..routeHops = cut.hops;
        blob = framed();
      }
    }
    final payload = MeshTraxPacket.seal(
      secret,
      toByte: contact.publicKey[0],
      fromByte: me[0],
      dataType: dataTypeMeshTraxAck,
      blob: blob,
    );
    final packet = route == null
        ? MeshTraxPacket.flood(
            payload,
            _pathHashByteWidth,
            scopeKey: _passingCopyScopeKey,
          )
        : MeshTraxPacket.routed(payload, routeBytes, route.hashSize);
    final timers = _queueRawPackets([packet], delayMs);
    if (ifUnsent != null) _unsentAnswers[timers.single] = ifUnsent;
    // Its copy, if one goes, is a new packet: the same ACK marked a copy.
    ack.copy = 1;
    final again = framed();
    final againPayload = again.length > room
        ? null
        : MeshTraxPacket.seal(
            secret,
            toByte: contact.publicKey[0],
            fromByte: me[0],
            dataType: dataTypeMeshTraxAck,
            blob: again,
          );
    _watchAck(contact, route,
        key: String.fromCharCodes(payload),
        what: 'MeshTrax ACK',
        packetBytes: packet.length,
        sendAgain: againPayload == null
            ? null
            : route == null
                ? MeshTraxPacket.flood(
                    againPayload,
                    _pathHashByteWidth,
                    scopeKey: _passingCopyScopeKey,
                  )
                : MeshTraxPacket.routed(
                    againPayload, routeBytes, route.hashSize),
        againKey:
            againPayload == null ? null : String.fromCharCodes(againPayload),
        delayMs: delayMs,
        message: message,
        tryKey: message == null ? null : '$message:${ack.tryNumber}');
    return route == null
        ? 'by flood'
        : route.hopCount == 0
            ? 'direct (no repeater)'
            : 'on ${PathHelper.formatPathHex(routeBytes, stride: route.hashSize)}';
  }

  /// The ACKs of mine listened for as they are passed on ([_watchAck]),
  /// and after their watch for [meshTraxAckLateGrace]: a copy heard later
  /// than the watch allowed still counts, as a DM's does (final review,
  /// 2026-12-12: a copy held for quiet air was passed on after the watch,
  /// and proved nothing). The app's own by their payload, the radio's own
  /// by their code ([_radiosAckKey]).
  final Map<String, _AckSent> _acksSent = {};

  /// How long after its watch an ACK's copy heard passed on still counts.
  static const meshTraxAckLateGrace = Duration(seconds: 30);

  /// Every ACK this radio sends is listened for as it is passed on, as a DM
  /// is (MessageRetryService): on a route, by its first repeater, when this
  /// radio hears that one; as a flood, by any repeater, while this radio
  /// hears one. Not heard, [sendAgain] goes once more, a new packet filed
  /// under [againKey]: a repeater drops the same bytes it received, passed
  /// on or not (Mesh.cpp, wasSeen; owner, 2026-12-18: no byte-identical
  /// packets). An ACK that cannot be made new, a standard one, goes once.
  /// The radio's own ACK is never sent again, only learned from (DM rules,
  /// section 3). A routed one listened
  /// for counts in its first repeater's record: carried when a copy is
  /// heard ([_ackCopyHeard]), not heard when neither copy was
  /// ([onAckNotPassedOn]). A first repeater this radio has not heard lately
  /// is listened for only to learn from: its copy heard proves it hears
  /// this radio. A flood stays out of the record.
  /// One ACK lost costs the sender a whole try (field, 2026-12-01: the ACK
  /// of a DM that arrived at once never got back, and the DM was delivered
  /// 36 s later), and for a flooded DM another flood of it (review,
  /// 2026-12-05: a flooded ACK went once, unwatched). The one sent back
  /// for a standard DM ([_meshTraxHello]) is the only packet that tells
  /// their phone this one runs MeshTrax: lost, both phones stay on standard
  /// DMs (simulator, 2026-12-05 to 07: the first one arrived 31 of 58
  /// times, and in 9 of 42 runs neither phone's did).
  void _watchAck(
    Contact contact,
    PathSelection? route, {
    required String key,
    required String what,
    required int packetBytes,
    Uint8List? sendAgain,
    String? againKey,
    int delayMs = 0,
    String? message,
    String? tryKey,
  }) {
    final int waitMs;
    final String unheard;
    var listened = true;
    if (route == null) {
      final now = DateTime.now();
      final width = _pathHashByteWidth;
      if (!_hearsOwnCopies ||
          !_heardFrom.values.any((at) =>
              now.difference(at) <= MessageRetryService.repeaterHeardWindow)) {
        return;
      }
      // A repeater's copy must reach the app to be heard at all.
      if (!ownCopyCanBeHeard(packetBytes, width, flood: true)) return;
      waitMs = meshTraxAckEchoWaitMs ??
          TimeoutHelper.echoWaitMs(
            _estimateAirtimeMs(packetBytes + width),
            Duration.millisecondsPerMinute,
          );
      unheard = 'No repeater was heard passing the flooded $what to '
          '${contact.name} on';
    } else {
      final width = route.hashSize;
      // A 1-byte code is shared by too many repeaters to say which was
      // heard.
      if (route.hopCount <= 0 ||
          width < 2 ||
          route.pathBytes.length < width) {
        return;
      }
      final firstHop = route.pathBytes.sublist(0, width);
      if (!_hearsOwnCopies) return;
      // Its copy must reach the app to be heard at all.
      if (!ownCopyCanBeHeard(packetBytes, width, flood: false)) return;
      waitMs = TimeoutHelper.passOnWaitMs(_estimateAirtimeMs(packetBytes));
      // A repeater not heard lately says nothing by its silence, but its
      // copy heard proves it hears this radio (second review, 2026-12-12).
      listened = _hearsPassOnBy(firstHop, width);
      unheard = '${PathHelper.hopHex(firstHop)} was not heard passing the '
          '$what to ${contact.name} on';
    }
    _acksSent.remove(key)?.watch?.cancel();
    final now = DateTime.now();
    _acksSent.removeWhere((_, s) =>
        s.watch == null && now.difference(s.at) > meshTraxAckLateGrace);
    final sent = _acksSent[key] = _AckSent(contact, route,
        what: what, listened: listened, message: message, tryKey: tryKey);
    while (_acksSent.length > 64) {
      _acksSent.remove(_acksSent.keys.first)?.watch?.cancel();
    }
    void notHeard() {
      sent
        ..watch = null
        ..at = DateTime.now();
      if (route == null) return;
      // Neither copy passed on: if they send the message again, its ACK
      // takes another way, and if this one arrives, it proves nothing of
      // its route.
      if (message != null) {
        _meshTraxAckSilentWay[message] = _ackRouteKey(route);
        _cap(_meshTraxAckSilentWay);
      }
      if (tryKey != null) {
        _meshTraxAckPassedOn[tryKey] = false;
        _cap(_meshTraxAckPassedOn);
      }
      _appDebugLogService?.info('ACK record: $unheard', tag: 'Connector');
      onAckNotPassedOn?.call(contact, route);
    }

    sent.watch = Timer(Duration(milliseconds: delayMs + waitMs), () {
      if (!listened) {
        sent
          ..watch = null
          ..at = DateTime.now();
        return;
      }
      if (sendAgain == null) return notHeard();
      _appDebugLogService?.info(
        '$unheard: sending it again as a new packet',
        tag: 'Connector',
      );
      if (againKey != null) _acksSent[againKey] = sent;
      _queueRawPackets([sendAgain], 0);
      // The copy is listened for too: it goes no third time.
      sent.watch = Timer(Duration(milliseconds: waitMs), notHeard);
    });
  }

  /// A copy of the ACK [sent], heard as a repeater passed it on while it
  /// was listened for, or in the [meshTraxAckLateGrace] after: false when
  /// it came later than that. Routed, its first repeater hears this radio:
  /// carried in that repeater's record, once a packet and only when this
  /// radio listened for it; any other copy only proves ([onOwnCopyPassedOn]).
  /// Heard after a "not heard" was told, it turns that into carried
  /// (dm-rules.md, "Its record").
  bool _ackCopyHeard(_AckSent sent, _RawPacket packet) {
    final watching = sent.watch != null;
    sent.watch?.cancel();
    sent.watch = null;
    final now = DateTime.now();
    if (!watching && now.difference(sent.at) > meshTraxAckLateGrace) {
      return false;
    }
    if (watching) sent.at = now;
    final route = sent.route;
    if (packet.isFlood || route == null) return true;
    final tryKey = sent.tryKey;
    if (tryKey != null) {
      _meshTraxAckPassedOn[tryKey] = true;
      _cap(_meshTraxAckPassedOn);
    }
    // Its way was not silent after all.
    final message = sent.message;
    if (message != null &&
        _meshTraxAckSilentWay[message] == _ackRouteKey(route)) {
      _meshTraxAckSilentWay.remove(message);
    }
    final counts = sent.listened && !sent.carried;
    if (counts) {
      sent.carried = true;
      _appDebugLogService?.info(
        'ACK record: '
        '${PathHelper.firstHopHex(route.pathBytes, stride: route.hashSize)} '
        'carried the ${sent.what} to ${sent.contact.name}',
        tag: 'Connector',
      );
    }
    onOwnCopyPassedOn?.call(sent.contact, route, counts: counts);
    return true;
  }

  /// A repeater was heard hearing this radio: messages and photo packets
  /// waiting for one go again. Only after the frame that showed it has
  /// reached Pathfinder, which reads [receivedFrames] in a later microtask:
  /// the route a woken message takes is planned from what that frame
  /// taught it (review, 2026-12-12: a Discover answer woke a DM that was
  /// planned again 44 ms before Pathfinder filed the answer, on the route
  /// the answer had just put second).
  void noteRepeaterHeardThisRadio() =>
      Timer.run(() => _retryService?.noteHeardByRepeater());

  /// A repeater answered this radio's Discover call: waiting messages go
  /// once, when the call's time for answers is up
  /// ([MessageRetryService.discoverFirstWait]), so the best share among the
  /// answers starts; an answer later than that wakes them at once (DM
  /// rules, section 2, Waiting). A waiting photo packet goes on the answer
  /// itself: it floods, and no start is chosen for it (photos.md).
  void _discoverAnswered() {
    Timer.run(_resumeWaitingPackets);
    if (_discoverWakeTimer?.isActive ?? false) return;
    final due = (_discoverStartedAt ?? DateTime.now())
        .add(MessageRetryService.discoverFirstWait)
        .difference(DateTime.now());
    _discoverWakeTimer = Timer(
        due.isNegative ? Duration.zero : due, noteRepeaterHeardThisRadio);
  }

  /// A MeshTrax ACK of mine, heard as a repeater passes it on
  /// ([_ownAckCopyHeard]).
  void _ownMeshTraxAckHeard(_RawPacket packet) =>
      _ownAckCopyHeard(packet, _ackSentFor(packet), mine: true);

  /// A firmware ACK of mine, the radio's own or the app's stand-in or
  /// second ACK, heard as a repeater passes it on: only one listened for
  /// can be told for mine ([_ownAckCopyHeard]).
  void _noteOwnAckCopy(_RawPacket packet) {
    final type = packet.payloadType;
    if (_acksSent.isEmpty ||
        (type != payloadTypeACK &&
            type != payloadTypeMULTIPART &&
            type != payloadTypePATH)) {
      return;
    }
    final code = (PassingCopyOpener.heardAck(type, packet.payload) ??
            (type == payloadTypePATH
                ? _passingCopyOpener?.pathReplyAck(
                    payload: packet.payload,
                    contactKeys: _contacts.map((c) => c.publicKey),
                    own: true,
                  )
                : null))
        ?.code;
    final sent = _ackSentFor(packet, code: code);
    if (sent != null) _ownAckCopyHeard(packet, sent, mine: false);
  }

  /// The ACK of mine listened for that [packet] is a copy of: by its very
  /// bytes (one the app built, [_ackKey]), else by its [code] (the radio's
  /// own, whose last byte is the radio's pick); a flood's copy for one that
  /// went by flood, a routed copy for one passed on along its route. Null
  /// for any other.
  _AckSent? _ackSentFor(_RawPacket packet, {int? code}) {
    bool fits(_AckSent? sent) => switch (sent?.route) {
          _ when sent == null => false,
          null => packet.isFlood,
          final route => !packet.isFlood && _passedOnAlong(route, packet),
        };
    final byBytes = _acksSent[_ackKey(packet)];
    if (fits(byBytes)) return byBytes;
    final byCode = code == null ? null : _acksSent[_radiosAckKey(code)];
    return fits(byCode) ? byCode : null;
  }

  /// What an ACK packet the app built is listened for by: its payload, or
  /// for a MULTIPART ACK the ACK inside it, which is all its first repeater
  /// passes on (simulator, 2026-12-17: A277 passed a second ACK on 0.9 s
  /// after it went, as that plain ACK, and the app sent it again for
  /// nothing).
  static String _ackKey(_RawPacket packet) => String.fromCharCodes(
      PassingCopyOpener.ackBytes(packet.payloadType, packet.payload) ??
          packet.payload);

  /// A copy of an ACK of mine heard as a repeater passed it on, [sent]
  /// when it is one listened for: that repeater hears this radio, as a
  /// pass-on of a DM of mine says (DM rules, "Where a route may start" and
  /// "Waiting"), whatever DM it answered, so a DM waiting for a repeater
  /// goes again (field, 2026-12-12: a DM waited 4 minutes while its first
  /// repeater passed on five of this phone's ACKs). Routed, it counts in
  /// its first repeater's record ([_ackCopyHeard]). A flood's copy, of any
  /// ACK of mine, is an echo: it proves its first repeater, as any echo of
  /// a flood of mine does, and stays out of the record ([onOwnAckEcho]).
  /// [mine]: known for mine though not listened for (opened with the
  /// shared secret).
  void _ownAckCopyHeard(_RawPacket packet, _AckSent? sent,
      {required bool mine}) {
    if (sent != null ? !_ackCopyHeard(sent, packet) : !mine) return;
    if (packet.isFlood && packet.hopCount > 0) {
      onOwnAckEcho?.call(String.fromCharCodes(packet.payload),
          packet.pathBytes, packet.hashSize);
    }
    noteRepeaterHeardThisRadio();
  }

  /// Whether [copy], a routed packet, is one sent on [route] and passed on
  /// by its first repeater at least: the hops it still has to go are the
  /// end of the route.
  static bool _passedOnAlong(PathSelection route, _RawPacket copy) {
    final bytes =
        route.pathBytes.take(route.hopCount * route.hashSize).toList();
    final left = copy.pathBytes;
    return copy.hashSize == route.hashSize &&
        left.length < bytes.length &&
        listEquals(bytes.sublist(bytes.length - left.length), left);
  }

  /// How long a repeater's copy of a flooded ACK is listened for; a test
  /// shortens it.
  @visibleForTesting
  int? meshTraxAckEchoWaitMs;

  /// A standard DM from a chat contact: this phone answers it with a
  /// MeshTrax ACK that answers no message (number 0), beside the radio's
  /// standard ACK. Their MeshTrax learns from it that this phone runs
  /// MeshTrax and sends its DMs as MeshTrax DMs; any other app's radio drops
  /// it unread. A contact known to run MeshTrax is answered too, while
  /// their phone may not know about this one (field, 2026-12-01: a contact's
  /// phone learned of this one from its MeshTrax ACK, then answered three
  /// standard DMs of mine with none, so mine stayed standard). Who and how
  /// often: [_meshTraxHelloDue].
  ///
  /// It names the standard DM it answers by the time that DM carries, so
  /// the sender's phone takes its message as delivered though the radio's
  /// own ACK was lost (DM rules, section 4, "It names the DM"). It goes as
  /// every ACK goes, by the chooser's way: by flood only when the chooser
  /// floods (owner, 2026-12-17, of the first one going by flood: "I don't
  /// like" it).
  ///
  /// Its way is chosen as it goes, once this DM's copies have reached
  /// Pathfinder: for a flooded DM after the wait for the flood's other
  /// copies ([meshTraxFloodAnswerWaitMs]), as the second ACK's is (DM
  /// rules, section 3: "The DM's way and list reach Pathfinder before its
  /// ACK's route is chosen").
  void _meshTraxHello(PassingCopy copy, _RawPacket packet, int snrByte) {
    if (!_meshTraxPacketsAllowed || copy.isRoomPost) return;
    final contact = _contactWithKey(copy.senderKey);
    final secret = _passingCopyOpener?.sharedSecret(copy.senderKey);
    if (contact == null ||
        secret == null ||
        contact.type != advTypeChat ||
        !_meshTraxHelloDue(contact.publicKeyHex, copy.timestamp) ||
        !_meshTraxHelloPending.add(contact.publicKeyHex)) {
      return;
    }
    final ack = DirectAck(
      // A number drawn anew, where an ACK names a try: no two hellos are
      // the same packet, which a repeater that carried the first would drop
      // (Packet.cpp:41-50, SimpleMeshTables.h:9). Not the time: the app
      // started again within the minute would repeat it.
      tryNumber: 1 + _helloNonce.nextInt(0xFFFFFF),
      level: (snrByte.toSigned(8) / 4).round(),
      dmTime: copy.timestamp,
    );
    late final Timer timer;
    timer = Timer(
        Duration(
            milliseconds: (packet.isFlood
                    ? meshTraxFloodAnswerWaitMs
                    : TimeoutHelper.ackDelayMs + TimeoutHelper.extraAckGapMs) +
                // After the radio's ACK and the app's second one.
                TimeoutHelper.extraAckGapMs), () {
      _rawPacketTimers.remove(timer);
      _meshTraxHelloPending.remove(contact.publicKeyHex);
      if (!isConnected) return;
      // Said when it goes. Taken out and put back, so the contact told last
      // is the last to be forgotten ([_cap]).
      final said = _meshTraxHelloSent.remove(contact.publicKeyHex);
      _meshTraxHelloSent[contact.publicKeyHex] = (
        count: (said?.count ?? 0) + 1,
        last: DateTime.now(),
        dm: copy.timestamp,
      );
      _cap(_meshTraxHelloSent);
      final live = _contactWithKey(copy.senderKey) ?? contact;
      final way = _sendMeshTraxAck(live, secret, ack, 0, forStandardDm: true);
      _appDebugLogService?.info(
        '${live.name} sent a standard DM: MeshTrax ACK sent back $way, '
        'so their phone learns this one runs MeshTrax',
        tag: 'Connector',
      );
    });
    _rawPacketTimers.add(timer);
  }

  final math.Random _helloNonce = math.Random();

  // Contacts whose hello waits to go ([_meshTraxHello]): one at a time.
  final Set<String> _meshTraxHelloPending = {};

  /// For a test: the hellos said so far are taken to be [by] older.
  @visibleForTesting
  void ageMeshTraxHellosForTest(Duration by) {
    for (final key in _meshTraxHelloSent.keys.toList()) {
      final said = _meshTraxHelloSent[key]!;
      _meshTraxHelloSent[key] =
          (count: said.count, last: said.last.subtract(by), dm: said.dm);
    }
  }

  /// For a test: the DMs of theirs that arrived are taken to be [by] older.
  @visibleForTesting
  void ageMeshTraxGotForTest(Duration by) {
    for (final key in _meshTraxGotLast.keys.toList()) {
      final got = _meshTraxGotLast[key]!;
      _meshTraxGotLast[key] = (number: got.number, at: got.at.subtract(by));
    }
  }

  /// For a test: my tries are taken to be [by] older.
  @visibleForTesting
  void ageMyTriesForTest(Duration by) {
    for (final t in _myTries.values) {
      t.at = t.at.subtract(by);
    }
  }

  /// Whether a standard DM of [textBytes] to [contact] on a route of
  /// [routeBytes] has two chances: their phone opens it on its way too
  /// (dm-rules.md, "Two chances"). Only while they are known to run
  /// MeshTrax and were not found with it off, when the DM with its route
  /// fits in the [heardPacketMaxBytes] their radio hands their phone (a
  /// fifth try or later carries two bytes more, [attempt] from 0), and when
  /// their key does not start with this radio's byte: their phone leaves a
  /// DM from such a sender to the radio. Otherwise only their radio opens
  /// it, from its last repeater's copy: one chance.
  bool standardDmHasTwoChances(Contact contact,
      {required int textBytes, required int routeBytes, int attempt = 0}) {
    final me = _selfPublicKey;
    final key = contact.publicKeyHex;
    return runsMeshTrax(key) &&
        !meshTraxNotAnswering(key) &&
        standardDmPacketBytes(textBytes,
                attempt: attempt, routeBytes: routeBytes) <=
            heardPacketMaxBytes &&
        me != null &&
        contact.publicKey.isNotEmpty &&
        contact.publicKey[0] != me[0];
  }

  /// Whether a try of [textBytes] (as sent) to [contact] goes as a MeshTrax
  /// DM: they are a chat contact whose DMs go as MeshTrax's
  /// ([sendsMeshTrax]), or one running MeshTrax with a text too long for a
  /// standard DM, which can go no other way.
  bool _goesAsMeshTrax(Contact contact, int textBytes) {
    final key = contact.publicKeyHex;
    return _meshTraxPacketsAllowed &&
        contact.type == advTypeChat &&
        (sendsMeshTrax(key) ||
            (runsMeshTrax(key) && textBytes > maxContactMessageBytes()));
  }

  /// Whether a standard DM from this contact is answered with a MeshTrax
  /// ACK now. A contact that reads version 1: at most once a minute, which
  /// keeps the copies and tries of one DM to one answer. A contact on
  /// version 0 whose phone knows this one runs MeshTrax ([_meshTraxKnowsMe]):
  /// never, as 1.12.1 itself answers no contact it knows; their standard DM
  /// is their Standard button or a last try, and 1.12.1 takes any MeshTrax
  /// ACK as "MeshTrax again", which would undo the button. Anyone else, most
  /// of whom run a stock app and never read it: on each of their next two
  /// new standard DMs ([dmTime] not the one answered last), as a routed
  /// hello can be lost (simulator, 2026-12-17: two phones met and never
  /// learned), else [meshTraxHelloGap].
  bool _meshTraxHelloDue(String contactKeyHex, int dmTime) {
    final v1 = readsMeshTraxVersion1(contactKeyHex);
    // VERSION 0.
    if (!v1 &&
        _meshTraxContacts.contains(contactKeyHex) &&
        _meshTraxKnowsMe.contains(contactKeyHex)) {
      return false;
    }
    final said = _meshTraxHelloSent[contactKeyHex];
    if (said == null) return true;
    final since = DateTime.now().difference(said.last);
    if (v1) return since >= meshTraxKnownAckGap;
    return (said.count < 3 && dmTime != said.dm) ||
        since >= meshTraxHelloGap(said.count);
  }

  /// How often a contact that reads version 1 gets a MeshTrax ACK for
  /// their standard DMs ([_meshTraxHelloDue]).
  @visibleForTesting
  static const Duration meshTraxKnownAckGap = Duration(minutes: 1);

  /// A MeshTrax ACK from [contact]: they run MeshTrax, and when it answers
  /// a try of a DM of mine, that DM is delivered, as the radio's
  /// PUSH_CODE_SEND_CONFIRMED says of a firmware DM.
  ///
  /// Pathfinder learns from it what it learns from the firmware's packets:
  /// the ACK came some way, whose first repeater heard them; and when the
  /// try it answers was a flood, the repeaters that flood passed on its way
  /// to them are the route a path reply would have named
  /// ([onMeshTraxFloodPath]).
  ///
  /// [carriesWay]: a version-0 ACK, which carries the route it was sent on
  /// ([_meshTraxDmHeard]).
  void _meshTraxAckHeard(
    Contact contact,
    DirectAck ack,
    _RawPacket packet,
    int snrByte, {
    required bool carriesWay,
  }) {
    final key = contact.publicKeyHex;
    // Number 0: the MeshTrax ACK their phone sends back for a standard DM
    // of mine ([_meshTraxHello]). It says they run MeshTrax, and leaves the
    // user's choice of standard DMs for them as it is: every standard DM
    // of mine gets one, and the choice would never stick.
    final forStandardDm = ack.number == 0;
    if (forStandardDm) {
      _appDebugLogService?.info(
        '${contact.name} sent back a MeshTrax ACK for a standard DM: their '
        'phone runs MeshTrax',
        tag: 'Connector',
      );
    }
    _setRunsMeshTrax(key, true, toMe: !forStandardDm);
    // One that answers a DM of mine: their phone knows mine runs MeshTrax.
    if (!forStandardDm) _setKnowsMe(key);
    final codeBytes = ack.codeBytes == 0 ? 2 : ack.codeBytes;
    _meshTraxHeardFrom(
      contact,
      carriesWay || packet.isFlood
          ? _meshTraxTravelled(packet, ack.route, ack.routeHops, codeBytes)
          : null,
      packet,
      snrByte,
      codeBytes,
      wholeWay: packet.isFlood ||
          !MeshTraxRouteEnds.isEnds(ack.route, ack.routeHops, codeBytes),
    );
    if (ack.hears.isNotEmpty || ack.heardBy.isNotEmpty) {
      onMeshTraxEnds?.call(contact, ack.hears, ack.heardBy, codeBytes);
    }
    onMeshTraxAckHeard?.call(contact, ack);
    // By its first copy, as for a DM ([_meshTraxHandedOver]): a later copy
    // came a longer way.
    if (packet.isFlood &&
        _remember(_meshTraxHandedOver, String.fromCharCodes(packet.payload))) {
      _noteFloodHopsFrom(key, packet.hopCount);
    }
    // The other tries of this message that reached them, whose own ACKs
    // never came: said before this delivery is, so a route given up as
    // failed is not held against their doorstep by it.
    for (var t = 0; t < 32; t++) {
      if (t == ack.tryNumber ||
          ack.triesArrived & (1 << t) == 0 ||
          !_bitNamesTry(key, ack.number, t)) {
        continue;
      }
      final other = _meshTraxSent.remove('$key:${ack.number}:$t');
      if (other == null) continue;
      _meshTraxTryArrived(contact, other.route, other.code, t,
          'their ACK of another try lists it');
    }
    // It names the standard DM it answers by the time that DM carries: my
    // message stamped so, whose standard DM went, is delivered, as a late
    // ACK would say. It names no try (DM rules, section 4, "It names the
    // DM").
    // Only when one message of mine to them, waiting or delivered lately,
    // carries that second, is not delivered, and a standard DM of it went
    // (review, 2026-12-17: DM1 delivered by its radio's ACK, its name then
    // delivered DM2 of the same second).
    if (forStandardDm && ack.dmTime != 0) {
      final tries = [
        for (final t in _myTries.values)
          if (t.contactKey == key && t.stamp == ack.dmTime) t,
      ];
      final texts = {for (final t in tries) t.text};
      if (texts.length == 1 &&
          !tries.any((t) => t.arrived) &&
          tries.any((t) => !t.meshTrax)) {
        _retryService?.deliveredByName(key, ack.dmTime, texts.single);
      }
    }
    final sent = _meshTraxSent.remove('$key:${ack.number}:${ack.tryNumber}');
    if (sent == null) return;
    _meshTraxAckHeardLast[key] =
        (number: ack.number, tryNumber: ack.tryNumber);
    _cap(_meshTraxAckHeardLast);
    _meshTraxTried.remove(sent.message);
    // The way my flood came to them is written in the codes my flood went
    // out with, whatever codes their ACK's own route uses ([codeBytes]):
    // read at another width it names repeaters that do not exist.
    final floodWidth = sent.width;
    final asEnds =
        MeshTraxRouteEnds.isEnds(ack.cameBy, ack.cameByHops, floodWidth);
    if (sent.route.useFlood &&
        ack.cameBy.isNotEmpty &&
        ack.cameBy.length % floodWidth == 0 &&
        // Cut to its ends at another width (a build before this one): the
        // two ends spliced are not a way anything took.
        (asEnds || ack.cameByHops == 0)) {
      if (asEnds) {
        // Too far for the whole path: the two ends are what is certain.
        onMeshTraxFloodEnds?.call(
          contact,
          ack.cameBy.sublist(0, floodWidth),
          ack.cameBy.sublist(ack.cameBy.length - floodWidth),
          floodWidth,
        );
      } else {
        onMeshTraxFloodPath?.call(contact, ack.cameBy, floodWidth);
      }
    }
    final tripMs =
        _retryService?.waitingForAck(sent.code)?.inMilliseconds ?? 0;
    // A MeshTrax ACK names the try it answers, where a firmware ACK shows
    // it only by its kind and a byte above 3: tries share an ACK code.
    _meshTraxAckedTry[sent.code] = ack.tryNumber;
    _handleSendConfirmed(Uint8List.fromList([
      pushCodeSendConfirmed,
      ...(ByteData(8)
            ..setUint32(0, sent.code, Endian.little)
            ..setUint32(4, tripMs, Endian.little))
          .buffer
          .asUint8List(),
    ]));
    _meshTraxAckedTry.remove(sent.code);
  }

  /// A MeshTrax DM from [contact] says which DM of mine reached their
  /// phone last, and which of its [tries] ([DirectMessage.got]): that DM is
  /// delivered, whether or not an ACK of it came, as a MeshTrax ACK would
  /// say ([_meshTraxAckHeard]). The newest try that arrived stands for the
  /// delivery; each one before it is a try that arrived and whose own ACK
  /// never came. A DM already answered, or not of this run, names no try
  /// on record and changes nothing.
  void _meshTraxGotHeard(Contact contact, int number, int tries) {
    final key = contact.publicKeyHex;
    final named = [
      for (var t = 31; t >= 0; t--)
        if (tries & (1 << t) != 0 && _bitNamesTry(key, number, t)) t,
    ];
    if (named.isEmpty) {
      // No bit names a try of it (only a try of 32 or more arrived, or an
      // older phone's bit names two): it is delivered all the same, as
      // their DM says, naming no try (review, 2026-12-17).
      final mine = _myTries.values
          .where((t) => t.contactKey == key && t.number == number)
          .firstOrNull;
      if (mine == null) return;
      _appDebugLogService?.info(
        '${contact.name} says in a DM that MeshTrax DM $number arrived, '
        'naming no try of it: it is delivered',
        tag: 'Connector',
      );
      _meshTraxTried.remove('$key:${mine.stamp}:${mine.text}');
      _retryService?.deliveredUnnamed(key, mine.stamp, mine.text);
      return;
    }
    // A try it names that I never sent, or whose news came already,
    // changes nothing.
    final arrived = [
      for (final t in named)
        (tryNumber: t, sent: _meshTraxSent.remove('$key:$number:$t')),
    ].where((a) => a.sent != null).toList();
    if (arrived.isEmpty) return;
    for (final other in arrived.skip(1)) {
      _meshTraxTryArrived(contact, other.sent!.route, other.sent!.code,
          other.tryNumber, 'their DM names it');
    }
    final newest = arrived.first;
    final sent = newest.sent!;
    _appDebugLogService?.info(
      '${contact.name} says in a DM that MeshTrax DM $number arrived '
      '(try ${newest.tryNumber}): it is delivered, though its ACK did not '
      'come',
      tag: 'Connector',
    );
    _meshTraxTried.remove(sent.message);
    final tripMs =
        _retryService?.waitingForAck(sent.code)?.inMilliseconds ?? 0;
    _meshTraxAckedTry[sent.code] = newest.tryNumber;
    _handleSendConfirmed(Uint8List.fromList([
      pushCodeSendConfirmed,
      ...(ByteData(8)
            ..setUint32(0, sent.code, Endian.little)
            ..setUint32(4, tripMs, Endian.little))
          .buffer
          .asUint8List(),
    ]));
    _meshTraxAckedTry.remove(sent.code);
  }

  /// Try [tryNumber] of my MeshTrax DM, expecting the ACK [code], sent on
  /// [route], reached [contact], [why]; its own ACK never came. Pathfinder
  /// takes back its failure, if one was told, by its name ([_tryId]).
  void _meshTraxTryArrived(Contact contact, PathSelection route, int code,
      int tryNumber, String why) {
    final key = contact.publicKeyHex;
    final sent = _myTries[_tryId(key, code, tryNumber)];
    // A later send of a failure told for several goes by that failure's
    // name ([MessageRetryService.nameOfSend]).
    final name = sent == null
        ? null
        : _retryService?.nameOfSend(key, sent.stamp, sent.text, tryNumber);
    final number = name?.code ?? code;
    final wire = name?.wire ?? tryNumber;
    final tried = _myTries[_tryId(key, number, wire)];
    final told = tried != null && tried.failedOn != null && !tried.arrived;
    sent?.arrived = true;
    tried?.arrived = true;
    if (route.useFlood) return;
    if (told) _sayTakenBack(contact, tried, wire, why);
    onMeshTraxTryArrived?.call(contact, route,
        number: number, tryNumber: wire);
  }

  // By contact and MeshTrax DM number, the numbers its tries went out with
  // ([_bitNamesTry]).
  final Map<String, Set<int>> _meshTraxWires = {};

  /// Whether bit [n] of a list of tries of my MeshTrax DM [number] to
  /// [contactKey] (their ACK's tries_arrived, their DM's got_tries) names
  /// my try [n] ([bitNamesTry]).
  bool _bitNamesTry(String contactKey, int number, int n) => bitNamesTry(
      n, _meshTraxWires['$contactKey:$number'] ?? const <int>{});

  /// Whether bit [n] of a list of tries arrived names the try sent as [n],
  /// of a message whose tries went out as [wiresSent]: only when none went
  /// as n + 32k, for which a receiver before this one set the same bit
  /// (its list is 32 bits, and it masked the number). A try of 32 or more
  /// has no bit of its own, so no bit names it (review, 2026-12-17).
  @visibleForTesting
  static bool bitNamesTry(int n, Iterable<int> wiresSent) =>
      n < 32 && !wiresSent.any((w) => w != n && w % 32 == n);

  /// A version-1 MeshTrax DM from [contact] names DM [got] of mine and its
  /// tries [gotTries] (none: 0). Each try of mine whose ACK wait had ended,
  /// sent in the last [TimeoutHelper.lateAckWindow], that it leaves out did
  /// not arrive, unless it names a later DM of mine (dm-rules.md, section
  /// 2, "A try with no ACK"). A try still waiting for its ACK is left out:
  /// their DM may have left before it arrived. Told once for each.
  void _meshTraxTriesNotArrived(Contact contact, int got, int gotTries) {
    final now = DateTime.now();
    for (final t in _myTries.values) {
      final route = t.failedOn;
      final number = t.number;
      if (t.contactKey != contact.publicKeyHex ||
          route == null ||
          number == null ||
          t.notArrived ||
          t.arrived ||
          now.difference(t.at) > TimeoutHelper.lateAckWindow ||
          (got != 0 && number < got) ||
          // A try the list of tries has no bit for is not named either way.
          (number == got && (t.wire >= 32 || gotTries & (1 << t.wire) != 0))) {
        continue;
      }
      t.notArrived = true;
      onMeshTraxTryNotArrived?.call(contact, route,
          number: t.code, tryNumber: t.wire);
    }
  }

  /// A MeshTrax DM of mine, heard as a repeater passes it on: what the
  /// retry ladder learns from a firmware DM's copy ([_noteOwnCopy]) and
  /// from a flood's echo.
  void _ownMeshTraxDmHeard(Contact contact, DirectMessage dm, _RawPacket packet) {
    final text = MeshTraxDmText.unpack(dm.packing, dm.text);
    if (text == null) return;
    if (packet.isFlood) {
      if (packet.hopCount > 0) {
        _retryService?.noteOwnFloodEcho(contact.publicKey[0]);
        onOwnMeshTraxFloodEcho?.call(
            contact, packet.pathBytes, packet.hashSize);
      }
      return;
    }
    _retryService?.noteOwnCopy(
      contact.publicKeyHex,
      dm.time,
      dm.tryNumber,
      utf8.encode(prepareContactOutboundText(contact, text)),
      packet.pathBytes,
      packet.hashSize,
    );
  }

  /// Sends this try of the DM [text] to [contact] as MeshTrax's own packet,
  /// on the route the ladder chose for it, when their phone is known to run
  /// MeshTrax and the packet can still be heard at that length. The retry
  /// ladder is told what the radio tells it of a firmware DM: the try is on
  /// the air, and which ACK code ends it. False: the caller sends it the
  /// firmware's way.
  ///
  /// A text too long for a standard DM goes as MeshTrax's even where DMs to
  /// them go standard ([sendsMeshTrax]: the user's Standard, their MeshTrax
  /// not answering, no list to tell): it can go no other way. 1.13.0 review:
  /// a long DM queued behind one whose standard last try their radio
  /// answered was never sent, and failed.
  Future<bool> _sendMeshTraxDm(
    Contact contact,
    String text,
    int attempt,
    int timestampSeconds,
    int code,
  ) async {
    final opener = _passingCopyOpener;
    final me = _selfPublicKey;
    final key = contact.publicKeyHex;
    final onRadio = _routeOnRadio;
    if (opener == null ||
        me == null ||
        !listEquals(opener.selfKey, me) ||
        !_goesAsMeshTrax(contact,
            utf8.encode(prepareContactOutboundText(contact, text)).length)) {
      return false;
    }
    if (onRadio == null || onRadio.key != key) {
      // Not on the route chosen for this try: it goes the firmware's way,
      // and says so (review, 2026-12-12: one did, unseen).
      _appDebugLogService?.warn(
        'This try to ${contact.name} goes as a standard DM: the route on the '
        'radio is not the one chosen for it',
        tag: 'AckHash',
      );
      return false;
    }
    final secret = opener.sharedSecret(contact.publicKey);
    if (secret == null) return false;
    final message = '$key:$timestampSeconds:$text';
    final tried = _meshTraxTried[message] ??= {};
    _cap(_meshTraxTried);
    // They stay on MeshTrax whatever goes unanswered. Only the last try of
    // a message none of whose tries got a MeshTrax ACK goes as a standard
    // DM: their phone may be away from its radio, and the radio keeps one.
    if (!tried.contains(attempt) &&
        tried.isNotEmpty &&
        _fitsStandardDm(contact, text) &&
        (_retryService?.isLastTry(key, timestampSeconds, text) ?? false)) {
      appLogger.info(
        'No MeshTrax ACK from ${contact.name} for ${tried.length} '
        'tr${tried.length == 1 ? "y" : "ies"}: the last try goes as a '
        'standard DM, which their radio keeps',
        tag: 'AckHash',
      );
      // Their radio's ACK for it says their MeshTrax is not running
      // ([_noteStandardLastTryAnswered]), after version-1 tries too: a radio
      // shared with a 1.12.1 app then gets standard DMs, which it reads
      // (simulator, 2026-12-17: giving version 0 its turn first cost a whole
      // DM, and one failed, when their app was closed).
      _meshTraxStandardLastTries[code.toRadixString(16)] =
          (key: key, message: message);
      _cap(_meshTraxStandardLastTries);
      return false;
    }
    final s = onRadio.selection;
    final width = s.useFlood ? _pathHashByteWidth : s.hashSize;
    final route = s.useFlood
        ? const <int>[]
        : s.pathBytes.sublist(0, s.hopCount * s.hashSize);
    final scope = s.useFlood ? _passingCopyScopeKey : null;
    final packed = MeshTraxDmText.pack(text);
    final number =
        _meshTraxNumbers.putIfAbsent(message, () => _nextMeshTraxNumber++);
    _cap(_meshTraxNumbers);
    // A copy of a try, and a try sent again, go under a number of their
    // own ([MessageRetryService._resendAttempt]), which a MeshTrax DM
    // carries, a text at the box's limit's too: a new packet, built afresh.
    // A repeater that received the first drops the same bytes unforwarded,
    // passed on or not (Mesh.cpp, wasSeen; owner, 2026-12-18: no packet
    // twice). Only the same number again, on the same route, is the packet
    // sent before.
    final before = _meshTraxSent['$key:$number:$attempt'];
    final Uint8List packet;
    // The DM of theirs this packet says arrived, for the log.
    int? saysGot;
    if (before != null &&
        _sameRoute(before.route, s) &&
        (_retryService?.isCopy(key, timestampSeconds, text) ?? false)) {
      packet = before.packet;
    } else {
      final room = MeshTraxPacket.roomFor(
        pathBytes:
            s.useFlood ? _meshTraxFloodHopsTo(contact) * width : route.length,
        scoped: scope != null,
      );
      // Inside the packet a long route is its ends.
      final inside = MeshTraxRouteEnds.of(route, width);
      final lastAck = _meshTraxAckHeardLast[key];
      final ackHeard = lastAck == null
          ? 0
          : DirectMessage.ackHeardFor(
              number, lastAck.number, lastAck.tryNumber);
      // Where I am, for the way back to me: the repeaters I hear best, the
      // end of every route to me (owner, 2026-12-01: "the most important
      // thing to know from whomever sends something ... is what repeaters
      // the sender hears best"). In version 1 that is all of the way it
      // carries. With none to say, a standard DM goes; one too long for that
      // goes as version 0, which carries its route and which they read too.
      final v1 = readsMeshTraxVersion1(key);
      final best = meshTraxBest?.call(width) ?? Uint8List(0);
      final lean = v1 && best.isNotEmpty;
      if (v1 && !lean && _fitsStandardDm(contact, text)) {
        _appDebugLogService?.info(
          'No repeater heard to tell ${contact.name} of: this try goes as a '
          'standard DM',
          tag: 'AckHash',
        );
        return false;
      }
      // The DM of theirs that arrived here last, while saying so can still
      // tell them something: only a version-1 DM says it.
      final gotLast = _meshTraxGotLast[key];
      final gotTries = gotLast == null ||
              DateTime.now().difference(gotLast.at) >=
                  TimeoutHelper.lateAckWindow
          ? null
          : _meshTraxTriesArrived['$key:${gotLast.number}'];
      Uint8List blobWith(Uint8List hears,
              {required bool ack, bool got = false}) =>
          frameDirect(
            DirectMessage(
              number: number,
              tryNumber: attempt,
              time: timestampSeconds,
              route: lean ? null : inside.bytes,
              routeHops: lean ? 0 : inside.hops,
              hears: hears,
              codeBytes: width == 2 ? 0 : width,
              packing: packed.packing,
              text: packed.bytes,
              ackHeard: ack ? ackHeard : 0,
              got: got && gotTries != null ? gotLast!.number : 0,
              gotTries: got ? gotTries ?? 0 : 0,
            ).encode(),
            senderSortsAbove: _keySortsAbove(me, contact.publicKey),
            version: lean ? directVersion1 : directVersion0,
            readsVersion1: !lean,
          );
      // Beside the text, while there is room. Version 1 keeps at least my
      // best repeater, which the message box leaves room for
      // ([meshTraxDmTextRoomFor]), and gives up the DM of theirs that
      // arrived last of all, for a text at the box's limit; version 0 gives
      // up the list first, then the ACK of theirs that was heard.
      final one = best.length > width + 1 ? best.sublist(0, width + 1) : best;
      final shapes = lean
          ? [
              (best, true, true),
              (best, false, true),
              (one, false, true),
              (one, false, false),
            ]
          : [
              (best, true, false),
              (Uint8List(0), true, false),
              (Uint8List(0), false, false),
            ];
      Uint8List? blob;
      for (final (hears, ack, got) in shapes) {
        final b = blobWith(hears, ack: ack, got: got);
        if (b.length <= room) {
          blob = b;
          if (got && gotTries != null) saysGot = gotLast!.number;
          break;
        }
      }
      // A text too long to be heard goes the firmware's way.
      if (blob == null) return false;
      final payload = MeshTraxPacket.seal(
        secret,
        toByte: contact.publicKey[0],
        fromByte: me[0],
        dataType: dataTypeMeshTraxDm,
        blob: blob,
      );
      packet = s.useFlood
          ? MeshTraxPacket.flood(payload, width, scopeKey: scope)
          : MeshTraxPacket.routed(payload, route, width);
    }
    // Their ACK comes back over as many repeaters as the try goes out.
    final ackHops = s.useFlood
        ? estimatedHopsTo(contact) ?? defaultFloodHops
        : s.hopCount;
    // Which kind each try was is not in the ladder's own "Try N" line.
    _appDebugLogService?.info(
      'This try to ${contact.name} goes as MeshTrax DM $number '
      '(try number $attempt inside it), '
      '${s.useFlood ? "a flood" : s.hopCount == 0 ? "direct" : "on ${PathHelper.formatPathHex(route, stride: width)}"}, '
      '${packet.length} bytes'
      '${saysGot == null ? "" : ", and says their DM $saysGot arrived"}',
      tag: 'AckHash',
    );
    tried.add(attempt);
    _meshTraxSent['$key:$number:$attempt'] = (
      code: code,
      message: message,
      route: s,
      width: width,
      packet: packet,
    );
    _cap(_meshTraxSent);
    (_meshTraxWires['$key:$number'] ??= {}).add(attempt);
    _cap(_meshTraxWires);
    _noteTry(contact, timestampSeconds, attempt, text, code, number: number);
    await sendFrame(
      Uint8List.fromList([cmdSendRawPacket, s.useFlood ? 1 : 0, ...packet]),
      expectsGenericAck: true,
    );
    _handleMessageSent(Uint8List.fromList([
      respCodeSent,
      s.useFlood ? 1 : 0,
      ...(ByteData(8)
            ..setUint32(0, code, Endian.little)
            ..setUint32(4, TimeoutHelper.heardAckGraceMs, Endian.little))
          .buffer
          .asUint8List(),
    ]),
        extraWaitMs: TimeoutHelper.meshTraxAckExtraMs(
          _estimateAirtimeMs(TimeoutHelper.meshTraxAckBytes + ackHops * width),
          ackHops,
        ),
        packetBytes: packet.length,
        fromRadio: false);
    return true;
  }

  static bool _sameRoute(PathSelection a, PathSelection b) =>
      a.useFlood == b.useFlood &&
      a.hashSize == b.hashSize &&
      a.hopCount == b.hopCount &&
      listEquals(a.pathBytes, b.pathBytes);

  /// An ACK for one of my sends, seen in the RX log, that the radio may
  /// not count (owner, 2026-11-20: any ACK for us the firmware can miss and
  /// the app can see, the app deals with):
  /// - a MULTIPART ACK with hops to go: on its way the firmware checks only
  ///   plain ACKs (Mesh.cpp onRecvPacket, "early received ACK");
  /// - any ACK for a send the radio no longer waits on: it remembers the
  ///   last 8 (EXPECTED_ACK_TABLE_SIZE) and forgets them on a restart.
  /// Plain ACKs, MULTIPART ACKs and the ACK in a path reply all count. The
  /// radio gets [TimeoutHelper.heardAckGraceMs] first; a send still waiting
  /// after that is confirmed as if the radio had.
  /// What the app saw of the ACK is kept for that moment too: it tells
  /// apart the attempts of one DM that share an ACK code.
  void _noteAckHeard(_RawPacket packet, double dB) {
    var heard = PassingCopyOpener.heardAck(packet.payloadType, packet.payload);
    if (heard == null && packet.payloadType == payloadTypePATH) {
      final opener = _passingCopyOpener;
      final me = _selfPublicKey;
      if (opener == null || me == null || !listEquals(opener.selfKey, me)) {
        return;
      }
      heard = opener.pathReplyAck(
        payload: packet.payload,
        contactKeys: _contacts.map((c) => c.publicKey),
      );
    }
    if (heard == null) return;
    // Every copy of an ACK for a DM of mine, the later ones too: which way
    // back carried it, and how well it was heard.
    if (_retryService?.isOurAck(heard.code) ?? false) {
      _measure.line('ackcopy', {
        'h': ackHashToHex(heard.code),
        'kind': switch (packet.payloadType) {
          payloadTypeMULTIPART => 'multi',
          payloadTypePATH => 'path',
          _ => 'ack',
        },
        'route': packet.isFlood ? 'flood' : 'routed',
        'left': packet.isFlood ? null : math.max(0, packet.hopCount),
        'r': packet.isFlood
            ? PathHelper.lastHopHex(packet.pathBytes, stride: packet.hashSize)
            : null,
        'w': packet.hashSize,
        'db': dB,
        'a': _measure.area(),
      });
    }
    if (_heardAckTimers.containsKey(heard.code)) return;
    final ack = heard.code;
    final waited = _retryService?.waitingForAck(ack);
    if (waited == null && !_pendingRepeaterAcks.containsKey(ackHashToHex(ack))) {
      return;
    }
    final tripMs = waited?.inMilliseconds ?? 0;
    final how = packet.isFlood
        ? 'by flood'
        : '${math.max(0, packet.hopCount)} hops to go';
    _heardAcks[ack] = heard;
    _heardAckTimers[ack] = Timer(
      const Duration(milliseconds: TimeoutHelper.heardAckGraceMs),
      () {
        _heardAckTimers.remove(ack);
        if (_retryService?.waitingForAck(ack) == null &&
            !_pendingRepeaterAcks.containsKey(ackHashToHex(ack))) {
          _heardAcks.remove(ack);
          return;
        }
        appLogger.info(
          'The radio missed ACK ${ackHashToHex(ack)} '
          '(${_heardAckKind(packet.payloadType)}, $how): '
          'counting it',
          tag: 'Connector',
        );
        _handleSendConfirmed(Uint8List.fromList([
          pushCodeSendConfirmed,
          ...(ByteData(8)
                ..setUint32(0, ack, Endian.little)
                ..setUint32(4, tripMs, Endian.little))
              .buffer
              .asUint8List(),
        ]));
        _heardAcks.remove(ack);
      },
    );
  }

  static String _heardAckKind(int payloadType) => switch (payloadType) {
    payloadTypeMULTIPART => 'MULTIPART',
    payloadTypePATH => 'path reply',
    _ => 'ACK',
  };

  /// The ACKs for a passing copy, which the radio never opened: the one the
  /// firmware would have sent, on the radio's stored route (with its extra
  /// MULTIPART copy when the radio sends two), and, when the app sends every
  /// second ACK, that one on another of Pathfinder's routes. Once per
  /// message, however many of its copies were heard, held until the hops it
  /// still had to go have passed it on. It needs CMD_SEND_RAW_PACKET
  /// (companion 1.16, code 13); without it the sender retries until a copy
  /// the radio opens itself, and the radio ACKs that one.
  void _sendPassingCopyAck(PassingCopy copy, int packetBytes) {
    if ((_firmwareVerCode ?? 0) < 13) return;
    final id = pubKeyToHex(copy.ack.sublist(0, 4));
    final contact = _contactWithKey(copy.senderKey);
    final delayMs = TimeoutHelper.passingCopyAckDelayMs(
      _estimateAirtimeMs(packetBytes),
      copy.hopsLeftCount,
    );
    if (!_remember(_passingCopyAcked, id)) {
      // The stand-in went for an earlier copy. A second ACK that a dropped
      // link took back goes for this one.
      if (contact != null &&
          _appSendsSecondAck &&
          _secondAckUnsent.containsKey(id) &&
          _remember(_secondAckSent, id)) {
        _queueSecondAck(
          id,
          _secondAckPackets(copy, contact, byFlood: false, delayMs: delayMs),
          delayMs,
        );
      }
      return;
    }
    if (contact == null) return;
    final standIn = PassingCopyOpener.ackPackets(
      copy.ack,
      routePathLen: PathHelper.encodePathLen(
        contact.pathLength,
        contact.pathHashSize,
      ),
      routePath: contact.path,
      extraAck: _multiAcks > 0,
      floodWidth: _pathHashByteWidth,
      scopeKey: _passingCopyScopeKey,
    );
    // With repeat on, the radio passes on a copy whose next hop is its own
    // hash and marks it seen (Mesh.cpp onRecvPacket, allowPacketForward), so
    // it never opens the last repeater's copy and sends no ACK: then the
    // stand-in is the ACK, and stays.
    final me = _selfPublicKey;
    final radioPassesItOn = _clientRepeat == true &&
        me != null &&
        PathHelper.firstHopHex(copy.hopsLeft, stride: copy.hopWidth) ==
            PathHelper.hopHex(
              PathHelper.pubKeyPrefix(me, stride: copy.hopWidth),
            );
    final gated = radioPassesItOn ? 0 : standIn.length;
    // After the stand-in, as [_queueRawPackets] spaces them.
    final second = _appSendsSecondAck && _remember(_secondAckSent, id)
        ? _secondAckPackets(copy, contact,
            byFlood: false,
            delayMs: delayMs +
                standIn.length * TimeoutHelper.extraAckGapMs +
                (gated > 0 ? TimeoutHelper.standInRecheckMs : 0))
        : null;
    // Listened for once it really goes, as every ACK this radio sends is,
    // and sent once: a standard ACK cannot be made a new packet (DM rules,
    // section 3, "Not heard passed on").
    void listen(int afterMs) => _watchAck(
          contact,
          _storedRoute(contact),
          key: _radiosAckKey(_ackCode(copy)),
          what: 'stand-in ACK',
          packetBytes: standIn.last.length,
          delayMs: afterMs,
        );
    final timers = _queueRawPackets(
      [...standIn, ...?second?.packets],
      delayMs,
      gated: gated,
      // Still held when its time comes: [_dropStandInAck] takes it out.
      stillWanted: (last) {
        if (!_standInAcks.containsKey(id)) return false;
        if (last) {
          _standInAcks.remove(id);
          listen(0);
        }
        return true;
      },
    );
    // If the link goes before they reach the radio, they were not given.
    _unsentAnswers[timers.first] = () => _passingCopyAcked.remove(id);
    if (second != null && second.packets.isNotEmpty) {
      _unsentAnswers[timers[standIn.length]] = () {
        _secondAckSent.remove(id);
        second.untry();
      };
    }
    if (radioPassesItOn) {
      listen(delayMs + (standIn.length - 1) * TimeoutHelper.extraAckGapMs);
    } else {
      _standInAcks[id] = timers.sublist(0, standIn.length);
      while (_standInAcks.length > 32) {
        _standInAcks.remove(_standInAcks.keys.first);
      }
    }
  }

  /// The radio opens its own copy of a DM or room post the app picked up on
  /// its way (the last repeater's copy, or a flood) and sends that ACK
  /// itself. The app's stand-in for it, if still held, is dropped, so the
  /// message gets no more ACKs than the radio's and the app's second, on
  /// another route (owner, 2026-11-21: the radio's ACK is the one we can't
  /// control, the second is the good one). A stand-in already sent can't be
  /// called back, and the firmware always ACKs a DM it opens.
  void _dropStandInAck(PassingCopy copy) {
    // Out of the map, a stand-in whose time has come but is still waiting
    // ([TimeoutHelper.standInRecheckMs]) is not sent either.
    final held = _standInAcks.remove(pubKeyToHex(copy.ack.sublist(0, 4)));
    if (held == null) return;
    for (final t in held) {
      t.cancel();
    }
    final from = _contactWithKey(copy.senderKey)?.name;
    appLogger.info(
      'The radio opened its own copy of a message${from == null ? '' : ' from $from'} '
      "picked up on its way: it sends that ACK, the app's stand-in is dropped",
      tag: 'Connector',
    );
  }

  /// A copy of a DM or room post to this radio that the radio opens itself
  /// (the last routed copy, or a flood). The radio sends one ACK; when the
  /// app sends every second ACK, it sends the other, as the radio's extra
  /// ACK would follow its first. A flood's path is the way it came, so
  /// Pathfinder is told who heard the sender first ([onFloodCopyOpened]):
  /// the ACK then goes by that repeater, not by where they were heard
  /// before (simulator 2026-11-21: the first DM after a move got its second
  /// ACK on the old ranking, and that was the one ACK that could arrive).
  void _sendSecondAckFor(
      PassingCopy copy, Contact contact, _RawPacket packet, int snrByte) {
    if (!_appSendsSecondAck) return;
    final ack = pubKeyToHex(copy.ack.sublist(0, 4));
    final snr = snrByte.toSigned(8);
    final hop = packet.isFlood
        ? PathHelper.firstHopHex(packet.pathBytes, stride: packet.hashSize)
        : null;
    if (packet.isFlood) {
      // Every copy: Pathfinder keeps the way of the one heard best (second
      // review, 2026-12-12: only the first was told, so waiting for the
      // others changed nothing).
      onFloodCopyOpened?.call(
        contact.publicKeyHex,
        packet.pathBytes,
        packet.hashSize,
        snr,
        packet.payload,
      );
      final best = _floodCopyBest[ack];
      if (best != null && snr > best.snr) {
        _floodCopyBest[ack] = (hop: hop, width: packet.hashSize, snr: snr);
      }
    }
    if (!_remember(_secondAckSent, ack)) return;
    if (packet.isFlood) {
      // Its route ends where the sender was heard, and is chosen as it goes,
      // once the flood's other copies have come: Pathfinder then ranks
      // first the way of the copy heard best, not of the first, which came
      // the shortest way, often over the weakest link (field, 2026-12-12: a
      // second ACK went on A277 alone, heard at -4 dB, 75 ms before the
      // copy through AA77 came in at +12 dB). It ends at the repeater that
      // heard the sender on that copy.
      _floodCopyBest[ack] = (hop: hop, width: packet.hashSize, snr: snr);
      _cap(_floodCopyBest);
      late final Timer timer;
      timer = Timer(
          const Duration(milliseconds: TimeoutHelper.floodAnswerWaitMs), () {
        _rawPacketTimers.remove(timer);
        final best = _floodCopyBest.remove(ack);
        if (!isConnected || best == null) {
          // Not sent: a copy heard next is answered.
          _secondAckSent.remove(ack);
          return;
        }
        final heardBy = best.hop;
        _queueSecondAck(
            ack,
            _secondAckPackets(copy, contact,
                byFlood: true,
                heardBy: heardBy == null
                    ? null
                    : (hop: heardBy, width: best.width),
                delayMs: 0),
            0);
      });
      _rawPacketTimers.add(timer);
      _unsentAnswers[timer] = () => _secondAckSent.remove(ack);
      return;
    }
    const delayMs = TimeoutHelper.ackDelayMs + TimeoutHelper.extraAckGapMs;
    _queueSecondAck(
      ack,
      _secondAckPackets(copy, contact, byFlood: false, delayMs: delayMs),
      delayMs,
    );
  }

  /// Queues [second], the second ACK of the DM [ack] names, [delayMs] on.
  /// If the link goes before it reaches the radio, it was not given.
  void _queueSecondAck(
    String ack,
    ({List<Uint8List> packets, void Function() untry}) second,
    int delayMs,
  ) {
    final timers = _queueRawPackets(second.packets, delayMs);
    if (timers.isEmpty) return;
    _unsentAnswers[timers.first] = () {
      _secondAckSent.remove(ack);
      second.untry();
    };
  }

  /// A DM or room post to this radio from one of the contacts, read from
  /// the radio's RX log and opened with its key, once for every use of it;
  /// null for any other packet.
  PassingCopy? _openToMe(_RawPacket packet) {
    final opener = _passingCopyOpener;
    final me = _selfPublicKey;
    final p = packet.payload;
    if (opener == null ||
        me == null ||
        !listEquals(opener.selfKey, me) ||
        p.length < 2 ||
        p[0] != me[0] ||
        p[1] == me[0]) {
      return null;
    }
    return opener.openAny(
      flood: packet.isFlood,
      pathLenRaw: packet.pathLenRaw,
      pathBytes: packet.pathBytes,
      payload: p,
      contactKeys: _contacts.map((c) => c.publicKey),
    );
  }

  /// [copy], a DM or room post the radio opens itself from [packet]: the
  /// last repeater's copy of a routed one, or a flood. Once a packet,
  /// however many of its copies come: its routed arrival says their way
  /// back works (rule 2), and the radio's own ACK of it is listened for.
  /// The app's stand-in is dropped and its second ACK follows; every copy
  /// of a flood still reaches Pathfinder ([_sendSecondAckFor]).
  void _radioOpensCopy(PassingCopy copy, _RawPacket packet, int snrByte) {
    _dropStandInAck(copy);
    final contact = _contactWithKey(copy.senderKey);
    if (contact == null) return;
    if (_remember(_radioOpened, String.fromCharCodes(packet.payload))) {
      if (!packet.isFlood) {
        onTheirRoutedArrival?.call(
            contact.publicKeyHex, payloadFingerprint(packet.payload));
      }
      _watchRadiosAck(copy, contact, packet);
    }
    _sendSecondAckFor(copy, contact, packet, snrByte);
  }

  // The packets the radio opened itself ([_radioOpensCopy]).
  final Set<String> _radioOpened = {};

  /// The radio's own ACK of [copy], which it opened from [packet]: on the
  /// route it stores to [contact], or by flood, a path reply for a flooded
  /// one. Listened for as every ACK of mine is, only to learn from: the
  /// app never sends it again (DM rules, section 3).
  void _watchRadiosAck(PassingCopy copy, Contact contact, _RawPacket packet) {
    final route = packet.isFlood ? null : _storedRoute(contact);
    _watchAck(
      contact,
      route,
      key: _radiosAckKey(_ackCode(copy)),
      what: "radio's ACK",
      // A path reply seals the way the flood came and the ACK in 16-byte
      // blocks, after both key bytes and its MAC.
      packetBytes: packet.isFlood
          ? 2 +
              4 +
              16 * ((packet.pathBytes.length + copy.ack.length + 2) ~/ 16 + 1)
          : 2 + (route?.pathBytes.length ?? 0) + copy.ack.length,
      delayMs: TimeoutHelper.ackDelayMs,
    );
  }

  /// The radio's own ACK of code [code], or the app's stand-in for it, in
  /// [_acksSent]: by its code, as its last byte is the radio's own pick.
  static String _radiosAckKey(int code) => 'radio:$code';

  /// The ACK code of [copy], as a heard ACK carries it
  /// ([PassingCopyOpener.heardAck]).
  static int _ackCode(PassingCopy copy) =>
      ByteData.sublistView(copy.ack, 0, 4).getUint32(0, Endian.little);

  /// The route the radio stores to [contact], which its own ACKs ride;
  /// null when it holds none.
  static PathSelection? _storedRoute(Contact contact) =>
      contact.pathLength >= 0
          ? PathSelection(
              pathBytes: contact.path,
              hopCount: contact.pathLength,
              hashSize: contact.pathHashSize,
              useFlood: false,
            )
          : null;

  /// The second ACK for [copy]: on the best route TO the contact that no ACK
  /// of this message has taken yet, the radio's stored route included (its
  /// own ACK rode that, unless the copy came by flood). The contact is read
  /// as the copy is heard, before the keeper can move the stored route. The
  /// routes are Pathfinder's, or the stored route alone when Pathfinder
  /// knows none or the user pinned one. On a message's first copy with no
  /// such route left, the stored route again (owner: one route, the same
  /// route); on a resend, a flood. A resend keeps the sender's timestamp, so
  /// each one brings a new route in (the Pathfinder session's audit).
  /// [heardBy] is the first repeater of a flood copy: it heard them seconds
  /// ago, so of the routes left the ACK takes the first that ends there,
  /// whichever doorstep Pathfinder ranks first for a message. It is
  /// listened for from [delayMs] on, when the caller hands it over
  /// ([_watchAck]). [untry] takes the routes this added back out of the
  /// message's record, for an ACK that never reached the radio; a first
  /// copy's leaves the copy answered in its place a first copy too.
  ({List<Uint8List> packets, void Function() untry}) _secondAckPackets(
    PassingCopy copy,
    Contact contact, {
    required bool byFlood,
    ({String hop, int width})? heardBy,
    required int delayMs,
  }) {
    final message =
        '${pubKeyToHex(copy.senderKey)}:${copy.timestamp}:${copy.isRoomPost}';
    final tried = _ackRoutesTried.remove(message) ?? <String>{};
    _ackRoutesTried[message] = tried;
    if (_ackRoutesTried.length > 64) {
      _ackRoutesTried.remove(_ackRoutesTried.keys.first);
    }
    final ack = pubKeyToHex(copy.ack.sublist(0, 4));
    final firstCopy = (_secondAckUnsent.remove(ack) ?? false) || tried.isEmpty;
    final added = <String>[];
    void untry() {
      added.forEach(tried.remove);
      _secondAckUnsent[ack] = firstCopy;
      _cap(_secondAckUnsent);
    }

    void addTried(PathSelection? r) {
      if (tried.add(_ackRouteKey(r))) added.add(_ackRouteKey(r));
    }
    final held = _storedRoute(contact);
    // The ACK on the stored route went (the radio's own, or a stand-in sent
    // before this): [untry] leaves it counted.
    if (!byFlood) tried.add(_ackRouteKey(held));
    final pinned = contact.pathOverride != null;
    final routes = _ackRoutes(contact) ?? const <PathSelection>[];
    final options =
        routes.isNotEmpty || (byFlood && !pinned) ? routes : [?held];
    final left = options.where((r) =>
        !tried.contains(_ackRouteKey(r)) && (byFlood || !r.heldBy(contact)));
    final endsWhereHeard = left
        .where((r) =>
            heardBy != null &&
            r.hashSize == heardBy.width &&
            PathHelper.lastHopHex(r.pathBytes, stride: r.hashSize) ==
                heardBy.hop)
        .firstOrNull;
    // A flooded DM's ends at the repeater that heard them on the copy
    // heard best, by the chooser's way; with no route there it floods,
    // rather than end at another repeater of theirs, and never rides the
    // route stored in the radio (DM rules, section 3).
    var route = byFlood && heardBy != null && !pinned
        ? endsWhereHeard
        : endsWhereHeard ?? left.firstOrNull;
    if (route == null && firstCopy && !byFlood) route = held;
    // No route at all, and the first ACK was a plain flood: a plain flood
    // second ACK would be the same packet, and every repeater that carried
    // the first would drop it.
    if (route == null && held == null && !byFlood) {
      return (packets: const <Uint8List>[], untry: untry);
    }
    addTried(route);
    _appDebugLogService?.info(
      'Second ACK to ${contact.name}: '
      '${route == null ? 'flood' : route.hopCount == 0 ? 'direct (no repeater)' : PathHelper.formatPathHex(route.pathBytes, stride: route.hashSize)}',
      tag: 'Connector',
    );
    final packets = PassingCopyOpener.secondAckPackets(
      copy.ack,
      routePathLen: route == null
          ? 0xFF
          : PathHelper.encodePathLen(route.hopCount, route.hashSize),
      routePath: route?.pathBytes ?? const [],
      floodWidth: _pathHashByteWidth,
      scopeKey: _passingCopyScopeKey,
    );
    _watchAck(
      contact,
      route,
      key: _ackKey(_parseRawPacket(packets.single)!),
      what: 'second ACK',
      packetBytes: packets.single.length,
      delayMs: delayMs,
    );
    return (packets: packets, untry: untry);
  }

  static String _ackRouteKey(PathSelection? r) => r == null || r.useFlood
      ? 'flood'
      : r.hopCount == 0
      ? 'direct'
      : '${r.hashSize}:${r.pathBytes.join(',')}';

  /// Pathfinder's routes TO [contact] for an ACK, best first: the list the
  /// DM ladder uses (planAttempts: no repeats, no weak routes), floods left
  /// out. Empty when the user pinned a route; null when Pathfinder can't
  /// route.
  List<PathSelection>? _ackRoutes(Contact contact) {
    if (contact.pathOverride != null) return const [];
    final graph = graphRouteCandidates?.call(contact);
    if (graph == null || graph.isEmpty) return graph;
    return planAttempts(
      contact,
      radioWidth: _pathHashByteWidth,
      budget: graph.length,
      graphRoutes: graph,
      floods: 0,
    ).where((r) => !r.useFlood).toList();
  }

  Contact? _contactWithKey(Uint8List key) =>
      _contacts.where((c) => listEquals(c.publicKey, key)).firstOrNull;

  /// Repeaters whose transmissions reached this radio lately, by the
  /// bytes that named them (a flood's last hop, or the start of the key in
  /// a repeater's own advert), and when.
  final Map<String, DateTime> _heardFrom = {};

  void _noteHeardFrom(List<int> code) {
    if (code.isEmpty) return;
    final now = DateTime.now();
    if (_heardFrom.length >= 64) {
      _heardFrom.removeWhere((_, at) =>
          now.difference(at) > MessageRetryService.repeaterHeardWindow);
    }
    _heardFrom[_hexOf(Uint8List.fromList(code))] = now;
  }

  /// Whether the repeater [hop] would be heard passing a routed DM of mine
  /// on: the app holds the radio's key, so it can tell its own packet in
  /// the RX log, and that repeater was heard within
  /// [MessageRetryService.repeaterHeardWindow]. A repeater that hears this
  /// radio and is not heard by it says nothing by its silence.
  /// Whether a copy of a MeshTrax packet of mine can be told as mine when
  /// the radio logs it.
  bool get _hearsOwnCopies {
    final me = _selfPublicKey;
    return me != null &&
        listEquals(_passingCopyOpener?.selfKey, me);
  }

  bool _hearsPassOnBy(List<int> hop, int width) {
    if (!_hearsOwnCopies) return false;
    final code = _hexOf(Uint8List.fromList(hop));
    final now = DateTime.now();
    // A sighting names at least the hop's bytes: a 1-byte flood hop "BE"
    // could be any of many repeaters, not the BEEF on my route.
    return _heardFrom.entries.any((e) =>
        e.key.startsWith(code) &&
        now.difference(e.value) <= MessageRetryService.repeaterHeardWindow);
  }

  void _notePathReply(_RawPacket packet) {
    final heard = onPathReplyHeard;
    final opener = _passingCopyOpener;
    final me = _selfPublicKey;
    if (heard == null ||
        packet.payloadType != payloadTypePATH ||
        opener == null ||
        me == null ||
        !listEquals(opener.selfKey, me)) {
      return;
    }
    final route = opener.pathReplyRoute(
      payload: packet.payload,
      contactKeys: _contacts.map((c) => c.publicKey),
    );
    if (route == null) return;
    final contact = _contacts
        .where((c) => listEquals(c.publicKey, route.contactKey))
        .firstOrNull;
    if (contact == null) return;
    heard(contact, route.path, PathHelper.pathLenWidth(route.pathLenRaw));
  }

  /// A routed DM of mine, heard as a repeater passed it on: the retry
  /// ladder learns its packet left the first repeater, and Pathfinder that
  /// the repeater heard this radio.
  void _noteOwnCopy(_RawPacket packet) {
    final opener = _passingCopyOpener;
    final me = _selfPublicKey;
    if (opener == null || me == null || !listEquals(opener.selfKey, me)) {
      return;
    }
    final payload = packet.payload;
    if (payload.length < 2 || payload[1] != me[0] || payload[0] == me[0]) {
      return;
    }
    final own = opener.openOwn(
      payload: payload,
      contactKeys: _contacts.map((c) => c.publicKey),
    );
    if (own == null) return;
    _retryService?.noteOwnCopy(
      pubKeyToHex(own.contactKey),
      own.timestamp,
      own.attempt,
      own.textBytes,
      packet.pathBytes,
      packet.hashSize,
    );
  }

  /// Adds [id] to [seen], which keeps the last 64; false when it was there.
  static bool _remember(Set<String> seen, String id) {
    if (!seen.add(id)) return false;
    if (seen.length > 64) seen.remove(seen.first);
    return true;
  }

  /// Hands raw packets to the radio (CMD_SEND_RAW_PACKET) from [delayMs] on,
  /// [TimeoutHelper.extraAckGapMs] apart, the way sendAckTo spaces its two
  /// ACKs. The radio queues a routed packet at priority 0 (sendDirect) and a
  /// flood at 1 (sendFlood).
  /// The timers are returned in the packets' order.
  /// The first [gated] packets may no longer be wanted when their time comes
  /// ([stillWanted], told whether it is the last of them): each waits
  /// [TimeoutHelper.standInRecheckMs] first, so radio frames a busy app has
  /// not handled yet are handled before the check, and the packets after them
  /// wait as long, so the gap stays.
  List<Timer> _queueRawPackets(
    List<Uint8List> packets,
    int delayMs, {
    int gated = 0,
    bool Function(bool last)? stillWanted,
  }) {
    final timers = <Timer>[];
    var delay = delayMs;
    for (var i = 0; i < packets.length; i++) {
      final packet = packets[i];
      final priority = (packet[0] & 0x03) == 0x02 ? 0 : 1;
      // The timer this packet waits on: its answer's take-back
      // ([_unsentAnswers]) moves with it.
      Timer? waitingOn;
      void send() {
        // When it is handed over, and whether that failed: "its ACK goes
        // on ..." is written when the route is chosen, and an ACK that
        // never arrived could not be placed (field, 2026-11-28).
        final what = '${packet.length} bytes, '
            '${priority == 0 ? "routed" : "a flood"}';
        // Not handed over: the answer it carried was not given.
        final unsent = _unsentAnswers.remove(waitingOn);
        if (!isConnected) {
          _appDebugLogService?.info(
            'Packet of the app ($what) not handed to the radio: '
            'no longer connected',
            tag: 'Connector',
          );
          unsent?.call();
          return;
        }
        _appDebugLogService?.info(
          'Packet of the app ($what) handed to the radio',
          tag: 'Connector',
        );
        // An ACK goes at its own time, outside the line to the air: held for
        // quiet air, a third of them came after the sender gave up on them
        // (simulator, 2026-12-18).
        final frame = Uint8List.fromList([cmdSendRawPacket, priority, ...packet]);
        _straightOut[frame] = true;
        unawaited(
          sendFrame(frame, expectsGenericAck: true).catchError((Object e) {
            _appDebugLogService?.info(
              'Packet of the app ($what) did not reach the radio: $e',
              tag: 'Connector',
            );
            unsent?.call();
          }),
        );
      }

      final gate = i < gated ? stillWanted : null;
      final last = i == gated - 1;
      final first = waitingOn = Timer(Duration(milliseconds: delay), () {
        if (gate == null) return send();
        // Held like the timer before it: a link that goes in the recheck
        // takes the answer back.
        final unsent = _unsentAnswers.remove(waitingOn);
        final recheck = waitingOn = Timer(
            const Duration(milliseconds: TimeoutHelper.standInRecheckMs), () {
          if (gate(last)) send();
        });
        _rawPacketTimers.add(recheck);
        if (unsent != null) _unsentAnswers[recheck] = unsent;
      });
      timers.add(first);
      delay += TimeoutHelper.extraAckGapMs;
      if (last) delay += TimeoutHelper.standInRecheckMs;
    }
    _rawPacketTimers
      ..removeWhere((t) => !t.isActive)
      ..addAll(timers);
    _unsentAnswers.removeWhere((t, _) => !t.isActive);
    return timers;
  }

  void _handleLogRxData(Uint8List frame) {
    if (frame.length < 4) return;
    try {
      final reader = BufferReader(frame);
      reader.skipBytes(3); // Skip header

      final raw = reader.readRemainingBytes();
      final packet = _parseRawPacket(raw);
      if (packet == null) return;
      final dB = frame[1].toSigned(8) / 4;
      _noteAckHeard(packet, dB);
      _noteOwnAckCopy(packet);
      _notePathReply(packet);
      // A repeater's own advert, zero hops: a repeater transmission
      // reached me just as surely as a relayed packet (the parked-message
      // wake; simulator 2026-10-25, where a 30 s advert was all the air
      // carried). Node type is the flags byte after key, time, signature.
      // Passed on by other repeaters, it says nothing of whether this radio
      // hears the one that sent it: the last of those is the one heard
      // (simulator audit, 2026-12-16: relayed adverts counted as heard).
      if (packet.payloadType == payloadTypeADVERT &&
          packet.hopCount == 0 &&
          packet.payload.length > 100 &&
          (packet.payload[100] & 0x0F) == advTypeRepeater &&
          !_isSharedAdvertRoute(packet.routeType, packet.pathBytes.length)) {
        _retryService?.noteRepeaterHeard();
        final prefix = PathHelper.pubKeyPrefix(packet.payload, stride: 3);
        _noteHeardFrom(prefix);
        _measure.noteHeard(PathHelper.hopHex(prefix), dB, from: 'advert');
      }
      // Message liveness, any hash width (the raw copy of my own flooded
      // DM carries [their byte][my byte]; a flood with hops passed through
      // a repeater I can hear). Never evidence for Pathfinder: it keeps
      // its own, width-checked reading of the same frame.
      if (packet.isFlood) {
        if (packet.hopCount > 0) {
          _retryService?.noteRepeaterHeard();
          final lastHop =
              PathHelper.lastHop(packet.pathBytes, stride: packet.hashSize);
          if (lastHop != null) {
            _noteHeardFrom(lastHop);
            _measure.noteHeard(PathHelper.hopHex(lastHop), dB, from: 'flood');
          }
        }
        final me = _selfPublicKey;
        if (packet.payloadType == _payloadTypeTxtMsg &&
            packet.payload.length >= 2 &&
            me != null &&
            packet.payload[1] == me[0] &&
            packet.payload[0] != me[0] &&
            isOwnDm(packet.payload) != false) {
          _retryService?.noteOwnFloodEcho(packet.payload[0]);
          // The first repeater on the echo's path heard my flood.
          _measure.line('echo', {
            'd': PathHelper.hopHex([packet.payload[0]]),
            'r': PathHelper.firstHopHex(packet.pathBytes,
                stride: packet.hashSize),
            'w': packet.hashSize,
            'hops': packet.hopCount,
            'db': dB,
            'a': _measure.area(),
          });
        }
        // A DM or room post to me ([my byte][their byte]): kept until the
        // radio hands over the decoded message, for its path line.
        if (packet.payloadType == _payloadTypeTxtMsg &&
            packet.payload.length >= 2 &&
            me != null &&
            packet.payload[0] == me[0] &&
            packet.payload[1] != me[0]) {
          _rememberFloodedText(packet, frame[1].toSigned(8));
        }
      }
      if (packet.payloadType == _payloadTypeTxtMsg) {
        if (!packet.isFlood) _noteOwnCopy(packet);
        final copy = _openToMe(packet);
        if (copy == null) return;
        if (_measuring) _measureGot(copy, packet, frame[1]);
        _meshTraxHello(copy, packet, frame[1]);
        if (!packet.isFlood && packet.hopCount > 0) {
          _openPassingCopy(copy, packet, frame[1]);
        } else {
          _radioOpensCopy(copy, packet, frame[1]);
        }
        return;
      }
      // Channel datagrams too, so a photo sent along a set path reaches every
      // radio on the way that hears it, not only the one at the end.
      if (packet.payloadType == _payloadTypeGroupData) {
        if (!_openMeshTraxPacket(packet, frame[1])) _handleRawGroupData(packet);
        return;
      }
      if (packet.payloadType != _payloadTypeGroupText) return;

      final payload = BufferReader(packet.payload);
      final channelHash = payload.readByte();
      final encrypted = Uint8List.fromList(payload.readRemainingBytes());

      // Only match against the LIVE channel list. Cached channels carry
      // stale slot indexes — filing under one puts the message into
      // whatever channel now occupies that slot. Pre-sync, the radio's own
      // queue delivers these messages with authoritative indexes instead.
      for (final channel in _channels) {
        if (channel.isEmpty) continue;
        final hash = _computeChannelHash(channel.psk);
        if (hash != channelHash) continue;
        try {
          final decryptedBytes = _decryptPayload(channel.psk, encrypted);
          if (decryptedBytes == null || decryptedBytes.length < 6) {
            // 1-byte channel hashes collide (1/256 per pair). This channel
            // matched the hash but failed the MAC — another of our channels
            // may be the real recipient, so keep trying (the firmware scans
            // up to 4 hash matches the same way). Returning here made every
            // channel whose hash collided with a lower slot appear deaf to
            // repeats.
            continue;
          }
          final decrypted = BufferReader(decryptedBytes);

          final timestampRaw = decrypted.readUInt32LE();
          final txtType = decrypted.readByte();
          if ((txtType >> 2) != 0) {
            return;
          }

          final text = decrypted.readCString();
          final parsed = _splitSenderText(text);
          final decodedText =
              Smaz.tryDecodePrefixed(parsed.text) ?? parsed.text;
          if (_shouldDropSelfChannelMessage(
            parsed.senderName,
            packet.pathBytes,
          )) {
            return;
          }

          final pktHash = _computePacketHash(
            packet.payloadType,
            packet.payload,
          );
          final regionCode = packet.routeType == _routeTransportFlood &&
                  (packet.regionCode ?? 0) != 0
              ? packet.regionCode
              : null;

          final message = ChannelMessage(
            senderKey: null,
            senderName: parsed.senderName,
            text: decodedText,
            timestamp: DateTime.fromMillisecondsSinceEpoch(timestampRaw * 1000),
            isOutgoing: false,
            status: ChannelMessageStatus.sent,
            pathLength: packet.isFlood ? packet.hopCount : 0,
            pathBytes: packet.pathBytes,
            pathHashSize: packet.hashSize,
            // No repeater in its path: this radio heard the sender's own,
            // a flood's first copy or a zero-hop one (Nearby only).
            heardDirect: packet.hopCount == 0,
            channelIndex: channel.index,
            packetHash: pktHash,
            regionCode: regionCode,
            region: regionCode == null
                ? null
                : _regionNamed(regionCode, packet.payloadType, packet.payload),
          );

          _updateContactLastMessageAtByName(
            parsed.senderName,
            message.timestamp,
            pathBytes: message.pathBytes,
            pathHashSize: message.pathHashSize,
          );
          // Pathfinder: my own echo only when it is a send this app made
          // (channel + wire stamp + text); a namesake's post is neither my
          // echo nor a usable sighting. Each first hop counts once per packet.
          final firstHop = PathHelper.firstHopHex(packet.pathBytes,
                  stride: packet.hashSize) ??
              '';
          if (parsed.senderName.trim() == (_selfName?.trim() ?? '')) {
            final send = _ownChannelSendKey(
                channel.index, timestampRaw, parsed.text);
            if (send != null &&
                packet.isFlood &&
                _firstChannelCopyVia('own:$send', firstHop)) {
              onOwnEchoHeard?.call(packet.pathBytes, packet.hashSize);
            }
          } else if (_firstChannelCopyVia(pktHash, firstHop)) {
            onChannelPacketHeard?.call(
                parsed.senderName, packet.pathBytes, packet.hashSize, pktHash);
          }
          final label = channel.displayName;
          unawaited(() async {
            final ingested =
                await _ingestChannelMessage(channel.index, message);
            if (ingested.isNew) {
              _maybeNotifyChannelMessage(
                message,
                channelName: label,
                repliesToMine: ingested.repliesToMine,
              );
            }
          }());
          return;
        } catch (e) {
          appLogger.warn('Decryption failed for channel ${channel.index}: $e');
        }
      }
    } catch (e) {
      appLogger.warn('Error handling log RX data frame: $e');
    }
  }

  /// Each channel datagram the radio logged, as it was heard
  /// ([RawChannelDatagram]): the blob, and how it came. Each part of the app
  /// that reads its own kind of packet from the log adds itself, and takes
  /// only its kind.
  final rawChannelDataListeners = <void Function(RawChannelDatagram d)>[];

  /// No [sendChannelPackets] group is going or waiting its turn.
  bool get channelPacketsIdle => _packetGroupsById.isEmpty;

  /// Whether this radio sends on [channel] as [packet] came: zero hop on a
  /// Nearby only channel, a packet sent zero hop; else a flood carrying the
  /// region this radio's floods there carry ([_floodRegionOf]), or none.
  bool _sendsAsCame(Channel channel, _RawPacket packet) {
    final zeroHop = !packet.isFlood && packet.pathBytes.isEmpty;
    if (_isNearbyOnly(channel.idKey)) return zeroHop;
    if (!packet.isFlood) return false;
    final code = packet.routeType == _routeTransportFlood
        ? packet.regionCode ?? 0
        : 0;
    final region = _floodRegionOf(channel.idKey);
    if (region == null) return code == 0;
    final key = _regionKeys.putIfAbsent(
      region,
      () => RegionHelper.keyFor(region),
    );
    return code != 0 &&
        RegionHelper.transportCode(key, packet.payloadType, packet.payload) ==
            code;
  }

  /// The region this radio's floods on channel [idKey] carry: the
  /// channel's own; with none, or none this firmware can send, the radio's
  /// default; none for Everywhere ([sendFrame]).
  String? _floodRegionOf(String idKey) {
    final region = regionService?.regionOf(idKey);
    if (supportsRegions && RegionHelper.isRegionName(region)) return region;
    if (supportsRegions &&
        region == RegionHelper.everywhere &&
        supportsRegionEverywhere) {
      return null;
    }
    return _radioDefaultRegion;
  }

  void _handleRawGroupData(_RawPacket packet) {
    if (packet.payload.length < 4) return;
    if (rawChannelDataListeners.isEmpty && _channelPackets.isEmpty) return;
    final channelHash = packet.payload[0];
    final encrypted = Uint8List.fromList(packet.payload.sublist(1));
    for (final channel in _channels) {
      if (channel.isEmpty) continue;
      if (_computeChannelHash(channel.psk) != channelHash) continue;
      // A 1-byte hash collides: one that fails the MAC isn't the channel.
      final plain = _decryptPayload(channel.psk, encrypted);
      if (plain == null || plain.length < 3) continue;
      final length = plain[2];
      if (3 + length > plain.length) continue;
      final dataType = plain[0] | (plain[1] << 8);
      final blob = Uint8List.sublistView(plain, 3, 3 + length);
      final path = packet.isFlood ? packet.pathBytes : Uint8List(0);
      if (path.isNotEmpty &&
          _ownChannelPacketCopy(channel, dataType, blob, path, packet.hashSize)) {
        return;
      }
      final heard = RawChannelDatagram(
        channelIndex: channel.index,
        dataType: dataType,
        blob: blob,
        path: path,
        pathHashSize: packet.hashSize,
        flood: packet.isFlood,
        transportCode: packet.routeType == _routeTransportFlood
            ? packet.regionCode
            : null,
        sendModeMatches: _sendsAsCame(channel, packet),
      );
      for (final listener in List.of(rawChannelDataListeners)) {
        listener(heard);
      }
      return;
    }
  }

  /// Whether [blob] of [dataType] on [channel], heard back through [path],
  /// is a copy of a packet of a [sendChannelPackets] group of mine: a
  /// repeater passed on a copy this radio sent. The group hears of every
  /// copy; the packet's wait for a repeat takes it as a text's wait takes
  /// its echo. A copy of the same packet that this radio never sent (another
  /// phone's answer to an ask for it, with the ask's number) is that
  /// phone's: it goes to [rawChannelDataListeners].
  bool _ownChannelPacketCopy(
    Channel channel,
    int dataType,
    Uint8List blob,
    Uint8List path,
    int width,
  ) {
    for (final packet in _channelPackets.values) {
      final group = packet.group;
      if (group.idKey != channel.idKey ||
          group.dataType != dataType ||
          !group.same(blob, packet.blob) ||
          !packet.sent.any((copy) => listEquals(copy, blob))) {
        continue;
      }
      group.onCopy?.call(packet.index, path, width);
      if (!packet.done.isCompleted) {
        if (_waitForSecondRepeater(packet.id, path, width)) {
          appLogger.info(
            'Heard ${packet.id} passed on, waiting for a second repeater',
            tag: 'Connector',
          );
          group.onPacket?.call(packet.index, ChannelPacketStep.waiting);
        } else {
          appLogger.info('Heard ${packet.id} passed on', tag: 'Connector');
          _channelRepeatTimers.remove(packet.id)?.cancel();
          _repeatersHeard.remove(packet.id);
          _channelMessageTimers.remove(packet.id)?.cancel();
          packet.settle();
        }
      }
      // A repeater passed my packet on: it hears this radio.
      noteRepeaterHeardThisRadio();
      return true;
    }
    return false;
  }

  void _handleControlData(Uint8List frame) {
    if (frame.length < 5) return;
    try {
      double quarterDb(int raw) => (raw > 127 ? raw - 256 : raw) / 4.0;
      final snr = quarterDb(frame[1]);
      final rssiRaw = frame[2]; // ignore: unused_local_variable
      final pathLen = frame[3]; // ignore: unused_local_variable

      final ctlPayload = frame.sublist(4);
      if (ctlPayload.isEmpty) return;

      final ctlType = ctlPayload[0] & 0xF0;
      if (ctlType == ctlTypeNodeDiscoverReq) {
        // Somebody near me is asking: their request uses up the repeaters'
        // shared answer budget just as ours would.
        _foreignDiscoverHeardAt = DateTime.now();
        return;
      }
      if (ctlType == ctlTypeNodeDiscoverResp) {
        final nodeType = ctlPayload[0] & 0x0F;
        if (nodeType != advTypeRepeater) return;
        // Whoever it answered, a repeater's transmission reached me.
        _retryService?.noteRepeaterHeard();

        if (ctlPayload.length < 6) return;
        final tag = ByteData.sublistView(ctlPayload, 2, 6).getUint32(0, Endian.little);

        if (_pendingDiscoverTag == null || tag != _pendingDiscoverTag) {
          _foreignDiscoverHeardAt = DateTime.now();
          return;
        }
        // It answered my request: it hears this radio.
        _discoverAnswered();

        // A repeater's NODE_DISCOVER_RESP is [type][snr][tag x4][pub_key x32]
        // — the full key, and no name at all (simple_repeater/MyMesh.cpp). We
        // ask for it in full (prefix_only = 0), so identity here is exact and
        // must never be narrowed to a hash. The name can only come from the
        // contact book, resolved against those 32 bytes.
        final hasFullPubKey = ctlPayload.length >= 6 + pubKeySize;
        final Uint8List? pubKey =
            hasFullPubKey ? ctlPayload.sublist(6, 6 + pubKeySize) : null;
        final hex = pubKey != null ? pubKeyToHex(pubKey) : null;
        // Kept for display and for matching hash-only neighbours heard from
        // advert paths; never used to identify a response that carried a key.
        final pubkeyPrefix = pubKey != null
            ? PathHelper.pubKeyPrefix(pubKey, stride: _pathHashByteWidth)
            : Uint8List.fromList(
                ctlPayload.sublist(
                  6,
                  math.min(6 + _pathHashByteWidth, ctlPayload.length),
                ),
              );

        // No firmware appends a name today; decoded only so a future one that
        // does is not silently ignored.
        String? parsedName;
        if (hasFullPubKey && ctlPayload.length > 6 + pubKeySize) {
          parsedName = utf8
              .decode(ctlPayload.sublist(6 + pubKeySize), allowMalformed: true)
              .trim();
          if (parsedName.isNotEmpty && parsedName.codeUnitAt(parsedName.length - 1) == 0) {
            parsedName = parsedName.substring(0, parsedName.length - 1);
          }
        }

        appLogger.info('Discovered repeater with pubkey prefix 0x${PathHelper.hopHex(pubkeyPrefix)} at SNR $snr dB');

        _directRepeaters.removeWhere((r) => r.isStale());
        final existing = _findTrackedRepeater(
          fullKey: pubKey,
          hashPrefix: pubkeyPrefix,
        );

        // How the repeater heard my request (it reports it, signed, x4).
        final uplink = quarterDb(ctlPayload[1]);
        if (existing != null) {
          existing.update(snr);
          existing.markAnswered(uplink, _discoverScan);
          existing.publicKey ??= pubKey;
          if (parsedName != null && parsedName.isNotEmpty) {
            existing.name = parsedName;
          }
        } else if (_makeRoomForDirectRepeater(answer: true)) {
          _directRepeaters.add(DirectRepeater(
            pubkeyPrefix: pubkeyPrefix,
            publicKey: pubKey,
            name: parsedName,
            snr: snr,
          )..markAnswered(uplink, _discoverScan));
        }

        if (hasFullPubKey && (_autoAddRepeaters == true)) {
          final alreadyKnown = _contacts.any((c) => c.publicKeyHex == hex!);
          if (!alreadyKnown && !_discoveredContacts.any((c) => c.publicKeyHex == hex!)) {
            final resolvedName = (parsedName != null && parsedName.isNotEmpty)
                ? parsedName
                : RepeaterIdentityHelper.unnamedLabel(pubKey!);
            final newContact = Contact(
              publicKey: pubKey!,
              name: resolvedName,
              type: advTypeRepeater,
              pathLength: 0,
              path: Uint8List(0),
              pathHashSize: _pathHashByteWidth,
              lastSeen: DateTime.now(),
            );
            
            // A heard row only: a Discover answer changes nothing on the radio
            // (firmware onControlDataRecv), so it did not save this repeater.
            _handleDiscovery(newContact, Uint8List(0));
            
          }
        }

        notifyListeners();
      }
    } catch (e) {
      appLogger.warn('Error handling control data frame: $e');
    }
  }

  /// The size of the standard DM of mine the radio just took, expecting
  /// the ACK [code], as it built it: on its route, or as a flood when it
  /// held none ([standardDmPacketBytes]). Null when it is no try of mine.
  int? _standardDmSent(int code, bool isFlood) {
    final t =
        _myTries.values.where((t) => t.code == code && !t.meshTrax).lastOrNull;
    return t == null
        ? null
        : _standardDmSize(t.textBytes, t.wire, isFlood ? null : t.routeBytes);
  }

  /// [fromRadio] false: a SENT made up for a packet the app built, which
  /// the radio answered with OK; it answers no claim.
  void _handleMessageSent(Uint8List frame,
      {int extraWaitMs = 0, int? packetBytes, bool fromRadio = true}) {
    // Frame format from C++:
    // [0] = RESP_CODE_SENT
    // [1] = is_flood (1 or 0)
    // [2-5] = expected_ack_hash (uint32)
    // [6-9] = estimated_timeout_ms (uint32)

    try {
      final reader = BufferReader(frame);
      reader.skipBytes(1);
      // How the radio actually sent it: it floods when it holds no route
      // to the contact, whatever the app asked for.
      final isFlood = reader.readUInt8() != 0;
      final ackHash = reader.readUInt32LE();
      final timeoutMs = reader.readUInt32LE();

      // Check if this is a CLI command ACK - if so, ignore it
      if (_lastSentWasCliCommand) {
        final ackHashHex = ackHashToHex(ackHash);
        debugPrint('Ignoring CLI command ACK (sent): $ackHashHex');
        _lastSentWasCliCommand = false;
        return;
      }

      if (_handleRepeaterCommandSent(ackHash, timeoutMs)) {
        if (fromRadio) _takeDmSentClaim();
        return;
      }

      final retryService = _retryService;
      if (retryService != null &&
          retryService.updateMessageFromSent(ackHash, timeoutMs,
              isFlood: isFlood,
              extraWaitMs: extraWaitMs,
              packetBytes: packetBytes ?? _standardDmSent(ackHash, isFlood))) {
        if (fromRadio) _takeDmSentClaim();
        return;
      }
      if (!fromRadio) return;

      // A request's SENT (its tag, not an ACK hash): no message owns it.
      if (_takeRequestSentClaim(frame)) {
        return;
      }

      if (_markNextPendingChannelMessageSent()) {
        return;
      }

      // Last-resort fallback: if the retry service couldn't match the hash
      // (e.g. self pubkey was null, no hash was pre-computed) and there's no
      // pending channel message, promote the oldest pending DM to 'sent' so
      // the timeout chain begins and the message is never stuck forever.
      unawaited(() async {
        final (updated, key) = await _messageStore.promoteLatestOutgoing(
          from: MessageStatus.pending,
          to: MessageStatus.sent,
        );
        if (updated) {
          appLogger.warn(
            'RESP_CODE_SENT: no retry-service match and no channel msg \u2014 '
            'promoted newest pending DM ($key) to sent',
            tag: 'Connector',
          );
          notifyListeners();
        }
      }());
    } catch (e) {
      appLogger.warn('Error handling message sent frame: $e');
      // Fallback to old behavior
      unawaited(() async {
        final (updated, _) = await _messageStore.promoteLatestOutgoing(
          from: MessageStatus.pending,
          to: MessageStatus.sent,
        );
        if (updated) notifyListeners();
      }());
    }
  }

  bool _markNextPendingChannelMessageSent() {
    while (_pendingChannelSentQueue.isNotEmpty) {
      final queuedMessageId = _pendingChannelSentQueue.removeAt(0);
      if (_isReactionSendQueueId(queuedMessageId)) {
        return true;
      }
      if (_markPendingChannelMessageSentById(queuedMessageId)) {
        return true;
      }
    }
    return false;
  }

  bool _markPendingChannelMessageSentById(String messageId) {
    _channelMessageTimers[messageId]?.cancel();
    _channelMessageTimers.remove(messageId);
    _pendingChannelSentQueue.remove(messageId);
    // The send queue only ever holds our own pending ids, so consuming the
    // entry answers the caller synchronously; the row update is async.
    unawaited(() async {
      ChannelMessage? sentRow;
      final (updated, idKey) = await _channelMessageStore.updateAnyByMessageId(
        messageId,
        (m) {
          if (m.isOutgoing && m.status == ChannelMessageStatus.pending) {
            sentRow = m.copyWith(status: ChannelMessageStatus.sent);
            return sentRow!;
          }
          return m;
        },
      );
      // Only a send this OK took from pending waits for a repeat. A late OK,
      // or the one more send after one repeater, leaves its row as it was;
      // a new wait could send a delivered message again.
      final row = sentRow;
      if (!updated || idKey == null || row == null) return;
      final liveIndex = _liveChannelByIdKey(idKey)?.index;
      if (liveIndex != null) {
        // Only wait for a repeat echo that can physically reach us: the
        // firmware's RX-log push drops packets that don't fit the serial
        // frame, so an oversize send's echo is unobservable — waiting
        // would just burn a pointless retry and end in a false amber.
        final observable = isChannelEchoObservable(
          _selfName,
          prepareChannelOutboundText(
            liveIndex,
            _rebuildOutboundWireText(liveIndex, row),
          ),
          _pathHashByteWidth,
        );
        if (_isNearbyOnly(idKey)) {
          // Zero-hop: no repeater carries it, so there is no echo to wait
          // for and nothing to retry. Sent is as far as it goes.
        } else if (observable) {
          _startWaitForRepeatTimer(liveIndex, messageId);
        } else {
          appLogger.info(
            'Echo unobservable for $messageId (repeated packet exceeds the '
            'RX-log frame) — settling as sent',
            tag: 'Connector',
          );
        }
      }
      notifyListeners();
    }());
    return true;
  }

  void _handleOk(Uint8List frame) {
    _dropLostAcks();
    if (_pendingGenericAckQueue.isEmpty) {
      return;
    }

    final pendingAck = _pendingGenericAckQueue.removeAt(0);
    pendingAck.complete(frame);
    if (pendingAck.commandCode == cmdSendChannelData &&
        pendingAck.channelSendQueueId != null) {
      _channelPacketTaken(pendingAck.channelSendQueueId!);
      return;
    }
    if (pendingAck.commandCode != cmdSendChannelTxtMsg ||
        pendingAck.channelSendQueueId == null) {
      return;
    }

    final queueId = pendingAck.channelSendQueueId!;
    _pendingChannelSentQueue.remove(queueId);
    if (_isReactionSendQueueId(queueId)) {
      return;
    }
    _markPendingChannelMessageSentById(queueId);
  }

  /// An ACK came for the standard DM that was the last try of a message
  /// whose MeshTrax tries all went unanswered: their radio answered it, and
  /// their phone still had not. A MeshTrax ACK for any of those tries,
  /// which counts here too, ends that message's record first
  /// ([_meshTraxTried]).
  void _noteStandardLastTryAnswered(int ackHash) {
    final last =
        _meshTraxStandardLastTries.remove(ackHash.toRadixString(16));
    if (last == null || !_meshTraxTried.containsKey(last.message)) return;
    final name = _contacts
            .where((c) => c.publicKeyHex == last.key)
            .firstOrNull
            ?.name ??
        'Their radio';
    _appDebugLogService?.info(
      "$name's radio answered the standard DM, and their phone answered "
      'none of its MeshTrax DMs: their MeshTrax is not running. Standard '
      'DMs to them until their phone sends a MeshTrax DM or ACK',
      tag: 'AckHash',
    );
    _setNotAnswering(last.key, true);
  }

  void _handleSendConfirmed(Uint8List frame) {
    // Frame format from C++:
    // [0] = PUSH_CODE_SEND_CONFIRMED
    // [1-4] = ack_hash (uint32)
    // [5-8] = trip_time_ms (uint32)

    try {
      final reader = BufferReader(frame);
      reader.skipBytes(1); // Skip code
      final ackHash = reader.readUInt32LE();
      final tripTimeMs = reader.readUInt32LE();

      // CLI command ACKs are already filtered in _handleMessageSent, so this should only see real messages

      if (_handleRepeaterCommandAck(ackHash, tripTimeMs)) {
        return;
      }
      for (final t in _myTries.values) {
        if (t.code == ackHash) t.arrived = true;
      }
      _noteStandardLastTryAnswered(ackHash);

      // Handle ACK in retry service
      if (_retryService != null) {
        final heard = _heardAcks[ackHash];
        _retryService!.handleAckReceived(ackHash, tripTimeMs,
            viaPathReply: heard?.pathReply,
            wireAttempt: heard?.attempt,
            exactWire: _meshTraxAckedTry[ackHash]);
      }
    } catch (e) {
      // Nothing is marked delivered: the newest sent DM may be anyone's,
      // and a false "Delivered" is worse than a late one. The ladder goes
      // on, and a real ACK still finds its message.
      appLogger.warn('Error handling send confirmed frame: $e');
    }
  }

  bool _handleRepeaterCommandSent(int ackHash, int timeoutMs) {
    final ackHashHex = ackHashToHex(ackHash);
    final entry = _pendingRepeaterAcks[ackHashHex];
    if (entry == null) return false;

    entry.timeout?.cancel();
    final effectiveTimeoutMs = timeoutMs > 0
        ? timeoutMs
        : calculateTimeout(
            pathLength: entry.pathLength,
            messageBytes: entry.messageBytes,
          );
    entry.timeout = Timer(Duration(milliseconds: effectiveTimeoutMs), () {
      _pendingRepeaterAcks.remove(ackHashHex);
    });
    return true;
  }

  bool _handleRepeaterCommandAck(int ackHash, int tripTimeMs) {
    final ackHashHex = ackHashToHex(ackHash);
    final entry = _pendingRepeaterAcks.remove(ackHashHex);
    if (entry == null) return false;
    entry.timeout?.cancel();
    return true;
  }

  /// Slot [channel.index] is now known to hold [channel]: import any legacy
  /// blobs for its identity, initialize its read watermark, and file the
  /// messages buffered for the slot. No in-memory state — rows and watched
  /// queries carry everything (Phase 3d).
  void _adoptSlotIdentity(Channel channel, {Channel? previous}) {
    // Messages buffered for a slot were received while that slot meant
    // something else. If it has changed hands, they cannot be handed to the
    // new occupant — that is one channel's traffic appearing in another's
    // history, with readable text and the right sender, because the firmware
    // had already decrypted it correctly and only the filing was wrong.
    //
    // Every caller computed `previous` and this method ignored it, so nothing
    // could ever notice. Delete a channel, let another take the freed slot,
    // and the old occupant's backlog landed in the new conversation.
    //
    // They are discarded rather than re-homed: nothing in a slot-keyed buffer
    // records which channel it belonged to, so any other destination would be
    // a guess.
    if (previous != null && previous.idKey != channel.idKey) {
      final orphaned = _pendingUntrackedChannelMessages.remove(channel.index);
      if (orphaned != null && orphaned.isNotEmpty) {
        appLogger.warn(
          'Discarding ${orphaned.length} message(s) buffered for slot '
          '${channel.index}: it now holds ${channel.displayName}, not '
          '${previous.displayName} — they cannot be attributed to either',
          tag: 'Connector',
        );
      }
    }
    unawaited(
      _channelMessageStore
          .migrateLegacyIndexKey(channel.index, channel.idKey)
          .then((_) async {
        await _channelMessageStore.initializeReadMarkIfAbsent(channel.idKey);
        _flushPendingForSlot(channel);
      }),
    );
  }

  /// Keeps the synchronous read-models in step with the database: unread
  /// counts and newest-message-per-channel. DB stays the single writer.
  void _resubscribeChannelUnreadWatch() {
    _channelUnreadSub?.cancel();
    _channelUnreadSub =
        _channelMessageStore.watchUnreadCounts().listen((counts) {
      _channelUnreadByIdKey = counts;
      notifyListeners();
    });
    _channelLatestSub?.cancel();
    _channelLatestSub =
        _channelMessageStore.watchLatestPerChannel().listen((latest) {
      _channelLatestByIdKey = latest;
      notifyListeners();
    });
    _contactUnreadSub?.cancel();
    _contactUnreadSub = _messageStore.watchUnreadCounts().listen((counts) {
      _contactUnreadByKey = counts;
      notifyListeners();
    });
    _contactLatestSub?.cancel();
    _contactLatestSub =
        _messageStore.watchLatestPerContact().listen((latest) {
      _contactLatestByKey = latest;
      notifyListeners();
    });
  }

  /// Newest message for a channel, from the watched query (chats screen
  /// subtitles).
  ChannelMessage? latestChannelMessage(Channel channel) =>
      _channelLatestByIdKey[channel.idKey]?.message;

  /// That newest channel message's shown time, in microseconds — what
  /// conversation tiles sort by, the same order the chat shows.
  int latestChannelSortUs(Channel channel) =>
      _channelLatestByIdKey[channel.idKey]?.sortUs ?? 0;

  /// The newest unread message of a channel, the one its badge counts; null
  /// when nothing in it is unread.
  ChannelMessage? newestUnreadChannelMessage(Channel channel) =>
      _channelLatestByIdKey[channel.idKey]?.unread;

  /// Newest message for a contact, from the watched query.
  Message? latestContactMessage(Contact contact) =>
      _contactLatestByKey[contact.publicKeyHex]?.message;

  /// When that newest DM arrived — the tile sort key.
  int latestContactArrivalUs(Contact contact) =>
      _contactLatestByKey[contact.publicKeyHex]?.arrivalUs ?? 0;

  /// Live stream of a conversation — the UI's ONLY DM read path. A room's
  /// rows come out in [roomPostOrder], every other conversation's in
  /// arrival order. A window that did not change is not passed on (any
  /// chat's write re-runs the query); a room is re-ordered first, since a
  /// login that measures its clock moves posts without changing a row.
  Stream<List<Message>> watchConversation(
    Contact contact, {
    int limit = 200,
  }) {
    final byArrival =
        _messageStore.watchConversation(contact.publicKeyHex, limit: limit);
    if (contact.type != advTypeRoom) {
      return byArrival.distinct(MessageStore.sameMessages);
    }
    return byArrival.map((rows) {
      final login = _lastMeasuredRoomLogins[contact.publicKeyHex];
      final clock = login?.serverClock;
      return roomPostOrder(
        rows,
        skewSecs: clock?.difference(login!.at).inSeconds,
      );
    }).distinct(MessageStore.sameMessages);
  }

  /// How much older than one of our posts a server stamp must be to move
  /// above it while the room's clock is unmeasured: the clock-skew banner's
  /// threshold, inside which a room clock passes for right.
  static const int _roomUnmeasuredSlackSecs = 5 * 60;

  /// A room conversation in the order its posts were made. Arrival order is
  /// wrong here: a room server gives up on a member after three pushes go
  /// unanswered, and starts again only when that member next posts, logs in
  /// or sends it a request. The posts it held back then arrive AFTER our
  /// own post, though they were made before it (field case 2026-10-26: a
  /// 07:32 post sat above the previous evening's 16:30–20:36 posts).
  ///
  /// Posts from others keep their arrival order: the server pushes its
  /// oldest unsent post first. Our own posts keep theirs. A post that
  /// arrived after one of ours goes above it only when the server stamped
  /// it before we sent ours, the stamp read on our clock by [skewSecs] (the
  /// server's clock minus ours, from this session's LOGIN_OK; null when not
  /// measured, which asks for [_roomUnmeasuredSlackSecs] of margin). A stamp
  /// the ingest rewrote as broken never moves a post. Rows keep their
  /// arrival stamps: unread counts and read marks still go by arrival.
  @visibleForTesting
  static List<Message> roomPostOrder(
    List<Message> byArrival, {
    int? skewSecs,
  }) {
    final theirs = <int>[];
    final ours = <int>[];
    for (var i = 0; i < byArrival.length; i++) {
      (byArrival[i].isOutgoing ? ours : theirs).add(i);
    }
    if (theirs.isEmpty || ours.isEmpty) return byArrival;

    final shift = skewSecs ?? 0;
    final slack = skewSecs == null ? _roomUnmeasuredSlackSecs : 0;
    bool goesFirst(int post, int own) {
      if (post < own) return true; // here before we sent ours
      final stamp = _messageWireSecs(byArrival[post]);
      final believed =
          byArrival[post].timestamp.millisecondsSinceEpoch ~/ 1000 == stamp;
      final sentSecs = byArrival[own].timestamp.millisecondsSinceEpoch ~/ 1000;
      return believed && stamp - shift < sentSecs - slack;
    }

    final ordered = <Message>[];
    var i = 0;
    var j = 0;
    while (i < theirs.length && j < ours.length) {
      if (goesFirst(theirs[i], ours[j])) {
        ordered.add(byArrival[theirs[i++]]);
      } else {
        ordered.add(byArrival[ours[j++]]);
      }
    }
    for (; i < theirs.length; i++) {
      ordered.add(byArrival[theirs[i]]);
    }
    for (; j < ours.length; j++) {
      ordered.add(byArrival[ours[j]]);
    }
    return ordered;
  }

  /// One-shot conversation read (export, bench, sorting).
  Future<List<Message>> loadMessagesFor(Contact contact) =>
      _messageStore.loadMessages(contact.publicKeyHex);

  /// The map's pin candidates, by contact key: messages that could carry a
  /// Location or SOS pin, in [loadMessagesFor] order.
  Future<Map<String, List<Message>>> loadPossiblePinMessages(
    Iterable<Contact> contacts,
  ) => _messageStore.loadPossiblePinMessages(
    contacts.map((c) => c.publicKeyHex),
  );

  void _flushPendingForSlot(Channel channel) {
    final pending = _pendingUntrackedChannelMessages.remove(channel.index);
    if (pending == null || pending.isEmpty) return;
    unawaited(() async {
      for (final entry in pending) {
        final message = entry.message;
        final ingested = await _ingestChannelMessage(
          channel.index,
          message,
          fromBacklog: entry.fromBacklog,
          leftover: entry.leftover,
          receivedAt: entry.receivedAt,
        );
        if (ingested.isNew) {
          // Parity with the live path — buffered messages were silent.
          _maybeNotifyChannelMessage(
            message,
            channelName: channel.displayName,
            fromBacklog: entry.fromBacklog,
            repliesToMine: ingested.repliesToMine,
          );
        }
      }
    }());
  }

  Channel? _previousIdentityForSlot(int index) {
    for (final c in _previousChannelsCache) {
      if (c.index == index) return c;
    }
    for (final c in _cachedChannels) {
      if (c.index == index) return c;
    }
    return null;
  }

  void _handleChannelInfo(Uint8List frame) {
    final channel = Channel.fromFrame(frame);
    if (channel == null) return;

    debugPrint(
      '[ChannelSync] Received channel ${channel.index}: ${channel.isEmpty ? "empty" : channel.name}',
    );

    if (channel.isEmpty) {
      // Radio says the slot is empty; anything buffered for it is orphaned.
      _pendingUntrackedChannelMessages.remove(channel.index);
      // Allow a fresh query if the slot is configured later this session.
      _queriedUntrackedChannels.remove(channel.index);
    }

    // Preserve unread count from the cached channel with the SAME IDENTITY —
    // matching by index would hand one channel's unread to whatever channel
    // now occupies its old slot.
    final cachedChannel = _cachedChannels.cast<Channel?>().firstWhere(
      (c) => c?.pskHex == channel.pskHex,
      orElse: () => null,
    );
    if (cachedChannel != null) {
      channel.unreadCount = cachedChannel.unreadCount;
    }

    // If we're syncing and this is the channel we're waiting for
    if (_isSyncingChannels && _channelSyncInFlight) {
      if (channel.index == _nextChannelIndexToRequest) {
        // Expected channel arrived
        _channelSyncTimeout?.cancel();
        _channelSyncInFlight = false;
        _channelSyncRetries = 0; // Reset retry counter on success

        // Only add non-empty channels. removeWhere first: a slot exists once
        // by definition — a duplicate reply must never yield twin entries
        // (field report: '#test' listed twice).
        if (!channel.isEmpty) {
          _channels.removeWhere((c) => c.index == channel.index);
          _channels.add(channel);
          _adoptSlotIdentity(
            channel,
            previous: _previousIdentityForSlot(channel.index),
          );
        }

        // Move to next channel
        _nextChannelIndexToRequest++;
        if (PlatformInfo.isWeb &&
            _activeTransport == MeshCoreTransportType.bluetooth &&
            channel.index == 0 &&
            _pendingInitialContactsSync) {
          _pendingInitialContactsSync = false;
          unawaited(getContacts());
          return;
        }
        unawaited(_requestNextChannel());
        return;
      } else {
        // Received a channel but not the one we're waiting for
        // This can happen if device sends unsolicited updates
        debugPrint(
          '[ChannelSync] Received unexpected channel ${channel.index}, expected $_nextChannelIndexToRequest',
        );
        // Add it anyway but don't advance sync
        if (!channel.isEmpty &&
            !_channels.any((c) => c.index == channel.index)) {
          _channels.add(channel);
          _adoptSlotIdentity(
            channel,
            previous: _previousIdentityForSlot(channel.index),
          );
        }
        return;
      }
    }

    // Not syncing, or received unsolicited update - handle normally
    if (!channel.isEmpty) {
      // Update or add channel
      final existingIndex = _channels.indexWhere(
        (c) => c.index == channel.index,
      );
      Channel? previous;
      if (existingIndex >= 0) {
        previous = _channels[existingIndex];
        // Preserve unread count only when it's the same channel
        if (previous.pskHex == channel.pskHex) {
          channel.unreadCount = previous.unreadCount;
        }
        _channels[existingIndex] = channel;
      } else {
        previous = _previousIdentityForSlot(channel.index);
        _channels.add(channel);
      }
      _adoptSlotIdentity(channel, previous: previous);
    }

    // Only notify if not in loading state
    if (!_isLoadingChannels) {
      _applyChannelOrder();
      notifyListeners();
    }
  }

  void _applyChannelOrder() {
    if (_channelOrder.isEmpty) {
      _channels.sort((a, b) => a.index.compareTo(b.index));
      return;
    }

    final orderIndex = <int, int>{};
    for (int i = 0; i < _channelOrder.length; i++) {
      orderIndex[_channelOrder[i]] = i;
    }

    _channels.sort((a, b) {
      final aPos = orderIndex[a.index];
      final bPos = orderIndex[b.index];
      if (aPos != null && bPos != null) return aPos.compareTo(bPos);
      if (aPos != null) return -1;
      if (bPos != null) return 1;
      return a.index.compareTo(b.index);
    });
  }

  Future<void> setChannelOrder(List<int> order) async {
    _channelOrder = List<int>.from(order);
    _applyChannelOrder();
    notifyListeners();
    await _channelOrderStore.saveChannelOrder(_channelOrder);
  }

  bool _shouldTrackUnreadForContactKey(String contactKeyHex) {
    final contact = _contacts.cast<Contact?>().firstWhere(
      (c) => c?.publicKeyHex == contactKeyHex,
      orElse: () => null,
    );
    if (contact == null) return true;
    return contact.type != advTypeRepeater;
  }

  Channel? _findChannelByIndex(int index) {
    return _channels.cast<Channel?>().firstWhere(
          (c) => c?.index == index,
          orElse: () => null,
        ) ??
        _cachedChannels.cast<Channel?>().firstWhere(
          (c) => c?.index == index,
          orElse: () => null,
        );
  }

  final Set<int> _queriedUntrackedChannels = {};

  void _queryUntrackedChannel(int channelIndex) {
    if (channelIndex < 0 || channelIndex >= _maxChannels) return;
    if (!_queriedUntrackedChannels.add(channelIndex)) return;
    unawaited(sendFrame(buildGetChannelFrame(channelIndex)));
  }



  /// Retry-service callback shim — the contract is synchronous, the ingest
  /// is a database write.
  void _addMessage(String pubKeyHex, Message message) {
    unawaited(_ingestContactMessage(pubKeyHex, message));
    // A DM of theirs: the way to them works, and a message waiting for them
    // goes at once ([MessageRetryService.noteHeardFrom]), after Pathfinder
    // has learned from this one.
    if (!message.isOutgoing) {
      Timer.run(() => _retryService?.noteHeardFrom(pubKeyHex));
    }
  }

  bool _contactUnreadEligible(Message message) =>
      !message.isOutgoing &&
      !message.isCli &&
      _shouldTrackUnreadForContactKey(message.senderKeyHex);

  /// Phase 3d ingest for DMs — the database is the only message state.
  /// Returns whether this frame carried anything NEW: false for a retry of
  /// an already-stored message (a sender that missed our ACK re-sends the
  /// same message) and for repeats of an already-applied reaction. Callers
  /// gate user-facing side effects — notifications — on it.
  Future<bool> _ingestContactMessage(
    String pubKeyHex,
    Message message, {
    bool leftover = false,
  }) async {
    devMessageTap?.call({
      'dm': pubKeyHex,
      'out': message.isOutgoing,
      'text': message.text,
    });
    // Rewrite only BROKEN sender clocks; ordering is arrival-based, so an
    // old-but-plausible time is display truth, not a sorting hazard.
    Message processedMessage = message;
    if (!message.isOutgoing) {
      // DMs keep the lenient window unconditionally: room servers push old
      // messages while LIVE (legitimate), so the channel-side live/backlog
      // split does not transfer. Follow-up: strict clamp for non-room DMs.
      final now = DateTime.now();
      final sane = sanitizeSenderTimestamp(
        message.timestamp,
        now,
        fromBacklog: true,
      );
      if (sane != message.timestamp) {
        processedMessage = message.copyWith(timestamp: sane);
      }
      // Its place is its arrival, under what came before: the line tells a
      // leftover's age. No floor, as above: the 30-day cap decides.
      final claimedAt =
          leftover ? heldClaimToShow(message.timestamp, now) : null;
      if (claimedAt != null) {
        processedMessage = processedMessage.copyWith(claimedAt: claimedAt);
      }
    }

    // Reactions mutate their target row; never a visible message.
    final reactionInfo = Message.parseReaction(processedMessage.text);
    if (reactionInfo != null) {
      // Our own reaction, arriving here only because the retry service files
      // every send it tracks. sendMessage already applied it under OUR name;
      // re-applying would attribute a second reactor — _resolveReactorName
      // returns the CONTACT's name in a 1:1 — and show one tap as a count of
      // two. (The legacy r: format was saved from this by the incoming-only
      // shouldSkip rule, which a strong MeshCore One hash does not need.)
      if (processedMessage.isOutgoing) return false;
      // Keyed by reactor: in a room two members reacting with the same emoji
      // are two reactions, not a duplicate of one.
      final reactorName = _resolveReactorName(pubKeyHex, processedMessage);
      _processedContactReactions.putIfAbsent(pubKeyHex, () => {});
      final reactionIdentifier =
          '${reactionInfo.targetHash}_${reactionInfo.emoji}_$reactorName';
      if (_processedContactReactions[pubKeyHex]!.contains(
        reactionIdentifier,
      )) {
        return false;
      }
      final sw = Stopwatch()..start();
      final rows = await _contactReactionRows(pubKeyHex);
      final applied = await _processContactReaction(
        rows,
        reactionInfo,
        pubKeyHex,
        reactorName,
      );
      appLogger.perf('DM reaction over ${rows.length} rows', sw);
      if (applied || reactionInfo.format == ReactionFormat.open) {
        // Unmatched r: text is unambiguously a reaction — drop it. A
        // MeshCore One-shaped message whose hash matches nothing we hold
        // could be a genuine two-line message, so fall through and show it.
        _remember(_processedContactReactions[pubKeyHex]!, reactionIdentifier);
        notifyListeners();
        return true;
      }
      unawaited(_logParkedContactReaction(
        pubKeyHex,
        processedMessage,
        reactionInfo,
        reactorName,
        rows,
      ));
    }

    if (!processedMessage.isOutgoing &&
        await _isContactRepeat(pubKeyHex, processedMessage)) {
      return false;
    }

    // The unique constraint is the dedup authority; a duplicate id is a
    // no-op (parity with the old recent-scan early return).
    final isNew = await _messageStore.insertIfNew(
      pubKeyHex,
      processedMessage,
      unreadEligible: _contactUnreadEligible(processedMessage),
    );
    if (!isNew) return false;
    // Viewing this conversation: the read watermark rides along.
    if (!_appAway && _activeContactKey == pubKeyHex) {
      unawaited(_messageStore.markRead(pubKeyHex));
    }
    // A stored MeshCore One reaction is a parked orphan (its target wasn't
    // here — yet); anything else might BE the target an orphan waits for.
    if (ReactionHelper.parseMeshCoreOneReaction(processedMessage.text) !=
        null) {
      if (!processedMessage.isOutgoing) {
        await _registerContactOrphan(pubKeyHex, processedMessage);
      }
    } else {
      await _resolveContactOrphansFor(pubKeyHex, processedMessage);
    }
    notifyListeners();
    return true;
  }

  /// Adds [reactorName]'s reaction to its target among [messages], writing
  /// only that row. False when no row matches.
  Future<bool> _processContactReaction(
    List<Message> messages,
    ReactionInfo reactionInfo,
    String contactPubKeyHex,
    String reactorName,
  ) async {
    final contact = _contacts.cast<Contact?>().firstWhere(
      (c) => c?.publicKeyHex == contactPubKeyHex,
      orElse: () => null,
    );
    final isRoomServer = contact?.type == advTypeRoom;
    final isOne = reactionInfo.format == ReactionFormat.one;
    final skew = roomSkewSecs(contact);

    final index = ReactionHelper.findTargetIndex<Message>(
      messages: messages,
      reactionInfo: reactionInfo,
      // Incoming reactions in 1:1: match against outgoing messages only.
      // MeshCore One hashes are strong (40-bit over full text) and its
      // clients may react to any message, so don't restrict those.
      shouldSkip: (msg) => !isOne && isRoomServer != true && !msg.isOutgoing,
      getTimestampSecs: (msg) => msg.timestamp.millisecondsSinceEpoch ~/ 1000,
      getWireTimestampSecs: (msg) =>
          contactWireSecsCandidates(msg, roomSkewSecs: skew),
      getMessageTextVariants: (msg) => mc1TextVariants(msg.text),
      getSenderName: (msg) =>
          _resolveContactSenderName(msg, contact, isRoomServer == true),
      getMessageText: (msg) => msg.text,
    );
    if (index < 0) return false;
    await _addContactReaction(
      contactPubKeyHex,
      messages[index].messageId,
      reactionInfo.emoji,
      reactorName,
    );
    return true;
  }

  /// Merges [reactorName]'s [emoji] into one stored DM or room row.
  Future<void> _addContactReaction(
    String pubKeyHex,
    String messageId,
    String emoji,
    String reactorName,
  ) => _messageStore.updatePayload(pubKeyHex, messageId, (m) {
    final merged = ReactionHelper.mergeReaction(
      m.reactions,
      m.reactionSenders,
      emoji,
      reactorName,
    );
    return merged == null
        ? null
        : m.copyWith(
            reactions: merged.reactions,
            reactionSenders: merged.senders,
          );
  });

  /// The rows a reaction in [pubKeyHex]'s chat searches: a room's recent
  /// arrivals (rooms grow like channels), or a 1:1 chat's whole history
  /// (small, and people react to older DMs).
  Future<List<Message>> _contactReactionRows(String pubKeyHex) =>
      _contacts.any(
        (c) => c.publicKeyHex == pubKeyHex && c.type == advTypeRoom,
      )
      ? _messageStore.loadMessagesArrivedSince(
          pubKeyHex,
          _reactionWindowStart(),
        )
      : _messageStore.loadMessages(pubKeyHex);

  /// The ORIGINAL wire timestamp of a DM in seconds — messageId is built at
  /// construction as `<wire-ms>_<senderKeyHex>_<text.hashCode>`, before the
  /// ingest clamp runs (same recovery as [wireTimestampMs] for channels).
  static int _messageWireSecs(Message message) {
    final id = message.messageId;
    final cut = id.indexOf('_');
    if (cut > 0) {
      final parsed = int.tryParse(id.substring(0, cut));
      if (parsed != null) return parsed ~/ 1000;
    }
    return message.timestamp.millisecondsSinceEpoch ~/ 1000;
  }

  /// Slack either side of a room post's estimated server stamp, in seconds:
  /// the measured skew lags the truth by the login's return trip.
  static const int _roomStampSlackSecs = 5;

  /// Widest stamp span searched for one of our own room posts.
  static const int _roomStampWindowSecs = 120;

  /// A post whose ACK never came may still have reached the server up to
  /// this long after its last attempt went out (about one attempt timeout).
  static const int _roomUndeliveredGraceSecs = 30;

  /// Every wire timestamp a DM row may have carried, for MeshCore One hash
  /// matching. Outgoing DMs get a small forward window: the frame is stamped
  /// after send delays, past the row's construction clock.
  ///
  /// [roomSkewSecs] (non-null for a room contact, see
  /// [MeshCoreConnector.roomSkewSecs]) changes the rule for our OWN posts. A
  /// room server re-stamps a post with its own clock when it arrives and
  /// never pushes it back to the author, so every other member — and every
  /// reaction they send — holds a stamp this phone never saw. It lies
  /// between the moment we built the row and the moment its ACK came back,
  /// shifted by the server's clock skew; try every second of that span.
  /// Incoming room rows carry the server stamp verbatim and need only
  /// themselves.
  static List<int> contactWireSecsCandidates(
    Message msg, {
    int? roomSkewSecs,
  }) {
    final secs = _messageWireSecs(msg);
    if (!msg.isOutgoing) return [secs];
    if (roomSkewSecs == null) return [secs, secs + 1, secs + 2, secs + 3];
    final deliveredMs = msg.deliveredAt?.millisecondsSinceEpoch;
    final sentMs = msg.sentAt?.millisecondsSinceEpoch;
    final lastArrival = deliveredMs != null
        ? deliveredMs ~/ 1000
        : sentMs != null
            ? sentMs ~/ 1000 + _roomUndeliveredGraceSecs
            : secs + 2 * _roomUndeliveredGraceSecs;
    final from = secs + roomSkewSecs - _roomStampSlackSecs;
    var to = lastArrival + roomSkewSecs + _roomStampSlackSecs;
    if (to < secs + roomSkewSecs + _roomStampSlackSecs) {
      to = secs + roomSkewSecs + _roomStampSlackSecs;
    }
    if (to - from > _roomStampWindowSecs) to = from + _roomStampWindowSecs;
    return [for (var s = from; s <= to; s++) s];
  }

  /// Every wire timestamp a channel row may have carried. Outgoing rows try
  /// the recorded send/retry stamps plus the t..t+3 window that covers rows
  /// sent before recording existed (field case: the gap was exactly 2).
  /// Incoming rows also try every stamp harvested from repeats: a sender's
  /// RETRY re-stamps the packet, so a reactor who heard the retry hashes a
  /// timestamp we only know if we heard (and merged) that copy too — the
  /// #mtdebug capture caught exactly this, a reaction 31 s off the stamp of
  /// the first-heard copy.
  static List<int> _channelWireSecsCandidates(ChannelMessage msg) {
    final secs = wireTimestampMs(msg) ~/ 1000;
    if (!msg.isOutgoing) return {secs, ...msg.sentWireSecs}.toList();
    return {
      secs,
      secs + 1,
      secs + 2,
      secs + 3,
      ...msg.sentWireSecs,
    }.toList();
  }

  /// Every text form a MeshCore One reaction to this row could have been
  /// hashed over. MC1 itself hashes the edge-trimmed body, mention kept
  /// ([ChannelMessage.mc1HashText]); the stripped forms tolerate clients
  /// that hash the addressed body. [wireText] covers rows whose display text
  /// was rewritten (replies) — the 2026-08-12 #mtdebug capture showed MC1
  /// hashing the raw reply markup, which no display-text variant can
  /// reproduce.
  static List<String> mc1TextVariants(String text, [String? wireText]) =>
      _mc1TextVariantsNamed(text, wireText).values.toList();

  /// [mc1TextVariants] keyed by the name each form goes by in the parked-
  /// reaction log. A form equal to an earlier one is dropped, so every text
  /// is hashed once.
  static Map<String, String> _mc1TextVariantsNamed(
    String text, [
    String? wireText,
  ]) {
    final out = <String, String>{};
    void add(String name, String value) {
      if (!out.containsValue(value)) out[name] = value;
    }

    add('raw', text);
    add('trimmed', ChannelMessage.mc1HashText(text));
    add('display', ChannelMessage.mc1DisplayText(text));
    add('stripped', ChannelMessage.stripLeadingMentions(text));
    if (wireText != null) {
      add('wire', wireText);
      add('wire-trimmed', ChannelMessage.mc1HashText(wireText));
      add('wire-display', ChannelMessage.mc1DisplayText(wireText));
    }
    return out;
  }

  /// Reaction wire text for a channel message — MeshCore One dialect,
  /// readable on every client. The hash commits to ONE text form — what an
  /// MC1 phone stores: the raw wire text (reply markup and leading mentions
  /// included) trimmed at the edges, see [ChannelMessage.mc1HashText] — and
  /// ONE wire timestamp: the received stamp for incoming rows, the last
  /// transmitted stamp for our own (the retry that actually got through is
  /// what everyone else holds).
  static String channelReactionText(ChannelMessage target, String emoji) {
    final secs = target.isOutgoing && target.sentWireSecs.isNotEmpty
        ? target.sentWireSecs.last
        : wireTimestampMs(target) ~/ 1000;
    final hash = ReactionHelper.fixedHashOf(target.packetHash) ??
        ReactionHelper.computeMeshCoreOneHash(
          ChannelMessage.mc1HashText(target.wireText ?? target.text),
          secs,
        );
    return ReactionHelper.encodeMeshCoreOne(
      emoji,
      hash,
      targetSender: target.senderName,
    );
  }

  /// Reaction wire text for a DM or room message — MeshCore One shape. A
  /// 1:1 DM names no sender: the hash alone identifies the target. A room
  /// has many voices, so the caller passes the target post's author as
  /// [targetSender] and the reaction reads `@[author]👍` on any client,
  /// decoded or not. Receivers match on the hash either way. MC1 stores DM
  /// and room text untouched, so the hash covers the stored text as-is.
  static String contactReactionText(
    Message target,
    String emoji, {
    String? targetSender,
  }) {
    final hash = ReactionHelper.computeMeshCoreOneHash(
      target.text,
      _messageWireSecs(target),
    );
    return ReactionHelper.encodeMeshCoreOne(
      emoji,
      hash,
      targetSender: targetSender,
    );
  }

  /// A clocked LOGIN_OK just measured (or re-measured) this room's skew:
  /// reactions parked against our own posts may now hash into the widened
  /// window. The first call per session scans history anyway; a later login
  /// re-runs the scan against a fresh load.
  Future<void> _rescanRoomOrphans(String pubKeyHex) async {
    final scanned = _contactOrphansScanned.contains(pubKeyHex);
    final orphans = await _contactOrphans(pubKeyHex);
    if (!scanned || orphans.isEmpty) return;
    await _resolveContactOrphansAgainstHistory(
      pubKeyHex,
      await _messageStore.loadMessages(pubKeyHex),
    );
  }

  // ── Why a reaction attached to nothing ─────────────────────────────────
  //
  // A parked MeshCore One reaction is a field puzzle: the hash commits to
  // one text form and one stamp, and either can differ between phones. The
  // exported debug log is all we get from a user's device, so when a
  // reaction lands on nothing, brute-force the nearby rows over a wide stamp
  // window and write down which row and offset WOULD have matched — or
  // everything that was tried. CPU-heavy, rare, off the UI isolate; the
  // ingest never waits on it and nothing acts on the answer.

  static const int _parkedReactionCandidateRows = 20;

  /// The [_parkedReactionCandidateRows] rows nearest the reaction's own
  /// stamp — a target is normally just before its reaction, but a skewed
  /// room clock can put it on either side.
  static List<ReactionCandidate> _parkedReactionCandidates<T>(
    Iterable<T> rows,
    int reactionSecs,
    int Function(T) secsOf,
    ReactionCandidate Function(T) build,
  ) {
    final sorted = rows.toList()
      ..sort(
        (a, b) => (secsOf(a) - reactionSecs)
            .abs()
            .compareTo((secsOf(b) - reactionSecs).abs()),
      );
    return [
      for (final row in sorted.take(_parkedReactionCandidateRows)) build(row),
    ];
  }

  static String _parkedReactionPreview(String text) {
    final flat = text.replaceAll('\n', '⏎');
    return flat.length <= 24 ? flat : '${flat.substring(0, 24)}…';
  }

  Future<void> _logParkedContactReaction(
    String pubKeyHex,
    Message reaction,
    ReactionInfo info,
    String reactorName,
    List<Message> history,
  ) async {
    final contact = _contacts.cast<Contact?>().firstWhere(
      (c) => c?.publicKeyHex == pubKeyHex,
      orElse: () => null,
    );
    final isRoom = contact?.type == advTypeRoom;
    final skew = roomSkewSecs(contact);
    final login = isRoom ? _lastRoomLoginEvents[pubKeyHex] : null;
    final reactionSecs = _messageWireSecs(reaction);
    final candidates = _parkedReactionCandidates<Message>(
      history.where(
        (m) =>
            m.messageId != reaction.messageId &&
            ReactionHelper.parseMeshCoreOneReaction(m.text) == null,
      ),
      reactionSecs,
      _messageWireSecs,
      (m) {
        final secs = _messageWireSecs(m);
        final delivered = m.deliveredAt == null
            ? 'never'
            : '+${m.deliveredAt!.millisecondsSinceEpoch ~/ 1000 - secs} s';
        final own = m.isOutgoing
            ? 'OWN $secs delivered $delivered, attempt ${m.retryCount + 1}'
            : 'IN $secs';
        return ReactionCandidate(
          label: '$own "${_parkedReactionPreview(m.text)}"',
          wireSecs: secs,
          texts: _mc1TextVariantsNamed(m.text),
          triedSecs: contactWireSecsCandidates(m, roomSkewSecs: skew),
        );
      },
    );
    final clockNote = !isRoom
        ? '1:1 DM'
        : login?.serverClock == null
            ? 'room skew unknown (no clocked login this session)'
            : 'room skew $skew s (login at ${login!.at.toIso8601String()})';
    final verdict = await compute(
      ReactionHelper.explainUnmatched,
      ReactionExplainRequest(
        targetHash: info.targetHash,
        candidates: candidates,
      ),
    );
    appLogger.warn(
      'Parked reaction ${info.emoji} by $reactorName in '
      '${contact?.name ?? pubKeyHex}: hash ${info.targetHash}, named target '
      '${info.targetSender ?? '(none)'}, reaction stamp $reactionSecs, '
      '$clockNote. $verdict',
      tag: 'Reactions',
    );
  }

  Future<void> _logParkedChannelReaction(
    Channel channel,
    ChannelMessage reaction,
    ReactionInfo info,
    List<ChannelMessage> history,
  ) async {
    final reactionSecs = wireTimestampMs(reaction) ~/ 1000;
    final candidates = _parkedReactionCandidates<ChannelMessage>(
      history.where(
        (m) =>
            m.messageId != reaction.messageId &&
            ReactionHelper.parseMeshCoreOneReaction(m.text) == null,
      ),
      reactionSecs,
      (m) => wireTimestampMs(m) ~/ 1000,
      (m) {
        final secs = wireTimestampMs(m) ~/ 1000;
        final stamps = m.sentWireSecs.isEmpty
            ? ''
            : ', heard stamps ${m.sentWireSecs.join(',')}';
        return ReactionCandidate(
          label: '${m.isOutgoing ? 'OWN' : 'IN'} $secs ${m.senderName}$stamps '
              '"${_parkedReactionPreview(m.text)}"',
          wireSecs: secs,
          texts: _mc1TextVariantsNamed(m.text, m.wireText),
          triedSecs: _channelWireSecsCandidates(m),
        );
      },
    );
    final verdict = await compute(
      ReactionHelper.explainUnmatched,
      ReactionExplainRequest(
        targetHash: info.targetHash,
        candidates: candidates,
      ),
    );
    appLogger.warn(
      'Parked reaction ${info.emoji} by ${reaction.senderName} in '
      '#${channel.name}: hash ${info.targetHash}, named target '
      '${info.targetSender ?? '(none)'}, reaction stamp $reactionSecs. '
      '$verdict',
      tag: 'Reactions',
    );
  }

  // ── Parked MeshCore One reactions ──────────────────────────────────────
  //
  // A MeshCore One reaction whose target isn't stored yet falls through
  // ingest as an ordinary row (the UI draws it as a compact reaction stub,
  // never the raw hash). Most of these are ordering, not loss: the reaction
  // beat its target out of the radio's backlog queue. So every newly stored
  // message is checked against the parked rows, and on a hash match the
  // reaction lands on its real target and the stub row is deleted.
  //
  // The per-chat lists are rebuilt lazily from the store (one history scan
  // per chat per session), so parked reactions survive restarts for free.
  final Map<String, List<ChannelMessage>> _channelOrphanRows = {};
  final Set<String> _channelOrphansScanned = {};
  final Map<String, List<Message>> _contactOrphanRows = {};
  final Set<String> _contactOrphansScanned = {};

  Future<List<ChannelMessage>> _channelOrphans(String idKey) async {
    if (_channelOrphansScanned.add(idKey)) {
      // SQL prefilters the reaction shape — a huge channel's plain
      // messages are never decoded here.
      final candidates =
          await _channelMessageStore.loadPossibleReactionRows(idKey);
      _channelOrphanRows[idKey] = [
        for (final m in candidates)
          if (!m.isOutgoing &&
              ReactionHelper.parseMeshCoreOneReaction(m.text) != null)
            m,
      ];
      // Retroactive pass: rows this build can parse as reactions but an
      // older build ingested as plain messages (e.g. mention-first MC1
      // reactions from before the dialect landed) never went through
      // ingest-time resolution — their targets are already stored, so the
      // arrival-driven re-match can never fire. Land them now.
      await _resolveChannelOrphansAgainstHistory(idKey);
    }
    return _channelOrphanRows.putIfAbsent(idKey, () => []);
  }

  /// A reaction lands close in time to its target, so the retroactive scan
  /// fetches and hashes only rows inside this window around the orphan's
  /// own wire time — never the full history. (The arrival-driven paths
  /// stay unbounded: they check exactly one new target.)
  static const _retroactiveOrphanWindow = Duration(days: 2);

  /// Lands every parked orphan in [idKey] whose target is already stored
  /// (the arrival-driven [_resolveChannelOrphansFor] only covers targets
  /// stored AFTER their reaction).
  Future<void> _resolveChannelOrphansAgainstHistory(String idKey) async {
    final orphans = _channelOrphanRows[idKey];
    if (orphans == null || orphans.isEmpty) return;
    final windowMs = _retroactiveOrphanWindow.inMilliseconds;
    var landed = false;
    for (final orphan in List.of(orphans)) {
      final info = ReactionHelper.parseMeshCoreOneReaction(orphan.text);
      if (info == null) continue;
      final orphanMs = wireTimestampMs(orphan);
      final nearby = await _channelMessageStore.loadChannelMessagesByWireWindow(
        idKey,
        fromMs: orphanMs - windowMs,
        toMs: orphanMs + windowMs,
      );
      final index = ReactionHelper.findTargetIndex<ChannelMessage>(
        messages: nearby,
        reactionInfo: info,
        shouldSkip: (m) =>
            m.messageId == orphan.messageId ||
            ReactionHelper.parseMeshCoreOneReaction(m.text) != null,
        getTimestampSecs: (m) => m.timestamp.millisecondsSinceEpoch ~/ 1000,
        getWireTimestampSecs: _channelWireSecsCandidates,
        getMessageTextVariants: (m) => mc1TextVariants(m.text, m.wireText),
        // By when it arrived here: the rows above are picked by its wire
        // time, which is its sender's clock and may be days off.
        getFixedHash: (m) => _fixedHashAt(m, orphan.timestamp),
        getSenderName: (m) => m.senderName,
        getMessageText: (m) => m.text,
      );
      if (index < 0) continue;
      final target = nearby[index];
      await _channelMessageStore.updateMessage(idKey, target.messageId, (m) {
        final merged = ReactionHelper.mergeReaction(
          m.reactions,
          m.reactionSenders,
          info.emoji,
          orphan.senderName,
        );
        return merged == null
            ? m
            : m.copyWith(
                reactions: merged.reactions,
                reactionSenders: merged.senders,
              );
      });
      await _channelMessageStore.deleteMessage(idKey, orphan.messageId);
      orphans.remove(orphan);
      landed = true;
      appLogger.info(
        'Retroactively landed parked reaction ${info.emoji} by '
        '${orphan.senderName} on ${target.messageId}',
        tag: 'Connector',
      );
    }
    if (landed) notifyListeners();
  }

  Future<List<Message>> _contactOrphans(String pubKeyHex) async {
    if (_contactOrphansScanned.add(pubKeyHex)) {
      // DM histories are per-contact and orders of magnitude smaller than
      // a busy channel, so the in-memory scan is fine here; the channel
      // side pushes both filters into SQL.
      final history = await _messageStore.loadMessages(pubKeyHex);
      _contactOrphanRows[pubKeyHex] = [
        for (final m in history)
          if (!m.isOutgoing &&
              ReactionHelper.parseMeshCoreOneReaction(m.text) != null)
            m,
      ];
      await _resolveContactOrphansAgainstHistory(pubKeyHex, history);
    }
    return _contactOrphanRows.putIfAbsent(pubKeyHex, () => []);
  }

  /// DM mirror of [_resolveChannelOrphansAgainstHistory].
  Future<void> _resolveContactOrphansAgainstHistory(
    String pubKeyHex,
    List<Message> history,
  ) async {
    final orphans = _contactOrphanRows[pubKeyHex];
    if (orphans == null || orphans.isEmpty) return;
    final contact = _contacts.cast<Contact?>().firstWhere(
      (c) => c?.publicKeyHex == pubKeyHex,
      orElse: () => null,
    );
    final isRoomServer = contact?.type == advTypeRoom;
    final skew = roomSkewSecs(contact);
    final windowSecs = _retroactiveOrphanWindow.inSeconds;
    var landed = false;
    for (final orphan in List.of(orphans)) {
      final info = ReactionHelper.parseMeshCoreOneReaction(orphan.text);
      if (info == null) continue;
      final orphanSecs = _messageWireSecs(orphan);
      final nearby = [
        for (final m in history)
          if ((orphanSecs - _messageWireSecs(m)).abs() <= windowSecs) m,
      ];
      final index = ReactionHelper.findTargetIndex<Message>(
        messages: nearby,
        reactionInfo: info,
        shouldSkip: (m) =>
            m.messageId == orphan.messageId ||
            ReactionHelper.parseMeshCoreOneReaction(m.text) != null,
        getTimestampSecs: (m) => m.timestamp.millisecondsSinceEpoch ~/ 1000,
        getWireTimestampSecs: (m) =>
            contactWireSecsCandidates(m, roomSkewSecs: skew),
        getMessageTextVariants: (m) => mc1TextVariants(m.text),
        getSenderName: (m) => contact == null
            ? null
            : _resolveContactSenderName(m, contact, isRoomServer),
        getMessageText: (m) => m.text,
      );
      if (index < 0) continue;
      final target = nearby[index];
      final reactorName = _resolveReactorName(pubKeyHex, orphan);
      await _messageStore.updateMessage(pubKeyHex, target.messageId, (m) {
        final merged = ReactionHelper.mergeReaction(
          m.reactions,
          m.reactionSenders,
          info.emoji,
          reactorName,
        );
        return merged == null
            ? m
            : m.copyWith(
                reactions: merged.reactions,
                reactionSenders: merged.senders,
              );
      });
      await _messageStore.deleteMessage(pubKeyHex, orphan.messageId);
      orphans.remove(orphan);
      landed = true;
      appLogger.info(
        'Retroactively landed parked DM reaction ${info.emoji} by '
        '$reactorName on ${target.messageId}',
        tag: 'Connector',
      );
    }
    if (landed) notifyListeners();
  }

  Future<void> _registerChannelOrphan(String idKey, ChannelMessage row) async {
    final orphans = await _channelOrphans(idKey);
    if (orphans.any((o) => o.messageId == row.messageId)) return;
    orphans.add(row);
  }

  Future<void> _registerContactOrphan(String pubKeyHex, Message row) async {
    final orphans = await _contactOrphans(pubKeyHex);
    if (orphans.any((o) => o.messageId == row.messageId)) return;
    orphans.add(row);
  }

  /// Every MeshCore One hash [target] could have been reacted to under.
  Set<String> _mc1HashesFor(
    Iterable<String> texts,
    Iterable<int> wireSecs,
  ) =>
      {
        for (final text in texts)
          for (final secs in wireSecs)
            ReactionHelper.computeMeshCoreOneHash(text, secs),
      };

  /// A new message just stored in [idKey]: land any parked reactions that
  /// were waiting for it, then remove their stub rows.
  Future<void> _resolveChannelOrphansFor(
    String idKey,
    ChannelMessage target,
  ) async {
    final orphans = await _channelOrphans(idKey);
    if (orphans.isEmpty) return;
    final hashes = _mc1HashesFor(
      mc1TextVariants(target.text, target.wireText),
      _channelWireSecsCandidates(target),
    );
    var landed = false;
    for (final orphan in List.of(orphans)) {
      final info = ReactionHelper.parseMeshCoreOneReaction(orphan.text);
      if (info == null) continue;
      // A voice note's or a Trex's hash comes round again: a reaction
      // parked further from it than the reaction window was for another.
      final itsOwn = hashes.contains(info.targetHash) ||
          _fixedHashAt(target, orphan.timestamp) == info.targetHash;
      if (!itsOwn) continue;
      await _channelMessageStore.updateMessage(idKey, target.messageId, (m) {
        final merged = ReactionHelper.mergeReaction(
          m.reactions,
          m.reactionSenders,
          info.emoji,
          orphan.senderName,
        );
        return merged == null
            ? m
            : m.copyWith(
                reactions: merged.reactions,
                reactionSenders: merged.senders,
              );
      });
      await _channelMessageStore.deleteMessage(idKey, orphan.messageId);
      orphans.remove(orphan);
      landed = true;
    }
    if (landed) notifyListeners();
  }

  Future<void> _resolveContactOrphansFor(
    String pubKeyHex,
    Message target,
  ) async {
    final orphans = await _contactOrphans(pubKeyHex);
    if (orphans.isEmpty) return;
    final contact = _contacts.cast<Contact?>().firstWhere(
      (c) => c?.publicKeyHex == pubKeyHex,
      orElse: () => null,
    );
    final hashes = _mc1HashesFor(
      mc1TextVariants(target.text),
      contactWireSecsCandidates(target, roomSkewSecs: roomSkewSecs(contact)),
    );
    var landed = false;
    for (final orphan in List.of(orphans)) {
      final info = ReactionHelper.parseMeshCoreOneReaction(orphan.text);
      if (info == null || !hashes.contains(info.targetHash)) continue;
      final reactorName = _resolveReactorName(pubKeyHex, orphan);
      await _messageStore.updateMessage(pubKeyHex, target.messageId, (m) {
        final merged = ReactionHelper.mergeReaction(
          m.reactions,
          m.reactionSenders,
          info.emoji,
          reactorName,
        );
        return merged == null
            ? m
            : m.copyWith(
                reactions: merged.reactions,
                reactionSenders: merged.senders,
              );
      });
      await _messageStore.deleteMessage(pubKeyHex, orphan.messageId);
      orphans.remove(orphan);
      landed = true;
    }
    if (landed) notifyListeners();
  }

  /// Adds our own reaction to its target among [messages], writing only
  /// that row. False when no row matches.
  Future<bool> _processOutgoingContactReaction(
    List<Message> messages,
    ReactionInfo reactionInfo,
    Contact contact,
  ) async {
    final isRoomServer = contact.type == advTypeRoom;
    final isOne = reactionInfo.format == ReactionFormat.one;
    final skew = roomSkewSecs(contact);

    final index = ReactionHelper.findTargetIndex<Message>(
      messages: messages,
      reactionInfo: reactionInfo,
      // Outgoing reactions in 1:1: match against incoming messages. The
      // MeshCore One hash is strong enough to trust against any row.
      shouldSkip: (msg) => !isOne && !isRoomServer && msg.isOutgoing,
      getTimestampSecs: (msg) => msg.timestamp.millisecondsSinceEpoch ~/ 1000,
      getWireTimestampSecs: (msg) =>
          contactWireSecsCandidates(msg, roomSkewSecs: skew),
      getMessageTextVariants: (msg) => mc1TextVariants(msg.text),
      getSenderName: (msg) =>
          _resolveContactSenderName(msg, contact, isRoomServer),
      getMessageText: (msg) => msg.text,
    );
    if (index < 0) return false;
    await _addContactReaction(
      contact.publicKeyHex,
      messages[index].messageId,
      reactionInfo.emoji,
      _selfName ?? 'Me',
    );
    return true;
  }

  /// [rows]: what the send already searched, so it isn't loaded again.
  Future<void> _setReactionStatus(
    String pubKeyHex,
    ReactionInfo reactionInfo,
    MessageStatus status, [
    List<Message>? rows,
  ]) async {
    var messages = rows ?? await _contactReactionRows(pubKeyHex);
    final contact = _contacts.cast<Contact?>().firstWhere(
      (c) => c?.publicKeyHex == pubKeyHex,
      orElse: () => null,
    );
    final isRoomServer = contact?.type == advTypeRoom;
    final skew = roomSkewSecs(contact);
    // The same matcher that applied the reaction finds its status row — the
    // formats hash differently, and re-deriving only one of them here is
    // exactly how MC1 chips would get stuck at "pending" forever.
    int find(List<Message> list) => ReactionHelper.findTargetIndex<Message>(
      messages: list,
      reactionInfo: reactionInfo,
      shouldSkip: (_) => false,
      getTimestampSecs: (msg) => msg.timestamp.millisecondsSinceEpoch ~/ 1000,
      getWireTimestampSecs: (msg) =>
          contactWireSecsCandidates(msg, roomSkewSecs: skew),
      getMessageTextVariants: (msg) => mc1TextVariants(msg.text),
      getSenderName: (msg) =>
          _resolveContactSenderName(msg, contact, isRoomServer == true),
      getMessageText: (msg) => msg.text,
    );
    var index = find(messages);
    if (index < 0 && rows == null && isRoomServer) {
      // Our reaction to an older room post: the send searched it all.
      messages = await _messageStore.loadMessages(pubKeyHex);
      index = find(messages);
    }
    if (index < 0) return;
    await _messageStore.updatePayload(
      pubKeyHex,
      messages[index].messageId,
      (m) => m.copyWith(
        reactionStatuses: {...m.reactionStatuses, reactionInfo.emoji: status},
      ),
    );
  }

  /// Who sent an incoming DM reaction: the contact itself in 1:1, or the room
  /// member the reaction came from when the contact is a room server.
  String _resolveReactorName(String pubKeyHex, Message reaction) {
    final contact = _contacts.cast<Contact?>().firstWhere(
      (c) => c?.publicKeyHex == pubKeyHex,
      orElse: () => null,
    );
    if (contact?.type == advTypeRoom) {
      final authorPrefix = reaction.fourByteRoomContactKey;
      // Our own post pushed back by the room carries our key prefix;
      // attribute it to ourselves so the send-side entry dedups it.
      final selfKey = _selfPublicKey;
      if (selfKey != null && _matchesPrefix(selfKey, authorPrefix)) {
        return _selfName ?? 'Me';
      }
      final member = allContactsUnfiltered.cast<Contact?>().firstWhere(
        (c) => c != null && _matchesPrefix(c.publicKey, authorPrefix),
        orElse: () => null,
      );
      if (member != null) return member.name;
      // Unresolvable author: never fall back to the room's own name — that
      // fabricates a distinct "person" and inflates the count.
      return 'Unknown';
    }
    return contact?.name ?? 'Unknown';
  }

  /// Room post notification, mirroring the channel rules: a mention or
  /// reply-to-me outranks the new-message toggle and the room's mute; an
  /// unplaced reaction never notifies (its "{emoji}@[target]" text would
  /// read as a mention and pierce a mute the user set).
  void _maybeNotifyRoomMessage(Contact room, Message message) {
    final settingsService = _appSettingsService;
    if (settingsService == null) return;
    final settings = settingsService.settings;

    if (ReactionHelper.parseMeshCoreOneReaction(message.text) != null) return;

    // Show the post's author and body, not the raw reply wire text.
    final replyBody =
        ChannelMessage.parseReply(message.text)?.actualMessage ?? message.text;
    final structured = StructuredMessage.parse(replyBody);
    final author = _resolveContactSenderName(message, room, true);
    final sender = author != null && author.isNotEmpty ? author : room.name;
    // Members are told apart by their key, named or not.
    final authorKey = pubKeyToHex(message.fourByteRoomContactKey);
    if (SosMessage.isCancel(replyBody)) {
      _sosAlarmDue(room.publicKeyHex, authorKey, anyName: false, cancel: true);
    }

    // An SOS always alerts, through the room's mute and the switch.
    if (structured is SosMessage) {
      _notificationService.showSosNotification(
        chatKey: room.publicKeyHex,
        senderName: sender,
        where: room.name,
        text: structured.text,
        payload: message.senderKeyHex,
        quiet: !_sosAlarmDue(room.publicKeyHex, authorKey, anyName: false),
      );
      return;
    }
    // A cancel, a test and a weather report never notify.
    if (structured?.notifies == false) return;

    final isMention = settings.notifyOnMention &&
        ChannelMessage.mentionsUser(message.text, _selfName);
    if (!isMention && !settings.notifyOnNewMessage) return;
    if (!isMention && settingsService.isContactMuted(room.publicKeyHex)) {
      return;
    }

    final body = structured?.summary ?? replyBody;
    _notificationService.showMessageNotification(
      contactName: room.name,
      message: author != null && author.isNotEmpty ? '$author: $body' : body,
      contactId: message.senderKeyHex,
      badgeCount: getTotalUnreadCount(),
    );
  }

  String? _resolveContactSenderName(
    Message msg,
    Contact? contact,
    bool isRoomServer,
  ) {
    if (!isRoomServer) return null;
    if (!msg.isOutgoing) {
      // Search discovered contacts too, matching _resolveContactFrom4Bytes.
      final senderContact = allContactsUnfiltered.cast<Contact?>().firstWhere(
        (c) =>
            c != null &&
            _matchesPrefix(c.publicKey, msg.fourByteRoomContactKey),
        orElse: () => null,
      );
      return senderContact?.name;
    }
    return selfName;
  }

  _RawPacket? _parseRawPacket(Uint8List raw) {
    try {
      final reader = BufferReader(raw);
      final header = reader.readByte();
      final routeType = header & _phRouteMask;
      final hasTransport =
          routeType == _routeTransportFlood ||
          routeType == _routeTransportDirect;
      // Two u16 transport codes; the first is the region code.
      final regionCode = hasTransport ? reader.readUInt16LE() : null;
      if (hasTransport) reader.skipBytes(2);
      final pathLenRaw = reader.readByte();
      final pathByteLen = PathHelper.pathLenBytes(pathLenRaw);
      // The radio logs a packet before it checks this, then drops it
      // (firmware Packet::isValidPathLen): 4-byte codes are reserved.
      if (pathLenRaw >> 6 == 3 || pathByteLen > maxPathSize) return null;
      final pathBytes = reader.readBytes(pathByteLen);
      final payload = reader.readBytes(reader.remaining);

      return _RawPacket(
        header: header,
        routeType: routeType,
        payloadType: (header >> _phTypeShift) & _phTypeMask,
        payloadVer: (header >> _phVerShift) & _phVerMask,
        pathLenRaw: pathLenRaw,
        pathBytes: pathBytes,
        payload: payload,
        regionCode: regionCode,
      );
    } catch (e) {
      appLogger.warn('Error parsing raw packet: $e');
      return null;
    }
  }

  int _computeChannelHash(Uint8List psk) {
    final digest = crypto.sha256.convert(psk).bytes;
    return digest[0];
  }

  /// Findings from the last post-sync audit of the radio's slot table.
  List<String> get channelHealthWarnings =>
      List.unmodifiable(_channelHealthWarnings);
  final List<String> _channelHealthWarnings = [];

  /// Audit the freshly synced slot table for states known to cause trouble:
  /// the same PSK keyed in two slots (twin channels sharing one history),
  /// channels whose 1-byte on-air hash collides (their repeat echoes are
  /// indistinguishable until the MAC check), and keyed-but-nameless slots.
  void _runChannelHealthCheck() {
    _channelHealthWarnings.clear();

    final byPsk = <String, List<int>>{};
    final byHash = <int, List<Channel>>{};
    for (final c in _channels) {
      if (c.isEmpty) continue;
      byPsk.putIfAbsent(c.pskHex, () => []).add(c.index);
      byHash.putIfAbsent(_computeChannelHash(c.psk), () => []).add(c);
      if (c.name.trim().isEmpty && !c.isPublicChannel) {
        _channelHealthWarnings.add(_l10n.channelHealth_noName(c.index));
      }
    }

    byPsk.forEach((psk, slots) {
      if (slots.length > 1) {
        _channelHealthWarnings.add(
          _l10n.channelHealth_duplicate(
            slots.join(', '),
            _channels.firstWhere((c) => c.pskHex == psk).displayNameIn(_l10n),
          ),
        );
      }
    });

    byHash.forEach((hash, group) {
      final distinct = {for (final c in group) c.pskHex};
      if (distinct.length > 1) {
        _channelHealthWarnings.add(
          _l10n.channelHealth_sharedHash(
            group.map((c) => c.displayNameIn(_l10n)).join(', '),
          ),
        );
      }
    });

    for (final warning in _channelHealthWarnings) {
      appLogger.warn('Channel health: $warning', tag: 'ChannelHealth');
    }
  }

  /// Firmware-compatible packet hash: SHA256(payloadType + payload) -> first 8 bytes as hex.
  String _computePacketHash(int payloadType, Uint8List payload) {
    final input = Uint8List(1 + payload.length);
    input[0] = payloadType;
    input.setRange(1, input.length, payload);
    final digest = crypto.sha256.convert(input).bytes;
    return digest
        .sublist(0, 8)
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
  }

  /// Content-based dedup hash for sync queue messages (no raw payload available).
  /// Prefixed with 'c:' to avoid collisions with packet hashes.
  String _computeContentHash(
    int channelIdx,
    int timestampSecs,
    String fullText,
  ) {
    final textBytes = utf8.encode(fullText);
    final input = Uint8List(5 + textBytes.length);
    input[0] = channelIdx;
    input[1] = timestampSecs & 0xFF;
    input[2] = (timestampSecs >> 8) & 0xFF;
    input[3] = (timestampSecs >> 16) & 0xFF;
    input[4] = (timestampSecs >> 24) & 0xFF;
    input.setRange(5, 5 + textBytes.length, textBytes);
    final digest = crypto.sha256.convert(input).bytes;
    return 'c:${digest.sublist(0, 8).map((b) => b.toRadixString(16).padLeft(2, '0')).join()}';
  }

  Uint8List? _decryptPayload(Uint8List psk, Uint8List encrypted) {
    if (encrypted.length <= _cipherMacSize) return null;
    final mac = encrypted.sublist(0, _cipherMacSize);
    final cipherText = encrypted.sublist(_cipherMacSize);

    final key32 = Uint8List(32);
    final copyLen = psk.length < 32 ? psk.length : 32;
    key32.setRange(0, copyLen, psk);

    final hmac = crypto.Hmac(crypto.sha256, key32).convert(cipherText).bytes;
    if (hmac[0] != mac[0] || hmac[1] != mac[1]) {
      return null;
    }

    if (cipherText.isEmpty || cipherText.length % 16 != 0) return null;
    final key16 = Uint8List(16);
    final keyLen = psk.length < 16 ? psk.length : 16;
    key16.setRange(0, keyLen, psk);

    final cipher = ECBBlockCipher(AESEngine());
    cipher.init(false, KeyParameter(key16));
    final out = Uint8List(cipherText.length);
    for (var i = 0; i < cipherText.length; i += 16) {
      cipher.processBlock(cipherText, i, out, i);
    }
    return out;
  }

  _ParsedText _splitSenderText(String text) {
    final colonIndex = text.indexOf(':');
    if (colonIndex > 0 && colonIndex < text.length - 1 && colonIndex < 50) {
      final potentialSender = text.substring(0, colonIndex);
      if (RegExp(r'[:\[\]]').hasMatch(potentialSender)) {
        return _ParsedText(senderName: 'Unknown', text: text);
      }
      final offset =
          (colonIndex + 1 < text.length && text[colonIndex + 1] == ' ')
          ? colonIndex + 2
          : colonIndex + 1;
      return _ParsedText(
        senderName: potentialSender,
        text: text.substring(offset),
      );
    }
    return _ParsedText(senderName: 'Unknown', text: text);
  }

  Future<_Ingested> _ingestChannelMessage(
    int channelIndex,
    ChannelMessage message, {
    ChannelMessage? replyTarget,
    Channel? identity,
    bool fromBacklog = false,
    bool leftover = false,
    DateTime? receivedAt,
  }) async {
    devMessageTap?.call({
      'channel': channelIndex,
      'from': message.senderName,
      'out': message.isOutgoing,
      'text': message.text,
    });
    final sw = Stopwatch()..start();
    final ingested = await _ingestChannelMessageInner(
      channelIndex,
      message,
      replyTarget: replyTarget,
      identity: identity,
      fromBacklog: fromBacklog,
      leftover: leftover,
      receivedAt: receivedAt,
    );
    appLogger.perf(
      'channel ingest',
      sw,
      detail: fromBacklog ? 'backlog' : 'live',
    );
    return ingested;
  }

  /// Phase 3d ingest — the database is the only message state. Inserts or
  /// merges a row; watched queries notify every consumer. Says whether the
  /// message was NEW (drives notifications; unread is a watched COUNT), and
  /// whether it replies to a message of mine.
  Future<_Ingested> _ingestChannelMessageInner(
    int channelIndex,
    ChannelMessage message, {
    ChannelMessage? replyTarget,
    Channel? identity,
    bool fromBacklog = false,
    bool leftover = false,
    DateTime? receivedAt,
  }) async {
    // [identity] bypasses the slot lookup for sends queued while the map is
    // unverified: the caller's Channel came from the last settled table, so
    // its idKey is trusted even though its slot index is not.
    final channel = identity ?? _findChannelByIndex(channelIndex);
    if (channel == null) {
      appLogger.warn(
        'Dropping message for unknown slot $channelIndex',
        tag: 'Connector',
      );
      return _notNew;
    }
    final idKey = channel.idKey;

    // Rewrite only BROKEN sender clocks. An old-but-plausible time is display
    // truth, and since #247 it is also where the message stands in the chat.
    ChannelMessage sanitizedMessage = message;
    DateTime? claimedAt;
    if (!message.isOutgoing) {
      // Buffered messages are judged against the moment the radio handed
      // them over, not the (possibly much later) flush time.
      final now = receivedAt ?? DateTime.now();
      final sane = sanitizeSenderTimestamp(
        message.timestamp,
        now,
        fromBacklog: fromBacklog,
        channelFloor: fromBacklog
            ? _drainFloorByIdKey.putIfAbsent(
                idKey,
                () => _channelLatestByIdKey[idKey]?.message.timestamp,
              )
            : null,
      );
      if (sane != message.timestamp) {
        sanitizedMessage = message.copyWith(timestamp: sane);
        final syncStart = _queueSyncStartUs;
        if (leftover && !fromBacklog && syncStart != null) {
          claimedAt = heldClaimToShow(
            message.timestamp,
            now,
            floor: await _channelMessageStore.newestShownTimeArrivedBefore(
              idKey,
              syncStart,
            ),
          );
        }
      }
    }

    // Reactions mutate their target row; never a visible message.
    final reactionInfo = ChannelMessage.parseReaction(sanitizedMessage.text);
    if (reactionInfo != null) {
      // Keyed by reactor: the same emoji from two people is two reactions,
      // while a repeater echo of one person's reaction is still one.
      final reactorName = sanitizedMessage.senderName;
      _processedChannelReactions.putIfAbsent(idKey, () => {});
      final reactionIdentifier =
          '${reactionInfo.targetHash}_${reactionInfo.emoji}_$reactorName';
      if (_processedChannelReactions[idKey]!.contains(reactionIdentifier)) {
        return _notNew;
      }
      // Another copy of one searched for and stored (it matched nothing):
      // merged by its packet hash below, not searched again.
      final copyHash = sanitizedMessage.packetHash;
      final searched = copyHash != null &&
          await _channelMessageStore.findByPacketHash(idKey, copyHash) != null;
      if (!searched) {
        final sw = Stopwatch()..start();
        final rows = await _channelMessageStore.loadChannelMessagesArrivedSince(
          idKey,
          _reactionWindowStart(),
        );
        // As of its own time, not the time it is read: one read from the
        // radio's queue days later still names the note of its day.
        final came = sanitizedMessage.timestamp;
        var applied = await _processReaction(
          idKey,
          rows,
          reactionInfo,
          reactorName,
          at: came,
        );
        // A reaction to an older message (field 2026-11-17: a 🍻 to a post
        // from 86 hours before). It names the target's sender, so that
        // sender's newest messages are searched.
        final named = reactionInfo.targetSender;
        if (!applied && named != null) {
          applied = await _processReaction(
            idKey,
            await _channelMessageStore.loadChannelMessagesFrom(idKey, named),
            reactionInfo,
            reactorName,
            at: came,
          );
        }
        appLogger.perf('channel reaction over ${rows.length} rows', sw);
        if (applied || reactionInfo.format == ReactionFormat.open) {
          // Unmatched r: text is unambiguously a reaction — drop it. A
          // MeshCore One-shaped message whose hash matches nothing we hold
          // could be a genuine two-line message, so fall through and show it.
          _remember(_processedChannelReactions[idKey]!, reactionIdentifier);
          notifyListeners();
          return _notNew;
        }
        if (!sanitizedMessage.isOutgoing) {
          unawaited(_logParkedChannelReaction(
            channel,
            sanitizedMessage,
            reactionInfo,
            rows,
          ));
        }
      }
    }

    // A repeater's copy of a message this app sent arrives as anyone else's
    // would: not outgoing, no sender key. Matched by the send itself, it
    // merges into the row it was sent from. Left to the guess by text and
    // name below, a copy whose text differs from the row's (a reply sent as
    // a bare mention) was stored as a second message and counted unread
    // (Martin, 2026-11-07).
    if (!sanitizedMessage.isOutgoing) {
      final ownId = _ownChannelSendRow(
        channelIndex,
        wireTimestampMs(sanitizedMessage) ~/ 1000,
        sanitizedMessage.text,
      );
      if (ownId != null) {
        final own = await _channelMessageStore.findByMessageId(idKey, ownId);
        if (own != null) {
          await _mergeChannelRepeat(idKey, own, sanitizedMessage);
        }
        return _notNew;
      }
    }

    // Repeat/echo by packet hash: one targeted row update via the index. A
    // received photo's ends with the hash of what it holds, and names the
    // photo but for when this phone filed it: the same photo filed again,
    // its rest asked for after the app forgot it, is a copy of its row
    // however much later (field, 2026-12-31: the next morning it was a
    // second message).
    final incomingHash = sanitizedMessage.packetHash;
    final receivedPhoto =
        !sanitizedMessage.isOutgoing &&
        ReactionHelper.photoHashOf(incomingHash) != null;
    if (incomingHash != null) {
      var existing = await _channelMessageStore.findByPacketHash(
        idKey,
        incomingHash,
      );
      if (existing == null && receivedPhoto) {
        existing = await _channelMessageStore.findSamePhoto(
          idKey,
          incomingHash,
        );
      }
      if (existing != null) {
        await _mergeChannelRepeat(idKey, existing, sanitizedMessage);
        return _notNew;
      }
    }

    // Resolve reply metadata. On the wire a reply is
    // "@[Name]\n><snippet>..\n<text>" (see ChannelMessage.parseReply, which
    // also reads the older "re:" dialect) — human-readable on other apps.
    final replyInfo = ChannelMessage.parseReply(sanitizedMessage.text);
    ChannelMessage processedMessage = sanitizedMessage;
    var repliesToMine = false;

    if (replyTarget != null) {
      // Our own outgoing reply — we know the exact message being replied to,
      // so quote it precisely regardless of the snippet.
      final displayText =
          replyInfo?.actualMessage ??
          _stripLeadingMention(sanitizedMessage.text, replyTarget.senderName);
      processedMessage = _withReplyMetadata(
        sanitizedMessage,
        text: displayText,
        replyToMessageId: replyTarget.messageId,
        replyToSenderName: replyTarget.senderName,
        replyToText: replyTarget.text,
      );
    } else if (replyInfo != null) {
      // Incoming reply — locate the quoted message by sender + snippet prefix,
      // among recent arrivals, else in the whole channel the way a tap on
      // the quote does: an original from days ago is linked too. If we don't
      // have it, still show a quote bubble using the snippet text.
      final unlinked = _withReplyMetadata(
        sanitizedMessage,
        text: replyInfo.actualMessage,
        replyToSenderName: replyInfo.mentionedNode,
        replyToText: replyInfo.snippet,
      );
      final originalMessage = _findMessageBySenderAndSnippet(
            await _channelMessageStore.loadChannelMessagesArrivedSince(
              idKey,
              _reactionWindowStart(),
            ),
            replyInfo.mentionedNode,
            replyInfo.snippet,
          ) ??
          (await _channelMessageStore.findReplyTarget(idKey, unlinked))
              ?.message;
      // Mine even when it names me otherwise, as after a rename.
      repliesToMine = originalMessage != null &&
          (originalMessage.isOutgoing || _isFromSelf(originalMessage));
      processedMessage = originalMessage == null
          ? unlinked
          : _withReplyMetadata(
              sanitizedMessage,
              text: replyInfo.actualMessage,
              replyToMessageId: originalMessage.messageId,
              replyToSenderName: originalMessage.senderName,
              replyToText: originalMessage.text,
            );
    }

    if (claimedAt != null) {
      processedMessage = processedMessage.copyWith(claimedAt: claimedAt);
    }

    // An SOS its sender keeps repeating is one card that updates in place.
    // Its copies are told apart there, by wire time: the guess by text
    // below would fold a new SOS, sent soon after a cancel with the same
    // words, into the cancelled card, and a second "SOS cancelled" into the
    // first, leaving the new card open. A copy of the very same message
    // still lands on it, by its id below. One under my own name may still
    // be my own, echoed after its send was forgotten, which the guess finds.
    final incomingSos = !processedMessage.isOutgoing &&
        StructuredMessage.parse(processedMessage.text) is SosMessage;
    if (incomingSos && await _mergeSosRepeat(channel, processedMessage)) {
      return _notNew;
    }
    final sosTraffic = incomingSos ||
        (!processedMessage.isOutgoing &&
            SosMessage.isCancel(processedMessage.text));

    // Heuristic echo match (no packet hash on our original, second-truncated
    // ids on the wire): compare against the newest rows exactly like the old
    // in-memory pass did — else our own send comes back as a new message.
    // A send of mine is never a copy: the same text sent again is a new
    // message with its own ticks and retries. Counted as a repeat, it showed
    // the first send ✓✓ with no repeater heard (Martin, 2026-11-25). Nor is
    // a received photo, matched by what it holds above: another photo under
    // the same id is a row of its own, though its text is the same.
    if (!processedMessage.isOutgoing &&
        !receivedPhoto &&
        (!sosTraffic || processedMessage.senderName == _selfName)) {
      final recent = await _channelMessageStore
          .watchChannelMessages(idKey, limit: 80)
          .first;
      for (final existing in recent.reversed) {
        if (_isChannelRepeat(existing, processedMessage)) {
          await _mergeChannelRepeat(idKey, existing, processedMessage);
          return _notNew;
        }
      }
    }

    final unreadEligible = !processedMessage.isOutgoing &&
        !_isFromSelf(processedMessage) &&
        !(_appSettingsService?.isSenderBlocked(processedMessage.senderName) ??
            false);
    final isNew = await _channelMessageStore.insertIfNew(
      idKey,
      processedMessage,
      unreadEligible: unreadEligible,
    );
    if (!isNew) {
      // Same content-derived id: an echo whose packet hash we didn't know.
      final existing = await _channelMessageStore.findByMessageId(
        idKey,
        processedMessage.messageId,
      );
      if (existing != null) {
        await _mergeChannelRepeat(idKey, existing, processedMessage);
      }
      return _notNew;
    }
    // Viewing this channel: the read watermark rides along so the message
    // never accrues as unread (parity with the old active-channel rule).
    if (!_appAway &&
        _activeChannelIndex != null &&
        _findChannelByIndex(_activeChannelIndex!)?.idKey == idKey) {
      unawaited(_channelMessageStore.markRead(idKey));
    }
    // A stored MeshCore One reaction is a parked orphan (its target wasn't
    // here — yet); anything else might BE the target an orphan waits for.
    if (ReactionHelper.parseMeshCoreOneReaction(processedMessage.text) !=
        null) {
      if (!processedMessage.isOutgoing) {
        await _registerChannelOrphan(idKey, processedMessage);
      }
    } else {
      await _resolveChannelOrphansFor(idKey, processedMessage);
    }
    if (!processedMessage.isOutgoing &&
        SosMessage.isCancel(processedMessage.text)) {
      await _closeSosCards(
        channel,
        processedMessage,
        arrived: receivedAt ?? DateTime.now(),
      );
    }
    notifyListeners();
    return (isNew: true, repliesToMine: repliesToMine);
  }

  /// How long an SOS card waits for its sender's next repeat (every 2 or 5
  /// minutes). One heard after a longer silence is a new SOS, with a card
  /// of its own at the bottom of the chat.
  static const _sosMergeWindow = Duration(minutes: 30);

  /// The newest SOS from [sender] among [rows], by the time it shows.
  static ChannelMessage? _newestSosFrom(
    List<ChannelMessage> rows,
    String sender,
  ) {
    ChannelMessage? newest;
    for (final m in rows) {
      if (m.isOutgoing || m.senderName != sender) continue;
      if (StructuredMessage.parse(m.text) is! SosMessage) continue;
      if (newest == null || !m.timestamp.isBefore(newest.timestamp)) {
        newest = m;
      }
    }
    return newest;
  }

  /// What [incoming], an SOS from [card]'s sender, is to that card. By the
  /// sender's own clock, which is the same clock for all of its messages:
  /// the times the chat shows are re-stamped where a clock looks broken,
  /// one message and not the next, and so cannot order them.
  @visibleForTesting
  static SosCopy sosCopyOf(ChannelMessage card, ChannelMessage incoming) {
    final secs = wireTimestampMs(incoming) ~/ 1000;
    final first = wireTimestampMs(card) ~/ 1000;
    if (secs == first || card.sentWireSecs.contains(secs)) {
      return SosCopy.relayed;
    }
    // The card closed when a cancel arrived, so this arrived after it: not
    // a copy of one held, it is a new SOS that alerts, whatever its time.
    if (card.sosCancelledAt != null) return SosCopy.apart;
    final window = _sosMergeWindow.inSeconds;
    if (secs < first - window) return SosCopy.apart;
    final latest = card.sentWireSecs.fold(first, math.max);
    if (secs - latest > window) return SosCopy.apart;
    return secs > latest ? SosCopy.newer : SosCopy.older;
  }

  /// [incoming] repeats the SOS its sender has open here: the card takes
  /// its text (the latest position) and time, and stays where it stands in
  /// the chat. A relayed copy of one already held counts as heard; an older
  /// repeat arriving late changes nothing shown. False for anything else,
  /// which is stored as usual: a first SOS, or one after a cancel or a long
  /// silence.
  Future<bool> _mergeSosRepeat(Channel channel, ChannelMessage incoming) async {
    final idKey = channel.idKey;
    final rows = await _channelMessageStore.loadChannelMessagesArrivedSince(
      idKey,
      _reactionWindowStart(),
    );
    final card = _newestSosFrom(rows, incoming.senderName);
    if (card == null) return false;
    final kind = sosCopyOf(card, incoming);
    if (kind == SosCopy.apart) return false;
    if (kind == SosCopy.relayed) {
      await _mergeChannelRepeat(idKey, card, incoming);
      return true;
    }
    final secs = wireTimestampMs(incoming) ~/ 1000;
    final newer = kind == SosCopy.newer;
    await _channelMessageStore.updatePayload(
      idKey,
      card.messageId,
      (m) => m.copyWith(
        text: newer ? incoming.text : null,
        sosUpdatedAt: newer ? incoming.timestamp : null,
        heardDirect: m.heardDirect || incoming.heardDirect,
        sentWireSecs: m.sentWireSecs.contains(secs)
            ? null
            : [...m.sentWireSecs, secs],
      ),
    );
    notifyListeners();
    if (newer) {
      final sos = StructuredMessage.parse(incoming.text) as SosMessage;
      _maybeNotifySosUpdate(channel, card, rows, text: sos.text);
    }
    return true;
  }

  /// How far ahead of its arrival an SOS or a cancel counts: the minute
  /// [sanitizeSenderTimestamp] grants any sender's clock.
  static const _sosClockAhead = Duration(minutes: 1);

  /// The time [m] counts at: its sender's stamp, but no more than a minute
  /// after its arrival. [arrived] defaults to its shown time, which is its
  /// arrival wherever the stamp ran further ahead.
  static int _sosCountedSecs(ChannelMessage m, {DateTime? arrived}) =>
      math.min(
        wireTimestampMs(m),
        (arrived ?? m.timestamp).add(_sosClockAhead).millisecondsSinceEpoch,
      ) ~/
      1000;

  /// The open SOS cards of [cancel]'s sender among [rows] (in arrival
  /// order) that it closes: those that arrived before it and count at or
  /// before it, [cancel] having arrived at [arrived].
  @visibleForTesting
  static List<ChannelMessage> sosCardsClosedBy(
    List<ChannelMessage> rows,
    ChannelMessage cancel, {
    required DateTime arrived,
  }) {
    final cancelSecs = _sosCountedSecs(cancel, arrived: arrived);
    final at = rows.indexWhere((m) => m.messageId == cancel.messageId);
    return [
      for (final m in at < 0 ? rows : rows.take(at))
        if (!m.isOutgoing &&
            m.senderName == cancel.senderName &&
            m.sosCancelledAt == null &&
            _sosCountedSecs(m) <= cancelSecs &&
            StructuredMessage.parse(m.text) is SosMessage)
          m,
    ];
  }

  /// [cancel] ("SOS cancelled"), heard at [arrived], closes the SOS cards of
  /// its sender here that [sosCardsClosedBy] names, as of the cancel's time.
  Future<void> _closeSosCards(
    Channel channel,
    ChannelMessage cancel, {
    required DateTime arrived,
  }) async {
    final aheadSecs =
        (wireTimestampMs(cancel) - arrived.millisecondsSinceEpoch) ~/ 1000;
    if (aheadSecs > _sosClockAhead.inSeconds) {
      appLogger.info(
        'SOS cancel from ${cancel.senderName}: its time is $aheadSecs s '
        'ahead of its arrival, so it counts a minute after its arrival',
        tag: 'Connector',
      );
    }
    _sosAlarmDue(
      channel.idKey,
      cancel.senderName,
      anyName: !channel.isPrivate,
      cancel: true,
    );
    final rows = await _channelMessageStore.loadChannelMessagesArrivedSince(
      channel.idKey,
      _reactionWindowStart(),
    );
    for (final m in sosCardsClosedBy(rows, cancel, arrived: arrived)) {
      final sos = StructuredMessage.parse(m.text) as SosMessage;
      await _channelMessageStore.updatePayload(
        channel.idKey,
        m.messageId,
        (row) => row.sosCancelledAt != null
            ? null
            : row.copyWith(sosCancelledAt: cancel.timestamp),
      );
      _maybeNotifySosUpdate(channel, m, rows, text: sos.text, cancelled: true);
    }
  }

  /// Repeat/echo bookkeeping: merge paths, bump the repeat count, flip our
  /// own echoed sends to delivered — one targeted row update.
  Future<void> _mergeChannelRepeat(
    String idKey,
    ChannelMessage existing,
    ChannelMessage incoming,
  ) async {
    // A repeat can be the sender's re-stamped RETRY: harvest its wire
    // timestamp so reaction hashes computed against THAT copy still match
    // this row (#mtdebug capture: a reaction 31 s off the first-heard stamp).
    final incomingSecs = wireTimestampMs(incoming) ~/ 1000;
    await _channelMessageStore.updateMessage(
      idKey,
      existing.messageId,
      (m) => _withHeardPaths(
        m,
        incoming.pathVariants,
        incoming.pathHashSize,
        hops: incoming.pathBytes.isEmpty ? incoming.pathLength : null,
      ).copyWith(
        repeatCount: m.repeatCount + 1,
        // Latch, never clear: any zero-hop copy means they were in range,
        // even though the display path adopts the longest observed route.
        heardDirect: m.heardDirect || incoming.heardDirect,
        packetHash: m.packetHash ?? incoming.packetHash,
        regionCode: m.regionCode ?? incoming.regionCode,
        region: m.region ?? incoming.region,
        status: m.isOutgoing ? ChannelMessageStatus.delivered : m.status,
        sentWireSecs: m.sentWireSecs.contains(incomingSecs)
            ? m.sentWireSecs
            : [...m.sentWireSecs, incomingSecs],
      ),
    );
    _pendingChannelSentQueue.remove(existing.messageId);
    if (existing.isOutgoing && incoming.packetHash != null) {
      onOwnChannelEcho?.call(existing.messageId, incoming.packetHash!);
    }
    // A repeater's copy of my own channel message: it hears this radio.
    if (existing.isOutgoing) noteRepeaterHeardThisRadio();
    if (existing.isOutgoing &&
        _waitForSecondRepeater(
          existing.messageId,
          incoming.pathBytes,
          incoming.pathHashSize,
        )) {
      appLogger.info(
        'Matched repeat for ${existing.messageId}, waiting for a second '
        'repeater',
        tag: 'Connector',
      );
    } else {
      appLogger.info(
        'Matched repeat for ${existing.messageId}, cancelling timer',
        tag: 'Connector',
      );
      _channelRepeatTimers[existing.messageId]?.cancel();
      _channelRepeatTimers.remove(existing.messageId);
      _repeatersHeard.remove(existing.messageId);
    }
    _channelMessageTimers[existing.messageId]?.cancel();
    _channelMessageTimers.remove(existing.messageId);
    // A retry with a new stamp can be what a parked reaction was hashed
    // against: one stored before it came lands now.
    if (!_channelWireSecsCandidates(existing).contains(incomingSecs) &&
        ReactionHelper.parseMeshCoreOneReaction(existing.text) == null) {
      final merged = await _channelMessageStore.findByMessageId(
        idKey,
        existing.messageId,
      );
      if (merged != null) await _resolveChannelOrphansFor(idKey, merged);
    }
    notifyListeners();
  }

  /// Finds the most recent message from [mentionedNode] whose text starts with
  /// [snippet] (both flattened/lower-cased). Includes our own messages so a
  /// reply to something we sent still links.
  ChannelMessage? _findMessageBySenderAndSnippet(
    List<ChannelMessage> messages,
    String mentionedNode,
    String snippet,
  ) {
    for (int i = messages.length - 1; i >= 0; i--) {
      final m = messages[i];
      if (m.senderName != mentionedNode) continue;
      if (ChannelMessage.snippetMatches(m.text, snippet, wireText: m.wireText)) {
        return m;
      }
    }
    return null;
  }

  String _stripLeadingMention(String text, String name) {
    // Tolerate either a space or a newline after the mention, since replies
    // fall back to "@[Name]\n<text>" for cleaner rendering on other apps.
    for (final sep in const [' ', '\n']) {
      final prefix = '@[$name]$sep';
      if (text.startsWith(prefix)) return text.substring(prefix.length);
    }
    return text;
  }

  /// Returns a copy of [base] with a new [text] and reply metadata attached.
  /// [base]'s original text is kept as [ChannelMessage.wireText]: MeshCore
  /// One hashes reactions over the raw on-air reply markup, so the row must
  /// remember what actually flew even though it displays only the body.
  ChannelMessage _withReplyMetadata(
    ChannelMessage base, {
    required String text,
    String? replyToMessageId,
    required String replyToSenderName,
    required String replyToText,
  }) {
    return ChannelMessage(
      senderKey: base.senderKey,
      senderName: base.senderName,
      text: text,
      wireText: base.text == text ? null : base.text,
      timestamp: base.timestamp,
      isOutgoing: base.isOutgoing,
      status: base.status,
      repeats: base.repeats,
      repeatCount: base.repeatCount,
      sendRetryCount: base.sendRetryCount,
      sentWireSecs: base.sentWireSecs,
      pathLength: base.pathLength,
      pathBytes: base.pathBytes,
      pathHashSize: base.pathHashSize,
      pathVariants: base.pathVariants,
      channelIndex: base.channelIndex,
      messageId: base.messageId,
      packetHash: base.packetHash,
      reactions: base.reactions,
      reactionSenders: base.reactionSenders,
      replyToMessageId: replyToMessageId,
      replyToSenderName: replyToSenderName,
      replyToText: replyToText,
      regionCode: base.regionCode,
      region: base.region,
    );
  }

  /// Which region [code] stands for, among the names the app knows: its
  /// own regions, the radio's default, and those nearby repeaters named.
  /// The code depends on the packet, so each name is tried in turn.
  String? _regionNamed(int code, int payloadType, Uint8List payload) {
    final names = <String>{
      ...?regionService?.regions,
      ?_radioDefaultRegion,
      ...?regionService?.heardFromRepeaters,
    };
    for (final name in names) {
      final key = _regionKeys.putIfAbsent(name, () => RegionHelper.keyFor(name));
      if (RegionHelper.transportCode(key, payloadType, payload) == code) {
        return name;
      }
    }
    return null;
  }

  final Map<String, Uint8List> _regionKeys = {};

  /// How far back a reaction or reply looks for its target in a channel or
  /// room, by when rows arrived HERE, so a sender's wrong clock cannot hide
  /// them. An older target is treated as unknown: the reaction parks.
  static const _reactionWindow = Duration(hours: 48);

  static DateTime _reactionWindowStart() =>
      DateTime.now().subtract(_reactionWindow);

  /// The hash [msg] is reacted to under whatever its time, for a reaction
  /// that came at [at]: its stored time, which is when it arrived here
  /// whatever its sender's clock says. A photo's names it for good. A voice
  /// note's or a Trex's comes round again ([ReactionHelper.transferHashOf]),
  /// so it counts only for a row filed within the reaction window of the
  /// reaction, before or after: one further away with the same sender and
  /// id is another transfer.
  static String? _fixedHashAt(ChannelMessage msg, DateTime at) =>
      ReactionHelper.photoHashOf(msg.packetHash) ??
      (at.difference(msg.timestamp).abs() > _reactionWindow
          ? null
          : ReactionHelper.transferHashOf(msg.packetHash));

  /// Index of the channel row [info] reacts to, or -1. [at]: when the
  /// reaction came, now unless given. [anyAge]: the reaction is my own, to a
  /// row I tapped, which may be older than the window.
  @visibleForTesting
  static int channelReactionTargetIndex(
    List<ChannelMessage> rows,
    ReactionInfo info, {
    DateTime? at,
    bool anyAge = false,
  }) => ReactionHelper.findTargetIndex<ChannelMessage>(
    messages: rows,
    reactionInfo: info,
    shouldSkip: (_) => false,
    getTimestampSecs: (msg) => msg.timestamp.millisecondsSinceEpoch ~/ 1000,
    getWireTimestampSecs: _channelWireSecsCandidates,
    getMessageTextVariants: (msg) => mc1TextVariants(msg.text, msg.wireText),
    getFixedHash: (msg) => anyAge
        ? ReactionHelper.fixedHashOf(msg.packetHash)
        : _fixedHashAt(msg, at ?? DateTime.now()),
    getSenderName: (msg) => msg.senderName,
    getMessageText: (msg) => msg.text,
  );

  /// Adds [reactorName]'s reaction to its target among [rows], writing only
  /// that row. False when no row matches. [at] and [anyAge] as for
  /// [channelReactionTargetIndex].
  Future<bool> _processReaction(
    String idKey,
    List<ChannelMessage> rows,
    ReactionInfo reactionInfo,
    String reactorName, {
    DateTime? at,
    bool anyAge = false,
  }) async {
    final index = channelReactionTargetIndex(
      rows,
      reactionInfo,
      at: at,
      anyAge: anyAge,
    );
    if (index < 0) return false;
    await _channelMessageStore.updatePayload(idKey, rows[index].messageId, (
      m,
    ) {
      final merged = ReactionHelper.mergeReaction(
        m.reactions,
        m.reactionSenders,
        reactionInfo.emoji,
        reactorName,
      );
      return merged == null
          ? null
          : m.copyWith(
              reactions: merged.reactions,
              reactionSenders: merged.senders,
            );
    });
    return true;
  }

  /// Display timestamps come from the sender's clock; ORDER comes from
  /// arrival (receivedAtUs). How much of the past to believe is causality,
  /// not a tunable:
  ///
  ///  - LIVE: the packet was heard over RF seconds ago; mesh propagation is
  ///    bounded by ~1 minute (not enough hops for more), so a claim beyond
  ///    ~2 minutes past (propagation + the same 1-minute skew we grant the
  ///    future direction) is a broken sender clock — never a real date.
  ///  - BACKLOG (this connection's first queue drain): the radio heard
  ///    these while we were away, so days-old claims are real — but the
  ///    radio heard every one of them AFTER the channel's newest stored
  ///    message ([channelFloor], the reference the user sees at the bottom
  ///    of the chat before sync). Claims from before the floor (minus a
  ///    small cross-sender skew slack) are broken clocks. A week away
  ///    keeps its real spread of days; 1970 RTCs and July-in-August do not
  ///    survive. Channels with no history fall back to a 30-day cap.
  ///
  /// Broken claims are rewritten to [now] — the only moment we can attest.
  @visibleForTesting
  static DateTime sanitizeSenderTimestamp(
    DateTime timestamp,
    DateTime now, {
    required bool fromBacklog,
    DateTime? channelFloor,
  }) {
    if (timestamp.isAfter(now.add(const Duration(minutes: 1)))) return now;

    final DateTime oldestBelievable;
    if (fromBacklog) {
      // When the channel has history the floor IS the rule — even a
      // months-old floor governs (companion off for six weeks: claims after
      // the floor are real). The 30-day cap only bounds channels with no
      // stored history to compare against.
      oldestBelievable = channelFloor != null
          ? channelFloor.subtract(const Duration(minutes: 10))
          : now.subtract(const Duration(days: 30));
    } else {
      oldestBelievable = now.subtract(const Duration(minutes: 2));
    }
    return timestamp.isBefore(oldestBelievable) ? now : timestamp;
  }

  /// The claimed send time a message read after a drain gave up shows as
  /// "sent 14:00 by its clock", or null.
  ///
  /// The radio held such a message past the give-up, so its old claim may
  /// be real, but it is read as LIVE and stands where it arrives: a channel
  /// shows it at [now], a DM at its arrival. Its place and time stay so; only
  /// the line is added. Fresh claims need no line, and a claim the BACKLOG
  /// rule would not believe ([floor] minus 10 minutes, the 30-day cap
  /// without one, more than a minute ahead) gets none.
  @visibleForTesting
  static DateTime? heldClaimToShow(
    DateTime claim,
    DateTime now, {
    DateTime? floor,
  }) {
    if (sanitizeSenderTimestamp(claim, now, fromBacklog: false) == claim) {
      return null;
    }
    final believed = sanitizeSenderTimestamp(
      claim,
      now,
      fromBacklog: true,
      channelFloor: floor,
    );
    return believed == claim ? claim : null;
  }

  /// The ORIGINAL wire timestamp of a message, in ms — even after the ingest
  /// clamp has rewritten the stored [ChannelMessage.timestamp].
  ///
  /// messageId is built at construction as
  /// `<wire-ms>_<senderName.hashCode>_<text.hashCode>`, before the clamp
  /// runs, and copyWith preserves it. So the id's leading field IS the wire
  /// time, recoverable for every stored row with no schema change.
  @visibleForTesting
  static int wireTimestampMs(ChannelMessage message) {
    final id = message.messageId;
    final cut = id.indexOf('_');
    if (cut > 0) {
      final parsed = int.tryParse(id.substring(0, cut));
      if (parsed != null && parsed > 0) return parsed;
    }
    return message.timestamp.millisecondsSinceEpoch;
  }

  bool _isChannelRepeat(ChannelMessage existing, ChannelMessage incoming) {
    if (existing.text != incoming.text) return false;

    // Compare WIRE times, never stored ones. The ingest clamp rewrites any
    // timestamp older than ten minutes to "now", so a retransmitted copy
    // drained from a radio's offline queue hours later carried a stored time
    // hours away from its original — the 5-minute window could not see them
    // as the same message, and the copy filed as a duplicate. That was the
    // field report: switch companions for a day, come home, messages double.
    final diffMs =
        (wireTimestampMs(existing) - wireTimestampMs(incoming)).abs();
    // Allow up to 5 minutes difference to account for resent messages
    if (diffMs > _repeatWindowMs) {
      appLogger.info('Repeat rejected for time diff: $diffMs ms', tag: 'Connector');
      return false;
    }

    if (existing.senderName == incoming.senderName) {
      appLogger.info('Repeat matched exactly on sender: ${existing.senderName}', tag: 'Connector');
      return true;
    }

    // A copy under my name of a send stored under another. Someone else's
    // same text is their own message: matched here, it vanished into mine
    // as a repeat and showed mine ✓✓.
    if (existing.isOutgoing && !incoming.isOutgoing) {
      final selfName = _selfName ?? 'Me';
      if (incoming.senderName == selfName) {
        appLogger.info('Repeat matched on selfName: $selfName', tag: 'Connector');
        return true;
      }
    }

    return false;
  }

  /// How far apart in wire time two copies of one text from one sender can
  /// be and still be one message: a resend carries a new timestamp.
  static const int _repeatWindowMs = 300000;

  /// A DM whose first copy got here but whose ACK was lost comes again with
  /// a new timestamp when the sender resends it (MeshTrax's Retry button
  /// does). The same text from the same sender, in a room the same author,
  /// within [_repeatWindowMs] of wire time is that message, as on channels.
  /// A copy with the same timestamp is the unique key's to drop.
  Future<bool> _isContactRepeat(String pubKeyHex, Message incoming) async {
    final wireSecs = _messageWireSecs(incoming);
    final near = await _messageStore.loadIncomingNear(
      pubKeyHex,
      incoming.timestamp,
      const Duration(milliseconds: _repeatWindowMs),
    );
    final first = near
        .where((m) =>
            m.messageId != incoming.messageId &&
            m.text == incoming.text &&
            listEquals(
                m.fourByteRoomContactKey, incoming.fourByteRoomContactKey) &&
            (_messageWireSecs(m) - wireSecs).abs() * 1000 <= _repeatWindowMs)
        .firstOrNull;
    if (first == null) return false;
    appLogger.info(
        'DM repeat dropped: same text ${wireSecs - _messageWireSecs(first)} s '
        'after the first copy',
        tag: 'Connector');
    return true;
  }

  bool _shouldDropSelfChannelMessage(String senderName, Uint8List pathBytes) {
    final trimmed = senderName.trim();
    if (trimmed.isEmpty) return false;

    final selfName = _selfName?.trim();
    if (selfName == null || selfName.isEmpty) return false;

    // If sender name doesn't match, keep the message
    if (trimmed != selfName) return false;

    // Name matches - this is from self
    // Drop only if pathBytes is empty (direct broadcast)
    // Keep if pathBytes has data (repeated through another node)
    if (pathBytes.isEmpty) {
      appLogger.info('Dropping self-message (direct broadcast, 0 hops)', tag: 'Connector');
      return true;
    }
    
    appLogger.info('Keeping self-message (repeated, ${pathBytes.length} path bytes)', tag: 'Connector');
    return false;
  }

  int? _mergePathLength(int? existing, int? incoming, Uint8List mergedPathBytes, int hashSize) {
    if (mergedPathBytes.isNotEmpty) {
      return PathHelper.getHopCount(mergedPathBytes, stride: hashSize);
    }
    // Fall back to max TTL recorded if we lack bytes
    if (existing == null) return incoming;
    if (incoming == null) return existing;
    return existing >= incoming ? existing : incoming;
  }

  bool _pathsEqual(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _handleDisconnection() {
    _appDebugLogService?.warn(
      'BLE link to ${_deviceDisplayName ?? _deviceId} dropped; '
      'scheduling reconnect',
      tag: 'Connection',
    );

    _forgetFloodedTexts();
    _forgetPassingCopies();
    _failWaitingPackets();
    _stopBatteryPolling();
    _stopChannelLoadPolling();
    _gpsPollTimer?.cancel();
    _gpsPollTimer = null;
    selfGps.value = null;
    _selfPositionLive = false;
    _forgetSelfGpsChanges();
    _stopRadioStatsPolling();
    _latestRadioStats = null;
    radioStatsNotifier.value = null;
    _prevTotalAirSecs = 0;
    _airtimeBumpStopwatch?.stop();
    _airtimeBumpStopwatch = null;

    for (final entry in _pendingRepeaterAcks.values) {
      entry.timeout?.cancel();
    }
    _pendingRepeaterAcks.clear();
    _roomRouteRelearnAt.clear();

    _notifySubscription?.cancel();
    _notifySubscription = null;
    _connectionSubscription?.cancel();
    _connectionSubscription = null;

    _device = null;
    _rxCharacteristic = null;
    _txCharacteristic = null;
    // Preserve deviceId and displayName for UI display during reconnection
    // They're only cleared on manual disconnect via disconnect() method
    _hasReceivedDeviceInfo = false;
    // The reconnect resyncs from scratch, so it shows the sync banner again.
    // A drop mid-handshake must also clear the device-info wait, or the
    // banner sticks on "Reading device info" until the next attempt.
    _initialSyncComplete = false;
    _channelHealthWarnings.clear();
    _unansweredSettingsReads = 0;
    _resetSecondApp();
    _clearSentClaims();
    _awaitingSelfInfo = false;
    _selfInfoThisLink = false;
    _selfInfoRetryTimer?.cancel();
    _selfInfoRetryTimer = null;
    _pendingInitialChannelSync = false;
    _pendingInitialContactsSync = false;
    _maxContacts = _defaultMaxContacts;
    _maxChannels = _defaultMaxChannels;
    _isSyncingQueuedMessages = false;
    _queuedMessageSyncInFlight = false;
    _didInitialQueueSync = false;
    _completedFirstQueueDrain = false;
    _drainFloorByIdKey.clear();
    _readingQueueLeftovers = false;
    _queueSyncStartUs = null;
    _pendingQueueSync = false;
    _pendingChannelSyncAfterQueueSync = false;
    _stopQueueDrainRetries();
    // As disconnect() does: one firing after the drop would run against
    // the reset state, or into the next link's handshake.
    _queueSyncTimeout?.cancel();
    _queueSyncTimeout = null;
    _queueSyncRetries = 0;
    _channelSyncTimeout?.cancel();
    _channelSyncTimeout = null;
    _channelSyncRetries = 0;
    // A channel pass cut off by the link going: the list it emptied shows
    // as it was, not half read, until the next pass.
    if (_isSyncingChannels) {
      _channels
        ..clear()
        ..addAll(_previousChannelsCache);
    }
    _pendingQueueSyncAfterChannelSync = false;
    _isSyncingChannels = false;
    _channelSyncInFlight = false;
    _isLoadingChannels = false;
    _giveUpOnAllHeldMessages();
    _flushContactPersist();
    // See disconnect(): END_OF_CONTACTS never arrives on a dropped link, so the
    // sync banner has to be cleared here or it sticks at its last count.
    _isLoadingContacts = false;
    _preserveContactsOnRefresh = false;
    _contactSyncStopwatch = null;
    _contactSyncSince = 0;
    _contactSyncRadioTotal = 0;
    _contactFullResyncPending = false;
    _fullContactSyncAfterStream = false;
    _unconfirmedContactKeys = null;
    _absentSenders.clear();
    _fetchAfterDownload.clear();
    _sharedCopyKeys.clear();
    // The slot map is untrusted from ANY disconnect (this is the
    // unexpected-drop path; disconnect() covers the manual one) until a
    // channel sync completes on the next connection. hasLoaded must fall with
    // verified: the reconnect fetches without force, so leaving it set skips
    // the sync entirely and the map never re-verifies.
    _hasLoadedChannels = false;
    _channelsVerified = false;
    _failStrandedUnverifiedSends();
    // Pending buffers KEPT (see disconnect()): dropping them lost radio-queue
    // messages that are never redelivered.
    _queriedUntrackedChannels.clear();
    _slotsToRequery.clear();
    _pendingChannelSentQueue.clear();
    _pendingGenericAckQueue.clear();
    _reactionSendQueueSequence = 0;

    for (final packet in _channelPackets.values.toList()) {
      _failChannelPacket(packet, const ChannelPacketsFailed(connected: false));
    }
    // These timers were the only thing that would ever settle their rows.
    _failPendingChannelSends(_channelMessageTimers.keys.toList());
    for (final timer in _channelMessageTimers.values) {
      timer.cancel();
    }
    _channelMessageTimers.clear();

    for (final timer in _channelRepeatTimers.values) {
      timer.cancel();
    }
    _channelRepeatTimers.clear();
    _repeatersHeard.clear();
    _channelMessageRetries.clear();

    _setState(MeshCoreConnectionState.disconnected);
    _scheduleReconnect();
  }

  @visibleForTesting
  void handleBleDropForTest() => _handleDisconnection();

  void _trackPendingGenericAck(
    Uint8List data, {
    required int seq,
    String? channelSendQueueId,
    required bool expectsGenericAck,
    Completer<Uint8List>? reply,
  }) {
    if (!expectsGenericAck || data.isEmpty) return;
    _pendingGenericAckQueue.add(
      _PendingCommandAck(
        commandCode: data[0],
        seq: seq,
        channelSendQueueId: channelSendQueueId,
        reply: reply,
      ),
    );
  }

  void _forgetPendingAck(int commandCode, String? channelSendQueueId) {
    final index = _pendingGenericAckQueue.lastIndexWhere(
      (a) =>
          a.commandCode == commandCode &&
          a.channelSendQueueId == channelSendQueueId,
    );
    if (index >= 0) _pendingGenericAckQueue.removeAt(index);
    // A message's row has its own timer; a reaction's id has nothing else to
    // clear it, and keeps hasSendsInFlight true until a disconnect.
    if (channelSendQueueId != null &&
        _isReactionSendQueueId(channelSendQueueId)) {
      _pendingChannelSentQueue.remove(channelSendQueueId);
    }
  }

  /// Long enough for a slow reply, short enough that a lost one only delays the
  /// send right behind it: left at the head, it would use up that send's OK,
  /// and the message would wait out its timer and go on the air twice.
  @visibleForTesting
  static Duration givenUpAckWindow = const Duration(seconds: 10);

  /// An entry nobody waits on is given up from its write: its reply
  /// lost, it would take every later reply in turn.
  void _dropLostAcks() {
    while (_pendingGenericAckQueue.isNotEmpty) {
      final head = _pendingGenericAckQueue.first;
      final givenUpAt =
          head.givenUpAt ?? (head.reply == null ? head.sentAt : null);
      if (givenUpAt == null ||
          DateTime.now().difference(givenUpAt) < givenUpAckWindow) {
        return;
      }
      _pendingGenericAckQueue.removeAt(0);
      final id = head.channelSendQueueId;
      if (id != null && _isReactionSendQueueId(id)) {
        _pendingChannelSentQueue.remove(id);
      }
      // A photo packet goes on as its OK would have let it: a "once more"
      // send has no timer of its own to settle it.
      if (id != null && head.commandCode == cmdSendChannelData) {
        _channelPacketTaken(id);
      }
    }
  }

  @visibleForTesting
  List<String?> get pendingGenericAckIdsForTest =>
      [for (final a in _pendingGenericAckQueue) a.channelSendQueueId];

  /// How many reactions are remembered as handled, channels' and DMs'.
  @visibleForTesting
  int get reactionsRememberedForTest => [
    ..._processedChannelReactions.values,
    ..._processedContactReactions.values,
  ].fold(0, (n, seen) => n + seen.length);

  String _nextReactionSendQueueId() {
    _reactionSendQueueSequence++;
    return '$_reactionSendQueuePrefix$_reactionSendQueueSequence';
  }

  bool _isReactionSendQueueId(String queueId) {
    return queueId.startsWith(_reactionSendQueuePrefix);
  }

  Map<String, String> _parseKeyValueString(String input) {
    final result = <String, String>{};

    // Split on commas first – empty entries are ignored.
    for (final pair in input.split(',')) {
      final trimmedPair = pair.trim();
      if (trimmedPair.isEmpty) continue;

      // Each pair must contain exactly one ':'.
      final separatorIndex = trimmedPair.indexOf(':');
      if (separatorIndex == -1) continue; // malformed, skip

      final key = trimmedPair.substring(0, separatorIndex).trim();
      final value = trimmedPair.substring(separatorIndex + 1).trim();

      if (key.isNotEmpty) {
        result[key] = value;
      }
    }

    return result;
  }

  void _handleCustomVars(Uint8List frame) {
    final buf = BufferReader(frame.sublist(1));
    try {
      _currentCustomVars = _parseKeyValueString(buf.readCString());
      // Off only for its restart: the app's setting stays on. On the link
      // it went off on, the restart's own wait turns it on again.
      final off = _gpsOffFor;
      if (off?.radio == selfPublicKeyHex && _currentCustomVars!['gps'] == '0') {
        _currentCustomVars = {..._currentCustomVars!, 'gps': '1'};
        if (off!.link != _linksGone) unawaited(_gpsOnAgain());
      }
      _updateGpsPolling();
      notifyListeners();
    } catch (e) {
      appLogger.warn('Malformed custom vars frame: $e', tag: 'Connector');
    }
  }

  void _setState(MeshCoreConnectionState newState) {
    if (_state != newState) {
      _state = newState;
      notifyListeners();
    }
  }

  void markNotifyDirty() {
    // A step that outlived dispose(), such as a message store write, has
    // nobody left to tell; its timer would notify a disposed connector.
    if (_disposed) return;
    if (_notifyListenersDirty && _notifyListenersTimer != null) {
      return;
    }

    _notifyListenersDirty = true;
    _notifyListenersTimer ??= Timer(
      _notifyListenersDebounce,
      _flushBatchedNotify,
    );
  }

  void _flushBatchedNotify() {
    _notifyListenersTimer = null;
    if (!_notifyListenersDirty) {
      return;
    }

    _notifyListenersDirty = false;
    // Synchronous listeners only (Pathfinder, keeper, watchers); widget
    // rebuilds come later in the frame and show in the UI stall lines.
    final sw = Stopwatch()..start();
    super.notifyListeners();
    appLogger.perf('connector listeners', sw);

    if (_notifyListenersDirty && _notifyListenersTimer == null) {
      _notifyListenersTimer = Timer(
        _notifyListenersDebounce,
        _flushBatchedNotify,
      );
    }
  }

  @override
  void notifyListeners() {
    // "Nothing in flight" is also true in the gaps between steps (SELF_INFO
    // handled but getContacts not yet called), which on BLE declared the
    // sync complete before the contact download even started. The first
    // queue drain is the last step on every transport, so gate on it.
    if (isConnected &&
        !_initialSyncComplete &&
        _hasReceivedDeviceInfo &&
        _completedFirstQueueDrain &&
        !_awaitingSelfInfo &&
        !_isLoadingContacts &&
        !_isLoadingChannels &&
        !_isSyncingQueuedMessages &&
        !_pendingInitialChannelSync &&
        !_pendingInitialContactsSync &&
        !_pendingQueueSync &&
        !_pendingDeferredChannelSyncAfterContacts &&
        !_pendingChannelSyncAfterQueueSync) {
      _initialSyncComplete = true;
      unawaited(_probeWifi().then((_) => _probeCliSettings()));
      unawaited(_clearLeftoverRegion());
      unawaited(_preparePassingCopies());
      if (_contactFullResyncPending) {
        _contactFullResyncPending = false;
        _appDebugLogService?.info(
          'Contact sync: running the deferred full sync',
          tag: 'Connector',
        );
        unawaited(getContacts());
      }
    }
    markNotifyDirty();
  }

  @override
  void dispose() {
    _disposed = true;
    if (_lifecycleObserved) WidgetsBinding.instance.removeObserver(this);
    _appSettingsService?.removeListener(_onAppSettingsChanged);
    _contactNotesSub?.cancel();
    _contactPersistTimer?.cancel();
    _contactDownloadWatch?.cancel();
    _discoverWakeTimer?.cancel();
    for (final t in _heardAckTimers.values) {
      t.cancel();
    }
    for (final s in _acksSent.values) {
      s.watch?.cancel();
    }
    for (final t in _rawPacketTimers) {
      t.cancel();
    }
    _scanSubscription?.cancel();
    _connectionSubscription?.cancel();
    _usbFrameSubscription?.cancel();
    _notifySubscription?.cancel();
    _notifyListenersTimer?.cancel();
    _measure.flushHeard();
    _reconnectTimer?.cancel();
    _batteryPollTimer?.cancel();
    _usbSilenceTimer?.cancel();
    _gpsPollTimer?.cancel();
    _selfGpsFreshTimer?.cancel();
    _channelLoadPollTimer?.cancel();
    _radioStatsPollTimer?.cancel();
    _queueDrainRetryTimer?.cancel();
    for (final timer in _channelMessageTimers.values) {
      timer.cancel();
    }
    _channelMessageTimers.clear();
    radioStatsNotifier.dispose();
    selfGps.dispose();
    _radioGpsExpiry?.cancel();
    _radioGpsAsked?.cancel();
    _receivedFramesController.close();
    _roomLoginEventsController.close();
    _blockedCliCommandsController.close();
    _channelMessagesInController.close();
    _channelDatagramsController.close();
    _sensorPushController.close();
    _usbManager.dispose();
    _tcpConnector.dispose();

    super.dispose();
  }

  void _handleRxData(Uint8List frame) {
    final packet = BufferReader(frame);
    try {
      packet.skipBytes(1); // Skip frame type byte
      final snr = packet.readInt8() / 4.0;
      packet.skipBytes(1); // Skip RSSI byte
      //final rssi = packet.readByte();
      final header = packet.readByte();
      final routeType = header & 0x03;
      final payloadType = (header >> 2) & 0x0F;
      if (routeType == _routeTransportFlood ||
          routeType == _routeTransportDirect) {
        packet.skipBytes(4); // Skip transport-specific bytes
      }
      //final payloadVer = (header >> 6) & 0x03;
      final pathLenRaw = packet.readByte();
      final pathByteLen = PathHelper.pathLenBytes(pathLenRaw);
      final pathBytes = packet.readBytes(pathByteLen);
      final payload = packet.readBytes(packet.remaining);

      final rawPacket = frame.sublist(3);
      switch (payloadType) {
        case payloadTypeADVERT:
          _handlePayloadAdvertReceived(
            rawPacket,
            payload,
            pathBytes,
            pathLenRaw,
            routeType,
            snr,
          );
          break;
        default:
      }
    } catch (e) {
      appLogger.warn('Malformed RX frame: $e', tag: 'Connector');
      return;
    }
  }

  /// Syncs a list of restored contacts from a JSON backup to the device.
  /// Skips the self-node and adds a small delay between frames to prevent
  /// buffer overflows on the BLE/serial connection.
  Future<void> restoreContacts(List<Contact> importedContacts) async {
    int successCount = 0;
    for (final contact in importedContacts) {
      if (contact.publicKeyHex == selfPublicKeyHex) continue;

      final frame = buildUpdateContactPathFrame(
        contact.publicKey,
        contact.pathOverrideBytes ?? contact.path,
        contact.pathOverride ?? contact.pathLength,
        contact.pathOverrideBytes != null
            ? contact.overrideHashSize(_pathHashByteWidth)
            : contact.pathHashSize,
        type: contact.type,
        flags: contact.flags,
        name: contact.name,
        lat: contact.latitude,
        lon: contact.longitude,
        lastModified: contact.lastSeen.millisecondsSinceEpoch > 0
            ? contact.lastSeen
            : null,
        lastAdvertEpochSeconds: contact.lastAdvertSecs ?? 0,
      );

      appLogger.info('Restoring contact ${contact.name}: type=${contact.type}, flags=${contact.flags}, isFavorite=${contact.isFavorite}', tag: 'Connector');
      await sendFrame(frame, expectsGenericAck: true);
      successCount++;
      // Small delay to let the device process and write to flash
      await Future.delayed(const Duration(milliseconds: 100));
    }
    appLogger.info('Successfully restored $successCount contacts to device', tag: 'Connector');
    
    // Refresh the local cache after restoring
    await getContacts();
  }

  // ---- Full device backup/restore ----

  bool _privateKeyExportDisabled = false;
  bool get privateKeyExportDisabled => _privateKeyExportDisabled;

  Future<Uint8List?> _sendAndWaitForFrame(
    Uint8List data,
    bool Function(Uint8List frame) matcher, {
    Duration timeout = const Duration(seconds: 3),
  }) async {
    if (!isConnected) return null;
    final completer = Completer<Uint8List?>();
    final subscription = receivedFrames.listen((frame) {
      if (frame.isEmpty) return;
      if (matcher(frame) && !completer.isCompleted) {
        completer.complete(frame);
      }
    });
    final timer = Timer(timeout, () {
      if (!completer.isCompleted) completer.complete(null);
    });
    try {
      await sendFrame(data);
      return await completer.future;
    } catch (_) {
      return null;
    } finally {
      timer.cancel();
      await subscription.cancel();
    }
  }

  Future<Uint8List?> exportPrivateKey() async {
    _privateKeyExportDisabled = false;
    final frame = await _sendAndWaitForFrame(
      buildExportPrivateKeyFrame(),
      (f) => f[0] == respCodePrivateKey || f[0] == respCodeDisabled,
    );
    if (frame == null) return null;
    if (frame[0] == respCodeDisabled || frame.length < 65) {
      _privateKeyExportDisabled = frame[0] == respCodeDisabled;
      return null;
    }
    return frame.sublist(1, 65);
  }

  Future<PrivateKeyImportResult> importPrivateKey(Uint8List key) async {
    if (key.length != 64) return PrivateKeyImportResult.error;
    final frame = await _sendAndWaitForFrame(
      buildImportPrivateKeyFrame(key),
      (f) =>
          f[0] == respCodeOk ||
          f[0] == respCodeErr ||
          f[0] == respCodeDisabled,
      // The device re-loads its whole contact table after the import.
      timeout: const Duration(seconds: 10),
    );
    if (frame == null) return PrivateKeyImportResult.error;
    switch (frame[0]) {
      case respCodeOk:
        return PrivateKeyImportResult.ok;
      case respCodeDisabled:
        return PrivateKeyImportResult.disabled;
      default:
        return PrivateKeyImportResult.error;
    }
  }

  Future<Uint8List?> exportContactAdvert(Uint8List pubKey) async {
    final frame = await _sendAndWaitForFrame(
      buildExportContactFrame(pubKey),
      (f) => f[0] == respCodeExportContact || f[0] == respCodeErr,
    );
    if (frame == null || frame[0] != respCodeExportContact || frame.length < 2) {
      return null;
    }
    return frame.sublist(1);
  }

  Future<bool> importContactAdvert(
    Uint8List rawAdvert, {
    Duration timeout = const Duration(seconds: 2),
  }) => _sendAndWaitForAck(
    buildImportContactFrame(rawAdvert),
    timeout: timeout,
    expectsGenericAck: true,
  );

  Future<BackupTuning?> getTuningParams() async {
    final frame = await _sendAndWaitForFrame(
      buildGetTuningParamsFrame(),
      (f) => f[0] == respCodeTuningParams || f[0] == respCodeErr,
    );
    if (frame == null || frame[0] != respCodeTuningParams || frame.length < 9) {
      return null;
    }
    final reader = BufferReader(frame)..skipBytes(1);
    return BackupTuning(
      rxDelayBase: reader.readUInt32LE(),
      airtimeFactor: reader.readUInt32LE(),
    );
  }

  /// Null when the radio has no default scope; a (name, key) record otherwise.
  /// Throws on no reply so the caller can tell "none" from "unknown". Only
  /// its own answer ends the wait: firmware that has the command always
  /// gives it (companion_radio MyMesh.cpp), and an ERR meanwhile is another
  /// command's, such as a CMD_SET_DEVICE_TIME refused for a clock ahead.
  Future<({String name, Uint8List key})?> getDefaultFloodScope() async {
    final frame = await _sendAndWaitForFrame(
      buildGetDefaultFloodScopeFrame(),
      (f) => f[0] == respCodeDefaultFloodScope,
    );
    if (frame == null) {
      throw StateError('Radio did not report its default flood scope');
    }
    return parseDefaultFloodScopeFrame(frame);
  }

  /// The radio's default region, null when it has none. Read once per
  /// connection by [loadRadioDefaultRegion]; see [radioDefaultRegionKnown].
  String? get radioDefaultRegion => _radioDefaultRegion;
  bool get radioDefaultRegionKnown => _radioDefaultRegionKnown;
  String? _radioDefaultRegion;
  bool _radioDefaultRegionKnown = false;

  Future<void> loadRadioDefaultRegion() async {
    if (!supportsRadioDefaultRegion || _radioDefaultRegionKnown) return;
    try {
      final scope = await getDefaultFloodScope();
      _radioDefaultRegion =
          scope == null ? null : RegionHelper.normalize(scope.name);
      _radioDefaultRegionKnown = true;
      notifyListeners();
    } on StateError {
      // No answer: stays unknown, and the next look asks again.
    }
  }

  /// Saves [name] as the radio's default region, null for none. False when
  /// the radio refused or didn't answer.
  /// [pin]: 100000–999999, or 0 for the radio's default. The radio uses it
  /// from its next restart.
  Future<bool> setBlePin(int pin) async {
    final ok = await _sendAndWaitForAck(
      buildSetDevicePinFrame(pin),
      expectsGenericAck: true,
    );
    if (ok) {
      _blePin = pin;
      notifyListeners();
    }
    return ok;
  }

  Future<bool> setRadioDefaultRegion(String? name) async {
    final region = name == null ? null : RegionHelper.normalize(name);
    final frame = buildSetDefaultFloodScopeFrame(
      region,
      region == null ? null : RegionHelper.keyFor(region),
    );
    final ok = await _sendAndWaitForAck(frame, expectsGenericAck: true);
    if (ok) {
      _radioDefaultRegion = region;
      _radioDefaultRegionKnown = true;
      _defaultScopeWritten(frame);
      notifyListeners();
    }
    return ok;
  }

  /// The radio took [frame], a CMD_SET_DEFAULT_FLOOD_SCOPE
  /// ([buildSetDefaultFloodScopeFrame]): the app's flooded ACKs carry that
  /// scope from now on, as the radio's own floods do.
  void _defaultScopeWritten(Uint8List frame) {
    _passingCopyScopeKey = frame.length >= 1 + 31 + 16
        ? Uint8List.fromList(frame.sublist(32, 48))
        : null;
  }

  /// A region set for a send stays on the radio until it reboots, so a send
  /// cut short (app killed, link lost) could leave it set for every flood.
  /// Cleared whenever the app has used regions at all: the channel that
  /// set it may have gone back to no region since.
  @visibleForTesting
  Future<void> clearLeftoverRegionForTest() => _clearLeftoverRegion();

  Future<void> _clearLeftoverRegion() async {
    final regions = regionService;

    if (!supportsRegions || regions == null) return;
    if (!regions.anyChannelHasRegion && regions.regions.isEmpty) return;

    await _sendAndWaitForAck(
      buildClearFloodScopeFrame(),
      expectsGenericAck: true,
    );
  }

  /// Re-reads CMD_GET_AUTOADD_CONFIG so a backup never relies on the
  /// connect-time reply, which a dropped BLE frame can leave unanswered.
  Future<bool> _refreshAutoAddConfig() async {
    final frame = await _sendAndWaitForFrame(
      buildGetAutoAddFlagsFrame(),
      (f) => f[0] == respCodeAutoAddConfig || f[0] == respCodeErr,
    );
    if (frame == null || frame[0] != respCodeAutoAddConfig) return false;
    _handleAutoAddConfig(frame);
    return true;
  }

  /// The advert timestamp sits after the packet header, path and pubkey in a
  /// raw advert blob (the form CMD_EXPORT/IMPORT_CONTACT use).
  int? _advertTimestampFromBlob(Uint8List blob) {
    try {
      final packet = BufferReader(blob);
      final header = packet.readByte();
      final routeType = header & 0x03;
      final payloadType = (header >> 2) & 0x0F;
      if (payloadType != payloadTypeADVERT) return null;
      if (routeType == _routeTransportFlood ||
          routeType == _routeTransportDirect) {
        packet.skipBytes(4);
      }
      final pathLenRaw = packet.readByte();
      packet.skipBytes(PathHelper.pathLenBytes(pathLenRaw));
      packet.skipBytes(32); // pubkey
      return packet.readUInt32LE();
    } catch (_) {
      return null;
    }
  }

  /// The app's language, for the backup, restore and channel health texts.
  static AppLocalizations get _l10n =>
      lookupAppLocalizations(NotificationService().locale);

  /// Contact and channel lists are eventually consistent after connect: the
  /// incremental sync path serves the cached list plus a delta first. A
  /// backup must never snapshot that interim state, so this waits out any
  /// in-flight sync, then runs one authoritative full sync and only
  /// snapshots after it completes. The radio's reported total can
  /// legitimately exceed what it streams — a row with lastmod 0 is counted
  /// but never served (the firmware filters on lastmod > since even when
  /// since is 0) — so a residual mismatch is logged, not fatal.
  Future<void> _settleBeforeBackup() async {
    final deadline = DateTime.now().add(const Duration(minutes: 5));
    Future<void> waitWhile(bool Function() busy, String what) async {
      while (busy()) {
        if (!isConnected) {
          throw StateError(_l10n.backup_abortedNotConnected);
        }
        if (DateTime.now().isAfter(deadline)) {
          throw StateError(_l10n.backup_abortedTimeout(what));
        }
        await Future.delayed(const Duration(milliseconds: 250));
      }
    }

    await waitWhile(
      () => !_channelsVerified || _isLoadingChannels,
      _l10n.backup_stepChannelSync,
    );
    await waitWhile(() => _isLoadingContacts, _l10n.backup_stepContactSync);
    _contactFullResyncPending = false;
    await getContacts();
    await waitWhile(() => _isLoadingContacts, _l10n.backup_stepFullContactSync);
    if (_contactDownloadCut) {
      throw StateError(
        _l10n.backup_abortedTimeout(_l10n.backup_stepFullContactSync),
      );
    }
    final total = _contactSyncRadioTotal;
    if (total != 0 && _contacts.length != total) {
      appLogger.warn(
        'Backup: radio reports $total contacts but serves '
        '${_contacts.length}; rows the firmware never streams (lastmod 0) '
        'cannot be backed up',
        tag: 'Connector',
      );
    }
  }

  Future<DeviceBackup> gatherDeviceBackup({
    void Function(int done, int total)? onContactProgress,
  }) async {
    await _settleBeforeBackup();
    bool has(RadioSetting s) =>
        firmwareSupports(s, _firmwareVerCode, _firmwareVersion);
    final privateKey = await exportPrivateKey();
    final tuning = await getTuningParams();
    final hasAutoAdd = has(RadioSetting.autoAdd) && await _refreshAutoAddConfig();
    ({String name, Uint8List key})? floodScope;
    var hasFloodScope = false;
    if (has(RadioSetting.floodScope)) {
      try {
        floodScope = await getDefaultFloodScope();
        hasFloodScope = true;
      } on StateError catch (e) {
        appLogger.warn('Backup: $e', tag: 'Connector');
      }
    }

    final cliSettings = <String, String>{};
    if (has(RadioSetting.cliSettings)) {
      for (final key in [
        ...backupCliKeys,
        if (_hasWifi == true) ...backupWifiKeys,
      ]) {
        try {
          final reply = CliReply(await companionCli.run('get $key'));
          if (reply.kind == CliReplyKind.value && reply.value != '(not set)') {
            cliSettings[key] = reply.value;
          }
        } catch (e) {
          appLogger.warn('Backup: get $key: $e', tag: 'Connector');
        }
      }
    }

    final deviceContacts = contacts;
    final backupContacts = <BackupContact>[];
    for (var i = 0; i < deviceContacts.length; i++) {
      final contact = deviceContacts[i];
      final blob =
          await exportContactAdvert(contact.publicKey) ?? contact.rawPacket;
      backupContacts.add(
        BackupContact(
          contact: contact,
          rawAdvert: blob,
          lastAdvertTimestamp: blob != null
              ? _advertTimestampFromBlob(blob)
              : null,
          note: contactNote(contact.publicKeyHex),
        ),
      );
      onContactProgress?.call(i + 1, deviceContacts.length);
      await Future.delayed(const Duration(milliseconds: 50));
    }

    return DeviceBackup(
      firmwareVersion: _firmwareVersion,
      firmwareVerCode: _firmwareVerCode,
      publicKeyHex: selfPublicKeyHex,
      privateKeyHex: privateKey != null ? pubKeyToHex(privateKey) : null,
      name: _selfName ?? '',
      txPower: _currentTxPower,
      latitude: _selfLatitude,
      longitude: _selfLongitude,
      freqHz: _currentFreqHz,
      bwHz: _currentBwHz,
      sf: _currentSf,
      cr: _currentCr,
      clientRepeat: has(RadioSetting.clientRepeat) ? _clientRepeat : null,
      pathHashMode: has(RadioSetting.pathHash) ? _pathHashByteWidth - 1 : null,
      multiAcks: has(RadioSetting.multiAcks) ? _multiAcks : null,
      advertLocPolicy:
          has(RadioSetting.advertLocPolicy) ? _advertLocPolicy : null,
      telemetryBase: has(RadioSetting.telemetry) ? _telemetryModeBase : null,
      telemetryLoc: has(RadioSetting.telemetry) ? _telemetryModeLoc : null,
      telemetryEnv: has(RadioSetting.telemetry) ? _telemetryModeEnv : null,
      manualAddContacts: (_firmwareVerCode ?? 0) >= 4 ? _manualAddRaw : null,
      autoAddChat: hasAutoAdd ? _autoAddUsers : null,
      autoAddRepeater: hasAutoAdd ? _autoAddRepeaters : null,
      autoAddRoomServer: hasAutoAdd ? _autoAddRoomServers : null,
      autoAddSensor: hasAutoAdd ? _autoAddSensors : null,
      autoAddOverwriteOldest: hasAutoAdd ? _overwriteOldest : null,
      autoAddMaxHops: hasAutoAdd ? _autoAddMaxHops : null,
      hasFloodScope: hasFloodScope,
      floodScopeName: floodScope?.name,
      floodScopeKeyHex:
          floodScope != null ? pubKeyToHex(floodScope.key) : null,
      tuning: tuning,
      customVars: Map.of(_currentCustomVars ?? {}),
      cliSettings: cliSettings,
      channels: [
        for (final ch in channels)
          if (!ch.isEmpty)
            BackupChannel(index: ch.index, name: ch.name, pskHex: ch.pskHex),
      ],
      contacts: backupContacts,
    );
  }

  Future<RestoreReport> restoreDeviceBackup(
    DeviceBackup backup, {
    void Function(RestoreStep step, int done, int total)? onProgress,
  }) async {
    final report = RestoreReport();
    // Snapshot before the identity import re-points the cached list.
    final existingKeys = {for (final c in _contacts) c.publicKeyHex};
    const frameGap = Duration(milliseconds: 100);
    // The radio periodically flushes dirty contacts to flash during a bulk
    // write and can sit silent well past the usual 2 s ack window.
    const ackTimeout = Duration(seconds: 10);

    // 1. Identity first: the device wipes shared secrets and reloads its
    // contact table on import, so everything else must come after.
    onProgress?.call(RestoreStep.identity, 0, 1);
    if (backup.privateKeyHex != null) {
      final result = await importPrivateKey(
        hex2Uint8List(backup.privateKeyHex!),
      );
      switch (result) {
        case PrivateKeyImportResult.ok:
          report.identityRestored = true;
          break;
        case PrivateKeyImportResult.disabled:
          report.identityUnsupported = true;
          break;
        case PrivateKeyImportResult.error:
          report.failures.add(_l10n.restore_identityNotAccepted);
          break;
      }
    } else {
      report.identityMissing = true;
    }
    onProgress?.call(RestoreStep.identity, 1, 1);

    // 2. Node settings: only what the backup has AND this radio understands.
    final plan = planRestoreSettings(
      backup,
      targetVerCode: _firmwareVerCode,
      targetVersion: _firmwareVersion,
      currentClientRepeat: _clientRepeat,
      currentManualAddByte: _manualAddRaw,
      currentTelemetryByte: (_telemetryModeEnv << 4) |
          (_telemetryModeLoc << 2) |
          _telemetryModeBase,
      currentAdvertLocPolicy: _advertLocPolicy,
      currentMultiAcks: _multiAcks,
    );
    report.notes.addAll(plan.notes);
    final writes = plan.writes;
    for (var i = 0; i < writes.length; i++) {
      onProgress?.call(RestoreStep.settings, i, writes.length);
      final w = writes[i];
      var ok = await _sendAndWaitForAck(
        w.frame,
        timeout: ackTimeout,
        expectsGenericAck: true,
      );
      if (!ok && w.retry != null) {
        await Future.delayed(frameGap);
        ok = await _sendAndWaitForAck(
          w.retry!,
          timeout: ackTimeout,
          expectsGenericAck: true,
        );
        if (ok) report.notes.add(w.retryNote!);
      }
      if (ok && w.frame[0] == cmdSetDefaultFloodScope) {
        _defaultScopeWritten(w.frame);
      }
      if (!ok) report.failures.add(_l10n.restore_notAccepted(w.label));
      await Future.delayed(frameGap);
    }
    final cliPlan = planRestoreCliSettings(
      backup,
      targetVerCode: _firmwareVerCode,
      targetVersion: _firmwareVersion,
      targetHasWifi: _hasWifi == true,
    );
    report.notes.addAll(cliPlan.notes);
    for (final command in cliPlan.commands) {
      try {
        final kind = CliReply(await companionCli.run(command)).kind;
        if (kind == CliReplyKind.error || kind == CliReplyKind.unknown) {
          report.failures.add(_l10n.restore_commandNotAccepted(command));
        }
      } catch (_) {
        report.failures.add(_l10n.restore_commandNoReply(command));
      }
    }
    onProgress?.call(RestoreStep.settings, writes.length, writes.length);

    // 3. Channels: write every slot the radio has, clearing the ones the
    // backup doesn't fill. Raw frames on purpose — setChannel() refuses
    // duplicate PSKs against the (stale) cached list mid-restore.
    final bySlot = {for (final ch in backup.channels) ch.index: ch};
    for (var slot = 0; slot < _maxChannels; slot++) {
      onProgress?.call(RestoreStep.channels, slot, _maxChannels);
      final ch = bySlot[slot];
      final frame = ch != null
          ? buildSetChannelFrame(slot, ch.name, Channel.parsePskHex(ch.pskHex))
          : buildSetChannelFrame(slot, '', Uint8List(16));
      final ok = await _sendAndWaitForAck(
        frame,
        timeout: ackTimeout,
        expectsGenericAck: true,
      );
      if (ok) {
        if (ch != null) report.channelsWritten++;
      } else {
        report.failures.add(
          ch == null
              ? _l10n.restore_channelSlotNotCleared(slot)
              : ch.name.isEmpty
              ? _l10n.restore_channelSlotNotAccepted(slot)
              : _l10n.restore_channelNotAccepted(ch.name),
        );
      }
      await Future.delayed(frameGap);
    }
    report.channelsDropped = backup.channels
        .where((ch) => ch.index >= _maxChannels)
        .length;
    onProgress?.call(RestoreStep.channels, _maxChannels, _maxChannels);

    // 4. Contacts. ADD_UPDATE first (bypasses the radio's auto-add gating for
    // brand-new contacts), with last_advert set just BEHIND the blob's
    // timestamp — the radio drops replayed adverts that aren't newer than the
    // stored value (BaseChatMesh replay check). The replay then rebuilds the
    // stored advert blob so share/export works on the restored radio.
    //
    // Self is the BACKUP's identity, not the connector's cached one — the key
    // import above already changed who the radio is, and the pre-restore
    // identity is a legitimate contact when restoring onto a different radio.
    final restorable = backup.contacts
        .where((bc) => bc.contact.publicKeyHex != backup.publicKeyHex)
        .where(
          (bc) =>
              report.identityRestored ||
              bc.contact.publicKeyHex != selfPublicKeyHex,
        )
        .toList();
    // Contacts the backup doesn't have go first. A full table with
    // "overwrite oldest" on would otherwise evict restored contacts — a
    // contact restored without an advert blob keeps its old lastmod and is
    // exactly the one the firmware picks.
    final keep = {for (final bc in restorable) bc.contact.publicKeyHex};
    final stale = existingKeys.where((k) => !keep.contains(k)).toList();
    for (var i = 0; i < stale.length; i++) {
      onProgress?.call(RestoreStep.removeContacts, i, stale.length);
      final ok = await _sendAndWaitForAck(
        buildRemoveContactFrame(hex2Uint8List(stale[i])),
        timeout: ackTimeout,
        expectsGenericAck: true,
      );
      if (ok) {
        report.contactsRemoved++;
        // Removed on purpose: not one the download's end keeps as discovered.
        _contacts.removeWhere((c) => c.publicKeyHex == stale[i]);
        _knownContactKeys.remove(stale[i]);
      }
      await Future.delayed(frameGap);
    }
    onProgress?.call(RestoreStep.removeContacts, stale.length, stale.length);
    // Saved now: the SELF_INFO below reloads the list from the saved copy, and
    // a contact removed here must not come back as one the radio dropped.
    if (report.contactsRemoved > 0) await _persistContacts();

    // Null means a pre-1.14 radio, which only had 1-byte path hashes.
    final hashWidth = (backup.pathHashMode ?? 0) + 1;
    for (var i = 0; i < restorable.length; i++) {
      onProgress?.call(RestoreStep.contacts, i, restorable.length);
      final bc = restorable[i];
      final contact = bc.contact;
      final advertTs = bc.lastAdvertTimestamp;
      final frame = buildUpdateContactPathFrame(
        contact.publicKey,
        contact.pathOverrideBytes ?? contact.path,
        contact.pathOverride ?? contact.pathLength,
        contact.pathOverrideBytes != null
            ? contact.overrideHashSize(hashWidth)
            : contact.pathHashSize,
        type: contact.type,
        flags: contact.flags,
        name: contact.name,
        lat: contact.latitude,
        lon: contact.longitude,
        // lastmod 0 would make the contact invisible to every future sync
        // (the firmware never streams such rows) — let the device stamp
        // "now" instead.
        lastModified: contact.lastSeen.millisecondsSinceEpoch > 0
            ? contact.lastSeen
            : null,
        lastAdvertEpochSeconds: advertTs != null
            ? advertTs - 1
            : contact.lastSeen.millisecondsSinceEpoch ~/ 1000,
      );
      final ok = await _sendAndWaitForAck(
        frame,
        timeout: ackTimeout,
        expectsGenericAck: true,
      );
      if (ok) {
        report.contactsWritten++;
      } else {
        report.failures.add(_l10n.restore_contactNotAccepted(contact.name));
      }
      await Future.delayed(frameGap);
      if (ok && bc.rawAdvert != null) {
        if (await importContactAdvert(bc.rawAdvert!, timeout: ackTimeout)) {
          report.advertsReplayed++;
        }
        await Future.delayed(frameGap);
      }
    }
    onProgress?.call(
      RestoreStep.contacts,
      restorable.length,
      restorable.length,
    );
    // What the user wrote about these contacts lives on this device, not
    // the radio. A backup without it leaves the notes here as they are.
    for (final bc in backup.contacts) {
      final note = bc.note;
      if (note != null) {
        await _contactNoteStore.save(bc.contact.publicKeyHex, note);
      }
    }

    // 5. Resync the app's view of the radio (new identity included). The
    // radio serves one request protocol at a time, so the contact stream
    // must finish before the channel sync starts.
    onProgress?.call(RestoreStep.resync, 0, 1);
    await refreshDeviceInfo();
    // refreshDeviceInfo only SENDS the handshake frames. Processing the
    // SELF_INFO reply re-points every store at the restored identity and
    // reloads cached lists — let that land first, or it clobbers the table
    // the sync below is about to stream.
    if (report.identityRestored) {
      final selfDeadline = DateTime.now().add(const Duration(seconds: 30));
      while (selfPublicKeyHex != backup.publicKeyHex &&
          DateTime.now().isBefore(selfDeadline)) {
        await Future.delayed(const Duration(milliseconds: 250));
      }
      if (selfPublicKeyHex != backup.publicKeyHex) {
        report.failures.add(_l10n.restore_identityNotConfirmed);
      }
    }
    await getContacts();
    // A big table over BLE can stream for minutes; giving up early would
    // start the channel sync mid-stream (one request protocol at a time).
    final contactsDeadline = DateTime.now().add(const Duration(minutes: 4));
    while (_isLoadingContacts && DateTime.now().isBefore(contactsDeadline)) {
      await Future.delayed(const Duration(milliseconds: 250));
    }
    if (_isLoadingContacts || _contactDownloadCut) {
      report.failures.add(_l10n.restore_contactsStillSyncing);
    }
    await getChannels(force: true);
    onProgress?.call(RestoreStep.resync, 1, 1);
    return report;
  }

  bool hasValidLocation(double? latitude, double? longitude) {
    const double epsilon = 1e-6;
    final lat = latitude ?? 0.0;
    final lon = longitude ?? 0.0;
    return (lat.abs() > epsilon || lon.abs() > epsilon) &&
        lat >= -90.0 &&
        lat <= 90.0 &&
        lon >= -180.0 &&
        lon <= 180.0;
  }

  static const Duration _maxAdvertClockSkew = Duration(minutes: 5);

  /// The newest advert time heard per contact key. With the radio's record
  /// of the contact ([Contact.lastAdvertSecs]), or an unsaved contact's own
  /// stored advert, whichever is newer, an advert no newer than it brings
  /// only its path. An older one, which the firmware does not take either,
  /// also says it was heard now. Dropped where the radio's record starts
  /// again: a contact removed or added, a full download, another radio.
  final Map<String, int> _newestAdvertSecs = {};

  /// The advert time whose path each contact's inbound path is. Another copy
  /// of that advert, through other repeaters, leaves it: the radio keeps the
  /// first copy's too (Mesh.cpp drops the later ones as seen). Dropped with
  /// [_newestAdvertSecs] at a full download and for another radio.
  final Map<String, int> _inboundPathSecs = {};

  /// An advert heard live can't be older (or newer) than mesh transit time,
  /// so a timestamp outside [_maxAdvertClockSkew] means the sender's clock is
  /// wrong: use the receive time instead and flag the correction.
  ({DateTime time, bool corrected}) _parseAdvertTimestamp(int timestampSeconds) {
    final claimed = DateTime.fromMillisecondsSinceEpoch(timestampSeconds * 1000);
    final now = DateTime.now();
    if (claimed.difference(now).abs() > _maxAdvertClockSkew) {
      return (time: now, corrected: true);
    }
    return (time: claimed, corrected: false);
  }

  void _handlePayloadAdvertReceived(
    Uint8List rawPacket,
    Uint8List payload,
    Uint8List path,
    int pathLenRaw,
    int routeType,
    double snr,
  ) {
    final advert = BufferReader(payload);
    double? latitude;
    double? longitude;
    String name = '';
    String contactKeyHex = '';
    Uint8List publicKey = Uint8List(0);
    int type = 0;
    int timestamp = 0;
    bool hasLocation = false;
    bool hasName = false;
    try {
      publicKey = advert.readBytes(32);
      contactKeyHex = publicKey
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join();

      timestamp = advert.readInt32LE();
      advert.skipBytes(64); // Signature, checked below.
      final flags = advert.readByte();
      type = flags & 0x0F;
      hasLocation = (flags & 0x10) != 0;
      // For future use:
      //final hasFeature1 = (flags & 0x20) != 0;
      //final hasFeature2 = (flags & 0x40) != 0;
      hasName = (flags & 0x80) != 0;
      if (hasLocation && advert.remaining >= 8) {
        latitude = advert.readInt32LE() / 1e6;
        longitude = advert.readInt32LE() / 1e6;
      }
      // Validate location values if present
      hasLocation = hasValidLocation(latitude, longitude);

      if (hasName && advert.remaining > 0) {
        name = advert.readCString();
      }
    } catch (e) {
      appLogger.warn('Malformed advert frame: $e', tag: 'Connector');
      return;
    }

    if (!advertSignatureValid(payload)) {
      appLogger.warn('Advert with a bad signature dropped: $contactKeyHex',
          tag: 'Connector');
      return;
    }

    // A neighbour passing on a stored advert (firmware shareContactZeroHop:
    // zero hop with transport codes). The copy can be old, and it says nothing
    // about how the contact reaches us or when it last spoke, so it only
    // introduces a contact we have never heard of.
    final shared = _isSharedAdvertRoute(routeType, path.length);
    _lastSharedAdvert = shared ? (key: contactKeyHex, secs: timestamp) : null;

    // This radio's own advert is no contact, and its position comes from
    // SELF_INFO and the radio's telemetry only.
    if (listEquals(publicKey, _selfPublicKey)) return;

    // Check if this is a new contact
    final isNewContact = !_knownContactKeys.contains(contactKeyHex);

    if (shared &&
        (!isNewContact ||
            _discoveredContacts.any((c) => c.publicKeyHex == contactKeyHex))) {
      return;
    }

    final existingIndex = _contacts.indexWhere(
      (c) => c.publicKeyHex == contactKeyHex,
    );
    final row = _discoveredContacts
        .where((c) => c.publicKeyHex == contactKeyHex)
        .firstOrNull;
    // An unsaved contact's row keeps the newest advert taken from it: its
    // record, over a restart too. A row removed takes its record with it.
    final rowAdvert = existingIndex < 0 ? row?.rawPacket : null;
    // A record of 0 is a contact no advert has reached yet.
    final newest = shared
        ? null
        : [
            if (!isNewContact || row != null) _newestAdvertSecs[contactKeyHex],
            if (existingIndex >= 0) _contacts[existingIndex].lastAdvertSecs,
            if (rowAdvert != null) _advertTimestampFromBlob(rowAdvert),
          ].nonNulls.where((secs) => secs > 0).fold<int?>(
            null,
            (a, b) => math.max(a ?? b, b),
          );
    final pathOnly = newest != null && timestamp <= newest;
    final sameAdvert = _inboundPathSecs[contactKeyHex] == timestamp;
    if (!shared) _inboundPathSecs[contactKeyHex] = timestamp;
    if (newest != null && timestamp < newest) {
      appLogger.info(
        'Advert from $contactKeyHex older than the last from that key '
        '($timestamp < $newest): only its path and the time heard are '
        'taken',
        tag: 'Connector',
      );
    }
    if (!shared && !pathOnly) _newestAdvertSecs[contactKeyHex] = timestamp;

    final hopCount = PathHelper.pathLenHops(pathLenRaw);
    final hashSize = PathHelper.pathLenWidth(pathLenRaw);
    final claimedTime = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    final advertTime = shared && claimedTime.isBefore(DateTime.now())
        ? (time: claimedTime, corrected: false)
        : _parseAdvertTimestamp(timestamp);

    if (!_isLoadingContacts && !shared) {
      _localDiscoveredTimes[contactKeyHex] = DateTime.now();
    }

    if (isNewContact) {
      final heard = pathOnly ? row : null;
      // Another copy of the advert the row has: only the repeater it came
      // from is news.
      if (heard != null && sameAdvert) {
        _updateDirectRepeater(heard, snr, path, pathLenRaw);
        return;
      }
      // An advert taken for its path only leaves the row's own, and its type.
      final advert = heard?.rawPacket ?? rawPacket;
      final newContact = Contact(
        rawPacket: advert,
        publicKey: publicKey,
        name: heard?.name ?? name,
        type: heard?.type ?? type,
        pathLength: -1,
        pathHashSize: hashSize,
        path: Uint8List(0),
        inboundPath: path,
        inboundHopCount: shared ? null : hopCount,
        inboundPathHashSize: shared ? null : hashSize,
        latitude: heard != null ? heard.latitude : latitude,
        longitude: heard != null ? heard.longitude : longitude,
        lastSeen: heard?.lastSeen ?? advertTime.time,
        clockCorrected: heard?.clockCorrected ?? advertTime.corrected,
      );
      // The radio logs a packet before it decides, so this can only be a heard
      // row. A node it saves comes back as key-only ADVERT, fetched from there;
      // one it refuses comes back as NEW_ADVERT.
      _handleDiscovery(newContact, advert);
      if (shared) {
        notifyListeners();
      } else {
        _updateDirectRepeater(newContact, snr, path, pathLenRaw);
      }
      return;
    }

    if (existingIndex >= 0) {
      final existing = _contacts[existingIndex];
      final mergedLastMessageAt = existing.lastMessageAt.isAfter(DateTime.now())
          ? DateTime.now()
          : existing.lastMessageAt;
      // Position, name and the time last seen come from a newer advert.
      // With no earlier one on record to compare, only from one whose time
      // is within [_maxAdvertClockSkew] of ours.
      final unchecked = newest == null && advertTime.corrected;
      final fresh = !pathOnly && !unchecked;
      // An older stamp (a repeater rebooted with no clock restarts at its
      // base time) gives nothing of its name or position, but it was heard
      // now: it is seen now, by our clock. Another copy of the same advert
      // (the same stamp) says nothing new of when.
      final heardNow =
          newest != null && timestamp < newest && !_isLoadingContacts;
      if (unchecked) {
        appLogger.info(
          'Advert from ${existing.name} has a time off ours by more than '
          '${_maxAdvertClockSkew.inMinutes} min and none on record: its '
          'position and name are not taken',
          tag: 'Connector',
        );
      }

      // The firmware's route (path/pathLength) is untouched: an advert only
      // tells us how the contact reaches us. Another copy of the advert the
      // path came from only says which repeater it came from.
      final keepPath = sameAdvert && existing.inboundHopCount != null;
      _contacts[existingIndex] = existing.copyWith(
        latitude: fresh && hasLocation ? latitude : existing.latitude,
        longitude: fresh && hasLocation ? longitude : existing.longitude,
        name: fresh && hasName ? name : existing.name,
        inboundPath: keepPath ? null : path,
        inboundHopCount: keepPath ? null : hopCount,
        inboundPathHashSize: keepPath ? null : hashSize,
        lastMessageAt: mergedLastMessageAt,
        lastSeen: fresh
            ? advertTime.time
            : heardNow
            ? DateTime.now()
            : existing.lastSeen,
        clockCorrected: fresh
            ? advertTime.corrected
            : heardNow || existing.clockCorrected,
        pathOverride: existing.pathOverride, // Preserve user's path choice
        pathOverrideBytes: existing.pathOverrideBytes,
        pathOverrideHashSize: existing.pathOverrideHashSize,
      );

      _updateDirectRepeater(_contacts[existingIndex], snr, path, pathLenRaw);
      _persistContactsSoon();
    }
  }

  static bool _isSharedAdvertRoute(int routeType, int pathBytes) =>
      routeType == _routeTransportDirect && pathBytes == 0;

  void _updateDirectRepeater(
    Contact contact,
    double snr,
    Uint8List path,
    int pathLenRaw,
  ) {
    final hashSize = PathHelper.pathLenWidth(pathLenRaw);
    // The direct (last) hop's full hash identifies the repeater we heard.
    final pubkeyPrefix = PathHelper.lastHop(path, stride: hashSize) ??
        PathHelper.pubKeyPrefix(contact.publicKey, stride: hashSize);

    _directRepeaters.removeWhere((r) => r.isStale());

    //We can use adverts from chat and sensor nodes, but only if the advert has a path to get the last hop.
    if ((contact.type == advTypeChat || contact.type == advTypeSensor) &&
        path.isEmpty) {
      notifyListeners();
      return;
    }

    Uint8List? lastHopPublicKey;
    if (path.isEmpty) {
      lastHopPublicKey = contact.publicKey;
    } else {
      // An advert only gives us the last hop's 1-2 byte hash, so this is a
      // guess by construction. Taking the first contact that shared the hash
      // is what named a repeater 100 miles away as the one in the room; with
      // several matches we do not know which node we heard, so we keep the
      // hash and leave the entry unidentified rather than pick.
      final matches = RepeaterIdentityHelper.contactsMatchingHash(
        [..._contacts, ..._discoveredContacts],
        pubkeyPrefix,
      );
      if (matches.length == 1) {
        lastHopPublicKey = matches.first.publicKey;
      }
    }

    final tracked = _findTrackedRepeater(
      fullKey: lastHopPublicKey,
      hashPrefix: pubkeyPrefix,
    );

    if (tracked != null) {
      final repeater = tracked;
      repeater.update(snr);
      if (repeater.publicKey == null && lastHopPublicKey != null) {
        repeater.publicKey = lastHopPublicKey;
      }
    } else if (_makeRoomForDirectRepeater(answer: false)) {
      _directRepeaters.add(
        DirectRepeater(
          pubkeyPrefix: pubkeyPrefix,
          publicKey: lastHopPublicKey,
          snr: snr,
        ),
      );
    }
    notifyListeners();
  }

  /// Room for one more nearby repeater: [DirectRepeater.maxTracked] at
  /// most, weakest out first — but a repeater that answered the latest
  /// Discover is never pushed out by one only overheard, and an answer to
  /// it is always kept. A list left long by a busy Discover shrinks back
  /// once its answers are old.
  bool _makeRoomForDirectRepeater({required bool answer}) {
    const max = DirectRepeater.maxTracked;
    final evictable = _directRepeaters
        .where((r) => r.answeredScan != _discoverScan)
        .toList()
      ..sort(DirectRepeater.compare);
    while (_directRepeaters.length >= max && evictable.isNotEmpty) {
      _directRepeaters.remove(evictable.removeLast());
    }
    return _directRepeaters.length < max || answer;
  }

  /// Nearby repeaters, their Discover answers and the channel load belong
  /// to the radio that heard them: a different radio starts with none.
  void _forgetNearbyOfOtherRadio(String radioKey) {
    if (_nearbyRadioKey == radioKey) return;
    if (_nearbyRadioKey != null) {
      _directRepeaters.clear();
      _discoverStartedAt = null;
      channelLoad.clear();
    }
    _nearbyRadioKey = radioKey;
  }

  DirectRepeater? _findTrackedRepeater({
    Uint8List? fullKey,
    required List<int> hashPrefix,
  }) => DirectRepeater.findTracked(
    _directRepeaters,
    fullKey: fullKey,
    hashPrefix: hashPrefix,
  );

  void _handleAutoAddConfig(Uint8List frame) {
    final reader = BufferReader(frame);
    try {
      reader.skipBytes(1); // Skip the response code byte
      final flags = reader.readByte();
      _autoAddUsers = (flags & autoAddChatFlag) != 0;
      _autoAddRepeaters = (flags & autoAddRepeaterFlag) != 0;
      _autoAddRoomServers = (flags & autoAddRoomServerFlag) != 0;
      _autoAddSensors = (flags & autoAddSensorFlag) != 0;
      _overwriteOldest = (flags & autoAddOverwriteOldestFlag) != 0;
      _autoAddMaxHops = reader.remaining > 0 ? reader.readByte() : null; // v10+
    } catch (e) {
      appLogger.error('Failed to parse auto-add config: $e', tag: 'Connector');
    }
  }

  void _handleDiscovery(
    Contact contact,
    Uint8List rawPacket, {
    bool noNotify = false,
    bool rebuild = true,
  }) {
    final existingIndex = _discoveredContacts.indexWhere(
      (c) => c.publicKeyHex == contact.publicKeyHex,
    );

    final strippedFlags = contact.flags & ~contactFlagFavorite;

    // Update existing contact
    if (existingIndex >= 0) {
      final updated = _discoveredContacts[existingIndex].copyWith(
        rawPacket: rawPacket,
        name: contact.name,
        type: contact.type,
        pathLength: contact.pathLength,
        path: contact.path,
        pathHashSize: contact.pathHashSize,
        inboundPath: contact.inboundPath,
        inboundHopCount: contact.inboundHopCount,
        inboundPathHashSize: contact.inboundPathHashSize,
        latitude: contact.latitude,
        longitude: contact.longitude,
        lastSeen: contact.lastSeen,
        flags: strippedFlags,
        isActive: false,
      );
      _discoveredContacts[existingIndex] = updated;
      if (rebuild) notifyListeners();
      unawaited(_discoveryContactStore.upsertContacts([updated]));
      return;
    }

    appLogger.info('Discovered new contact: ${contact.name}', tag: 'Connector');
    final disContact = Contact(
      rawPacket: rawPacket,
      publicKey: contact.publicKey,
      name: contact.name,
      type: contact.type,
      pathLength: contact.pathLength,
      path: contact.path,
      pathHashSize: contact.pathHashSize,
      inboundPath: contact.inboundPath,
      inboundHopCount: contact.inboundHopCount,
      inboundPathHashSize: contact.inboundPathHashSize,
      latitude: contact.latitude,
      longitude: contact.longitude,
      lastSeen: contact.lastSeen,
      lastMessageAt: contact.lastMessageAt,
      isActive: false,
      flags: strippedFlags,
    );
    _discoveredContacts.add(disContact);

    unawaited(_discoveryContactStore.upsertContacts([disContact]));

    // Show notification for new contact (advertisement)
    if (_appSettingsService != null && !noNotify) {
      final settings = _appSettingsService!.settings;
      if (settings.notificationsEnabled && settings.notifyOnNewAdvert) {
        _notificationService.showAdvertNotification(
          contactName: contact.name,
          contactType: contact.typeLabel,
          contactId: contact.publicKeyHex,
        );
      }
    }
  }

  void removeAllDiscoveredContacts({bool includeRepeaters = false}) {
    final removed = [
      for (final c in _discoveredContacts)
        if (includeRepeaters || c.type != advTypeRepeater) c.publicKeyHex,
    ];
    _discoveredContacts.removeWhere((c) => removed.contains(c.publicKeyHex));
    unawaited(_discoveryContactStore.removeContacts(removed));
    // The names photos and Trex carried are facts about other nodes too.
    senderNames.clear();
    notifyListeners();
  }

  void removeDiscoveredContactsOlderThan(Duration maxAge, {bool includeRepeaters = false}) {
    final cutoff = DateTime.now().subtract(maxAge);
    final removed = [
      for (final c in _discoveredContacts)
        if ((includeRepeaters || c.type != advTypeRepeater) &&
            c.lastSeen.isBefore(cutoff))
          c.publicKeyHex,
    ];
    _discoveredContacts.removeWhere((c) => removed.contains(c.publicKeyHex));
    unawaited(_discoveryContactStore.removeContacts(removed));
    notifyListeners();
  }

  /// The repeaters [removeRepeaters] takes, by key: all but favorites, or
  /// only those last heard ([heardAt], as Manage Repeaters shows it) more
  /// than [maxAge] ago.
  Set<String> repeatersToRemove({Duration? maxAge}) {
    final cutoff = maxAge != null ? DateTime.now().subtract(maxAge) : null;
    return {
      for (final c in allContacts)
        if (c.type == advTypeRepeater &&
            !c.isFavorite &&
            (cutoff == null || heardAt(c).isBefore(cutoff)))
          c.publicKeyHex,
    };
  }

  Future<void> removeRepeaters({Duration? maxAge}) async {
    if (!isConnected) return;
    final keys = repeatersToRemove(maxAge: maxAge);

    final toRemove = _contacts
        .where((c) => keys.contains(c.publicKeyHex))
        .toList();

    for (final contact in toRemove) {
      await sendFrame(
        buildRemoveContactFrame(contact.publicKey),
        expectsGenericAck: true,
      );
      await Future.delayed(const Duration(milliseconds: 50));
      _contacts.removeWhere((c) => c.publicKeyHex == contact.publicKeyHex);
      _knownContactKeys.remove(contact.publicKeyHex);
      _newestAdvertSecs.remove(contact.publicKeyHex);

      _messageStore.clearMessages(contact.publicKeyHex);
      _noteHistoryClear('contact', contact.publicKeyHex, 'clear');
    }

    final removedDiscovered = [
      for (final c in _discoveredContacts)
        if (keys.contains(c.publicKeyHex)) c.publicKeyHex,
    ];
    _discoveredContacts.removeWhere(
        (c) => removedDiscovered.contains(c.publicKeyHex));

    unawaited(_persistContacts());
    unawaited(_discoveryContactStore.removeContacts(removedDiscovered));
    notifyListeners();
  }


  /// False when nothing went out. The radio keeps a contact's advert only if
  /// it has heard one since saving the contact, and refuses without it. It
  /// refuses with ERR_CODE_TABLE_FULL, which here says nothing about table space.
  Future<bool> shareContactZeroHop(Uint8List contactPubKey) async {
    if (!isConnected) return false;
    _shareReplyPending = true;
    try {
      return await _sendAndWaitForAck(
        buildZeroHopContact(contactPubKey),
        expectsGenericAck: true,
      );
    } finally {
      _shareReplyPending = false;
    }
  }

  /// Records the companion that just answered (HistoryRecordStore), its
  /// name as it is now: a settings re-read after a rename comes here too.
  void _noteCompanion(String nodeName) {
    final key = _selfPublicKey;
    final transport = _activeTransport;
    if (key == null) return;
    final (name, ref) = switch (transport) {
      MeshCoreTransportType.bluetooth => ('ble', _device?.remoteId.toString()),
      MeshCoreTransportType.usb => ('usb', _lastUsbPort),
      MeshCoreTransportType.tcp => (
        'tcp',
        _lastTcpHost == null ? null : '$_lastTcpHost:$_lastTcpPort',
      ),
    };
    unawaited(HistoryRecordStore.instance.noteCompanion(
      publicKeyHex: pubKeyToHex(key),
      nodeName: nodeName,
      transport: name,
      deviceRef: ref,
    ));
  }

  /// Records a user's clear of a conversation's history on this companion,
  /// kind 'channel' or 'contact' (HistoryRecordStore).
  void _noteHistoryClear(
    String kind,
    String convKey,
    String action, {
    int? beforeUs,
  }) {
    unawaited(HistoryRecordStore.instance.noteClear(
      kind: kind,
      convKey: convKey,
      scope: kind == 'channel'
          ? _channelMessageStore.publicKeyHex
          : _messageStore.publicKeyHex,
      action: action,
      beforeUs: beforeUs,
    ));
  }

  /// Deletes the chat's history on this device, or with [olderThan] only
  /// what arrived longer ago than that; newer messages keep their unread
  /// state.
  void clearMessagesForContact(Contact contact, {Duration? olderThan}) {
    final contactKeyHex = contact.publicKeyHex;
    if (olderThan != null) {
      final cutoff = DateTime.now().subtract(olderThan);
      unawaited(_messageStore.clearMessagesOlderThan(contactKeyHex, cutoff));
      _noteHistoryClear(
        'contact',
        contactKeyHex,
        'older_than',
        beforeUs: cutoff.microsecondsSinceEpoch,
      );
      return;
    }
    _noteHistoryClear('contact', contactKeyHex, 'clear');
    unawaited(_messageStore.clearMessages(contactKeyHex));
    markContactRead(contactKeyHex);
    notifyListeners();
  }

  void clearMessagesForChannel(int channelIndex, {Duration? olderThan}) {
    // Explicit user clear — the only whole-history deletion besides
    // deleting the channel itself.
    final channel = _findChannelByIndex(channelIndex);
    if (channel == null) return;
    if (olderThan != null) {
      final cutoff = DateTime.now().subtract(olderThan);
      unawaited(_channelMessageStore.clearChannelMessagesOlderThan(
        channel.idKey,
        cutoff,
      ));
      _noteHistoryClear(
        'channel',
        channel.idKey,
        'older_than',
        beforeUs: cutoff.microsecondsSinceEpoch,
      );
      return;
    }
    unawaited(_channelMessageStore.clearChannelMessages(channel.idKey));
    _noteHistoryClear('channel', channel.idKey, 'clear');
    markChannelRead(channelIndex);
    notifyListeners();
  }

  /// Changes the named auto-add settings and keeps the rest. The new values
  /// are held at once, so a second change right after this one keeps the first.
  /// Nothing is read back here: a reply to an earlier read could land between
  /// two changes and bring the old values back.
  Future<void> setAutoAddConfig({
    bool? users,
    bool? repeaters,
    bool? rooms,
    bool? sensors,
    bool? overwriteOldest,
  }) async {
    _autoAddUsers = users ?? _autoAddUsers;
    _autoAddRepeaters = repeaters ?? _autoAddRepeaters;
    _autoAddRoomServers = rooms ?? _autoAddRoomServers;
    _autoAddSensors = sensors ?? _autoAddSensors;
    _overwriteOldest = overwriteOldest ?? _overwriteOldest;
    await sendFrame(
      buildSetAutoAddConfigFrame(
        autoAddChat: _autoAddUsers,
        autoAddRepeater: _autoAddRepeaters,
        autoAddRoomServer: _autoAddRoomServers,
        autoAddSensor: _autoAddSensors,
        overwriteOldest: _overwriteOldest,
        maxHops: _autoAddMaxHops,
      ),
      expectsGenericAck: true,
    );
    notifyListeners();
  }

  Future<void> enableOverwriteOldest() async {
    if (!isConnected) return;
    _overwriteOldest = true;
    await sendFrame(
      buildSetAutoAddConfigFrame(
        autoAddChat: _autoAddUsers,
        autoAddRepeater: _autoAddRepeaters,
        autoAddRoomServer: _autoAddRoomServers,
        autoAddSensor: _autoAddSensors,
        overwriteOldest: true,
      ),
      expectsGenericAck: true,
    );
    notifyListeners();
  }
}

const int _phRouteMask = 0x03;
const int _phTypeShift = 2;
const int _phTypeMask = 0x0F;
const int _phVerShift = 6;
const int _phVerMask = 0x03;

const int _routeTransportFlood = 0x00;
const int _routeFlood = 0x01;
const int _routeTransportDirect = 0x03;

const int _payloadTypeTxtMsg = 0x02;
const int _payloadTypeGroupText = 0x05;
const int _payloadTypeGroupData = 0x06;
const int _cipherMacSize = 2;

class _RawPacket {
  final int header;
  final int routeType;
  final int payloadType;
  final int payloadVer;
  final int pathLenRaw;
  final Uint8List pathBytes;
  final Uint8List payload;

  /// The first transport code: the region a scoped flood carries. Null
  /// without transport codes; 0 counts as no region.
  final int? regionCode;

  _RawPacket({
    required this.header,
    required this.routeType,
    required this.payloadType,
    required this.payloadVer,
    required this.pathLenRaw,
    required this.pathBytes,
    required this.payload,
    this.regionCode,
  });

  bool get isFlood =>
      routeType == _routeFlood || routeType == _routeTransportFlood;

  int get hopCount => PathHelper.pathLenHops(pathLenRaw);

  int get hashSize => PathHelper.pathLenWidth(pathLenRaw);
}

/// A flooded DM or room post to this radio, as its raw copy was logged.
class _FloodedText {
  final DateTime at;

  /// The sender's first key byte (the payload's second byte).
  final int srcByte;

  /// The frame's signed SNR byte, which a V3 message frame repeats.
  final int snrByte;
  final int pathLenRaw;
  final Uint8List pathBytes;

  /// The same in every copy of one flood: tells copies of a packet apart
  /// from another packet.
  final Uint8List payload;

  _FloodedText({
    required this.at,
    required this.srcByte,
    required this.snrByte,
    required this.pathLenRaw,
    required this.pathBytes,
    required this.payload,
  });
}

/// What the connector made of a channel message it took in: whether it was
/// new, and whether it replies to a message of mine.
typedef _Ingested = ({bool isNew, bool repliesToMine});

const _Ingested _notNew = (isNew: false, repliesToMine: false);

class _ParsedText {
  final String senderName;
  final String text;

  _ParsedText({required this.senderName, required this.text});
}

class _RepeaterAckContext {
  final String contactKeyHex;
  final PathSelection selection;
  final int pathLength;
  final int messageBytes;
  Timer? timeout;

  _RepeaterAckContext({
    required this.contactKeyHex,
    required this.selection,
    required this.pathLength,
    required this.messageBytes,
  });
}

class _PendingCommandAck {
  final int commandCode;
  final String? channelSendQueueId;

  /// The write's place in order ([MeshCoreConnector._writeSeq]), and when
  /// it went.
  final int seq;
  final DateTime sentAt = DateTime.now();

  // The sender stopped waiting for this reply. It may still come.
  DateTime? givenUpAt;

  /// Completed with the OK or ERR that pops this entry, for a sender
  /// waiting on its own reply.
  final Completer<Uint8List>? reply;

  _PendingCommandAck({
    required this.commandCode,
    required this.seq,
    this.channelSendQueueId,
    this.reply,
  });

  void complete(Uint8List frame) {
    final waiting = reply;
    if (waiting != null && !waiting.isCompleted) waiting.complete(frame);
  }
}

/// What an SOS heard again is to the card its sender has open
/// ([MeshCoreConnector.sosCopyOf]).
enum SosCopy {
  /// A copy of one already held, through another repeater.
  relayed,

  /// A repeat newer than the card: the card takes it.
  newer,

  /// A repeat older than the card, arriving late: nothing shown changes.
  older,

  /// Not this card's: a new SOS, after a cancel or a long silence.
  apart,
}

/// A group of [MeshCoreConnector.sendChannelPackets].
class _ChannelPacketGroup {
  _ChannelPacketGroup({
    required this.id,
    required this.idKey,
    required this.dataType,
    required this.again,
    required this.same,
    required this.zeroHop,
    this.once = false,
    this.againWithin,
    this.againUntil,
    this.onPacket,
    this.onCopy,
  });

  final String id;

  /// Each packet goes once, done with when the radio has it.
  final bool once;

  /// The channel's identity: its slot can move on a resync.
  final String idKey;
  final int dataType;
  final Uint8List? Function(Uint8List packet, int sendsBefore) again;
  final bool Function(Uint8List copy, Uint8List sent) same;
  final bool zeroHop;
  final Duration? againWithin;
  final DateTime? againUntil;

  /// When its first packet went to the radio.
  DateTime? startedAt;

  /// Until when its packets may go again: [againUntil], or [againWithin] of
  /// its first packet; null for no limit.
  DateTime? get againDeadline {
    if (againUntil != null) return againUntil;
    final within = againWithin, started = startedAt;
    return within == null || started == null ? null : started.add(within);
  }

  /// Completes when it is stopped ([MeshCoreConnector.stopChannelPackets]).
  final Completer<void> stopped = Completer<void>();
  final void Function(int index, ChannelPacketStep step)? onPacket;
  final void Function(int index, Uint8List path, int pathHashSize)? onCopy;
}

/// One packet of a [_ChannelPacketGroup], while it goes and is listened for.
class _ChannelPacket {
  _ChannelPacket(this.group, this.index, this.blob);

  final _ChannelPacketGroup group;
  final int index;

  /// As handed over: each send goes as the group's again of it.
  final Uint8List blob;

  /// How many times it went to the radio.
  int sends = 0;

  /// The copies of it that went to the radio, as they went.
  final List<Uint8List> sent = [];

  /// When it last went to the radio.
  DateTime? lastHandedOver;

  /// The one more send after only one repeater carried it.
  bool oneMore = false;

  /// It waits for a repeater that hears this radio
  /// ([MeshCoreConnector._waitForHearer]).
  bool waitingForHearer = false;

  /// It waited so once already: it doesn't again.
  bool waitedForHearer = false;

  /// Ends that wait when the group's time to go again is over.
  Timer? hearerWaitEnd;

  /// Completes when it is done with: heard, out of retries, sent once more,
  /// or failed.
  final Completer<void> done = Completer<void>();

  /// Why it failed, when it did.
  ChannelPacketsFailed? failure;

  /// Its send id, as the observer server is asked about it.
  String get id => '${group.id}/${index + 1}';

  void settle() {
    waitingForHearer = false;
    hearerWaitEnd?.cancel();
    hearerWaitEnd = null;
    if (!done.isCompleted) done.complete();
  }
}

/// The copy of a flooded MeshTrax DM heard best so far, while its ACK waits.
class _MeshTraxFloodCopy {
  _MeshTraxFloodCopy(this.packet, this.travelled, this.snrByte);

  _RawPacket packet;
  ({Uint8List start, Uint8List? end})? travelled;
  int snrByte;
}

/// An ACK of mine listened for as it is passed on
/// ([MeshCoreConnector._watchAck]).
class _AckSent {
  _AckSent(
    this.contact,
    this.route, {
    required this.what,
    required this.listened,
    this.message,
    this.tryKey,
  });

  final Contact contact;

  /// The route it went on; null: by flood.
  final PathSelection? route;

  /// Which ACK, for the log: "MeshTrax ACK", "radio's ACK", "second ACK".
  final String what;

  /// This radio could listen for its pass-on: it heard the first repeater
  /// lately, so the ACK counts in that repeater's record.
  final bool listened;

  /// The message and try a MeshTrax ACK answers.
  final String? message;
  final String? tryKey;

  /// Runs while its pass-on is listened for.
  Timer? watch;

  /// When it went, then when its watch ended.
  DateTime at = DateTime.now();

  /// Its pass-on counted as carried.
  bool carried = false;
}

/// A try of a DM of mine, as it went: for Pathfinder whether its delivery
/// shows an end, and whether their next DM leaves it out.
class _MyTry {
  _MyTry(this.contactKey, this.stamp, this.code, this.wire, this.text,
      this.textBytes, this.routeBytes,
      {this.number, required this.showsEnd});

  /// Its contact, the time its DM carries, the ACK code it expects and the
  /// number it went out with ([MeshCoreConnector._tryId]).
  final String contactKey;
  final int stamp;
  final int code;
  final int wire;

  final String text;

  /// The text as it went, and the route it went on, in bytes (null: a
  /// flood).
  final int textBytes;
  final int? routeBytes;

  /// The number of the MeshTrax DM it went as; null: a standard DM.
  final int? number;
  bool get meshTrax => number != null;

  /// Its delivery shows which copy they opened.
  final bool showsEnd;

  /// When it went.
  DateTime at = DateTime.now();

  /// The route it was told failed on at its timeout: its ACK wait ended.
  PathSelection? failedOn;

  /// Their next DM left it out, and Pathfinder was told.
  bool notArrived = false;

  /// It arrived: its ACK came, on time or late, or their ACK or DM names
  /// it. Kept so, until it ages out, so a name by time is not taken for
  /// another message of the same second ([MeshCoreConnector._meshTraxAckHeard]).
  bool arrived = false;
}
