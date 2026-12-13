import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:crypto/crypto.dart';
import '../helpers/path_helper.dart';
import '../helpers/timeout_helper.dart';
import '../models/contact.dart';
import '../models/message.dart';
import '../models/path_selection.dart';
import '../connector/meshcore_protocol.dart';
import 'app_settings_service.dart';
import 'app_debug_log_service.dart';
import 'dm_measure_log.dart';

class _AckHistoryEntry {
  final String messageId;
  final List<int> ackHashes;
  final DateTime timestamp;

  _AckHistoryEntry({
    required this.messageId,
    required this.ackHashes,
    required this.timestamp,
  });
}

/// One try of a message on the air: the size of its packet, and what was
/// heard of it. Every copy of a try is the same packet, so what is heard
/// of any copy is heard of the try.
class _Try {
  /// Its packet as sent, path and all: the sender's own count for a
  /// MeshTrax DM, a standard DM's worked out from its text.
  int packetBytes = 0;

  /// It went as a flood, as the radio says ([MessageRetryService
  /// .updateMessageFromSent]): a rung planned on a route floods when the
  /// radio holds none.
  bool flood = false;

  /// A repeater's copy of it can be heard: its first repeater's (routed)
  /// or any repeater's (a flood), and was listened for.
  bool listened = false;

  /// Routed: how many hops of its route were heard passing it on. A flood:
  /// 1 once a repeater's copy was heard.
  int heard = 0;

  /// Routed: a second copy was asked for, and the radio took it.
  bool copyAsked = false;
  bool copyTaken = false;

  /// A copy of its packet, routed or flood, was asked for and the radio has
  /// not taken it yet: it may still wait for quiet air.
  bool copyWaiting = false;

  /// The watch for its last copy ran out with nothing heard. Only a guess
  /// until its ACK wait ends ([MessageRetryService._handleTimeout]): a copy
  /// heard late clears it.
  bool unheard = false;
}

/// (messageId, timestamp, attemptIndex, pathLength) — stored per ACK hash
/// for O(1) lookup, so a late PUSH_CODE_SEND_CONFIRMED credits the attempt
/// it belongs to and the route kind (-1 flood) that attempt used.
typedef AckHashMapping = ({
  String messageId,
  DateTime timestamp,
  int attemptIndex,
  int? pathLength,
});

class RetryServiceConfig {
  final FutureOr<void> Function(Contact, String, int, int) sendMessage;
  // Writes the attempt's route and runs the send with no other route write
  // in between (the connector's sendOnRoute). Without it the service writes
  // the route itself and then sends.
  final Future<void> Function(
      Contact, PathSelection, Future<void> Function() send)? sendOnRoute;
  final void Function(String, Message) addMessage;
  final void Function(Message) updateMessage;
  final Function(Contact)? clearContactPath;
  // (contact, path bytes, hop count, hash width of the bytes)
  final Function(Contact, Uint8List, int, int)? setContactPath;
  final int Function(int pathLength, int messageBytes, {Contact? contact})?
  calculateTimeout;
  final Uint8List? Function()? getSelfPublicKey;
  // The radio's on-air hash width: the width a user override is written at.
  final int Function()? pathHashByteWidth;
  // LoRa airtime of a packet of this many bytes at the radio's settings:
  // sizes the wait for a repeater's copy of my own flood.
  final int Function(int packetBytes)? estimateAirtime;
  final String Function(Contact, String)? prepareContactOutboundText;
  // The time a DM to this contact carries on the air for one stamped this
  // second: a room's is on the radio's clock. Its ACK is hashed over it.
  final int Function(Contact, int timestampSeconds)? wireTimestampFor;
  // A message to this contact was just delivered by a flood attempt.
  final Function(Contact)? onFloodDelivered;
  // Pathfinder's ranked routes to a contact, best first; null while it is off.
  final List<PathSelection>? Function(Contact)? graphRoutes;
  // How long ago a repeater other than the one named, that may start a
  // route now, proved it hears this radio; null: none has, or Pathfinder
  // is off.
  final Duration? Function(String repeaterHash)? otherStartProvedAgo;
  // How long ago the repeater named last proved it hears this radio; null:
  // never, or Pathfinder is off.
  final Duration? Function(String repeaterHash)? startProvedAgo;
  // How one direct attempt ended: the route it went on, whether its ACK
  // came, and how many hops of the route were heard passing it on (0: the
  // first repeater was listened for and not heard; null: nobody could be
  // listened for).
  final void Function(Contact, PathSelection, bool delivered,
      int? tripTimeMs, int? hopsHeard)? onAttemptResult;
  // A direct attempt told failed ([onAttemptResult]) was acked after all:
  // its ACK was late, and the failure is taken back. [hopsHeard] as it was
  // told.
  final void Function(Contact, PathSelection, int? hopsHeard)?
      onArrivedAfterAll;
  // A silent try's message went again at once on a route from another
  // start that proved itself moments ago ([MessageRetryService._rerouteNow]).
  final void Function(Contact)? onWentAgainAtOnce;
  // Pathfinder may ask for a moment before a message's first attempt: the
  // time a Discover's answers take, where it does not know who hears this
  // radio. Null: send now.
  final Future<void>? Function(Contact)? beforeFirstAttempt;
  // Whether the repeater [hop] ([width] bytes) would be heard passing a
  // routed DM of mine on: the app can read its own packets in the radio's
  // RX log, and that repeater was heard lately.
  final bool Function(List<int> hop, int width)? hearsPassOnBy;
  // Asks which repeaters hear this radio (a Discover: zero hop, no flood).
  // A message waiting for a repeater asks when one is heard
  // ([MessageRetryService.noteRepeaterHeard]).
  final void Function()? askWhoHearsMe;
  // Something besides a DM waits for a repeater that hears this radio (a
  // photo's packet): a repeater heard asks for it too, on the same clock.
  final bool Function()? othersWaitForHearer;
  // A repeater was heard hearing this radio ([MessageRetryService
  // .noteHeardByRepeater]): whatever else waits for one may go.
  final void Function()? onHeardByRepeater;
  // A repeater was heard passing a routed attempt on, for the first time:
  // the first repeater of its route heard this radio.
  final void Function(Contact, PathSelection)? onPassedOn;
  // An attempt is about to go out: Pathfinder gates my own echoes on it.
  final void Function(Contact, PathSelection, int attempt)? onAttemptStarted;
  // The radio confirmed an ACK for a message to this contact (uint32 hash).
  final void Function(Contact, int ackHash)? onAckMatched;
  // The last ladder to this contact (pubkey hex) ended: the route it left
  // on the radio is no longer the ladder's to hold. [delivered] is that
  // last message's outcome; a ladder that ran out cleared the route, and
  // the graph hears of its failures only after [lateAckGrace].
  final void Function(String contactKey, {required bool delivered})?
      onLadderEnded;
  // One message's ladder is over: delivered or not, and whether a repeater
  // was heard echoing a flood of it (null: no flood of it was observable).
  final void Function(String contactKey,
      {required bool delivered, required bool? echoHeard})? onSendOutcome;
  // A flood attempt that went on the air ended: its ACK came, or its wait
  // ran out. Floods are never reported through onAttemptResult (nothing
  // to judge a route by), but Pathfinder still needs to know.
  final void Function(Contact, {required bool delivered})? onFloodAttemptEnded;
  // The longest the sender may hold a copy back for a quiet radio. It
  // says when the radio takes the copy ([MessageRetryService.radioTakes]).
  final int maxSendHoldMs;
  final AppSettingsService? appSettingsService;
  final AppDebugLogService? debugLogService;
  // The measurement lines: each try, its end, every ACK, every pass-on.
  final MeasureLog? measureLog;

  const RetryServiceConfig({
    required this.sendMessage,
    this.sendOnRoute,
    required this.addMessage,
    required this.updateMessage,
    this.clearContactPath,
    this.setContactPath,
    this.calculateTimeout,
    this.getSelfPublicKey,
    this.pathHashByteWidth,
    this.estimateAirtime,
    this.prepareContactOutboundText,
    this.wireTimestampFor,
    this.onFloodDelivered,
    this.graphRoutes,
    this.otherStartProvedAgo,
    this.startProvedAgo,
    this.onAttemptResult,
    this.onArrivedAfterAll,
    this.onWentAgainAtOnce,
    this.beforeFirstAttempt,
    this.hearsPassOnBy,
    this.askWhoHearsMe,
    this.othersWaitForHearer,
    this.onHeardByRepeater,
    this.onPassedOn,
    this.onAttemptStarted,
    this.onAckMatched,
    this.onLadderEnded,
    this.onSendOutcome,
    this.onFloodAttemptEnded,
    this.maxSendHoldMs = 0,
    this.appSettingsService,
    this.debugLogService,
    this.measureLog,
  });
}

/// Sends a contact message and retries it until an ACK arrives.
///
/// With Pathfinder able to route, the ladder is planned by [planAttempts]:
/// Pathfinder's best route twice, then its next, then floods; the radio's
/// stored route is never tried. Otherwise (Pathfinder off, a user
/// override, a manual resend) each attempt is resolved from the live
/// contact: the known route (the override, else the firmware's) gets one
/// try, two at 4 or more attempts, then floods. A flood resets the path,
/// which is also how the firmware re-learns the route. The app writes a
/// route to the radio only for a Pathfinder route or a user override,
/// never for the firmware's own.
class MessageRetryService extends ChangeNotifier {
  static const int maxAckHistorySize = 100;
  static const int retryBackoffMs = 5000;
  static const Duration lateAckGrace = Duration(minutes: 5);
  int _maxRetries = 3;

  /// Read live from settings so a slider change applies to the next send.
  int get maxRetries =>
      (_config?.appSettingsService?.settings.maxMessageRetries ?? _maxRetries)
          .clamp(1, 5);

  final Map<String, Timer> _timeoutTimers = {};
  final Map<String, Message> _pendingMessages = {};
  final Map<String, Contact> _pendingContacts = {};
  // Pathfinder's ladder, by attempt index, for the messages in
  // [_pathfinderLadders]. The rest (Pathfinder off, a user override, a
  // manual resend) resolve each attempt from the live contact, as before
  // Pathfinder.
  final Map<String, List<PathSelection>> _plans = {};
  final Set<String> _pathfinderLadders = {};
  final Set<String> _floodFirst = {};
  // Texts too long for the firmware's fifth attempt
  // (maxTextBytesForLateAttempt): their ladder stops at four.
  final Set<String> _nearMaxText = {};
  // What each attempt actually went out on, and which attempts the radio
  // accepted (RESP_CODE_SENT): only those were on the air.
  final Map<String, Map<int, PathSelection>> _attemptRoutes = {};
  final Map<String, Set<int>> _onAir = {};
  // Attempts already reported to Pathfinder as failed, at their timeout.
  final Map<String, Set<int>> _reported = {};
  // Each failure Pathfinder was told of, by attempt: the route, and the
  // tries on the wire it stood for (an attempt can go again, on another
  // route too, and its ACK code stays the same). An ACK of one of those
  // takes the failure back ([_reportAttempts]).
  final Map<String,
          Map<int, List<({PathSelection route, Set<int> wires, int? hops})>>>
      _toldFailed = {};
  // Each try on the air, by attempt index ([_Try]), and the watch for the
  // first repeater of the routed try in flight ([_armPassOnWatch]).
  final Map<String, Map<int, _Try>> _tries = {};
  final Map<String, Timer> _passOnTimers = {};

  _Try _try(String messageId, int rung) =>
      (_tries[messageId] ??= {})[rung] ??= _Try();
  // Waiting for a repeater: the watch for a repeater's copy of a flood
  // in flight, how long it was, when a message was parked for lack of one,
  // and how often it has been sent again on a repeater coming into range.
  final Map<String, Timer> _echoTimers = {};
  final Map<String, int> _echoWaitMs = {};
  // Parked messages: false until their cooldown has run.
  final Map<String, bool> _parkedReady = {};
  final Map<String, Timer> _cooldownTimers = {};
  final Map<String, int> _autoResends = {};
  // How often a flood nobody passed on went out again at once, a repeater
  // having been heard within [quickResendWindow] (see [_park]).
  final Map<String, int> _quickResends = {};
  static const int maxQuickResends = 2;
  static const Duration quickResendWindow = Duration(minutes: 1);
  // How often a routed try whose first repeater stayed silent went again
  // at once by another repeater that had just proved it hears this radio
  // (see [_neverCarried]).
  final Map<String, int> _quickReroutes = {};
  // By message, the first repeaters its tries found silent: a quick reroute
  // never goes back to one (final review, 2026-12-12).
  final Map<String, Set<String>> _silentStarts = {};
  // Messages that went again once after a silence, their repeater having
  // proved itself moments before ([_goAgainAfterSilence]).
  final Set<String> _wentAgainAfterSilence = {};
  // ...and when the pause after that first silence would have ended.
  final Map<String, ({int rung, DateTime ends})> _silenceFloor = {};
  static const int maxQuickReroutes = 2;
  static const Duration rerouteProofWindow = Duration(minutes: 2);

  // Per contact: routed attempts in a row that got no ACK, and when the
  // last of them was. Attempts that never left my first repeater are not
  // counted.
  final Map<String, ({int count, DateTime at})> _unanswered = {};

  /// After this many routed attempts in a row to a contact got no ACK, a
  /// ladder to them tries only Pathfinder's best route before it floods,
  /// until a routed attempt is answered. A contact who has moved and sends
  /// nothing keeps the old way back to this radio: their radio takes a
  /// routed DM and its ACK goes nowhere, so every route to them looks
  /// dead, and only a flood gets an answer (simulator, 2026-11-24: none of
  /// 60 routed tries to such a contact was answered, and with three
  /// routes tried before each flood a DM took twice as long as before).
  static const int bestRouteOnlyAfter = 3;

  /// How long that count is remembered after the last such attempt.
  static const Duration unansweredMemory = Duration(hours: 1);

  int _unansweredTo(String contactKey) {
    final seen = _unanswered[contactKey];
    if (seen == null) return 0;
    final since = _now().difference(seen.at);
    return since.isNegative || since > unansweredMemory ? 0 : seen.count;
  }

