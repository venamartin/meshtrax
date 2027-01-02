import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:traxproto/traxproto.dart';
import 'package:traxshare/traxshare.dart';

import '../connector/meshcore_connector.dart';
import '../models/channel_datagram.dart';
import '../utils/app_build.dart';
import '../utils/app_logger.dart';
import 'trax_service.dart';
import 'trax_track.dart';
import 'trip_service.dart';

enum TraxBeaconState {
  /// Not in TRAX mode, or no trip channel.
  off,

  /// The radio's firmware can't send it.
  unsupported,

  /// The radio has no location to send.
  noLocation,
  sending,
}

/// In TRAX mode, sends this radio's location to the trip channel every
/// [TripService.locationInterval], so the trip sees everyone without
/// asking: with the trail behind it in every 5th report, one older piece of
/// its [track] halfway between trails, and the pieces a member asks for
/// ([TraxAsk]). Only while this phone is connected: the radio sends nothing
/// on its own. On the regular mesh, locations are only asked for.
///
/// TRAX on the mesh sends nothing on a timer: one report with the trail
/// for each ask, and one without for each [sendNow].
class TraxBeaconService extends ChangeNotifier {
  TraxBeaconService(
    this._connector,
    this._trax,
    this._trip, {
    Random? random,
    DateTime Function()? clock,
  }) : _random = random ?? Random(),
       _clock = clock ?? DateTime.now {
    track = TraxTrack(_connector, clock: _clock, random: _random)
      ..addListener(notifyListeners);
    _asks = _connector.channelDatagrams.listen(_onDatagram);
    unawaited(appBuild().then((build) => _build = build));
    _connector.addListener(_sync);
    _trax.addListener(_sync);
    _sync();
  }

  /// This radio's own way while TRAX mode is on.
  late final TraxTrack track;

  final MeshCoreConnector _connector;
  final TraxService _trax;
  final TripService _trip;
  final Random _random;
  final DateTime Function() _clock;
  late final StreamSubscription<ChannelDatagram> _asks;

  /// This app's build, beside the name; 0 until the platform says.
  int _build = 0;

  /// The radio's name and this app's build go in the first report, then
  /// this often.
  static const nameEvery = Duration(minutes: 30);

  /// A reading this recent is sent as it is; an older one is read again.
  static const _readAfter = Duration(seconds: 20);

  /// The trail goes in the first report, then in every [trailEvery]th, and
  /// no sooner than [trailAfter] after the last.
  static const trailEvery = 5;
  static const trailAfter = Duration(minutes: 10);

  /// The pieces an ask wants go a tenth of [interval] apart, or this.
  static const _answerSpacing = Duration(seconds: 3);

  TraxBeaconState _state = TraxBeaconState.off;
  Timer? _timer;
  DateTime? _dueAt;
  bool _running = false;

  /// [_running] on the mesh: no timer.
  bool _quiet = false;
  bool _sending = false;
  bool _disposed = false;
  int _seq = 0;
  DateTime? _nameSentAt;
  DateTime? _sentAt;
  DateTime? _trailSentAt;
  int _sinceTrail = 0;
  bool _olderSent = false;
  bool _trailAsked = false;

  /// The pieces asked for, newest first.
  final _answer = <int>[];

  TraxBeaconState get state => _state;

  /// The latest report the radio took.
  DateTime? get sentAt => _sentAt;

  Duration get interval => _trip.locationInterval;

  Duration get _spacing {
    final tenth = interval ~/ 10;
    return tenth > _answerSpacing ? tenth : _answerSpacing;
  }

