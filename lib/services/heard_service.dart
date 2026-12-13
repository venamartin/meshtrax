import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path_graph/path_graph.dart' show MeshId;
import 'package:traxheard/traxheard.dart';

import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../storage/prefs_manager.dart';
import '../utils/app_logger.dart';

/// "Check sends with observers": while it is on, MeshTrax asks an observer
/// server about every channel message it sends, and one that an observer
/// heard isn't sent again. Who heard which message is kept for the grey
/// ear in the chat. The traxheard package does the asking.
///
/// While observers hear this radio, a message only one repeater carried
/// goes out once more, with a back-off (traxheard's README).
class HeardService extends ChangeNotifier {
  HeardService._();

  static HeardService instance = HeardService._();

  @visibleForTesting
  static void resetForTesting() {
    instance._checker.dispose();
    for (final timer in [
      ...instance._missTimers.values,
      ...instance._learnTimers.values,
    ]) {
      timer.cancel();
    }
    instance = HeardService._();
  }

  static const _keyEnabled = 'heard_check_enabled';
  static const _keyServer = 'heard_check_server';
  static const _keyHeard = 'heard_check_heard';
  static const _keyLastEar = 'heard_check_last_ear';
  static const _keyRegions = 'heard_check_regions';
  static const _keyRegionsOff = 'heard_check_regions_off';
  static const _keyServerMoved = 'heard_check_server_moved';

  /// Northern California's observer server moved here from
  /// corescope.stonekitty.net (owner, 2026-12-12). Its observers are the
  /// same, so what they heard is kept.
  static const _movedFrom = 'corescope.stonekitty.net';
  static const serverMovedTo = 'https://cs.baymc.org';

  /// Messages whose observers are kept, newest last.
  static const _keptMessages = 300;

  /// A resend after one repeater needs an observer to have heard this
  /// radio this lately. A day, so a quiet morning doesn't switch it off
  /// for the next message (owner, 2026-11-24: at 2 hours it did); a radio
  /// taken out of the observers' reach is stopped by [missesBeforeBackOff].
  static const proofWindow = Duration(hours: 24);

  /// Resends after one repeater that went unheard, in a row, before they
  /// stop until an observer hears this radio again.
  static const missesBeforeBackOff = 3;

  /// Sends in a region, in a row, that no observer heard before the
  /// region counts as having none: its channels go unchecked, and get no
  /// resend after one repeater, for [regionQuietFor]. Then one send is
  /// checked again, so an observer added since is found; unheard, the
  /// region is quiet for another 48 hours (owner, 2026-12-04; a day
  /// before).
  static const regionMissesBeforeQuiet = 3;
  static const regionQuietFor = Duration(hours: 48);

  /// The region rule's clock; tests move it.
  @visibleForTesting
  static DateTime Function() now = DateTime.now;

  MeshCoreConnector? _connector;
  bool _enabled = false;
  String _server = '';
  ObserverServer? _observerServer;
  final _heard = <String, List<Sighting>>{};

  /// When an observer last heard a channel message of each radio on each
  /// mesh, by key@mesh; for a message sent in a region, by key@mesh|region.
  /// A mesh is the radio's frequency, bandwidth, SF and CR, as Pathfinder
  /// keeps its graphs: observers that hear the home mesh say nothing about
  /// another frequency (owner, 2026-12-01: "No observer on 920, no point
  /// to check").
  final _lastEar = <String, DateTime>{};

  /// Unheard resends after one repeater in a row, by mesh.
  final _misses = <String, int>{};
  final _missTimers = <String, Timer>{};

  /// The region each recent send of mine went out in.
  final _sendRegion = <String, String>{};

  /// The mesh each recent send of mine went out on.
  final _sendMesh = <String, String>{};

  /// What each recent send of mine counts towards for [_regions]: its
  /// mesh|region, or mesh| for a send on a mesh where no observer heard
  /// this radio lately ([_areaFor]).
  final _sendArea = <String, String>{};

  /// Photos of mine asked about packet by packet: each packet's id to its
  /// photo and index, and per photo its packets' ids and, by index, the
  /// observers that heard each.
  final _photoPacket = <String, (String, int)>{};
  final _photoPackets = <String, List<String>>{};
  final _photoPacketsHeard = <String, Map<int, Set<String>>>{};

