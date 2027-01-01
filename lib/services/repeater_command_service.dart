import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/contact.dart';
import '../models/path_selection.dart';
import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../helpers/timeout_helper.dart';

/// Try [attempt] of [attempts] of a request is going out on [route];
/// again with [wait] once the radio took it and the wait for the answer
/// began.
typedef RequestTry = void Function(
    int attempt, int attempts, PathSelection route, Duration? wait);

class RepeaterCommandService {
  final MeshCoreConnector _connector;
  final Map<String, Completer<String>> _pendingCommands = {};
  final Map<String, Timer> _commandTimeouts = {};
  final Map<String, String> _commandPrefixes = {};
  final Map<String, String> _pendingByPrefix = {};
  // Every token a command was sent under, until the command is done. A
  // reply to an earlier try still answers it: that try ran on the repeater,
  // and the reply that try's retry gets back can differ (a second
  // `region remove` says "not found").
  final Map<String, Completer<String>> _lateByPrefix = {};
  int _prefixCounter = 0;

  static const int maxRetries = 5;

  /// Floor for an early attempt, not a target.
  ///
  /// The repeater waits CLI_REPLY_DELAY_MILLIS (600 ms,
  /// simple_repeater/MyMesh.cpp:59) before it even transmits its reply, so a
  /// budget much under this cannot succeed on any path and would only add a
  /// duplicate transmission.
  static const int minAttemptTimeoutMs = TimeoutHelper.minAttemptMs;

  RepeaterCommandService(this._connector);

  /// A CLI reply that refuses its command, in the firmware's words
  /// (MeshCore CommonCLI and each node's handleCommand): a first word
  /// starting with "err" ("Err - …", "ERR - repeat now deprecated",
  /// "Error, …", "ERROR: …") or "unknown" ("unknown config: …" for a `set`,
  /// "Unknown command", before 1.6.2 "Unknown: …"), in any case, or "??"
  /// (a `get` of a setting it doesn't have: "??: …").
  static bool isRefusal(String reply) {
    final text = reply.trim();
    final word = text.split(RegExp(r'\s')).first.toLowerCase();
    return text.startsWith('??') ||
        word.startsWith('err') ||
        word.startsWith('unknown');
  }

  /// Every attempt scales with the path, and the last attempt keeps the full
  /// conservative budget so a genuinely slow multi-hop path still completes.
  ///
  /// [baseTimeoutMs] is the connector's ROUND-TRIP budget: request legs +
  /// the repeater's reply delay + reply legs + one CAD stall, so on the
  /// bench radios it runs 6.2 s direct, 7.9 s at one hop, 11.1 s at three.
  /// Scaling attempts by it keeps a distant repeater's first attempt long
  /// enough to succeed, which a flat constant did not: 3 s would have expired
  /// on nearly every 3-hop command and put a duplicate on the mesh before the
  /// real reply arrived.
  ///
  /// About 5% of commands get no reply even on a quiet band with the repeater
  /// in the same room, because a half-duplex radio is deaf while it forwards
  /// someone else's traffic. Retrying is the only cure, so what matters is
  /// the cost of one retry — previously `max(8000, base*3)` on every attempt,
  /// i.e. 12.4 s direct and 28.6 s flood against a measured 955 ms round trip.
  ///
  /// Only safe because [handleResponse] discards a reply whose token no
  /// longer matches a pending command. Without that, shortening the timeout
  /// would turn every late reply into an answer for the next command.
  @visibleForTesting
  static int attemptTimeoutMs(
    int baseTimeoutMs,
    int attempt,
    int attemptCount,
  ) =>
      TimeoutHelper.attemptMs(baseTimeoutMs, attempt, attemptCount);

  /// A try's wait. A direct try and a flood wait one round trip, every
  /// time: what a direct answer takes does not grow with the try, and a
  /// flood's budget is already doubled (owner, 2027-01-01: a repeater with
  /// none between waited 6, 12, then 37 s). A route through repeaters keeps
  /// the growing ladder of [attemptTimeoutMs].
  @visibleForTesting
  static int tryTimeoutMs(
    PathSelection route,
    int baseTimeoutMs,
    int attempt,
    int attemptCount,
  ) =>
      route.useFlood || route.hopCount == 0
          ? TimeoutHelper.attemptMs(baseTimeoutMs, 0, 1)
          : attemptTimeoutMs(baseTimeoutMs, attempt, attemptCount);