  void _sync() {
    if (_disposed) return;
    track.keepHours = _trax.setup.keepTrackHours;
    if (_trax.isOn) {
      track.start();
    } else {
      track.stop();
    }
    final c = _connector;
    final wanted =
        _trax.isOn &&
        _trax.tripChannel != null &&
        c.isConnected &&
        c.channelsVerified;
    if (wanted && c.supportsChannelData) {
      final quiet = _trax.onMesh;
      if (_running && quiet == _quiet) return;
      _running = true;
      _quiet = quiet;
      _seq = 0;
      _nameSentAt = null;
      _trailSentAt = null;
      _sinceTrail = 0;
      _olderSent = false;
      _trailAsked = false;
      _answer.clear();
      _timer?.cancel();
      _timer = null;
      _dueAt = null;
      // Not with the rest of the trip, as they all reconnect after a switch.
      if (!quiet) _schedule(Duration(seconds: 10 + _random.nextInt(21)));
      _setState(TraxBeaconState.sending);
      return;
    }
    _running = false;
    _timer?.cancel();
    _timer = null;
    _dueAt = null;
    _trailAsked = false;
    _answer.clear();
    _setState(wanted ? TraxBeaconState.unsupported : TraxBeaconState.off);
  }

  /// A member's ask for this radio's track: the trail soon, then each piece
  /// they lack. One heard while this app was away isn't answered: they ask
  /// again.
  void _onDatagram(ChannelDatagram d) {
    if (!_running || d.fromBacklog || d.dataType != meshTraxDataType) return;
    final trip = _trax.tripChannel;
    final key = _connector.selfPublicKey;
    if (trip == null || d.channel.idKey != trip.idKey || key == null) return;
    final ask = TraxAsk.decode(d.payload);
    if (ask == null ||
        key.length < 4 ||
        !listEquals(ask.target, key.sublist(0, 4))) {
      return;
    }
    // On the mesh an ask gets the trail alone: every piece more would
    // flood through the mesh's repeaters.
    if (!_quiet) {
      for (final m in track.missing(ask.have)) {
        if (!_answer.contains(m)) _answer.add(m);
      }
      _answer.sort((a, b) => b.compareTo(a));
    }
    _trailAsked = true;
    if (_sending) return;
    // Asks that come close together share one trail: no report goes
    // sooner than the spacing after the last, however many asks come.
    final now = _clock();
    var at = now.add(Duration(milliseconds: 500 + _random.nextInt(2000)));
    final earliest = _sentAt?.add(_spacing);
    if (earliest != null && earliest.isAfter(at)) at = earliest;
    final due = _dueAt;
    if (_timer?.isActive != true || due == null || due.isAfter(at)) {
      _schedule(at.difference(now));
    }
  }

  void _schedule(Duration after) {
    _timer?.cancel();
    _dueAt = _clock().add(after);
    _timer = Timer(after, () => unawaited(_tick()));
  }

  Future<void> _tick() async {
    if (!_running || _sending) return;
    // On the mesh a tick only ever answers an ask: one that Send my
    // location now answered meanwhile sends nothing more.
    if (_quiet && !_trailAsked) return;
    _sending = true;
    var sent = false;
    try {
      sent = await _send();
    } catch (e) {
      appLogger.warn('TRAX location: $e', tag: 'Trax');
    } finally {
      _sending = false;
    }
    if (!_running || _disposed) return;
    if (sent && (_trailAsked || _answer.isNotEmpty)) {
      _schedule(_spacing);
      return;
    }
    if (_quiet) {
      // An answer that didn't go is dropped: they ask again.
      _trailAsked = false;
      return;
    }
    final jitter = 0.8 + 0.4 * _random.nextDouble();
    _schedule(
      Duration(milliseconds: (interval.inMilliseconds * jitter).round()),
    );
  }

  /// "Send my location now": one report, without the trail. True when the
  /// radio took it.
  Future<bool> sendNow() async {
    if (!_running || _sending) return false;
    _sending = true;
    var sent = false;
    try {
      sent = await _send();
    } catch (e) {
      appLogger.warn('TRAX location: $e', tag: 'Trax');
    } finally {
      _sending = false;
    }
    // An ask heard meanwhile is still to answer.
    if (_running && !_disposed && _trailAsked && _timer?.isActive != true) {
      _schedule(_spacing);
    }
    return sent;
  }