  /// Photos of mine one of whose packets went out once more after only
  /// one repeater.
  final _photosResent = <String>{};

  /// Regions the user turned observer checks off in: no check there, and
  /// no resend after one repeater (owner, 2026-12-04: observers at the
  /// edge of "vena" heard a text now and then and no photo packet, so
  /// each packet went twice).
  final _regionsOff = <String>{};

  /// Per mesh|region (mesh| for a whole mesh): unheard sends in a row, and
  /// until when it counts as having no observer.
  final _regions = <String, ({int misses, DateTime? quietUntil})>{};
  final _learnTimers = <String, Timer>{};

  late final _checker = HeardChecker(
    server: () => _enabled ? _observerServer : null,
    onHeard: _onHeard,
    onError: (e) => appLogger.warn('Asking the observer server: $e', tag: 'Heard'),
  );

  bool get enabled => _enabled;

  /// The server's address as the user gave it; empty when there is none.
  String get server => _server;

  /// True from the start that moved the saved server to its new address
  /// until [serverMoveShown]: the chats list says so, once.
  bool get serverMoved =>
      PrefsManager.instance.getBool(_keyServerMoved) ?? false;

  Future<void> serverMoveShown() =>
      PrefsManager.instance.remove(_keyServerMoved);

  /// The observers that heard channel message [messageId], or null.
  List<Sighting>? heardBy(String messageId) => _heard[messageId];

  void attach(MeshCoreConnector connector) {
    _connector = connector;
    final prefs = PrefsManager.instance;
    _enabled = prefs.getBool(_keyEnabled) ?? false;
    _server = prefs.getString(_keyServer) ?? '';
    if (observerServerUri(_server)?.host == _movedFrom) {
      _server = serverMovedTo;
      unawaited(prefs.setString(_keyServer, _server));
      // Told only when checks are on; off, the address just changes.
      if (_enabled) unawaited(prefs.setBool(_keyServerMoved, true));
      appLogger.info('Observer server moved to $serverMovedTo', tag: 'Heard');
    }
    _observerServer = observerServer(ObserverServerKind.coreScope, _server);
    try {
      final saved = jsonDecode(prefs.getString(_keyHeard) ?? '{}') as Map;
      for (final MapEntry(:key, :value) in saved.entries) {
        _heard[key as String] = [
          for (final s in value as List)
            Sighting.fromJson((s as Map).cast<String, Object?>()),
        ];
      }
    } catch (e) {
      appLogger.warn('Unreadable observer list: $e', tag: 'Heard');
    }
    try {
      final saved = jsonDecode(prefs.getString(_keyLastEar) ?? '{}') as Map;
      for (final MapEntry(:key, :value) in saved.entries) {
        _lastEar[key as String] =
            DateTime.fromMillisecondsSinceEpoch(value as int);
      }
    } catch (e) {
      appLogger.warn('Unreadable last observer times: $e', tag: 'Heard');
    }
    _regionsOff
      ..clear()
      ..addAll(prefs.getStringList(_keyRegionsOff) ?? const []);
    try {
      final saved = jsonDecode(prefs.getString(_keyRegions) ?? '{}') as Map;
      for (final MapEntry(:key, :value) in saved.entries) {
        final quiet = (value as Map)['quietUntil'] as int?;
        _regions[key as String] = (
          misses: value['misses'] as int? ?? 0,
          quietUntil: quiet == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(quiet),
        );
      }
    } catch (e) {
      appLogger.warn('Unreadable region observer state: $e', tag: 'Heard');
    }
    connector.onChannelSendStamped = _onSendStamped;
    connector.onChannelPacketSent = _onPacketSent;
    connector.onOwnChannelEcho = _onOwnEcho;
    connector.mayResendAfterOneRepeater = _mayResendAfterOneRepeater;
    connector.onResentAfterOneRepeater = _onResentAfterOneRepeater;
  }

  Future<void> setEnabled(bool enabled) async {
    _enabled = enabled;
    notifyListeners();
    await PrefsManager.instance.setBool(_keyEnabled, enabled);
  }