  // The attempt numbers those sends went out with, and the number the
  // radio was last given for each message, with the attempt it was for.
  final Map<String, Set<int>> _resendAttempts = {};
  final Map<String, int> _wireAttempts = {};
  final Map<String, int> _wireRungs = {};
  // For each message, the try every attempt number it went out with
  // belongs to: a resend's number is above the ladder's, and a copy heard
  // later is filed under its try by it, not under the number itself.
  final Map<String, Map<int, int>> _rungOfWire = {};
  // ...and the routes each of those sends went on, as the radio took
  // them: a try that goes again can go on another route under the same
  // rung, and a try's second copy on a route chosen again while it waited
  // for quiet air (final review, 2026-12-12).
  final Map<String, Map<int, List<PathSelection>>> _routeOfWire = {};
  // Earlier sends of a message a copy of was heard of, after their try
  // went again: each proves its first repeater once.
  final Set<String> _earlierSendsHeard = {};
  // Every send the radio took for each ACK code: the firmware hashes only
  // an attempt's low two bits into its ACK (composeMsgPacket), so attempts
  // 0 and 4 of one DM share a code, as a rung and its resends do.
  // [blind]: the receiver's ACK names no attempt for this send (see
  // _blindAttemptByte).
  final Map<String, List<({int rung, int wire, bool flood, bool blind})>>
      _sendsByAck = {};

  /// Whether the receiver's ACK carries no attempt byte worth reading for a
  /// send of [textBytes] (as sent) at attempt [wire]: at 0-3 the byte comes
  /// after the text, and when the 5 header bytes plus the text fill their
  /// AES blocks exactly there is no padding there, so the receiver reads
  /// past its decrypted bytes (Mesh.cpp, `data[MAX_PACKET_PAYLOAD]`).
  static bool _blindAttemptByte(int wire, int textBytes) =>
      wire <= 3 && (5 + textBytes) % 16 == 0;

  /// Sends a waiting message gets on a repeater being heard hearing this
  /// radio, outside Max Message Retries; after that its ladder moves on.
  /// Each is a new packet on a route planned afresh.
  static const int maxAutoResends = 10;

  /// While a message waits, how often this radio may ask which repeaters
  /// hear it (owner, 2026-11-30: once a minute at most).
  static Duration askPace = const Duration(minutes: 1);
  DateTime? _askedAt;

  /// Floor between one parked send and the next, on top of the echo wait.
  static const int repeaterCooldownMs = 30000;

  /// A flood nobody echoed is parked only when a repeater was heard this
  /// recently. With none heard for longer, none is near: waiting for one
  /// would hold the message, and every later one to the contact, so it
  /// goes on up its ladder like any other and fails if no ACK comes.
  static const Duration repeaterHeardWindow = Duration(minutes: 10);

  /// A waiting message that no repeater has heard for this long fails,
  /// so the messages queued behind it to the same contact can go. The
  /// default of the setting (owner, 2026-11-30: "a setting and default to
  /// 1 hr").
  static const Duration parkLimit = Duration(hours: 1);

  /// The limit as set.
  Duration get waitLimit {
    final minutes =
        _config?.appSettingsService?.settings.messageWaitLimitMinutes;
    return minutes == null ? parkLimit : Duration(minutes: minutes);
  }
  final Map<String, Timer> _parkLimitTimers = {};
  final DateTime Function() _now;
  DateTime? _repeaterHeardAt;

  /// Whether a repeater was heard within [repeaterHeardWindow]: where
  /// none was, a direct route can't be relied on.
  bool get repeaterHeardRecently => repeaterHeardWithin(repeaterHeardWindow);

  /// Whether a repeater was heard within [window].
  bool repeaterHeardWithin(Duration window) {
    final at = _repeaterHeardAt;
    if (at == null) return false;
    // A clock set back can't tell: no park, the default.
    final since = _now().difference(at);
    return !since.isNegative && since < window;
  }
  final Map<String, AckHashMapping> _ackHashToMessageId = {};
  final Map<String, List<int>> _expectedAckHashes = {};
  final List<_AckHistoryEntry> _ackHistory = [];
  final Map<String, List<String>> _sendQueue = {};
  final Set<String> _activeMessages = {};
  final Set<String> _resolvedMessages = {};
  final Map<String, String> _expectedHashToMessageId = {};
  // Messages whose attempt went out with no ACK hash to know its SENT by
  // (no self key yet): the only ones a SENT that matches nothing may go to.
  final Set<String> _sentWithoutHash = {};

  RetryServiceConfig? _config;

  int _radioWidth(Contact contact) =>
      _config?.pathHashByteWidth?.call() ?? contact.pathHashSize;

  MessageRetryService({DateTime Function()? clock})
      : _now = clock ?? DateTime.now;

  void initialize(RetryServiceConfig config) {
    _config = config;
  }

  void setMaxRetries(int value) {
    _maxRetries = value.clamp(1, 5);
  }

  /// Compute expected ACK hash using same algorithm as firmware:
  /// SHA256([timestamp(4)][attempt(1)][text][sender_pubkey(32)]) -> first 4 bytes
  static int computeExpectedAckHash(
    int timestampSeconds,
    int attempt,
    String text,
    Uint8List senderPubKey,
  ) {
    final textBytes = utf8.encode(text);
    final buffer = Uint8List(4 + 1 + textBytes.length + senderPubKey.length);
    int offset = 0;

    // timestamp (4 bytes, little-endian)
    buffer[offset++] = timestampSeconds & 0xFF;
    buffer[offset++] = (timestampSeconds >> 8) & 0xFF;
    buffer[offset++] = (timestampSeconds >> 16) & 0xFF;
    buffer[offset++] = (timestampSeconds >> 24) & 0xFF;

    // attempt (1 byte)
    buffer[offset++] = attempt & 0x03;

    // text
    buffer.setRange(offset, offset + textBytes.length, textBytes);
    offset += textBytes.length;

    // sender public key (32 bytes)
    buffer.setRange(offset, offset + senderPubKey.length, senderPubKey);

    // Compute SHA256 and return first 4 bytes
    final hash = sha256.convert(buffer);
    final bytes = Uint8List.fromList(hash.bytes.sublist(0, 4));
    return (bytes[3] << 24) | (bytes[2] << 16) | (bytes[1] << 8) | bytes[0];
  }

  /// Whether [messageId] is waiting behind another message to its contact.
  bool isQueued(String messageId) =>
      _pendingMessages.containsKey(messageId) &&
      !_activeMessages.contains(messageId);

  /// [floodFirst] floods every attempt, for resending a message whose route
  /// just failed. Ignored when the contact has a manual route override — a
  /// user-pinned route outranks the flood heuristic.
  Future<void> sendMessageWithRetry({
    required Contact contact,
    required String text,
    Uint8List? pathBytes,
    int? pathLength,
    bool floodFirst = false,
  }) async {
    final messageId = const Uuid().v4();
    // A user override outranks the resend's flood.
    if (floodFirst && contact.pathOverride == null) _floodFirst.add(messageId);
    final outboundText =
        _config?.prepareContactOutboundText?.call(contact, text) ?? text;
    if (utf8.encode(outboundText).length > maxTextBytesForLateAttempt) {
      _nearMaxText.add(messageId);
    }
    _plan(messageId, contact);
    final first = _selectionFor(messageId, 0, contact);
    final messagePathBytes = pathBytes ?? Uint8List.fromList(first.pathBytes);
    final messagePathLength =
        pathLength ?? (first.useFlood ? -1 : first.hopCount);
    final message = Message(
      senderKey: contact.publicKey,
      text: text,

      timestamp: DateTime.now(),
      isOutgoing: true,
      status: MessageStatus.pending,
      messageId: messageId,
      retryCount: 0,
      pathLength: messagePathLength,
      pathBytes: messagePathBytes,
      pathHashSize: first.hashSize,
      routeSource: first.source ?? RouteSource.firmware,
    );

    _pendingMessages[messageId] = message;
    _pendingContacts[messageId] = contact;

    _config?.addMessage(contact.publicKeyHex, message);

    // Queue per contact — only one message in-flight at a time to avoid
    // overflowing the firmware's 8-entry expected_ack_table.
    final contactKey = contact.publicKeyHex;
    _sendQueue[contactKey] ??= [];
    _sendQueue[contactKey]!.add(messageId);

    if (!_activeMessages.any(
      (id) => _pendingContacts[id]?.publicKeyHex == contactKey,
    )) {
      _sendNextForContact(contactKey);
    }
  }

  void _sendNextForContact(String contactKey) {
    final queue = _sendQueue[contactKey];
    if (queue == null) return;

    // Drain stale entries iteratively instead of recursing.
    while (queue.isNotEmpty) {
      final messageId = queue.removeAt(0);
      if (_pendingMessages.containsKey(messageId)) {
        _activeMessages.add(messageId);
        final contact = _pendingContacts[messageId];
        final wait = contact == null
            ? null
            : _config?.beforeFirstAttempt?.call(contact);
        if (wait == null) {
          // Planned again now its turn has come: the plan made when it was
          // queued is from before the messages ahead of it went (field,
          // 2026-12-10 and 12: messages queued while a failed try had
          // flipped the ranking went first on a route rated 24%, though
          // the one at 94% had just delivered the message ahead).
          if (contact != null) _plan(messageId, contact);
          _send(messageId);
        } else {
          // The ladder is planned again from what the wait brought; a
          // wait that failed still ends in the send.
          void go() {
            final to = _pendingContacts[messageId];
            if (to == null ||
                !_pendingMessages.containsKey(messageId) ||
                _resolvedMessages.contains(messageId)) {
              return;
            }
            _plan(messageId, to);
            _send(messageId);
          }

          wait.then((_) => go(), onError: (_) => go());
        }
        return;
      }
    }
  }

  /// Sends [messageId]'s current attempt. One that throws (a radio write
  /// that failed) fails the message: left pending with no timer, it would
  /// hold every later message to the contact behind it for good.
  void _send(String messageId, {bool resend = false, bool same = false}) {
    final attempt = _pendingMessages[messageId]?.retryCount;
    _attemptSend(messageId, resend: resend, same: same).catchError((e) {
      debugPrint('_attemptSend threw for $messageId: $e');
      final message = _pendingMessages[messageId];
      final contact = _pendingContacts[messageId];
      // Settled already, or its ladder moved on with a timer of its own.
      if (message == null ||
          contact == null ||
          _resolvedMessages.contains(messageId) ||
          message.retryCount != attempt ||
          message.status != MessageStatus.pending) {
        return;
      }
      _config?.debugLogService?.warn(
        'Sending "${_short(message.text)}" to ${contact.name} failed: $e',
        tag: 'AckHash',
      );
      _fail(messageId, message, contact, clearRoute: false);
    });
  }

  static String _short(String text) =>
      text.length > 20 ? '${text.substring(0, 20)}...' : text;

  /// A try's route for the log: the repeaters, or a flood.
  static String _routeText(PathSelection s) => s.useFlood
      ? 'flood'
      : s.hopCount == 0
          ? 'direct, no repeater'
          : PathHelper.formatPathHex(s.pathBytes, stride: s.hashSize);

  /// Who chose the route of try [attempt] of [messageId]: `flood`, `you`
  /// (a route you set), `radio` (its stored route), `again` (the same
  /// route as the try before), `next` or `best` (Pathfinder's). Null when
  /// it is not known.
  String? _who(String messageId, int attempt) {
    final routes = _attemptRoutes[messageId] ?? const <int, PathSelection>{};
    final s = routes[attempt];
    if (s == null) return null;
    if (s.useFlood) return 'flood';
    bool same(PathSelection? other) =>
        other != null &&
        !other.useFlood &&
        listEquals(other.pathBytes, s.pathBytes);
    if (s.source == RouteSource.custom) return 'you';
    if (s.source != RouteSource.graph) return 'radio';
    if (same(routes[attempt - 1])) return 'again';
    if (routes.entries
        .any((e) => e.key < attempt && e.value.source == RouteSource.graph)) {
      return 'next';
    }
    return 'best';
  }

  /// What try [attempt] of [messageId] goes out on and who chose it, for
  /// the log: a field log is judged by which routes were tried and why.
  String _describeTry(String messageId, int attempt) {
    final s = _attemptRoutes[messageId]?[attempt];
    final who = _who(messageId, attempt);
    if (s == null || who == null) return 'not known';
    if (who == 'flood') return 'flood';
    final text = switch (who) {
      'you' => 'the route you set',
      'radio' => "the radio's stored route",
      'again' => 'the same route again',
      'next' => "Pathfinder's next",
      _ => "Pathfinder's best",
    };
    final est = s.estDelivery;
    return '${_routeText(s)}, $text'
        '${est == null ? '' : ' (${(est * 100).round()}%)'}';
  }

  /// A route as the measurement lines write it.
  static String _routeCode(PathSelection s) => s.useFlood
      ? 'flood'
      : s.hopCount == 0
          ? 'direct'
          : PathHelper.formatPathHex(s.pathBytes, stride: s.hashSize);

  /// One line when a DM's ladder ends, delivered on try [deliveredOn] or
  /// given up: every try in order, and how long it took from the send. It
  /// names the contact, never the text: a contact's DMs go one at a time,
  /// so it follows that DM's own "Try" lines.
  void _logSummary(String messageId, Message message, Contact contact,
      {int? deliveredOn}) {
    final log = _config?.debugLogService;
    final measure = _config?.measureLog;
    final routes = _attemptRoutes[messageId];
    if ((log == null && measure == null) || routes == null) return;
    final onAir = _onAir[messageId] ?? const <int>{};
    final tries = [
      for (final MapEntry(key: i, value: s)
          in routes.entries.toList()..sort((a, b) => a.key.compareTo(b.key)))
        if (deliveredOn == null || i <= deliveredOn)
          '${_routeText(s)}${onAir.contains(i) ? '' : ' (not sent)'}',
    ];
    final seconds = _now().difference(message.timestamp).inSeconds;
    final String ended;
    if (deliveredOn == null) {
      ended = 'failed after ${tries.length} tries in';
    } else {
      final late = message.status == MessageStatus.failed;
      ended = 'delivered on try ${deliveredOn + 1} of '
          '${_attemptBudget(messageId)}'
          '${late ? ', after it was given up,' : ''} after';
    }
    log?.info(
      'DM to ${contact.name} $ended $seconds s. Tries: ${tries.join('; ')}',
      tag: 'AckHash',
    );
    measure?.line('end', {
      'c': MeasureLog.contact(contact.publicKeyHex),
      'ts': message.timestamp.millisecondsSinceEpoch ~/ 1000,
      'ok': deliveredOn == null ? 0 : 1,
      'on': deliveredOn == null ? null : deliveredOn + 1,
      'of': _attemptBudget(messageId),
      'sent': onAir.length,
      'late': deliveredOn != null && message.status == MessageStatus.failed
          ? 1
          : null,
      's': seconds,
    });
  }

