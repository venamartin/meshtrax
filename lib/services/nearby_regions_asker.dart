import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../models/contact.dart';
import '../models/path_selection.dart';
import '../models/repeater_regions.dart';
import '../utils/app_logger.dart';
import 'region_service.dart';

/// After a Discover the user started, asks each repeater that answered for
/// the regions it carries (ANON_REQ_TYPE_REGIONS), one at a time.
///
/// Firmware limits (simple_repeater/MyMesh.cpp, companion MyMesh.cpp):
/// - the question must arrive DIRECT, so it goes on the repeater's route,
///   or on a zero-hop route when the radio has none (it just answered a
///   zero-hop Discover);
/// - a repeater not saved on the radio is skipped: asking one would make
///   the radio add a nameless contact for it;
/// - each repeater answers 4 such questions every 3 minutes, from anyone,
///   so a repeater is asked at most once an hour;
/// - the radio tracks one pending request, so these go one after another.
class NearbyRegionsAsker {
  NearbyRegionsAsker(this._connector, this._regions);

  final MeshCoreConnector _connector;
  final RegionService _regions;

  /// How long to wait for a repeater's answer.
  @visibleForTesting
  static Duration answerWait = const Duration(seconds: 12);

  bool _busy = false;

  Future<void> askAll(List<Uint8List> answered) async {
    if (_busy || !_connector.supportsRegions) return;
    _busy = true;
    try {
      for (final key in answered) {
        if (!_connector.isConnected) break;
        await _ask(key);
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> _ask(Uint8List key) async {
    final keyHex = pubKeyToHex(key);
    if (_regions.askedLately(keyHex)) return;
    final repeater = _connector.contacts
        .where((c) => c.publicKeyHex == keyHex && c.type == advTypeRepeater)
        .firstOrNull;
    if (repeater == null) return;

    final answer = await _request(repeater);
    if (answer == null) return;
    final names = RepeaterRegions.parseNameList(answer);
    appLogger.info(
      'Regions of ${repeater.name}: ${names.isEmpty ? 'none' : names.join(', ')}',
      tag: 'Regions',
    );
    await _regions.saveReport(keyHex, names);
  }

  /// The repeater's comma list, or null when no answer came.
  Future<String?> _request(Contact repeater) async {
    final route = repeater.pathLength >= 0
        ? PathSelection(
            pathBytes: repeater.path,
            hopCount: repeater.pathLength,
            hashSize: repeater.pathHashSize,
            useFlood: false,
            source: RouteSource.firmware,
          )
        : PathSelection(
            pathBytes: const [],
            hopCount: 0,
            hashSize: _connector.pathHashByteWidth,
            useFlood: false,
            source: RouteSource.custom,
          );
    final done = Completer<String?>();
    final taken = Completer<void>();
    Uint8List? tag;
    Uint8List? sentFrame;
    final sub = _connector.receivedFrames.listen((frame) {
      if (frame.isEmpty || done.isCompleted) return;
      if (frame[0] == pushCodeBinaryResponse &&
          frame.length >= 10 &&
          tag != null &&
          listEquals(frame.sublist(2, 6), tag)) {
        // [code][reserved][tag x4][repeater clock x4][names], then zeros:
        // the reply is padded to its cipher block.
        final names = frame.sublist(10);
        final end = names.indexOf(0);
        done.complete(
          utf8.decode(
            end < 0 ? names : names.sublist(0, end),
            allowMalformed: true,
          ),
        );
      }
    });
    try {
      await _connector.sendOnRoute(repeater, route, () {
        final frame = sentFrame = buildRegionsRequestFrame(repeater.publicKey);
        unawaited(
          _connector.sentFor(frame).then((sent) {
            if (done.isCompleted) return;
            // Refused, or flooded: the repeater only answers a DIRECT
            // question.
            if (sent == null || sent[0] != respCodeSent || sent[1] == 1) {
              return done.complete(null);
            }
            tag = Uint8List.fromList(sent.sublist(2, 6));
            if (!taken.isCompleted) taken.complete();
          }),
        );
        return _connector.sendFrame(frame);
      });
      // The answer's time starts once the radio has taken it: its SENT can
      // come seconds late while it saves its contacts.
      var inTime = true;
      await Future.any([taken.future, done.future]).timeout(
        MeshCoreConnector.requestSentWindow,
        onTimeout: () => inTime = false,
      );
      if (!inTime) return null;
      return await done.future.timeout(answerWait, onTimeout: () => null);
    } catch (e) {
      appLogger.warn('Asking ${repeater.name} for regions: $e', tag: 'Regions');
      return null;
    } finally {
      if (sentFrame case final f?) _connector.forgetSentFor(f);
      await sub.cancel();
    }
  }
}