  Future<void> setServer(String address) async {
    _observerServer?.close();
    _server = address.trim();
    _observerServer = observerServer(ObserverServerKind.coreScope, _server);
    // What the old server's observers heard says nothing about the new one.
    _lastEar.clear();
    _misses.clear();
    _regions.clear();
    notifyListeners();
    await PrefsManager.instance.setString(_keyServer, _server);
    await PrefsManager.instance.remove(_keyLastEar);
    await PrefsManager.instance.remove(_keyRegions);
  }

  /// Whether sends in [region] are checked with observers: on unless the
  /// user turned it off. The app still learns a region with no observer
  /// ([regionQuietUntil]).
  bool checksRegion(String region) => !_regionsOff.contains(region);

  Future<void> setChecksRegion(String region, bool on) async {
    if (on ? !_regionsOff.remove(region) : !_regionsOff.add(region)) return;
    notifyListeners();
    await PrefsManager.instance.setStringList(
      _keyRegionsOff,
      _regionsOff.toList()..sort(),
    );
  }

  /// Until when [region], on the mesh the radio is on now, counts as
  /// having no observer, learned from sends no observer heard; null while
  /// it is checked.
  DateTime? regionQuietUntil(String region) {
    final until = _regions[_areaFor(_meshKey, region) ?? region]?.quietUntil;
    return until != null && now().isBefore(until) ? until : null;
  }

  /// Whether the server at [address] answers: it is asked about one
  /// made-up hash, the same request the real checks make.
  static Future<bool> serverAnswers(String address) async {
    final server = observerServer(ObserverServerKind.coreScope, address);
    if (server == null) return false;
    try {
      await server.sightings(const ['0000000000000000']);
      return true;
    } catch (e) {
      appLogger.info('Observer server $address: $e', tag: 'Heard');
      return false;
    } finally {
      server.close();
    }
  }

  void _onSendStamped(
    ({
      String messageId,
      Uint8List channelKey,
      String senderName,
      String text,
      int secs,
      String? region,
    }) send,
  ) {
    if (!_enabled || _observerServer == null) return;
    if (!_noteSend(send.messageId, send.region, learn: true)) return;
    _checker.track(
      send.messageId,
      channelTextPacketHash(
        channelKey: send.channelKey,
        senderName: send.senderName,
        text: send.text,
        timestampSecs: send.secs,
      ),
    );
  }

  /// A packet of a group of mine went out as a flood, first or again
  /// ([MeshCoreConnector.sendChannelPackets]): a photo's, asked about as a
  /// channel text is after each send, its group being the photo's row.
  void _onPacketSent(
    ({
      String id,
      String groupId,
      int index,
      Uint8List channelKey,
      int dataType,
      Uint8List blob,
      String? region,
    }) packet,
  ) {
    if (!_photoPackets.containsKey(packet.groupId) &&
        !startPhoto(packet.groupId, region: packet.region)) {
      return;
    }
    trackPhotoPacket(
      packet.groupId,
      packet.index,
      packet.channelKey,
      packet.dataType,
      packet.blob,
    );
  }

  /// A photo of mine, filed as [messageId], starts to go out in [region] if
  /// any: each packet is asked about on its own as it goes
  /// ([trackPhotoPacket]), as a channel text is after each send, and the
  /// photo's row gets the ear when an observer heard any of them. False
  /// when the check is off, or the region has no observer.
  bool startPhoto(String messageId, {String? region}) {
    if (!_enabled || _observerServer == null) return false;
    if (!_noteSend(messageId, region, learn: false)) return false;
    _photoPackets[messageId] = [];
    _photoPacketsHeard[messageId] = {};
    while (_photoPackets.length > _keptMessages) {
      final old = _photoPackets.keys.first;
      _photoPackets.remove(old)?.forEach(_photoPacket.remove);
      _photoPacketsHeard.remove(old);
      _photosResent.remove(old);
    }
    return true;
  }