  /// True when the radio took a report.
  Future<bool> _send() async {
    final c = _connector;
    final channel = _trax.tripChannel;
    final key = c.selfPublicKey;
    if (channel == null || key == null || key.length < 4) return false;
    await _readPosition();
    final gps = c.gpsOn ? c.selfGps.value : null;
    if (gps == null || !c.hasValidLocation(gps.latitude, gps.longitude)) {
      _setState(TraxBeaconState.noLocation);
      return false;
    }
    final now = _clock();
    final trailDue =
        _trailAsked ||
        (!_quiet &&
            (_trailSentAt == null ||
                (_sinceTrail + 1 >= trailEvery &&
                    now.difference(_trailSentAt!) >= trailAfter)));
    final piece = trailDue ? null : _answer.firstOrNull;
    final answering = piece != null;
    final olderDue =
        !_quiet &&
        !trailDue &&
        !answering &&
        !_olderSent &&
        _sinceTrail + 1 >= (trailEvery + 1) ~/ 2 &&
        now.difference(_trailSentAt!) >= trailAfter ~/ 2;
    // A piece alone goes without the name, to go at its finest.
    final nameDue =
        !answering &&
        !olderDue &&
        (_nameSentAt == null || now.difference(_nameSentAt!) >= nameEvery);
    final name = nameDue ? c.selfName : null;
    final build = nameDue ? _build : 0;
    final anchor = wirePosition(gps.latitude, gps.longitude);
    final room = TraxReport.trackRoom(name: name, build: build);
    final block = trailDue
        ? track.trail(anchor, room)
        : piece != null
        ? track.piece(piece, anchor, room)
        : olderDue
        ? track.nextOlder(anchor, room)
        : null;
    final motion = track.motion();
    final report = TraxReport(
      seq: _seq,
      senderPrefix: Uint8List.fromList(key.sublist(0, 4)),
      sentAt: now,
      lat: gps.latitude,
      lon: gps.longitude,
      // Exactly 0 is a radio that has had no fix.
      altitude: gps.altitude == 0 ? null : gps.altitude.round(),
      heading: motion?.heading,
      speed: motion?.speed,
      stillFor: motion?.stillFor,
      battery: c.batteryPercent,
      mayBeOld: !c.selfGpsIsFresh,
      icon: _trax.setup.icon,
      name: name,
      build: build == 0 ? null : build,
      track: block,
    );
    _seq = (_seq + 1) & 0xFF;
    if (!await c.sendChannelData(channel, meshTraxDataType, report.encode())) {
      appLogger.warn('TRAX location: the radio did not take it', tag: 'Trax');
      return false;
    }
    _sentAt = now;
    if (nameDue) _nameSentAt = now;
    // Asks heard while it went out are still to answer.
    if (answering) {
      _answer.remove(piece);
    } else if (trailDue && block != null) {
      _trailAsked = false;
      _trailSentAt = now;
      _sinceTrail = 0;
      _olderSent = false;
      // What it carried at its finest isn't sent again for an ask.
      if (block.gridM == TrackPiece.fineGridM) {
        _answer.removeWhere((m) => block.pieces.any((p) => p.minute == m));
      }
    } else {
      if (trailDue) _trailAsked = false;
      _sinceTrail++;
      if (olderDue) _olderSent = true;
    }
    _setState(TraxBeaconState.sending);
    return true;
  }

  /// A fresh reading from the radio, unless the GPS poll just brought one.
  Future<void> _readPosition() async {
    final c = _connector;
    final at = c.selfGps.value?.at;
    if (!c.canAskSelfPosition ||
        (at != null && DateTime.now().difference(at) < _readAfter)) {
      return;
    }
    final read = Completer<void>();
    void onReading() {
      if (!read.isCompleted) read.complete();
    }

    c.selfGps.addListener(onReading);
    try {
      await c.requestSelfPosition();
      await read.future.timeout(const Duration(seconds: 3), onTimeout: () {});
    } finally {
      c.selfGps.removeListener(onReading);
    }
  }

  void _setState(TraxBeaconState state) {
    if (_state == state) return;
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    unawaited(_asks.cancel());
    track.dispose();
    _connector.removeListener(_sync);
    _trax.removeListener(_sync);
    super.dispose();
  }
}