  /// Plans Pathfinder's ladder for [messageId] when it applies to
  /// [contact]: no override, no manual resend, and Pathfinder can route.
  /// The first [keep] attempts already went out and stay as they were.
  void _plan(String messageId, Contact contact, {int keep = 0}) {
    final known = contact.pathOverride == null &&
            !_floodFirst.contains(messageId)
        ? _config?.graphRoutes?.call(contact)
        : null;
    if (known == null) {
      _pathfinderLadders.remove(messageId);
      _plans.remove(messageId);
      return;
    }
    final routes = _unansweredTo(contact.publicKeyHex) >= bestRouteOnlyAfter
        ? known.take(1).toList()
        : known;
    final width = _radioWidth(contact);
    final old = _plans[messageId] ?? const <PathSelection>[];
    if (old.isEmpty || keep <= 0) {
      _plans[messageId] = planAttempts(contact,
          radioWidth: width,
          budget: _budgetFor(messageId),
          graphRoutes: routes,
          bestTwice: true);
    } else {
      // The rungs already sent stay; the rest is planned again from the
      // routes not yet tried, still closing with the floods the ladder
      // owes.
      final kept = old.take(keep).toList();
      final owed = old.where((s) => s.useFlood).length -
          kept.where((s) => s.useFlood).length;
      _plans[messageId] = [
        ...kept,
        ...planAttempts(contact,
            radioWidth: width,
            budget: old.length - kept.length,
            graphRoutes: routes,
            // An attempt that never left my doorstep tried nothing of its
            // route.
            tried: [
              for (var i = 0; i < kept.length; i++)
                if (!_silent(messageId, i)) kept[i],
            ],
            floods: owed,
            bestTwice: true),
      ];
    }
    _pathfinderLadders.add(messageId);
  }

  /// The route attempt [attempt] goes out on.
  PathSelection _selectionFor(String messageId, int attempt, Contact contact) {
    final width = _radioWidth(contact);
    if (_pathfinderLadders.contains(messageId)) {
      final plan = _plans[messageId]!;
      return attempt < plan.length ? plan[attempt] : PathSelection.flood(width);
    }
    final routeAttempts = maxRetries >= 4 ? 2 : 1;
    return attempt < routeAttempts && !_floodFirst.contains(messageId)
        ? resolvePathSelection(contact, radioWidth: width)
        : PathSelection.flood(width);
  }

  /// Attempts this message gets: Pathfinder's ladder keeps its planned
  /// length; the firmware ladder follows the setting, as before.
  int _attemptBudget(String messageId) => _pathfinderLadders.contains(messageId)
      ? _plans[messageId]!.length
      : _budgetFor(messageId);

  /// The Max Message Retries setting, except that a text the firmware
  /// refuses to send a fifth time stops at four.
  int _budgetFor(String messageId) => _nearMaxText.contains(messageId)
      ? math.min(maxRetries, maxAttemptsForNearMaxText)
      : maxRetries;

  void _onMessageResolved(String messageId, String contactKey,
      {required bool delivered}) {
    if (_resolvedMessages.contains(messageId)) return;
    _resolvedMessages.add(messageId);
    _activeMessages.remove(messageId);
    _config?.onSendOutcome?.call(contactKey,
        delivered: delivered,
        echoHeard: _echoHeard.remove(messageId)
            ? true
            : _echoObservable.remove(messageId)
                ? false
                : null);
    _sendNextForContact(contactKey);
    if (!isSendingTo(contactKey)) {
      _config?.onLadderEnded?.call(contactKey, delivered: delivered);
    }
  }

  // Messages a flood of which could be seen echoed, and those one was.
  final Set<String> _echoObservable = {};
  final Set<String> _echoHeard = {};

  /// Whether a message to [contactKey] is on its ladder now: that ladder
  /// owns the route stored on the radio.
  bool isSendingTo(String contactKey) => _activeMessages
      .any((id) => _pendingContacts[id]?.publicKeyHex == contactKey);

  /// Whether the copy numbered [attempt] of the DM [text] to [contactKey]
  /// stamped [timestampSeconds] should still go out: the DM waits for its
  /// ACK, and the attempt this copy was made for is the one running. A
  /// copy that waited for a quiet radio while the ACK came is not worth
  /// sending, and one whose attempt ended meanwhile would pass for the
  /// next attempt with this one's bytes (simulator, 2026-11-24).
  bool awaitsAck(
          String contactKey, int timestampSeconds, String text, int attempt) =>
      // Any message still on its ladder that it could be: two with one text
      // in one second read the same here. One that failed or was delivered
      // sends nothing more: its late ACK needs no new copy.
      _pendingMessages.entries.any((e) =>
          _onLadder(e.key, e.value) &&
          e.value.text == text &&
          e.value.timestamp.millisecondsSinceEpoch ~/ 1000 ==
              timestampSeconds &&
          _pendingContacts[e.key]?.publicKeyHex == contactKey &&
          _wireAttempts[e.key] == attempt &&
          _wireRungs[e.key] == e.value.retryCount &&
          !_copyNotNeeded(e.key, e.value.retryCount));

  /// A copy still waiting for the radio, whose try was heard passed on or
  /// echoed meanwhile ([_heardLate]).
  bool _copyNotNeeded(String messageId, int rung) {
    final tried = _tries[messageId]?[rung];
    return tried != null && tried.copyWaiting && tried.heard > 0;
  }

  /// Whether what goes out now for the DM [text] to [contactKey] stamped
  /// [timestampSeconds] is a copy of the try in flight, which must be the
  /// very packet its first copy was. Anything else, a parked try sent again
  /// included, is a new packet.
  bool isCopy(String contactKey, int timestampSeconds, String text) {
    final id = _messageIdOf(contactKey, timestampSeconds, text);
    final message = id == null ? null : _pendingMessages[id];
    return message != null &&
        (_tries[id]?[message.retryCount]?.copyWaiting ?? false);
  }

  /// Whether the try of the DM [text] to [contactKey] stamped
  /// [timestampSeconds] that is going out now is the last its ladder has.
  bool isLastTry(String contactKey, int timestampSeconds, String text) {
    final id = _messageIdOf(contactKey, timestampSeconds, text);
    final message = id == null ? null : _pendingMessages[id];
    return id != null &&
        message != null &&
        message.retryCount >= _attemptBudget(id) - 1;
  }

  /// The try of the DM [text] to [contactKey] stamped [timestampSeconds]
  /// that is going out now goes as MeshTrax's own packet ([meshTrax]) or as
  /// a standard, firmware message: kept on the message, for the chat.
  void noteSentVia(String contactKey, int timestampSeconds, String text,
      {required bool meshTrax}) {
    final id = _messageIdOf(contactKey, timestampSeconds, text);
    final message = id == null ? null : _pendingMessages[id];
    if (id == null || message == null || message.viaMeshTrax == meshTrax) {
      return;
    }
    final updated = message.copyWith(viaMeshTrax: meshTrax);
    _pendingMessages[id] = updated;
    _config?.updateMessage(updated);
  }

  /// Whether [message] is still on its ladder: not failed, not delivered.
  bool _onLadder(String messageId, Message message) =>
      message.status != MessageStatus.failed &&
      !_resolvedMessages.contains(messageId);

  /// The message still on its ladder that a copy of [text] to [contactKey]
  /// stamped [timestampSeconds] belongs to. A failed one is left alone: its
  /// late-ACK grace runs on (audit 2026-11-27: a late copy cancelled it).
  String? _messageIdOf(String contactKey, int timestampSeconds, String text) =>
      _pendingMessages.entries
          .where(
            (e) =>
                _onLadder(e.key, e.value) &&
                e.value.text == text &&
                e.value.timestamp.millisecondsSinceEpoch ~/ 1000 ==
                    timestampSeconds &&
                _pendingContacts[e.key]?.publicKeyHex == contactKey,
          )
          .firstOrNull
          ?.key;

  /// The route of the attempt now going out with the DM [text] to
  /// [contact] (as the radio holds it now) stamped [timestampSeconds],
  /// chosen again: the radio learned a route from them while the attempt
  /// waited, and stored it over the one written for it. Pathfinder's ladder
  /// plans this rung again from what it knows now; the firmware ladder takes
  /// the radio's route as it is. The attempt is recorded on the new route,
  /// so its outcome is credited to the route that carried it. Null when no
  /// such message waits.
  PathSelection? rechooseRoute(
      Contact contact, int timestampSeconds, String text) {
    final messageId =
        _messageIdOf(contact.publicKeyHex, timestampSeconds, text);
    final message = messageId == null ? null : _pendingMessages[messageId];
    if (messageId == null || message == null) return null;
    final attempt = message.retryCount;
    final before = _attemptRoutes[messageId]?[attempt];
    if (_pathfinderLadders.contains(messageId)) {
      _plan(messageId, contact, keep: attempt);
    }
    final selection = _selectionFor(messageId, attempt, contact);
    (_attemptRoutes[messageId] ??= {})[attempt] = selection;
    _pendingMessages[messageId] = message.copyWith(
      pathLength: selection.useFlood ? -1 : selection.hopCount,
      pathBytes: Uint8List.fromList(selection.pathBytes),
      pathHashSize: selection.hashSize,
      routeSource: selection.source ?? RouteSource.firmware,
    );
    // A flood's echoes are told apart by attempt from its start.
    if (selection.useFlood && !(before?.useFlood ?? false)) {
      _config?.onAttemptStarted?.call(contact, selection, attempt);
    }
    if (before == null || _routeCode(before) != _routeCode(selection)) {
      _config?.measureLog?.line('route', {
        'c': MeasureLog.contact(contact.publicKeyHex),
        'ts': timestampSeconds,
        'n': attempt + 1,
        'r': _routeCode(selection),
        'w': selection.hashSize,
        'by': _who(messageId, attempt),
        'est': selection.estDelivery,
      });
    }
    return selection;
  }

  /// The attempt number a parked rung is sent again with. Its own number
  /// would repeat the packet exactly, and every radio that heard it drops
  /// a packet it has seen, unforwarded and unACKed (Mesh.cpp, wasSeen). A
  /// number above the ladder's with the rung's low two bits is a new packet
  /// whose ACK still names the rung: the firmware hides the number in a
  /// tail byte and hashes only its low two bits into the ACK
  /// (BaseChatMesh::composeMsgPacket). A text too long for the tail byte
  /// goes out as before.
  int _resendAttempt(String messageId, int rung) {
    if (_nearMaxText.contains(messageId)) return rung;
    final used = _resendAttempts[messageId] ??= {};
    var attempt = (rung & 3) + 4;
    while (attempt < _attemptBudget(messageId) || used.contains(attempt)) {
      attempt += 4;
    }
    used.add(attempt);
    return attempt;
  }

  /// [resend]: a parked rung goes out again as a new packet
  /// ([_resendAttempt]). [same]: the attempt in flight goes out again as
  /// the same packet ([_armPassOnWatch]); its ACK wait runs on until the
  /// radio takes this copy.
  Future<void> _attemptSend(String messageId,
      {bool resend = false, bool same = false}) async {
    final message = _pendingMessages[messageId];
    final contact = _pendingContacts[messageId];
    final config = _config;

    if (message == null || contact == null || config == null) return;

    final selection = _selectionFor(messageId, message.retryCount, contact);
    (_attemptRoutes[messageId] ??= {})[message.retryCount] = selection;
    _pendingMessages[messageId] = message.copyWith(
      pathLength: selection.useFlood ? -1 : selection.hopCount,
      pathBytes: Uint8List.fromList(selection.pathBytes),
      pathHashSize: selection.hashSize,
      routeSource: selection.source ?? RouteSource.firmware,
    );

    final attempt = message.retryCount;
    final wireAttempt = same
        ? _wireAttempts[messageId] ?? attempt
        : resend
            ? _resendAttempt(messageId, attempt)
            : attempt;
    final timestampSeconds = message.timestamp.millisecondsSinceEpoch ~/ 1000;
    Future<void> send() async {
      // Re-validate after the route write — a timer or ACK could have
      // resolved/retried this message while it waited.
      final currentMessage = _pendingMessages[messageId];
      if (currentMessage == null || _resolvedMessages.contains(messageId)) {
        debugPrint(
          '_attemptSend: message $messageId resolved during path sync, aborting',
        );
        return;
      }
      if (currentMessage.retryCount != attempt) {
        debugPrint(
          '_attemptSend: message $messageId retryCount changed during path sync, aborting',
        );
        return;
      }
      _wireAttempts[messageId] = wireAttempt;
      _wireRungs[messageId] = attempt;
      (_rungOfWire[messageId] ??= {})[wireAttempt] = attempt;
      final ackHex = _registerExpectedAck(
          messageId, message, contact, wireAttempt, timestampSeconds);
      if (!same) {
        config.debugLogService?.info(
          'Try ${attempt + 1} of ${_attemptBudget(messageId)} to '
          '${contact.name}: ${_describeTry(messageId, attempt)}',
          tag: 'AckHash',
        );
        final s = _attemptRoutes[messageId]?[attempt];
        config.measureLog?.line('try', {
          'c': MeasureLog.contact(contact.publicKeyHex),
          'ts': timestampSeconds,
          'n': attempt + 1,
          'of': _attemptBudget(messageId),
          'wire': wireAttempt == attempt ? null : wireAttempt,
          'r': s == null ? null : _routeCode(s),
          'w': s?.hashSize,
          'by': _who(messageId, attempt),
          'est': s?.estDelivery,
          'h': ackHex,
          'a': config.measureLog?.area(),
        });
        config.onAttemptStarted?.call(contact, selection, attempt);
        // Before the send, as always: its RESP_CODE_SENT replaces this
        // timer with the real one, and can arrive while the send is
        // awaited.
        _startPreSentTimer(messageId, holdMs: config.maxSendHoldMs);
      }
      await config.sendMessage(
          contact, message.text, wireAttempt, timestampSeconds);
      // The route it went on, as chosen when the radio took it: chosen
      // again while it waited, it is not the one planned (review,
      // 2026-12-12: the new first repeater's pass-on proved the old one).
      if (_pendingMessages.containsKey(messageId)) {
        if (_attemptRoutes[messageId]?[attempt] case final sentOn?) {
          final ways = (_routeOfWire[messageId] ??= {})[wireAttempt] ??= [];
          if (!ways.any((w) => _routeCode(w) == _routeCode(sentOn))) {
            ways.add(sentOn);
          }
        }
      }
    }

    final onRoute = config.sendOnRoute;
    if (onRoute != null) {
      await onRoute(contact, selection, send);
    } else {
      if (selection.useFlood) {
        await config.clearContactPath?.call(contact);
      } else if (selection.source != RouteSource.firmware) {
        await config.setContactPath?.call(
          contact,
          Uint8List.fromList(selection.pathBytes),
          selection.hopCount,
          selection.hashSize,
        );
      }
      await send();
    }
  }