  /// Packet [index] of photo [messageId] ([startPhoto]) went out, first or
  /// again, as [blob] of channel data type [dataType] on the channel with
  /// secret [channelKey]: it is asked about from now, as a channel text is
  /// after each send. Sent again under another type, it has another hash,
  /// asked about with the first.
  void trackPhotoPacket(
    String messageId,
    int index,
    Uint8List channelKey,
    int dataType,
    Uint8List blob,
  ) {
    final ids = _photoPackets[messageId];
    if (ids == null) return;
    final id = photoPacketId(messageId, index);
    final hash = channelDataPacketHash(
      channelKey: channelKey,
      dataType: dataType,
      data: blob,
    );
    _checker.track(id, hash);
    _photoPacket[id] = (messageId, index);
    if (!ids.contains(id)) ids.add(id);
    // The photo counts as one send towards its area going quiet: unheard
    // if no observer heard any of its packets by the last ask of the last
    // one to go (owner, 2026-12-04: a photo had taught nothing, so a region
    // only photos went to was checked for ever).
    final area = _sendArea[messageId];
    if (area != null && (_photoPacketsHeard[messageId]?.isEmpty ?? true)) {
      _learnTimers.remove(messageId)?.cancel();
      _learnTimers[messageId] = Timer(
        _checker.askAfter.last + const Duration(seconds: 30),
        () => _regionMissed(messageId, area),
      );
    }
    appLogger.info(
      'Observer check for packet ${index + 1} of photo $messageId: $hash',
      tag: 'Heard',
    );
  }

  /// The id packet [index] of photo [messageId] is asked about by.
  static String photoPacketId(String messageId, int index) =>
      '$messageId/${index + 1}';

  /// The packets of photo [messageId] an observer heard, by index.
  Set<int> photoPacketsHeard(String messageId) =>
      _photoPacketsHeard[messageId]?.keys.toSet() ?? const {};

  /// The observers that heard packet [index] of photo [messageId], by name.
  Set<String> photoPacketHeardBy(String messageId, int index) =>
      _photoPacketsHeard[messageId]?[index] ?? const {};

  /// Whether the observers are asked about the packets of photo [messageId].
  bool asksAboutPhoto(String messageId) => _photoPackets.containsKey(messageId);

  /// How long after a send its first and last asks come.
  Duration get firstAsk => _checker.askAfter.first;
  Duration get lastAsk => _checker.askAfter.last;

  /// Our radio heard a copy back: its hash should be one we worked out. If
  /// it isn't, the log says so and the server is asked about it too.
  void _onOwnEcho(String messageId, String packetHash) {
    final predicted = _checker.hashesOf(messageId);
    if (predicted == null || predicted.contains(packetHash)) return;
    appLogger.warn(
      'Observer check for $messageId: worked out ${predicted.join(', ')}, '
      'heard $packetHash',
      tag: 'Heard',
    );
    _checker.addHash(messageId, packetHash);
  }

  String? get _radioKey {
    final key = _connector?.selfPublicKey;
    return key == null ? null : pubKeyToHex(key);
  }

  /// The mesh the radio is on now, as Pathfinder names its graphs.
  String? get _meshKey {
    final c = _connector;
    final f = c?.currentFreqHz, b = c?.currentBwHz, sf = c?.currentSf;
    final cr = c?.currentCr;
    if (f == null || b == null || sf == null || cr == null) return null;
    return MeshId(freqKHz: f, bwHz: b, sf: sf, cr: cr).key;
  }

  /// An observer heard this radio on [mesh] within [proofWindow].
  bool _meshHeardLately(String mesh) {
    final radio = _radioKey;
    if (radio == null) return false;
    final lane = '$radio@$mesh';
    final since = DateTime.now().subtract(proofWindow);
    return _lastEar.entries.any(
      (e) =>
          (e.key == lane || e.key.startsWith('$lane|')) &&
          e.value.isAfter(since),
    );
  }

  /// What a send on [mesh], in [region] if any, counts towards for
  /// [_regions]: mesh|region; for no region, the whole mesh (mesh|) while
  /// no observer heard this radio there lately, so a frequency no observer
  /// hears goes quiet after a few sends. A mesh observers do hear never
  /// goes quiet as a whole: a few sends from a dead spot must not stop the
  /// checks at home.
  String? _areaFor(String? mesh, String? region) {
    if (mesh == null) return region;
    if (region != null) return '$mesh|$region';
    return _meshHeardLately(mesh) ? null : '$mesh|';
  }

  static void _keep(Map<String, String> map, String messageId, String value) {
    map.remove(messageId);
    map[messageId] = value;
    while (map.length > _keptMessages) {
      map.remove(map.keys.first);
    }
  }