  /// Send a CLI command to a repeater with automatic retries
  /// Returns a future that completes when a response is received or after max retries
  /// Plans the route of each attempt once for a batch of commands: with
  /// Pathfinder, its routes best first then floods; otherwise the
  /// contact's route for every attempt. A route the app already wrote is
  /// not written again, so a ten-command save does not push the same path
  /// ten times.
  List<PathSelection> preparePath(Contact repeater,
          {int attempts = maxRetries}) =>
      _connector.planRequestAttempts(repeater, attempts);

  /// Pass [plan] from [preparePath] when sending several commands in a
  /// row; omit it for one-offs and it is planned per call. [txtType] is
  /// txtTypeCliCommand when the target is another companion.
  Future<String> sendCommand(
    Contact repeater,
    String command, {
    Function(String)? onResponse,
    Function(int)? onAttempt,
    int retries = maxRetries,
    List<PathSelection>? plan,
    int txtType = txtTypeCliData,
  }) async {
    final repeaterKey = repeater.publicKeyHex;
    final hasPending = _pendingCommands.keys.any(
      (id) => id.startsWith(repeaterKey),
    );
    if (hasPending) {
      throw Exception('Another command is still awaiting a response.');
    }

    final attemptCount = retries < 1 ? 1 : retries;
    final routes = plan ?? preparePath(repeater, attempts: attemptCount);
    final lateReply = Completer<String>();
    final tokens = <String>[];

    try {
      for (int attempt = 0; attempt < attemptCount; attempt++) {
        onAttempt?.call(attempt + 1);
        try {
          final response = await _sendCommandAttempt(
            repeater,
            command,
            _routeFor(routes, attempt),
            attempt,
            attemptCount,
            txtType,
            lateReply,
            tokens,
          );
          onResponse?.call(response);
          return response;
        } catch (e) {
          if (attempt == attemptCount - 1) rethrow;
        }
      }
    } finally {
      tokens.forEach(_lateByPrefix.remove);
    }

    throw Exception('Command failed after $attemptCount attempts');
  }

  Future<String> _sendCommandAttempt(
    Contact repeater,
    String command,
    PathSelection selection,
    int attempt,
    int attemptCount,
    int txtType,
    Completer<String> lateReply,
    List<String> tokens,
  ) async {
    final repeaterKey = repeater.publicKeyHex;
    final commandId = '${repeaterKey}_${DateTime.now().millisecondsSinceEpoch}';
    final completer = Completer<String>();
    _pendingCommands[commandId] = completer;

    final pathLengthValue = selection.useFlood ? -1 : selection.hopCount;
    var responseBytes = maxFrameSize;

    try {
      final prefix = _nextPrefixToken();
      _commandPrefixes[commandId] = prefix;
      _pendingByPrefix[prefix] = commandId;
      _lateByPrefix[prefix] = lateReply;
      tokens.add(prefix);
      final framedCommand = '$prefix$command';
      final timestampSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      _connector.trackRepeaterAck(
        contact: repeater,
        selection: selection,
        text: framedCommand,
        timestampSeconds: timestampSeconds,
        attempt: attempt,
      );
      final frame = buildSendCliCommandFrame(
        repeater.publicKey,
        framedCommand,
        attempt: attempt,
        timestampSeconds: timestampSeconds,
        txtType: txtType,
      );
      responseBytes = frame.length > maxFrameSize ? frame.length : maxFrameSize;
      final baseTimeoutMs = _connector.calculateRoundTripTimeout(
        pathLength: pathLengthValue,
        messageBytes: responseBytes,
        contact: repeater,
      );
      final timeoutMs =
          tryTimeoutMs(selection, baseTimeoutMs, attempt, attemptCount);
      final timeoutSeconds = (timeoutMs / 1000).ceil();
      await _connector.sendOnRoute(repeater, selection, () async {
        if (!lateReply.isCompleted) await _connector.sendFrame(frame);
      });
      _commandTimeouts[commandId]?.cancel();
      _commandTimeouts[commandId] = Timer(
        Duration(milliseconds: timeoutMs),
        () {
          final completer = _pendingCommands[commandId];
          if (completer != null && !completer.isCompleted) {
            completer.completeError(
              'Command timeout after $timeoutSeconds seconds',
            );
            _cleanup(commandId);
          }
        },
      );
    } catch (e) {
      _cleanup(commandId);
      throw Exception('Failed to send command: $e');
    }

    try {
      return await Future.any([completer.future, lateReply.future]);
    } finally {
      _cleanup(commandId);
    }
  }