  /// Returns the ACK code expected, as 8 hex digits, or null when this
  /// radio's key is not known yet.
  String? _registerExpectedAck(String messageId, Message message,
      Contact contact, int attempt, int timestampSeconds) {
    final config = _config;
    if (config == null) return null;
    // Compute expected ACK hash that device will return in RESP_CODE_SENT
    // IMPORTANT: Use the transformed text (with SMAZ encoding if enabled) to match device's hash
    final selfPubKey = config.getSelfPublicKey?.call();
    if (selfPubKey == null) {
      _sentWithoutHash.add(messageId);
      return null;
    } else {
      _sentWithoutHash.remove(messageId);
      final outboundText =
          config.prepareContactOutboundText?.call(contact, message.text) ??
          message.text;
      final expectedHash = MessageRetryService.computeExpectedAckHash(
        config.wireTimestampFor?.call(contact, timestampSeconds) ??
            timestampSeconds,
        attempt,
        outboundText,
        selfPubKey,
      );
      final expectedHashHex = expectedHash.toRadixString(16).padLeft(8, '0');
      _expectedHashToMessageId[expectedHashHex] = messageId;

      final shortText = message.text.length > 20
          ? '${message.text.substring(0, 20)}...'
          : message.text;
      config.debugLogService?.info(
        'Sent "$shortText" to ${contact.name} → expect ACK hash $expectedHashHex (attempt $attempt)',
        tag: 'AckHash',
      );
      return expectedHashHex;
    }
  }

  /// The radio is taking a copy of the DM [text] to [contactKey] stamped
  /// [timestampSeconds] now, after any wait for a quiet radio: its answer
  /// is due from this moment, not from when the copy was made (field
  /// 2026-11-26: a copy held 15 s was given up as it went out, and the
  /// attempt was lost).
  void radioTakes(String contactKey, int timestampSeconds, String text) {
    final id = _messageIdOf(contactKey, timestampSeconds, text);
    final status = id == null ? null : _pendingMessages[id]?.status;
    if (id == null || status == null) return;
    _startPreSentTimer(id, copy: status == MessageStatus.sent);
  }

  /// [copy]: the attempt's packet is going out a second time
  /// ([_notPassedOn]); the message stays "sent" while it does.
  /// [holdMs]: how long the sender may still hold the copy back.
  void _startPreSentTimer(String messageId,
      {bool copy = false, int holdMs = 0}) {
    final config = _config;

    // Safety timer: if RESP_CODE_SENT never arrives (silent BLE failure, device
    // busy, etc.) the message would stay at 'pending' forever.  Start a fallback
    // timer here that triggers _handleTimeout if updateMessageFromSent() hasn't
    // already started a real timer.
    final preSentTimeoutMs = TimeoutHelper.preSentTimeoutMs(holdMs);
    _timeoutTimers[messageId]?.cancel();
    _timeoutTimers[messageId] = Timer(
      Duration(milliseconds: preSentTimeoutMs),
      () {
        // Only act if the message is still pending (no RESP_CODE_SENT received yet)
        final status = _pendingMessages[messageId]?.status;
        if (status == MessageStatus.pending ||
            (copy && status == MessageStatus.sent)) {
          config?.debugLogService?.warn(
            'No RESP_CODE_SENT received within ${preSentTimeoutMs}ms for message $messageId — triggering retry',
            tag: 'AckHash',
          );
          _handleTimeout(messageId);
        }
      },
    );
  }

  /// [isFlood]: how the radio sent it (RESP_CODE_SENT byte 1). The radio
  /// floods whenever it holds no route to the contact, whatever the app
  /// asked for, and a route the app did not ask for means a stale stored
  /// one went out — either way the attempt's evidence is not what the
  /// ladder thinks. [packetBytes]: the packet's size on the air, when the
  /// app built it (a MeshTrax DM).
  bool updateMessageFromSent(int ackHash, int timeoutMs,
      {bool? isFlood, int extraWaitMs = 0, int? packetBytes}) {
    final config = _config;
    if (config == null) return false;

    final ackHashHex = ackHash.toRadixString(16).padLeft(8, '0');

    // Try hash-based matching (fixes LoRa message drops causing mismatches)
    String? messageId = _expectedHashToMessageId.remove(ackHashHex);
    Contact? contact;

    if (messageId != null) {
      contact = _pendingContacts[messageId];
      final message = _pendingMessages[messageId];

      if (contact != null && message != null) {
        final shortText = message.text.length > 20
            ? '${message.text.substring(0, 20)}...'
            : message.text;
        config.debugLogService?.info(
          'RESP_CODE_SENT received: ACK hash $ackHashHex ✓ matched "$shortText" to ${contact.name}',
          tag: 'AckHash',
        );
      } else {
        config.debugLogService?.warn(
          'RESP_CODE_SENT: ACK hash $ackHashHex matched but message no longer pending',
          tag: 'AckHash',
        );
        return true;
      }
    } else if (_checkAckHistory(ackHash)) {
      // A copy of a message already done with, such as a resend that went
      // out as its ACK came: it is nobody else's SENT.
      config.debugLogService?.info(
        'RESP_CODE_SENT: ACK hash $ackHashHex is a completed message\'s copy',
        tag: 'AckHash',
      );
      return true;
    }

    if (messageId == null || contact == null) {
      // Hash lookup failed. This can happen when selfPubKey was null during
      // _attemptSend, so no hash was stored. Fall back to the oldest active
      // pending message sent that way so the timeout timer is always started
      // and the message never gets stuck at 'pending' forever. A message
      // sent with a hash only takes its own SENT: another contact's once
      // marked it delivered on that contact's ACK.
      final fallbackId = _activeMessages
          .where(_sentWithoutHash.contains)
          .firstOrNull;
      if (fallbackId != null) {
        final fallbackMsg = _pendingMessages[fallbackId];
        final fallbackContact = _pendingContacts[fallbackId];
        if (fallbackMsg != null && fallbackContact != null &&
            fallbackMsg.status == MessageStatus.pending) {
          _sentWithoutHash.remove(fallbackId);
          messageId = fallbackId;
          contact = fallbackContact;
          config.debugLogService?.warn(
            'RESP_CODE_SENT: ACK hash $ackHashHex not matched — using fallback for "${fallbackMsg.text.length > 20 ? "${fallbackMsg.text.substring(0, 20)}..." : fallbackMsg.text}" to ${fallbackContact.name}',
            tag: 'AckHash',
          );
        }
      }
      if (messageId == null || contact == null) {
        debugPrint('No pending message found for ACK hash: $ackHashHex');
        return false;
      }
    }

    final message = _pendingMessages[messageId]!;
    (_onAir[messageId] ??= {}).add(message.retryCount);
    if (isFlood != null) {
      final askedFlood = (message.pathLength ?? -1) < 0;
      final asked = _attemptRoutes[messageId]?[message.retryCount];
      if (askedFlood == isFlood) {
        config.debugLogService?.info(
          'RESP_CODE_SENT: attempt ${message.retryCount + 1} to ${contact.name} '
          'went out ${isFlood ? "as a flood" : "on the route"}, as asked',
          tag: 'AckHash',
        );
      } else if (!isFlood && asked?.source == RouteSource.firmware) {
        config.debugLogService?.info(
          'RESP_CODE_SENT: attempt ${message.retryCount + 1} to ${contact.name} '
          "went out on the radio's route, one the contact list didn't show yet",
          tag: 'AckHash',
        );
      } else {
        config.debugLogService?.warn(
          'RESP_CODE_SENT: attempt ${message.retryCount + 1} to ${contact.name} '
          'was asked to go ${askedFlood ? "as a flood" : "on a route"} but the '
          'radio sent it ${isFlood ? "as a flood" : "on its stored route"}',
          tag: 'AckHash',
        );
      }
    }
    _ackHashToMessageId[ackHashHex] = (
      messageId: messageId,
      timestamp: _now(),
      attemptIndex: message.retryCount,
      pathLength: message.pathLength,
    );
    final wire = _wireAttempts[messageId] ?? message.retryCount;
    final sends = _sendsByAck[ackHashHex] ??= [];
    if (!sends.any((s) => s.rung == message.retryCount && s.wire == wire)) {
      final sentText =
          config.prepareContactOutboundText?.call(contact, message.text) ??
              message.text;
      sends.add((
        rung: message.retryCount,
        wire: wire,
        flood: isFlood ?? (message.pathLength ?? -1) < 0,
        blind: _blindAttemptByte(wire, utf8.encode(sentText).length),
      ));
    }

    // Add this ACK hash to the list of expected ACKs for this message (for history)
    _expectedAckHashes[messageId] ??= [];
    if (!_expectedAckHashes[messageId]!.any((hash) => hash == ackHash)) {
      _expectedAckHashes[messageId]!.add(ackHash);
    }

    final pathLengthValue = message.pathLength ?? contact.pathLength;

    // Every wait of this try is sized from the packet that went: a MeshTrax
    // DM's own ([packetBytes]), or the standard DM the radio built, with
    // the two bytes it hides a fifth try's number in, and a flood's four
    // bytes of region, which it adds when one is set.
    final rung = message.retryCount;
    final flood = isFlood ?? pathLengthValue < 0;
    final tried = _try(messageId, rung)
      ..flood = flood
      ..packetBytes = packetBytes ??
          txtMsgPacketBytes(
                  _sentBytes(contact, message).length + (wire > 3 ? 2 : 0),
                  hops: flood ? 0 : message.pathBytes.length) +
              (flood ? 4 : 0);

    int actualTimeout = timeoutMs;
    if (config.calculateTimeout != null) {
      actualTimeout = config.calculateTimeout!(
        pathLengthValue,
        tried.packetBytes,
        contact: contact,
      );
    }
    // A MeshTrax DM: its ACK is built by their phone and is a long packet
    // ([TimeoutHelper.meshTraxAckExtraMs]).
    actualTimeout = math.min(actualTimeout + extraWaitMs, TimeoutHelper.maxMs);

    final updatedMessage = message.copyWith(
      status: MessageStatus.sent,
      expectedAckHash: ackHash,
      estimatedTimeoutMs: actualTimeout,
      sentAt: DateTime.now(),
    );

    _pendingMessages[messageId] = updatedMessage;
    config.updateMessage(updatedMessage);

    // The radio took the second copy of this try's packet.
    if (tried.copyAsked) tried.copyTaken = true;
    tried.copyWaiting = false;
    _startTimeoutTimer(messageId, actualTimeout);
    _armEchoWatch(messageId, contact, updatedMessage, actualTimeout,
        isFlood: isFlood);
    _armPassOnWatch(messageId, contact, updatedMessage, isFlood: isFlood);
    return true;
  }

  /// A routed attempt just left the radio. Its first repeater sends it on
  /// within [TimeoutHelper.passOnWaitMs], and this radio hears that when it
  /// has heard that repeater lately ([RetryServiceConfig.hearsPassOnBy]).
  /// Not heard: most likely the packet never reached the repeater (two
  /// radios sending at once), so the same packet goes out once more. A
  /// repeater that did pass the first on drops the second unsent (Mesh.cpp
  /// onRecvPacket, wasSeen), so nothing is doubled on the air but this
  /// radio's own transmission, and the receiver never gets two. Not heard
  /// again: the attempt is over now, without waiting out its ACK.
  ///
  /// The second copy waits for a quiet radio like any send, which after a
  /// message came in is several seconds. The attempt's ACK wait stops
  /// while it does and starts again when the radio takes the copy:
  /// running on, it ended the attempt on one unheard copy, and the copy
  /// then went out as the next attempt (simulator, 2026-11-24).
  void _armPassOnWatch(String messageId, Contact contact, Message message,
      {bool? isFlood}) {
    final config = _config;
    final airtime = config?.estimateAirtime;
    final rung = message.retryCount;
    final selection = _attemptRoutes[messageId]?[rung];
    if (config == null || airtime == null || selection == null) return;
    if ((isFlood ?? false) ||
        selection.useFlood ||
        selection.hopCount <= 0 ||
        selection.pathBytes.length < selection.hashSize) {
      return;
    }
    // A 1-byte code is shared by too many repeaters to say which one was
    // heard lately.
    if (selection.hashSize < 2) return;
    final tried = _try(messageId, rung);
    if (tried.heard > 0) return;
    final firstHop = PathHelper.getHops(selection.pathBytes,
            stride: selection.hashSize)
        .firstOrNull;
    if (firstHop == null ||
        !(config.hearsPassOnBy?.call(firstHop, selection.hashSize) ?? false)) {
      return;
    }
    // The first repeater's copy must fit the radio's RX log to be seen at
    // all: a silence that could not be heard says nothing (as #117 has it
    // for flood echoes). Its copy is the packet less that repeater's code.
    if (tried.packetBytes - firstHop.length + 3 > maxFrameSize) return;
    tried.listened = true;
    final waitMs = TimeoutHelper.passOnWaitMs(airtime(tried.packetBytes));
    _passOnTimers[messageId]?.cancel();
    _passOnTimers[messageId] = Timer(
        Duration(milliseconds: waitMs), () => _notPassedOn(messageId, rung));
  }