  /// Files send [messageId], in [region] if any, under the mesh the radio
  /// is on now. False when its area has no observer for now: no check.
  /// [learn]: the send counts towards its area going quiet when unheard.
  bool _noteSend(String messageId, String? region, {required bool learn}) {
    final mesh = _meshKey;
    final area = _areaFor(mesh, region);
    if (mesh != null) _keep(_sendMesh, messageId, mesh);
    if (region != null) _keep(_sendRegion, messageId, region);
    if (region != null && _regionsOff.contains(region)) return false;
    if (area == null) return true;
    _keep(_sendArea, messageId, area);
    if (_regionQuiet(area)) return false;
    if (learn) {
      _learnTimers.remove(messageId)?.cancel();
      _learnTimers[messageId] = Timer(
        _checker.askAfter.last + const Duration(seconds: 30),
        () => _regionMissed(messageId, area),
      );
    }
    return true;
  }

  /// Where an ear on [messageId] proves observers hear this radio: the
  /// radio on that message's mesh, and in its region if it had one.
  String? _laneOf(String messageId) {
    final radio = _radioKey;
    final mesh = _sendMesh[messageId] ?? _meshKey;
    if (radio == null || mesh == null) return null;
    final region = _sendRegion[messageId];
    return region == null ? '$radio@$mesh' : '$radio@$mesh|$region';
  }

  bool _regionQuiet(String area) {
    final until = _regions[area]?.quietUntil;
    return until != null && now().isBefore(until);
  }

  /// No observer heard [messageId], sent in [area], by its last ask.
  void _regionMissed(String messageId, String area) {
    _learnTimers.remove(messageId);
    final misses = (_regions[area]?.misses ?? 0) + 1;
    if (misses >= regionMissesBeforeQuiet) {
      final cut = area.indexOf('|');
      final region = cut < 0 ? area : area.substring(cut + 1);
      appLogger.info(
        region.isEmpty
            ? 'No observer heard $misses sends in a row on this frequency: '
                'no observer checks on it for a day'
            : 'No observer heard $misses sends in a row in region $region: '
                'no observer checks there for a day',
        tag: 'Heard',
      );
      // After the day, one unheard send is enough to stay quiet.
      _regions[area] = (
        misses: regionMissesBeforeQuiet - 1,
        quietUntil: now().add(regionQuietFor),
      );
    } else {
      _regions[area] = (misses: misses, quietUntil: null);
    }
    _saveRegions();
    notifyListeners();
  }

  void _saveRegions() => unawaited(
    PrefsManager.instance.setString(
      _keyRegions,
      jsonEncode({
        for (final MapEntry(:key, :value) in _regions.entries)
          key: {
            'misses': value.misses,
            'quietUntil': value.quietUntil?.millisecondsSinceEpoch,
          },
      }),
    ),
  );

  @visibleForTesting
  bool regionQuietForTest(String region) =>
      _regionQuiet(_areaFor(_meshKey, region) ?? region);

  /// The whole of the mesh the radio is on now has no observer for now.
  @visibleForTesting
  bool meshQuietForTest() => _regionQuiet('${_meshKey ?? ''}|');

  @visibleForTesting
  bool checkingForTest(String messageId) =>
      _checker.hashesOf(messageId) != null;

  @visibleForTesting
  Set<String>? hashesForTest(String messageId) {
    final ids = _photoPackets[messageId];
    if (ids == null) return _checker.hashesOf(messageId);
    return {for (final id in ids) ...?_checker.hashesOf(id)};
  }

  String _meshOfSend(String messageId) =>
      _sendMesh[messageId] ?? _meshKey ?? '';