  /// Attempts for a binary request (status / telemetry / neighbors). One
  /// fewer than [maxRetries]: these are user-watched screens where 3 slow
  /// attempts already take ~15 s, and the per-request cost of a retry is a
  /// whole packet, not a keystroke.
  static const int maxBinaryRequestAttempts = 3;

  /// Sends a CMD_SEND_BINARY_REQ (PAYLOAD_TYPE_REQ) to a repeater with the
  /// same retry-and-escalate treatment CLI commands get, and returns the
  /// response payload (everything after the reflected 4-byte tag).
  ///
  /// The screens used to send ONE frame and arm ONE timer, so ~5% baseline
  /// packet loss meant a red "timed out" banner — and their still-subscribed
  /// listeners then painted the screen green when the reply arrived anyway.
  /// Retrying is safe here in a way it never was for CLI text: the companion
  /// stamps every attempt with getCurrentTimeUnique() (a fresh tag, so the
  /// repeater's strict replay guard accepts it) and clearPendingReqs() makes
  /// it drop a late response to an earlier attempt, so cross-talk cannot
  /// happen at this layer.
  Future<Uint8List> sendBinaryRequest(
    Contact repeater,
    Uint8List requestPayload, {
    int retries = maxBinaryRequestAttempts,
    RequestTry? onAttempt,
    List<PathSelection>? plan,
  }) {
    return _requestWithRetries(
      repeater: repeater,
      buildFrame: () =>
          buildSendBinaryReq(repeater.publicKey, payload: requestPayload),
      match: (frame, tag) {
        if (frame[0] != pushCodeBinaryResponse || frame.length < 7) {
          return null;
        }
        if (tag == null || !listEquals(frame.sublist(2, 6), tag)) return null;
        return Uint8List.fromList(frame.sublist(6));
      },
      retries: retries,
      onAttempt: onAttempt,
      plan: plan,
    );
  }

  /// Sends a CMD_SEND_STATUS_REQ and returns the full
  /// pushCodeStatusResponse frame (callers already parse that layout).
  /// Status responses carry the repeater's key prefix instead of a tag.
  Future<Uint8List> sendStatusRequest(
    Contact repeater, {
    int retries = maxBinaryRequestAttempts,
    RequestTry? onAttempt,
    List<PathSelection>? plan,
  }) {
    return _requestWithRetries(
      repeater: repeater,
      buildFrame: () => buildSendStatusRequestFrame(repeater.publicKey),
      match: (frame, tag) {
        if (frame[0] != pushCodeStatusResponse || frame.length < 8) {
          return null;
        }
        if (!_prefixMatches(frame.sublist(2, 8), repeater.publicKey)) {
          return null;
        }
        return frame;
      },
      retries: retries,
      onAttempt: onAttempt,
      plan: plan,
    );
  }

  /// Telemetry: repeaters answer a binary request (tag-matched); chat
  /// contacts answer with pushCodeTelemetryResponse (prefix-matched).
  /// Returns the Cayenne LPP payload either way.
  Future<Uint8List> sendTelemetryRequest(
    Contact contact, {
    int retries = maxBinaryRequestAttempts,
    RequestTry? onAttempt,
    List<PathSelection>? plan,
  }) {
    if (contact.type != advTypeChat) {
      return sendBinaryRequest(
        contact,
        Uint8List.fromList([reqTypeGetTelemetry]),
        retries: retries,
        onAttempt: onAttempt,
        plan: plan,
      );
    }
    return _requestWithRetries(
      repeater: contact,
      buildFrame: () => buildSendTelemetryReq(contact.publicKey),
      match: (frame, tag) {
        if (frame[0] != pushCodeTelemetryResponse || frame.length < 8) {
          return null;
        }
        if (!_prefixMatches(frame.sublist(2, 8), contact.publicKey)) {
          return null;
        }
        return Uint8List.fromList(frame.sublist(8));
      },
      retries: retries,
      onAttempt: onAttempt,
      plan: plan,
    );
  }