  Uint8List _sentBytes(Contact contact, Message message) => utf8.encode(
      _config?.prepareContactOutboundText?.call(contact, message.text) ??
          message.text);

  void _notPassedOn(String messageId, int rung) {
    _passOnTimers.remove(messageId);
    final message = _pendingMessages[messageId];
    final contact = _pendingContacts[messageId];
    final selection = _attemptRoutes[messageId]?[rung];
    if (message == null || contact == null || selection == null) return;
    // Not on this attempt any more, or settled.
    if (message.retryCount != rung ||
        message.status != MessageStatus.sent ||
        _resolvedMessages.contains(messageId)) {
      return;
    }
    final hop = PathHelper.firstHopHex(selection.pathBytes,
            stride: selection.hashSize) ??
        'The first repeater';
    final tried = _try(messageId, rung);
    if (!tried.copyAsked) {
      tried
        ..copyAsked = true
        ..copyWaiting = true;
      _config?.debugLogService?.info(
        '$hop was not heard passing "${_short(message.text)}" to '
        '${contact.name} on: sending the same packet once more',
        tag: 'AckHash',
      );
      _startPreSentTimer(messageId,
          copy: true, holdMs: _config?.maxSendHoldMs ?? 0);
      _send(messageId, same: true);
      return;
    }
    // Not heard twice. Only a guess: a busy repeater passes a packet on
    // later than the wait allows (field, 2026-12-01: 1.66 s after a wait of
    // 1.43 s, and the try was given up 0.2 s before it was heard). The try
    // is settled when its ACK wait ends ([_handleTimeout]).
    tried.unheard = true;
    _config?.debugLogService?.info(
      '$hop was not heard passing "${_short(message.text)}" to '
      '${contact.name} on, twice: if no ACK comes either, the try will not '
      'count',
      tag: 'AckHash',
    );
  }

  /// A routed try's first repeater stayed silent, but another repeater
  /// that may start a route proved it hears this radio in the last
  /// [rerouteProofWindow]: the silence is that repeater's, not the
  /// radio's. The try does not count, and the message goes again at once
  /// as a new packet on a route planned afresh, which Pathfinder no longer
  /// starts at the silent one; twice at most, then it waits as usual
  /// (field, 2026-12-12: three DMs waited 47 s to 4 minutes after A277,
  /// which never heard the radio, though AA77 had proved it does 10 to
  /// 22 s before).
  bool _rerouteNow(String messageId, Message message, Contact contact,
      PathSelection selection) {
    final config = _config;
    final hop = PathHelper.firstHopHex(selection.pathBytes,
        stride: selection.hashSize);
    final done = _quickReroutes[messageId] ?? 0;
    if (config == null || hop == null) return false;
    final silentStarts = (_silentStarts[messageId] ??= <String>{})..add(hop);
    if (done >= maxQuickReroutes) return false;
    final ago = config.otherStartProvedAgo?.call(hop);
    if (ago == null || ago.isNegative || ago >= rerouteProofWindow) {
      return false;
    }
    // Only when the route planned afresh starts at none of the repeaters
    // this message's tries found silent: Pathfinder may still put one
    // first, where the repeater that proved itself leads nowhere near them
    // (second review, 2026-12-12); and with all of them tried, the rules
    // ask who hears this radio (final review, 2026-12-12).
    _plan(messageId, contact, keep: message.retryCount);
    final next = _plans[messageId]?.elementAtOrNull(message.retryCount);
    if (next == null ||
        (!next.useFlood &&
            silentStarts.contains(PathHelper.firstHopHex(next.pathBytes,
                stride: next.hashSize)))) {
      return false;
    }
    _quickReroutes[messageId] = done + 1;
    config.onWentAgainAtOnce?.call(contact);
    config.debugLogService?.info(
      'Another repeater proved it hears this radio ${ago.inSeconds} s ago: '
      '"${_short(message.text)}" to ${contact.name} goes again at once '
      '(${done + 1}/$maxQuickReroutes)',
      tag: 'AckHash',
    );
    _timeoutTimers.remove(messageId)?.cancel();
    final again = message.copyWith(status: MessageStatus.pending);
    _pendingMessages[messageId] = again;
    _config?.updateMessage(again);
    // A new packet: a new try record.
    _tries[messageId]?.remove(again.retryCount);
    _send(messageId, resend: true);
    return true;
  }

  /// A silent try's first repeater proved it hears this radio within
  /// [rerouteProofWindow] before it went silent: on a busy mesh such a
  /// repeater often misses a send, or this radio misses its pass-on (owner,
  /// 2026-12-12: "It happens a lot"), far more often than the radio has
  /// moved. The message goes again once, after [retryBackoffMs] rather than
  /// [repeaterCooldownMs], with no new proof; a second silence waits for
  /// one (simulator, 2026-12-12: a DM whose repeater had passed this phone's
  /// ACKs on 15 s before waited 4 minutes for a Discover answer).
  bool _goAgainAfterSilence(String messageId, Message message,
      Contact contact, PathSelection selection) {
    final config = _config;
    final hop = PathHelper.firstHopHex(selection.pathBytes,
        stride: selection.hashSize);
    if (config == null ||
        hop == null ||
        _wentAgainAfterSilence.contains(messageId)) {
      return false;
    }
    final ago = config.startProvedAgo?.call(hop);
    if (ago == null || ago.isNegative || ago >= rerouteProofWindow) {
      return false;
    }
    _wentAgainAfterSilence.add(messageId);
    config.debugLogService?.info(
      '$hop proved it hears this radio ${ago.inSeconds} s before it went '
      'silent: "${_short(message.text)}" to ${contact.name} goes again in '
      '${retryBackoffMs ~/ 1000} s, once',
      tag: 'AckHash',
    );
    return true;
  }

  /// The ACK wait of try [rung] ended with nothing heard of it since its
  /// last copy's watch ran out: no repeater's copy, no ACK. Only now is it
  /// settled that the mesh never carried it, so it is not one of the
  /// message's tries (owner, 2026-11-29: "It shouldn't count as a retry
  /// over the mesh. Since the mesh never heard it"). The message waits
  /// until a repeater is heard hearing this radio, then goes again as a
  /// new packet on a route planned afresh. Pathfinder is told now, and
  /// asks which repeaters hear this radio only now: never while an ACK
  /// could still be on its way back.
  void _neverCarried(String messageId, Message message, Contact contact,
      int rung, PathSelection selection) {
    final config = _config;
    if (!(_tries[messageId]?[rung]?.flood ?? selection.useFlood)) {
      final hop = PathHelper.firstHopHex(selection.pathBytes,
              stride: selection.hashSize) ??
          'The first repeater';
      config?.debugLogService?.warn(
        '$hop was not heard passing "${_short(message.text)}" to '
        '${contact.name} on, and no ACK came: the try does not count, '
        'waiting for a repeater that hears this radio',
        tag: 'AckHash',
      );
      _routedResult(messageId, rung, contact, selection, delivered: false);
      if (_rerouteNow(messageId, message, contact, selection)) return;
      final goAgain =
          _goAgainAfterSilence(messageId, message, contact, selection);
      // The silence of the send that went again waits out only what is
      // left of the first silence's pause: going again must not put the
      // wait off (simulator, 2026-12-12: the repeater heard the radio again
      // during that send, whose silence then started 30 s anew).
      final floor = _silenceFloor.remove(messageId);
      final cooldownMs = goAgain
          ? retryBackoffMs
          : floor != null && floor.rung == rung
              ? math.max(0, floor.ends.difference(_now()).inMilliseconds)
              : repeaterCooldownMs;
      if (goAgain) {
        _silenceFloor[messageId] = (
          rung: rung,
          ends: _now().add(const Duration(milliseconds: repeaterCooldownMs)),
        );
      }
      _wait(messageId, message, cooldownMs: cooldownMs, goAgain: goAgain);
      return;
    }
    config?.debugLogService?.warn(
      'No repeater heard "${_short(message.text)}" to ${contact.name}, and '
      'no ACK came — waiting for one to be in range',
      tag: 'AckHash',
    );
    _wait(messageId, message,
        cooldownMs: math.max(_echoWaitMs[messageId] ?? 0, repeaterCooldownMs));
    // A flood nobody echoed is a flood that ended without delivery for
    // now: Pathfinder may answer it with one Discover, whose answers
    // resume the waiting message.
    config?.onFloodAttemptEnded?.call(contact, delivered: false);
  }

  /// Whether attempt [rung] of [messageId] never left my doorstep, as far
  /// as can be told: its first repeater was listened for and heard passing
  /// on neither of the two copies sent.
  bool _silent(String messageId, int rung) {
    final tried = _tries[messageId]?[rung];
    return tried != null &&
        tried.listened &&
        tried.heard == 0 &&
        tried.copyTaken;
  }

  /// What Pathfinder is told of how far attempt [rung] was heard passed
  /// on. [skip]: a failed attempt whose first repeater was listened for
  /// and not heard, with one copy sent, says nothing: most likely two
  /// radios sent at once, and one such miss is no doubt about a doorstep.
  ({int? hops, bool skip}) _heardFor(String messageId, int rung,
      {required bool delivered}) {
    final tried = _tries[messageId]?[rung];
    final hops = tried == null || (tried.heard == 0 && !tried.listened)
        ? null
        : tried.heard;
    if (hops != 0) return (hops: hops, skip: false);
    // Delivered, though its first repeater, listened for, passed neither
    // copy on: they heard this radio another way, which proves nothing of
    // that repeater (rule audit, 2026-12-12).
    if (delivered) return (hops: 0, skip: false);
    return (hops: 0, skip: !_silent(messageId, rung));
  }

  /// A repeater's copy of the try in flight of [messageId] was heard after
  /// its watch ran out, or while its second copy still waited for the
  /// radio: the mesh carries it, later than the wait allowed. Its ACK wait
  /// starts again from now, and a second copy not sent yet is not sent
  /// ([awaitsAck]).
  void _heardLate(String messageId, Message message, _Try tried) {
    final late = tried.unheard || tried.copyWaiting;
    tried.unheard = false;
    final timeoutMs = message.estimatedTimeoutMs;
    if (!late ||
        timeoutMs == null ||
        message.status != MessageStatus.sent ||
        message.waitingForRepeater ||
        _resolvedMessages.contains(messageId)) {
      return;
    }
    final contact = _pendingContacts[messageId];
    _config?.debugLogService?.info(
      'Heard after its wait ran out: the wait for the ACK of '
      '"${_short(message.text)}" to ${contact?.name} starts again',
      tag: 'AckHash',
    );
    _startTimeoutTimer(messageId, timeoutMs);
  }

  /// A repeater's copy of a routed DM of mine was read from the radio's RX
  /// log: the DM stamped [timestampSeconds] to [contactKey], sent as
  /// attempt [wireAttempt] with [textBytes], heard with [hopsLeft] still to
  /// go ([hopWidth] bytes each). The hops of its route before those have
  /// carried it, and the first of them heard this radio.
  void noteOwnCopy(String contactKey, int timestampSeconds, int wireAttempt,
      List<int> textBytes, List<int> hopsLeft, int hopWidth) {
    final config = _config;
    if (config == null) return;
    for (final MapEntry(key: id, value: message)
        in _pendingMessages.entries) {
      final contact = _pendingContacts[id];
      // The try that went out under this number: a resend's number is not
      // its try's. The route that very send went on.
      final rung = _rungOfWire[id]?[wireAttempt];
      if (rung == null ||
          contact == null ||
          contact.publicKeyHex != contactKey ||
          message.timestamp.millisecondsSinceEpoch ~/ 1000 !=
              timestampSeconds ||
          !listEquals<int>(_sentBytes(contact, message), textBytes)) {
        continue;
      }
      // The routes that send went on that this copy fits. Two whose ends
      // match cannot be told apart by the hops still to go: neither first
      // repeater is proved (final review, 2026-12-12).
      final fits = [
        for (final way in _routeOfWire[id]?[wireAttempt] ??
            [?_attemptRoutes[id]?[rung]])
          if (!way.useFlood &&
              way.hashSize == hopWidth &&
              (PathHelper.hopsBefore(way.pathBytes, hopsLeft, stride: hopWidth)
                      ?.isNotEmpty ??
                  false))
            way,
      ];
      final firsts = {
        for (final way in fits)
          PathHelper.firstHopHex(way.pathBytes, stride: way.hashSize),
      };
      if (firsts.length > 1) {
        config.debugLogService?.info(
          'A copy of "${_short(message.text)}" to ${contact.name} was passed '
          'on, but its try went two ways that end alike: neither first '
          'repeater is credited',
          tag: 'AckHash',
        );
        noteHeardByRepeater();
        return;
      }
      final selection = fits.firstOrNull;
      if (selection == null) continue;
      final route = selection.pathBytes;
      // The hops in front of the ones still to go carried it.
      final carried =
          PathHelper.hopsBefore(route, hopsLeft, stride: hopWidth);
      if (carried == null || carried.isEmpty) return;
      final hops = carried.length ~/ hopWidth;
      // A send whose try has gone again since, on a new packet: its copy
      // proves its own first repeater and leaves the send in flight alone
      // (third review, 2026-12-12: a late pass-on of a silent try was
      // credited to the route it was sent again on, and stopped that
      // send's watch).
      final newest = _rungOfWire[id]!.entries
          .where((e) => e.value == rung)
          .map((e) => e.key)
          .reduce(math.max);
      if (wireAttempt != newest) {
        if (_earlierSendsHeard.add('$id $wireAttempt')) {
          config.debugLogService?.info(
            '${PathHelper.lastHopHex(carried, stride: hopWidth)} passed an '
            'earlier send of "${_short(message.text)}" to ${contact.name} on, '
            'late (attempt ${rung + 1}): its first repeater hears this radio',
            tag: 'AckHash',
          );
          config.onPassedOn?.call(contact, selection);
          // Told failed as never passed on, it was passed on: its ACK, if
          // it comes, takes back no silence (final review, 2026-12-12).
          final told = _toldFailed[id]?[rung];
          if (told != null) {
            for (var i = 0; i < told.length; i++) {
              final t = told[i];
              if (t.hops == 0 && t.wires.contains(wireAttempt)) {
                told[i] = (route: t.route, wires: t.wires, hops: hops);
              }
            }
          }
        }
        noteHeardByRepeater();
        return;
      }
      final tried = _try(id, rung);
      final before = tried.heard;
      if (before >= hops) return;
      tried.heard = hops;
      if (message.retryCount == rung) {
        _passOnTimers.remove(id)?.cancel();
        // The first heard of it: one more hop later starts nothing again.
        if (before == 0) _heardLate(id, message, tried);
      }
      // How long it took is logged: the wait is sized from firmware
      // defaults, and a repeater's owner can set its delay longer.
      final sentAt = message.sentAt;
      final after = sentAt == null || message.retryCount != rung
          ? ''
          : ', ${DateTime.now().difference(sentAt).inMilliseconds} ms '
              'after the radio took it';
      config.debugLogService?.info(
        '${PathHelper.lastHopHex(carried, stride: hopWidth)} '
        'passed "${_short(message.text)}" to ${contact.name} on '
        '(attempt ${rung + 1}, hop $hops of ${selection.hopCount}$after)',
        tag: 'AckHash',
      );
      config.measureLog?.line('out', {
        'c': MeasureLog.contact(contactKey),
        'ts': timestampSeconds,
        'n': rung + 1,
        'r': PathHelper.lastHopHex(carried, stride: hopWidth),
        'w': hopWidth,
        'hops': hops,
        'of': selection.hopCount,
        'a': config.measureLog?.area(),
      });
      if (before == 0) config.onPassedOn?.call(contact, selection);
      noteHeardByRepeater();
      return;
    }
  }