  /// Whether channel message [messageId], which only one repeater carried,
  /// may go out once more: an observer heard this radio on that message's
  /// mesh, in its region, within [proofWindow]; the user didn't turn checks
  /// off in its region, and its area isn't quiet; fewer than
  /// [missesBeforeBackOff] such resends in a row on that mesh went
  /// unheard; and,
  /// for a photo, none of its packets went once more yet unless an
  /// observer heard one of them.
  bool _mayResendAfterOneRepeater(String messageId) {
    if (!_enabled || _observerServer == null) return false;
    final region = _sendRegion[messageId];
    if (region != null && _regionsOff.contains(region)) return false;
    final mesh = _meshOfSend(messageId);
    if ((_misses[mesh] ?? 0) >= missesBeforeBackOff) return false;
    final area = _sendArea[messageId];
    if (area != null && _regionQuiet(area)) return false;
    // One packet sent once more with no observer hearing any is enough to
    // know they don't hear this photo (owner, 2026-12-04: #07 in "vena",
    // every packet twice).
    if (_photosResent.contains(messageId) &&
        (_photoPacketsHeard[messageId]?.isEmpty ?? true)) {
      return false;
    }
    final heardAt = _lastEar[_laneOf(messageId)];
    return heardAt != null && DateTime.now().difference(heardAt) < proofWindow;
  }

  /// A miss on its mesh unless an observer hears the message, or its
  /// resend, by the resend's last ask.
  void _onResentAfterOneRepeater(String messageId) {
    final mesh = _meshOfSend(messageId);
    if (_photoPackets.containsKey(messageId)) _photosResent.add(messageId);
    _missTimers.remove(messageId)?.cancel();
    _missTimers[messageId] = Timer(
      _checker.askAfter.last + const Duration(seconds: 30),
      () {
        _missTimers.remove(messageId);
        final misses = _misses[mesh] = (_misses[mesh] ?? 0) + 1;
        appLogger.info(
          'Sent $messageId once more and no observer heard it '
          '($misses in a row)',
          tag: 'Heard',
        );
        if (misses == missesBeforeBackOff) {
          appLogger.info(
            'No more sends after one repeater until an observer hears this '
            'radio again',
            tag: 'Heard',
          );
        }
      },
    );
  }

  @visibleForTesting
  void heardForTest(String messageId, List<Sighting> sightings) =>
      _onHeard(messageId, sightings);

  void _onHeard(String id, List<Sighting> heardNow) {
    // A photo's packet: the photo is heard, by every observer of any packet.
    final packet = _photoPacket.remove(id);
    final messageId = packet?.$1 ?? id;
    var sightings = heardNow;
    if (packet != null) {
      _photoPacketsHeard[messageId]
          ?.putIfAbsent(packet.$2, () => {})
          .addAll(heardNow.map((s) => s.observer));
      final kept = _heard[messageId] ?? const <Sighting>[];
      sightings = [
        ...kept,
        for (final s in heardNow)
          if (!kept.any((k) => k.observer == s.observer)) s,
      ];
    }
    appLogger.info(
      'Observers heard $messageId'
      '${packet == null ? '' : ' (packet ${packet.$2 + 1})'}: '
      '${heardNow.map((s) => s.observer).join(', ')}',
      tag: 'Heard',
    );
    // An ear starts the row on its mesh again: a resend there still
    // waiting on its own ear isn't a miss after it.
    final mesh = _meshOfSend(messageId);
    _misses.remove(mesh);
    _missTimers.removeWhere((id, timer) {
      if (_meshOfSend(id) != mesh) return false;
      timer.cancel();
      return true;
    });
    final area = _sendArea[messageId];
    if (area != null) {
      _learnTimers.remove(messageId)?.cancel();
      if (_regions.remove(area) != null) _saveRegions();
    }
    final lane = _laneOf(messageId);
    if (lane != null) {
      _lastEar[lane] = DateTime.now();
      unawaited(
        PrefsManager.instance.setString(
          _keyLastEar,
          jsonEncode({
            for (final MapEntry(:key, :value) in _lastEar.entries)
              key: value.millisecondsSinceEpoch,
          }),
        ),
      );
    }
    _heard.remove(messageId);
    _heard[messageId] = sightings;
    while (_heard.length > _keptMessages) {
      _heard.remove(_heard.keys.first);
    }
    _connector?.confirmChannelSendHeard(messageId);
    // The packet itself is on air: it doesn't go again.
    if (packet != null) _connector?.confirmChannelSendHeard(id);
    notifyListeners();
    unawaited(
      PrefsManager.instance.setString(
        _keyHeard,
        jsonEncode({
          for (final MapEntry(:key, :value) in _heard.entries)
            key: [for (final s in value) s.toJson()],
        }),
      ),
    );
  }
}