  /// A plan shorter than the attempts keeps its last route.
  static PathSelection _routeFor(List<PathSelection> plan, int attempt) =>
      attempt < plan.length ? plan[attempt] : plan.last;

  static bool _prefixMatches(Uint8List prefix, Uint8List pubKey) {
    if (pubKey.length < 6 || prefix.length < 6) return false;
    for (var i = 0; i < 6; i++) {
      if (prefix[i] != pubKey[i]) return false;
    }
    return true;
  }

  Future<Uint8List> _requestWithRetries({
    required Contact repeater,
    required Uint8List Function() buildFrame,
    required Uint8List? Function(Uint8List frame, Uint8List? tag) match,
    required int retries,
    RequestTry? onAttempt,
    List<PathSelection>? plan,
  }) async {
    final attemptCount = retries < 1 ? 1 : retries;
    final routes = plan ?? preparePath(repeater, attempts: attemptCount);
    for (var attempt = 0; attempt < attemptCount; attempt++) {
      final route = _routeFor(routes, attempt);
      onAttempt?.call(attempt + 1, attemptCount, route, null);
      try {
        final response = await _requestAttempt(
          repeater: repeater,
          frame: buildFrame(),
          match: match,
          selection: route,
          attempt: attempt,
          attemptCount: attemptCount,
          onWait: (wait) =>
              onAttempt?.call(attempt + 1, attemptCount, route, wait),
        );
        return response;
      } on TimeoutException {
        // fall through to the next attempt
      }
    }
    throw TimeoutException('No response after $attemptCount attempts');
  }

  Future<Uint8List> _requestAttempt({
    required Contact repeater,
    required Uint8List frame,
    required Uint8List? Function(Uint8List frame, Uint8List? tag) match,
    required PathSelection selection,
    required int attempt,
    required int attemptCount,
    void Function(Duration wait)? onWait,
  }) async {
    final pathLengthValue = selection.useFlood ? -1 : selection.hopCount;
    // The RESPONSE dominates the round trip — a full neighbors reply is
    // ~150 bytes against a ~50-byte request — and the repeater holds it for
    // SERVER_RESPONSE_DELAY (300 ms) first. Budgeting a full frame keeps
    // the airtime estimate honest for the return leg.
    final messageBytes =
        frame.length > maxFrameSize ? frame.length : maxFrameSize;
    final baseTimeoutMs = _connector.calculateRoundTripTimeout(
      pathLength: pathLengthValue,
      messageBytes: messageBytes,
      contact: repeater,
    );
    final timeoutMs =
        tryTimeoutMs(selection, baseTimeoutMs, attempt, attemptCount);

    final completer = Completer<Uint8List>();
    // Ended by a refusal even when the write failed and nothing awaits it.
    completer.future.ignore();
    // The radio took it, or refused it in a way that waits out the attempt.
    final taken = Completer<void>();
    Uint8List? tag;
    final sub = _connector.receivedFrames.listen((f) {
      if (f.isEmpty || f[0] == respCodeSent) return;
      final payload = match(f, tag);
      if (payload != null && !completer.isCompleted) {
        completer.complete(payload);
      }
    });
    try {
      await _connector.sendOnRoute(repeater, selection, () {
        unawaited(
          _connector.sentFor(frame).then((sent) {
            if (sent != null && sent[0] == respCodeSent && sent.length >= 6) {
              tag = Uint8List.fromList(sent.sublist(2, 6));
            } else if ((sent == null ||
                    (sent.length > 1 && sent[1] == errCodeNotFound)) &&
                !completer.isCompleted) {
              // Its answer lost, or no such contact on the radio: the next
              // attempt now. Other refusals (a full request table) wait out
              // the attempt.
              completer.completeError(TimeoutException('Not sent'));
            }
            if (!taken.isCompleted) taken.complete();
          }),
        );
        return _connector.sendFrame(frame);
      });
      // The reply's time starts once the radio has taken it: its SENT can
      // come seconds late while it saves its contacts, and an attempt that
      // ended first would leave it to the next request's claim.
      await Future.any([taken.future, completer.future]).timeout(
        MeshCoreConnector.requestSentWindow,
        onTimeout: () => throw TimeoutException('Not sent'),
      );
      onWait?.call(Duration(milliseconds: timeoutMs));
      return await completer.future
          .timeout(Duration(milliseconds: timeoutMs));
    } finally {
      _connector.forgetSentFor(frame);
      await sub.cancel();
    }
  }