  /// A flood just left the radio: if a repeater's copy of it can be seen
  /// at all, wait the firmware-anchored echo window for one; none means
  /// no repeater heard this radio, and the message is parked when one was
  /// heard within [repeaterHeardWindow]. [isFlood] is how the radio says it
  /// sent it (RESP_CODE_SENT), which wins over the plan: a rung planned as a
  /// flood that the radio sent on a route it still held can never come back
  /// as a flood echo, so waiting for one parked it next to a repeater; and
  /// a rung the radio flooded for want of a route can.
  void _armEchoWatch(
      String messageId, Contact contact, Message message, int attemptTimeoutMs,
      {bool? isFlood}) {
    final config = _config;
    final airtime = config?.estimateAirtime;
    final selection = _attemptRoutes[messageId]?[message.retryCount];
    if (config == null || airtime == null || selection == null) return;
    if (!(isFlood ?? selection.useFlood)) return;
    final width = config.pathHashByteWidth?.call() ?? contact.pathHashSize;
    // A repeater's copy is the packet with that repeater's code added, and
    // must fit the radio's RX log to be seen at all (#117).
    final tried = _try(messageId, message.retryCount);
    final echoBytes = tried.packetBytes + width;
    if (echoBytes + 3 > maxFrameSize) return;
    tried.listened = true;
    final waitMs =
        TimeoutHelper.echoWaitMs(airtime(echoBytes), attemptTimeoutMs);
    _echoWaitMs[messageId] = waitMs;
    _echoObservable.add(messageId);
    _echoTimers[messageId]?.cancel();
    _echoTimers[messageId] =
        Timer(Duration(milliseconds: waitMs), () => _park(messageId));
  }

  /// The raw RX log showed a repeater's copy of a flooded DM of mine to
  /// the contact whose first key byte is [destByte]: somebody heard me.
  /// One heard after its watch ran out is heard all the same
  /// ([_heardLate]).
  void noteOwnFloodEcho(int destByte) {
    for (final MapEntry(key: id, value: message)
        in _pendingMessages.entries) {
      final key = _pendingContacts[id]?.publicKey;
      if (key == null || key.isEmpty || key[0] != destByte) continue;
      final tried = _tries[id]?[message.retryCount];
      // Watched for now, or a flood try whose watch ran out or whose copy
      // still waits to go: an echo then is late, and heard all the same. A
      // routed try is never one, whatever its first key byte.
      final late = tried != null &&
          tried.flood &&
          (tried.unheard || tried.copyWaiting);
      final watch = _echoTimers.remove(id);
      if (watch == null && !late) continue;
      watch?.cancel();
      _echoHeard.add(id);
      // The first echo heard of it: the echoes after it start nothing
      // again.
      if (tried != null && tried.heard == 0) {
        tried.heard = 1;
        _heardLate(id, message, tried);
      }
    }
    // Once Pathfinder has filed the echo, which it reads in a later
    // microtask: a woken message is planned from it (second review,
    // 2026-12-12).
    Timer.run(noteHeardByRepeater);
  }

  void _park(String messageId) {
    _echoTimers.remove(messageId);
    final message = _pendingMessages[messageId];
    final contact = _pendingContacts[messageId];
    final config = _config;
    if (message == null || contact == null || config == null) return;
    // Not on this attempt any more, or settled: its own timer runs.
    if (message.status != MessageStatus.sent ||
        _resolvedMessages.contains(messageId)) {
      return;
    }
    if (!repeaterHeardRecently) {
      // The ACK wait runs on, and the ladder after it.
      config.debugLogService?.warn(
        'No repeater heard "${_short(message.text)}" to ${contact.name} '
        'within ${((_echoWaitMs[messageId] ?? 0) / 1000).toStringAsFixed(0)} s, '
        'and none was heard in the last '
        '${repeaterHeardWindow.inMinutes} min — not waiting for one',
        tag: 'AckHash',
      );
      return;
    }
    // A repeater was heard within the last minute, so one is in range: the
    // flood most likely met another transmission. The same packet goes
    // out again now, with nothing shown: a repeater that did pass the
    // first on drops it, so the mesh never carries the flood twice (owner,
    // 2026-11-24: 30 s parked beside a repeater 30 m away).
    final heardAt = _repeaterHeardAt;
    final quick = _quickResends[messageId] ?? 0;
    if (heardAt != null &&
        // A message that waited before goes again once: it was woken by a
        // repeater that proved it hears this radio, and on an edge where
        // proofs come and go each wake would otherwise bring three floods
        // (field, 2026-12-12: two floods nobody echoed, sent seconds after
        // such a proof, waited 2 minutes each).
        quick < (_autoResends.containsKey(messageId) ? 1 : maxQuickResends) &&
        !_now().difference(heardAt).isNegative &&
        _now().difference(heardAt) < quickResendWindow) {
      _quickResends[messageId] = quick + 1;
      config.debugLogService?.info(
        'No repeater passed on "${_short(message.text)}" to ${contact.name} '
        'within ${((_echoWaitMs[messageId] ?? 0) / 1000).toStringAsFixed(0)} s, '
        'but one was heard ${_now().difference(heardAt).inSeconds} s ago: '
        'sending the same packet again (${quick + 1}/$maxQuickResends)',
        tag: 'AckHash',
      );
      // The copy may wait for quiet air: the attempt waits for it, as a
      // routed attempt's second copy does ([_notPassedOn]).
      _try(messageId, message.retryCount).copyWaiting = true;
      _startPreSentTimer(messageId, copy: true, holdMs: config.maxSendHoldMs);
      _send(messageId, same: true);
      return;
    }
    // Only a guess until the ACK wait ends ([_handleTimeout],
    // [_neverCarried]): an echo heard late clears it.
    _try(messageId, message.retryCount).unheard = true;
    config.debugLogService?.info(
      'No repeater heard "${_short(message.text)}" to ${contact.name} within '
      '${((_echoWaitMs[messageId] ?? 0) / 1000).toStringAsFixed(0)} s: if '
      'no ACK comes either, it waits for one to be in range',
      tag: 'AckHash',
    );
  }

  /// [message] waits for a repeater that hears this radio
  /// ([noteHeardByRepeater]), at most [waitLimit]. The ACK wait is
  /// cancelled, not the ACK itself: a copy I failed to hear can still be
  /// delivered, and its ACK flips the message as usual.
  void _wait(String messageId, Message message,
      {required int cooldownMs, bool goAgain = false}) {
    _timeoutTimers.remove(messageId)?.cancel();
    final parked = message.copyWith(waitingForRepeater: true);
    _pendingMessages[messageId] = parked;
    _parkedReady[messageId] = false;
    _heardInCooldown.remove(messageId);
    // Its repeater proved it hears this radio moments before it went
    // silent: it goes when the pause ends, as if heard hearing this radio
    // in it ([_goAgainAfterSilence]).
    if (goAgain) _heardInCooldown.add(messageId);
    _cooldownTimers[messageId]?.cancel();
    _cooldownTimers[messageId] = Timer(Duration(milliseconds: cooldownMs), () {
      _cooldownTimers.remove(messageId);
      if (!_parkedReady.containsKey(messageId)) {
        _heardInCooldown.remove(messageId);
        return;
      }
      _parkedReady[messageId] = true;
      // A repeater said it hears this radio while the message cooled down:
      // it goes now, not after the next ask a minute on (field 2026-12-01:
      // A277 answered 7 s into the cooldown, and the DM waited 61 s more).
      if (_heardInCooldown.remove(messageId)) _resumeParked(messageId);
    });
    _parkLimitTimers[messageId]?.cancel();
    _parkLimitTimers[messageId] =
        Timer(waitLimit, () => _parkLimitReached(messageId));
    _config?.updateMessage(parked);
    notifyListeners();
  }

  /// No repeater came into range in [parkLimit]: the parked message fails.
  /// A late ACK still delivers it within [lateAckGrace].
  void _parkLimitReached(String messageId) {
    _parkLimitTimers.remove(messageId);
    if (_parkedReady.remove(messageId) == null) return;
    _cooldownTimers.remove(messageId)?.cancel();
    final message = _pendingMessages[messageId];
    final contact = _pendingContacts[messageId];
    if (message == null ||
        contact == null ||
        _resolvedMessages.contains(messageId)) {
      return;
    }
    _config?.debugLogService?.warn(
      'No repeater heard this radio for ${waitLimit.inMinutes} min: '
      '"${_short(message.text)}" to ${contact.name} failed',
      tag: 'AckHash',
    );
    _fail(messageId, message, contact);
  }

  /// A repeater's transmission reached this radio. That it is heard says
  /// nothing of whether it hears this radio (field, 2026-11-30: inside a
  /// store the phone heard a repeater at 10 dB that never heard it, and a
  /// waiting message went out again and again). So a waiting message is
  /// not sent: this radio asks which repeaters hear it, at most once in
  /// [askPace], and their answer wakes it ([noteHeardByRepeater]).
  void noteRepeaterHeard() {
    _repeaterHeardAt = _now();
    if (_parkedReady.isEmpty && _config?.othersWaitForHearer?.call() != true) {
      return;
    }
    askWhoHearsMe();
  }

  /// Asks which repeaters hear this radio, unless it asked within
  /// [askPace]: one clock for waiting DMs and whatever else waits.
  void askWhoHearsMe() {
    final asked = _askedAt;
    if (asked != null) {
      final since = _now().difference(asked);
      if (!since.isNegative && since < askPace) return;
    }
    _askedAt = _now();
    _config?.askWhoHearsMe?.call();
  }

  /// A repeater was heard hearing this radio: its answer to this radio's
  /// Discover, or its copy of a packet this radio sent. Every waiting
  /// message past its cooldown goes again as a new packet, on a route
  /// planned afresh for the try it was on (up to [maxAutoResends] times),
  /// then its ladder moves on. One still in its cooldown goes when the
  /// cooldown ends.
  void noteHeardByRepeater() {
    for (final id in _parkedReady.keys.toList()) {
      if (_parkedReady[id] == true) {
        _resumeParked(id);
      } else if (_pendingMessages.containsKey(id)) {
        _heardInCooldown.add(id);
      }
    }
    _config?.onHeardByRepeater?.call();
  }

  /// Waiting messages a repeater was heard hearing this radio for while
  /// they cooled down ([noteHeardByRepeater]).
  final Set<String> _heardInCooldown = {};

  void _resumeParked(String id) {
    final message = _pendingMessages[id];
    final contact = _pendingContacts[id];
    if (message == null || contact == null) {
      _parkedReady.remove(id);
      _cooldownTimers.remove(id)?.cancel();
      _parkLimitTimers.remove(id)?.cancel();
      return;
    }
    _parkedReady.remove(id);
    _parkLimitTimers.remove(id)?.cancel();
    final resumed = message.copyWith(
        status: MessageStatus.pending, waitingForRepeater: false);
    _pendingMessages[id] = resumed;
    _config?.updateMessage(resumed);
    final shortText = message.text.length > 20
        ? '${message.text.substring(0, 20)}...'
        : message.text;
    final n = _autoResends[id] ?? 0;
    if (n < maxAutoResends) {
      _autoResends[id] = n + 1;
      _config?.debugLogService?.info(
        'A repeater hears this radio: sending "$shortText" to '
        '${contact.name} again (${n + 1}/$maxAutoResends)',
        tag: 'AckHash',
      );
      // What was learned while it waited decides the route.
      // A new packet: a new try record. Its first wake gets the one quick
      // resend after waiting, whatever was used before it (review,
      // 2026-12-12).
      _tries[id]?.remove(resumed.retryCount);
      if (n == 0) _quickResends.remove(id);
      _plan(id, contact, keep: resumed.retryCount);
      _send(id, resend: true);
    } else {
      _handleTimeout(id);
    }
  }

  bool get hasPendingMessages => _pendingMessages.isNotEmpty;

  /// A message is queued, on the air, awaiting its ACK, or parked for a
  /// repeater to come into range: something still wants to be sent.
  bool get hasMessagesWaiting => _pendingMessages.values.any((m) =>
      m.status == MessageStatus.pending || m.status == MessageStatus.sent);