  /// Hands [reply] to the command waiting on [node] when it answers one:
  /// CLI data from [node] that carries the "XX|" token each command goes
  /// out with, and the firmware reflects. [handleResponse] gives an
  /// untokened text to whatever command is waiting, so a room's posts
  /// (signed plain text, pushed from 2 s after login) and the reply to a
  /// "clock sync" sent by the login dialog or the room chat's Fix clock
  /// would otherwise answer it.
  void handleReply(Contact node, ParsedContactText reply) {
    final text = reply.text;
    if (reply.txtType != txtTypeCliData) return;
    if (text.length < 3 || text[2] != '|') return;
    if (!_prefixMatches(reply.senderPrefix, node.publicKey)) return;
    handleResponse(node, text);
  }

  /// Call this when a text message response is received from a repeater
  void handleResponse(Contact repeater, String responseText) {
    // Find pending command for this repeater and complete it
    final repeaterKey = repeater.publicKeyHex;

    String? commandId;
    String responsePayload = responseText;
    if (responseText.length >= 3 && responseText[2] == '|') {
      // The repeater reflects the token it was sent back on the reply
      // (simple_repeater/MyMesh.cpp:1211), so a token matching nothing
      // pending belongs to an attempt this service has already given up on.
      //
      // It used to fall through to "complete whatever is pending for this
      // repeater", which meant a late reply always landed on the NEXT
      // command — and the settings screen refreshes in batches 200 ms
      // apart. Confirmed on hardware: the app asked "get tx" and was handed
      // "910.5250244,62.5,7,5", which it then stored as the TX power.
      final prefix = responseText.substring(0, 3);
      final match = _pendingByPrefix[prefix];
      if (match == null) {
        final late = _lateByPrefix[prefix];
        if (late != null && !late.isCompleted) {
          late.complete(responseText.substring(3).trimLeft());
        }
        return;
      }
      commandId = match;
      responsePayload = responseText.substring(3).trimLeft();
    }

    // No token at all: firmware that does not reflect the prefix, so there
    // is nothing to match on and the single pending command is the only
    // possible owner.
    commandId ??= _pendingCommands.keys.firstWhere(
      (id) => id.startsWith(repeaterKey),
      orElse: () => '',
    );

    if (commandId.isEmpty) return;

    final completer = _pendingCommands[commandId];
    if (completer != null && !completer.isCompleted) {
      completer.complete(responsePayload);
      _cleanup(commandId);
    }
  }

  void _cleanup(String commandId) {
    _commandTimeouts[commandId]?.cancel();
    _commandTimeouts.remove(commandId);
    _pendingCommands.remove(commandId);
    final prefix = _commandPrefixes.remove(commandId);
    if (prefix != null) {
      _pendingByPrefix.remove(prefix);
    }
  }

  void dispose() {
    for (final timer in _commandTimeouts.values) {
      timer.cancel();
    }
    _commandTimeouts.clear();
    _pendingCommands.clear();
    _commandPrefixes.clear();
    _pendingByPrefix.clear();
    _lateByPrefix.clear();
  }

  String _nextPrefixToken() {
    for (var i = 0; i < 256; i++) {
      final value = _prefixCounter++ & 0xFF;
      final token = '${value.toRadixString(16).padLeft(2, '0').toUpperCase()}|';
      if (!_pendingByPrefix.containsKey(token) &&
          !_lateByPrefix.containsKey(token)) {
        return token;
      }
    }
    return '00|';
  }
}