  /// A message is queued, on the air or awaiting its ACK. Failed messages
  /// kept for a late ACK do not count.
  /// A parked message is not in flight: nothing is on the air for it.
  bool get hasMessagesInFlight => _pendingMessages.values.any(
        (m) =>
            !m.waitingForRepeater &&
            (m.status == MessageStatus.pending ||
                m.status == MessageStatus.sent),
      );

  /// Update the stored contact snapshot for all pending messages to this
  /// contact. Call this when the contact's route choice changes so the
  /// attempts still to come follow it: the firmware ladder reads the live
  /// contact at each attempt, and Pathfinder's ladder is re-planned from
  /// the next attempt on (an override hands it to the firmware ladder).
  void updatePendingContact(Contact contact) {
    final keys = _pendingContacts.entries
        .where((e) => e.value.publicKeyHex == contact.publicKeyHex)
        .map((e) => e.key)
        .toList();
    for (final key in keys) {
      _pendingContacts[key] = contact;
      final message = _pendingMessages[key];
      if (message == null || _resolvedMessages.contains(key)) continue;
      final started = _activeMessages.contains(key);
      _plan(key, contact, keep: started ? message.retryCount + 1 : 0);
    }
  }

  void _startTimeoutTimer(String messageId, int timeoutMs) {
    _timeoutTimers[messageId]?.cancel();
    _timeoutTimers[messageId] = Timer(Duration(milliseconds: timeoutMs), () {
      _handleTimeout(messageId);
    });
  }

  /// A direct attempt that went on the air timed out: tell the graph now,
  /// not at the message's end, so the rungs still to come can be planned
  /// around it (field 2026-10-17: rungs 2 and 3 repeated rung 1's stale
  /// first hop), and a Discover the failure calls for is answered within
  /// the backoff. An ACK of it after that takes the failure back
  /// ([_reportAttempts]).
  void _reportTimedOut(String messageId, int attempt) {
    final contact = _pendingContacts[messageId];
    final selection = _attemptRoutes[messageId]?[attempt];
    if (contact == null || selection == null) return;
    if (selection.useFlood || !(_onAir[messageId]?.contains(attempt) ?? false)) {
      return;
    }
    if (!(_reported[messageId] ??= {}).add(attempt)) return;
    _routedResult(messageId, attempt, contact, selection, delivered: false);
  }

  /// How routed attempt [attempt] ended: for Pathfinder, and for the count
  /// of attempts in a row to this contact that got no answer.
  void _routedResult(
      String messageId, int attempt, Contact contact, PathSelection selection,
      {required bool delivered, int? tripTimeMs}) {
    final told = _toldFailed[messageId]?[attempt] ?? const [];
    final wires = _wiresOf(messageId, attempt)
        .difference({for (final t in told) ...t.wires});
    // Every send of this attempt was told already: once is enough (third
    // review, 2026-12-12: a silent send told again at the end counted as
    // a second silence).
    if (!delivered && told.isNotEmpty && wires.isEmpty) return;
    final heard = _heardFor(messageId, attempt, delivered: delivered);
    final key = contact.publicKeyHex;
    if (delivered) {
      _unanswered.remove(key);
    } else if (heard.hops != 0) {
      _unanswered[key] = (count: _unansweredTo(key) + 1, at: _now());
    }
    if (!heard.skip) {
      if (!delivered) {
        ((_toldFailed[messageId] ??= {})[attempt] ??= [])
            .add((route: selection, wires: wires, hops: heard.hops));
      }
      _config?.onAttemptResult
          ?.call(contact, selection, delivered, tripTimeMs, heard.hops);
    }
  }

  /// Tells the graph how each direct attempt ended, once: the acked one
  /// delivered, those that went on the air and timed out before it
  /// failed (unless already reported at their timeout). An attempt still
  /// on the air when an earlier one is acked is left unjudged, and one the
  /// radio never accepted (a dropped link) says nothing about its route.
  void _reportAttempts(String messageId,
      {int? ackedAttempt,
      int? tripTimeMs,
      int? exactWire,
      int? heardWire,
      Set<int> unjudged = const {}}) {
    final message = _pendingMessages[messageId];
    final contact = _pendingContacts[messageId];
    final routes = _attemptRoutes[messageId];
    if (message == null || contact == null || routes == null) return;
    final onAir = _onAir[messageId] ?? const <int>{};
    final reported = _reported[messageId] ?? const <int>{};
    final timedOut = message.status == MessageStatus.failed
        ? message.retryCount + 1
        : message.retryCount;
    for (final MapEntry(key: i, value: selection) in routes.entries) {
      if (unjudged.contains(i)) continue;
      final told = i == ackedAttempt
          ? _toldOf(messageId, i, exactWire: exactWire, heardWire: heardWire)
          : null;
      if (told != null) {
        // Told it had failed, and its ACK came after all: the failure is
        // taken back, not answered by a delivery beside it (review,
        // 2026-12-12: ACKs 0.3 to 1 s late each flipped the ranking, and
        // a DM typed then went on the worse route). On the route it was
        // told on: the attempt may have gone again on another since.
        _unanswered.remove(contact.publicKeyHex);
        _config?.onArrivedAfterAll?.call(contact, told.route, told.hops);
        continue;
      }
      if (i == ackedAttempt) {
        // The send it names went on its own way: a flood, or a route the
        // attempt has left since, which this delivery proves nothing of
        // (review, 2026-12-12: a flood's ACK credited the route the attempt
        // had gone again on, and wiped that route's silence).
        final sentOn = _routeOfNamedSend(messageId, i,
            exactWire: exactWire, heardWire: heardWire);
        if (selection.useFlood ||
            (sentOn != null && _routeCode(sentOn) != _routeCode(selection)) ||
            // Naming none, of an attempt that went more than one way: which
            // carried it is not known.
            (sentOn == null && _waysOf(messageId, i) > 1)) {
          continue;
        }
        _routedResult(messageId, i, contact, selection,
            delivered: true, tripTimeMs: tripTimeMs);
      } else if (!selection.useFlood &&
          i < timedOut &&
          onAir.contains(i) &&
          !reported.contains(i)) {
        _routedResult(messageId, i, contact, selection, delivered: false);
      }
    }
  }

  /// The route of the send of attempt [rung] an ACK names: [exactWire], or
  /// the one whose attempt byte it carried ([heardWire]) when that tells
  /// one send. Null when it names none.
  PathSelection? _routeOfNamedSend(String messageId, int rung,
      {int? exactWire, int? heardWire}) {
    final routes = _routeOfWire[messageId];
    if (routes == null) return null;
    // A send that went two ways names no one route.
    PathSelection? oneWay(List<PathSelection>? ways) =>
        ways != null && {for (final w in ways) _routeCode(w)}.length == 1
            ? ways.first
            : null;
    if (exactWire != null) return oneWay(routes[exactWire]);
    if (heardWire == null) return null;
    final sends = _sendsOf(messageId, rung);
    if (sends.any((s) => s.blind)) return null;
    final fits = {
      for (final s in sends)
        if (heardWire > 3 ? s.wire == heardWire : s.wire <= 3) s.wire,
    };
    return fits.length == 1 ? oneWay(routes[fits.single]) : null;
  }

  /// The sends attempt [rung] of [messageId] has made, as the radio took
  /// them.
  List<({int rung, int wire, bool flood, bool blind})> _sendsOf(
          String messageId, int rung) =>
      [
        for (final MapEntry(:key, :value) in _ackHashToMessageId.entries)
          if (value.messageId == messageId)
            for (final s in _sendsByAck[key] ?? const [])
              if (s.rung == rung) s,
      ];

  /// The routed tries on the wire attempt [rung] of [messageId] has made:
  /// a flood is never told failed, so no routed failure holds one (final
  /// review, 2026-12-12: a flood's late ACK took a routed failure back and
  /// proved that route's start).
  Set<int> _wiresOf(String messageId, int rung) =>
      {for (final s in _sendsOf(messageId, rung)) if (!s.flood) s.wire};

  /// How many ways the sends of attempt [rung] of [messageId] went.
  int _waysOf(String messageId, int rung) => {
        for (final MapEntry(key: wire, value: ways)
            in (_routeOfWire[messageId] ?? const <int, List<PathSelection>>{})
                .entries)
          if (_rungOfWire[messageId]?[wire] == rung)
            for (final way in ways) _routeCode(way),
      }.length;

  /// The failure told of attempt [rung] that an ACK of it answers: the one
  /// that stood for the try the ACK names ([exactWire], a MeshTrax ACK), or
  /// whose attempt byte it carried on the air ([heardWire]: above 3 a
  /// resend's own number, 3 or below a first send, unless a send of the
  /// attempt filled its blocks and the byte says nothing); with neither,
  /// the last told, unless the attempt has gone again since, whose ACK it
  /// then is taken to be.
  ({PathSelection route, Set<int> wires, int? hops})? _toldOf(
      String messageId, int rung,
      {int? exactWire, int? heardWire}) {
    final told = _toldFailed[messageId]?[rung];
    if (told == null || told.isEmpty) return null;
    if (exactWire != null) {
      return told.where((t) => t.wires.contains(exactWire)).firstOrNull;
    }
    final sends = _sendsOf(messageId, rung);
    if (heardWire != null && !sends.any((s) => s.blind)) {
      bool fits(int w) => heardWire > 3 ? w == heardWire : w <= 3;
      return told.where((t) => t.wires.any(fits)).firstOrNull;
    }
    final wires = {for (final t in told) ...t.wires};
    return sends.every((s) => wires.contains(s.wire)) ? told.last : null;
  }

  void _cleanupMessage(String messageId) {
    _moveAckHashesToHistory(messageId);
    _ackHashToMessageId.removeWhere((hash, mapping) {
      if (mapping.messageId != messageId) return false;
      _sendsByAck.remove(hash);
      return true;
    });
    _expectedHashToMessageId.removeWhere((_, msgId) => msgId == messageId);
    _sentWithoutHash.remove(messageId);
    _pendingMessages.remove(messageId);
    _pendingContacts.remove(messageId);
    _plans.remove(messageId);
    _pathfinderLadders.remove(messageId);
    _floodFirst.remove(messageId);
    _nearMaxText.remove(messageId);
    _attemptRoutes.remove(messageId);
    _onAir.remove(messageId);
    _reported.remove(messageId);
    _toldFailed.remove(messageId);
    _tries.remove(messageId);
    _passOnTimers.remove(messageId)?.cancel();
    _echoTimers.remove(messageId)?.cancel();
    _echoWaitMs.remove(messageId);
    _echoObservable.remove(messageId);
    _echoHeard.remove(messageId);
    _parkedReady.remove(messageId);
    _cooldownTimers.remove(messageId)?.cancel();
    _parkLimitTimers.remove(messageId)?.cancel();
    _autoResends.remove(messageId);
    _quickResends.remove(messageId);
    _quickReroutes.remove(messageId);
    _silentStarts.remove(messageId);
    _wentAgainAfterSilence.remove(messageId);
    _silenceFloor.remove(messageId);
    _heardInCooldown.remove(messageId);
    _resendAttempts.remove(messageId);
    _wireAttempts.remove(messageId);
    _wireRungs.remove(messageId);
    _rungOfWire.remove(messageId);
    _routeOfWire.remove(messageId);
    _earlierSendsHeard.removeWhere((k) => k.startsWith('$messageId '));
    _timeoutTimers.remove(messageId);
    _resolvedMessages.remove(messageId);
  }

  void _handleTimeout(String messageId) {
    final message = _pendingMessages[messageId];
    final contact = _pendingContacts[messageId];
    final config = _config;

    if (message == null || contact == null) {
      debugPrint(
        'Timeout fired but message $messageId no longer pending (likely already delivered)',
      );
      return;
    }

    // Its last copy went unheard, and nothing was heard of it since.
    final tried = _tries[messageId]?[message.retryCount];
    final selection = _attemptRoutes[messageId]?[message.retryCount];
    if (tried != null &&
        tried.unheard &&
        selection != null &&
        message.status == MessageStatus.sent &&
        !message.waitingForRepeater) {
      tried.unheard = false;
      _passOnTimers.remove(messageId)?.cancel();
      _neverCarried(messageId, message, contact, message.retryCount, selection);
      return;
    }

    final shortText = message.text.length > 20
        ? '${message.text.substring(0, 20)}...'
        : message.text;
    // "retrying" was said of the last try too, a line before "failed".
    final more = message.retryCount < _attemptBudget(messageId) - 1;
    config?.debugLogService?.warn(
      'Timeout: No ACK received for "$shortText" to ${contact.name} (attempt ${message.retryCount}) → ${more ? "retrying" : "that was the last try"}',
      tag: 'AckHash',
    );

    _passOnTimers.remove(messageId)?.cancel();
    _reportTimedOut(messageId, message.retryCount);
    final timedOut = _attemptRoutes[messageId]?[message.retryCount];
    if (timedOut != null &&
        timedOut.useFlood &&
        (_onAir[messageId]?.contains(message.retryCount) ?? false)) {
      config?.onFloodAttemptEnded?.call(contact, delivered: false);
    }

    if (message.retryCount < _attemptBudget(messageId) - 1) {
      const backoffMs = retryBackoffMs;

      final updatedMessage = message.copyWith(
        retryCount: message.retryCount + 1,
        status: MessageStatus.pending,
        waitingForRepeater: false,
      );

      _pendingMessages[messageId] = updatedMessage;
      config?.updateMessage(updatedMessage);
      // The failure just reported may have changed Pathfinder's ranking
      // (a doorstep held, a corridor marked down): re-plan the rungs still
      // to come instead of repeating this one's mistake.
      _plan(messageId, contact, keep: updatedMessage.retryCount);

      config?.debugLogService?.info(
        'Scheduling retry for "$shortText" to ${contact.name} after ${backoffMs}ms backoff',
        tag: 'AckHash',
      );

      _timeoutTimers[messageId] = Timer(Duration(milliseconds: backoffMs), () {
        final waiting = _pendingMessages[messageId];
        final to = _pendingContacts[messageId];
        if (waiting == null || to == null) return;
        // What the wait brought counts too: a Discover's answers, a
        // repeater heard passing the last attempt on after all.
        _plan(messageId, to, keep: waiting.retryCount);
        _send(messageId);
      });
    } else {
      _fail(messageId, message, contact);
    }
  }

  /// The ladder is over without an ACK: max retries reached, the park
  /// limit, or a send that threw ([clearRoute] false: nothing to clear
  /// over a link that just failed a write).
  void _fail(String messageId, Message message, Contact contact,
      {bool clearRoute = true}) {
    final config = _config;
    _logSummary(messageId, message, contact);
    final failedMessage = message.copyWith(
        status: MessageStatus.failed, waitingForRepeater: false);
    _pendingMessages[messageId] = failedMessage;

    if (clearRoute) config?.clearContactPath?.call(contact);

    config?.updateMessage(failedMessage);

    notifyListeners();

    _onMessageResolved(messageId, contact.publicKeyHex, delivered: false);

    // Keep the message matchable so a late ACK from any attempt still
    // flips it to delivered; the firmware holds 8 expected ACKs itself.
    _timeoutTimers[messageId]?.cancel();
    _timeoutTimers[messageId] = Timer(lateAckGrace, () {
      _reportAttempts(messageId);
      _cleanupMessage(messageId);
    });
  }

  void _moveAckHashesToHistory(String messageId) {
    final ackHashes = _expectedAckHashes.remove(messageId);
    if (ackHashes != null && ackHashes.isNotEmpty) {
      _ackHistory.add(
        _AckHistoryEntry(
          messageId: messageId,
          ackHashes: ackHashes,
          timestamp: DateTime.now(),
        ),
      );

      while (_ackHistory.length > maxAckHistorySize) {
        _ackHistory.removeAt(0);
      }
    }
  }

  bool _checkAckHistory(int ackHash) {
    for (final entry in _ackHistory) {
      for (final expectedHash in entry.ackHashes) {
        if (expectedHash == ackHash) {
          return true;
        }
      }
    }
    return false;
  }

  /// Whether [ackHash] is the ACK code of a DM of mine that waits for it or
  /// was settled lately: a copy of it heard on the air belongs to my DM.
  bool isOurAck(int ackHash) =>
      waitingForAck(ackHash) != null || _checkAckHistory(ackHash);

  /// How long ago the attempt [ackHash] belongs to went out, while its DM
  /// still waits for an ACK; null when nothing waits for that hash.
  Duration? waitingForAck(int ackHash) {
    final mapping = _ackHashToMessageId[ackHash.toRadixString(16).padLeft(8, '0')];
    if (mapping == null || !_pendingMessages.containsKey(mapping.messageId)) {
      return null;
    }
    return _now().difference(mapping.timestamp);
  }

  /// Which rung of [sends], the sends sharing one ACK code, an ACK was for,
  /// from what the app saw of it: a path reply answers a flooded copy, a
  /// plain or MULTIPART ACK a routed one (BaseChatMesh::onPeerDataRecv);
  /// and the byte the receiver copies from the DM's tail is the attempt
  /// number above 3, 0 at or below, except for a [_blindAttemptByte] send,
  /// which any byte fits. Null while more than one rung fits.
  ///
  /// [exactWire]: the try a MeshTrax ACK names, which settles it alone. Its
  /// other marks are a firmware ACK's and say nothing of a MeshTrax one: a
  /// flooded MeshTrax try is answered by no path reply, and a text too long
  /// for a standard DM makes every try [_blindAttemptByte] (second audit,
  /// 2026-11-28: a delivered fifth-try flood was credited to the first
  /// try's route).
  static int? _rungAcked(
      List<({int rung, int wire, bool flood, bool blind})> sends,
      {bool? viaPathReply, int? wireAttempt, int? exactWire}) {
    if (exactWire != null) {
      final rungs = {for (final s in sends) if (s.wire == exactWire) s.rung};
      return rungs.length == 1 ? rungs.single : null;
    }
    var fit = sends;
    if (viaPathReply != null) {
      fit = [for (final s in fit) if (s.flood == viaPathReply) s];
    }
    if (wireAttempt != null && {for (final s in fit) s.rung}.length > 1) {
      fit = [
        for (final s in fit)
          if (s.blind ||
              (wireAttempt > 3 ? s.wire == wireAttempt : s.wire <= 3))
            s,
      ];
    }
    final rungs = {for (final s in fit) s.rung};
    return rungs.length == 1 ? rungs.single : null;
  }

  /// [viaPathReply] and [wireAttempt]: what the app saw of the ACK on the
  /// air (a HeardAck), when it saw it.
  void handleAckReceived(int ackHash, int tripTimeMs,
      {bool? viaPathReply, int? wireAttempt, int? exactWire}) {
    final config = _config;
    String? matchedMessageId;
    int? matchedAttemptIndex;
    int? matchedPathLength;
    // Rungs the ACK may be for, when it can't be told which: none of them
    // proves or fails its route.
    var unjudged = const <int>{};
    final ackHashHex = ackHash.toRadixString(16).padLeft(8, '0');

    // Clean up old ACK hash mappings (older than 15 minutes)
    final cutoffTime = _now().subtract(TimeoutHelper.lateAckWindow);
    final hashesToRemove = <String>[];
    for (var entry in _ackHashToMessageId.entries) {
      // Not while its message is on the way: one that waited for a
      // repeater longer still needs its tries told apart (second review,
      // 2026-12-12).
      if (entry.value.timestamp.isBefore(cutoffTime) &&
          !_pendingMessages.containsKey(entry.value.messageId)) {
        hashesToRemove.add(entry.key);
      }
    }
    for (var hash in hashesToRemove) {
      _ackHashToMessageId.remove(hash);
      _sendsByAck.remove(hash);
    }

    // Use direct O(1) lookup via ACK hash mapping
    final mapping = _ackHashToMessageId[ackHashHex];
    if (mapping != null) {
      matchedMessageId = mapping.messageId;
      matchedAttemptIndex = mapping.attemptIndex;
      matchedPathLength = mapping.pathLength;
      final sends = _sendsByAck[ackHashHex];
      final rungs = <int>{...?sends?.map((s) => s.rung)};
      // Also for one try on record when the ACK names its try: it may
      // name another, whose own record never came (third review,
      // 2026-11-29).
      if (rungs.length > 1 || (exactWire != null && rungs.isNotEmpty)) {
        final rung = _rungAcked(sends!,
            viaPathReply: viaPathReply,
            wireAttempt: wireAttempt,
            exactWire: exactWire);
        if (rung != null) {
          matchedAttemptIndex = rung;
        } else {
          unjudged = rungs;
        }
        // Said when there was a choice to make, or none could be made.
        if (rungs.length > 1 || rung == null) {
          config?.debugLogService?.info(
          'ACK hash $ackHashHex stands for attempts '
          '${rungs.map((r) => r + 1).join(" and ")}: '
          '${rung == null ? "can't tell which, no route credited" : "it was attempt ${rung + 1}"}',
          tag: 'AckHash',
          );
        }
      }
    } else {
      config?.debugLogService?.warn(
        'PUSH_CODE_SEND_CONFIRMED: ACK hash $ackHashHex not found in direct mapping, trying fallback',
        tag: 'AckHash',
      );
      // Fallback: Check against ALL expected ACK hashes (from all retry attempts)
      for (var entry in _expectedAckHashes.entries) {
        final messageId = entry.key;
        final expectedHashes = entry.value;

        for (final expectedHash in expectedHashes) {
          if (expectedHash == ackHash) {
            matchedMessageId = messageId;
            matchedAttemptIndex = expectedHashes.indexOf(expectedHash);
            break;
          }
        }

        if (matchedMessageId != null) break;
      }
    }

    final ackMessage =
        matchedMessageId == null ? null : _pendingMessages[matchedMessageId];
    final ackContact =
        matchedMessageId == null ? null : _pendingContacts[matchedMessageId];
    final ackRung = ackMessage == null
        ? null
        : (matchedAttemptIndex ?? ackMessage.retryCount) + 1;
    config?.measureLog?.line('ack', {
      'h': ackHashHex,
      'c': ackContact == null
          ? null
          : MeasureLog.contact(ackContact.publicKeyHex),
      'ts': ackMessage == null
          ? null
          : ackMessage.timestamp.millisecondsSinceEpoch ~/ 1000,
      'n': unjudged.isEmpty ? ackRung : null,
      // Heard on the air before the radio counted it: a path reply, or a
      // plain or MULTIPART ACK.
      'heard': viaPathReply == null ? null : (viaPathReply ? 'path' : 'ack'),
      'ms': tripTimeMs,
    });

    if (matchedMessageId != null) {
      final message = _pendingMessages[matchedMessageId];
      if (message == null) {
        _ackHashToMessageId.remove(ackHashHex);
        _sendsByAck.remove(ackHashHex);
        return;
      }
      final contact = _pendingContacts[matchedMessageId];
      final ackedAttempt = matchedAttemptIndex ?? message.retryCount;
      if (contact != null) config?.onAckMatched?.call(contact, ackHash);

      final shortText = message.text.length > 20
          ? '${message.text.substring(0, 20)}...'
          : message.text;
      config?.debugLogService?.info(
        'PUSH_CODE_SEND_CONFIRMED: ACK hash $ackHashHex ✓ "$shortText" delivered to ${contact?.name ?? "unknown"} on attempt $ackedAttempt in ${tripTimeMs}ms',
        tag: 'AckHash',
      );

      _timeoutTimers[matchedMessageId]?.cancel();

      // Record the attempt that was actually acknowledged, not the one
      // that happened to be in flight — its route too, since a later
      // attempt may have overwritten the message's.
      final acked = _routeOfNamedSend(matchedMessageId, ackedAttempt,
              exactWire: exactWire, heardWire: wireAttempt) ??
          _attemptRoutes[matchedMessageId]?[ackedAttempt];
      if (acked != null && acked.useFlood && contact != null &&
          unjudged.isEmpty) {
        config?.onFloodAttemptEnded?.call(contact, delivered: true);
      }
      final deliveredMessage = message.copyWith(
        status: MessageStatus.delivered,
        deliveredAt: DateTime.now(),
        tripTimeMs: tripTimeMs,
        retryCount: ackedAttempt,
        pathLength: acked == null
            ? (matchedPathLength ?? message.pathLength)
            : (acked.useFlood ? -1 : acked.hopCount),
        pathBytes:
            acked == null ? null : Uint8List.fromList(acked.pathBytes),
        pathHashSize: acked?.hashSize,
        routeSource: acked?.source ?? RouteSource.firmware,
        deliveredLate: message.status == MessageStatus.failed,
        waitingForRepeater: false,
      );

      final wasAlreadyResolved = _resolvedMessages.contains(matchedMessageId);

      _reportAttempts(matchedMessageId,
          ackedAttempt: unjudged.isEmpty ? ackedAttempt : null,
          tripTimeMs: tripTimeMs,
          exactWire: exactWire,
          heardWire: wireAttempt,
          unjudged: unjudged);
      if (contact != null) {
        _logSummary(matchedMessageId, message, contact,
            deliveredOn: ackedAttempt);
      }
      _cleanupMessage(matchedMessageId);

      config?.updateMessage(deliveredMessage);

      if (contact != null && !wasAlreadyResolved) {
        _onMessageResolved(matchedMessageId, contact.publicKeyHex,
            delivered: true);
      }

      // After the queue has moved on, so the listener can tell whether
      // another send is already in flight.
      if (contact != null && deliveredMessage.pathLength == -1) {
        config?.onFloodDelivered?.call(contact);
      }

      notifyListeners();
    } else {
      if (_checkAckHistory(ackHash)) {
        config?.debugLogService?.info(
          'PUSH_CODE_SEND_CONFIRMED: ACK hash $ackHashHex matched a recently completed message (duplicate ACK)',
          tag: 'AckHash',
        );
      } else {
        config?.debugLogService?.error(
          'PUSH_CODE_SEND_CONFIRMED: ACK hash $ackHashHex has no matching message!',
          tag: 'AckHash',
        );
        debugPrint('No matching message found for ACK: $ackHashHex');
      }
    }
  }

  String? getContactKeyForAckHash(int ackHash) {
    for (var entry in _pendingMessages.entries) {
      final message = entry.value;
      if (message.expectedAckHash != null &&
          message.expectedAckHash == ackHash) {
        final contact = _pendingContacts[entry.key];
        return contact?.publicKeyHex;
      }
    }
    return null;
  }

  @override
  void dispose() {
    for (var timer in _timeoutTimers.values) {
      timer.cancel();
    }
    _timeoutTimers.clear();
    _pendingMessages.clear();
    _pendingContacts.clear();
    _plans.clear();
    _pathfinderLadders.clear();
    _floodFirst.clear();
    _nearMaxText.clear();
    _attemptRoutes.clear();
    _onAir.clear();
    _reported.clear();
    _toldFailed.clear();
    for (final timer in _passOnTimers.values) {
      timer.cancel();
    }
    _passOnTimers.clear();
    _tries.clear();
    _unanswered.clear();
    for (final timer in _echoTimers.values) {
      timer.cancel();
    }
    for (final timer in _cooldownTimers.values) {
      timer.cancel();
    }
    for (final timer in _parkLimitTimers.values) {
      timer.cancel();
    }
    _parkLimitTimers.clear();
    _echoTimers.clear();
    _echoWaitMs.clear();
    _parkedReady.clear();
    _cooldownTimers.clear();
    _autoResends.clear();
    _quickResends.clear();
    _quickReroutes.clear();
    _silentStarts.clear();
    _wentAgainAfterSilence.clear();
    _silenceFloor.clear();
    _heardInCooldown.clear();
    _resendAttempts.clear();
    _wireAttempts.clear();
    _wireRungs.clear();
    _rungOfWire.clear();
    _routeOfWire.clear();
    _earlierSendsHeard.clear();
    _expectedAckHashes.clear();
    _ackHistory.clear();
    _ackHashToMessageId.clear();
    _sendsByAck.clear();
    _sendQueue.clear();
    _activeMessages.clear();
    _resolvedMessages.clear();
    _sentWithoutHash.clear();
    super.dispose();
  }
}
