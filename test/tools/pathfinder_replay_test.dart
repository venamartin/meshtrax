// Replays a drive's recordings through Pathfinder and asks its chooser at
// every moment a phone really sent a direct message, so two versions of the
// chooser can be compared on the same evidence. Not a test: it runs only when
// PATHFINDER_REPLAY names the folder with the two recordings of the remote
// bench (the phone's and the desk phone's), and prints totals.
//
//   PATHFINDER_REPLAY=<folder> flutter test test/tools/pathfinder_replay_test.dart
//
// What it can and cannot say:
// - Pathfinder starts empty and learns from the recording alone, so both
//   versions get the same evidence; it is not the phone's graph of that day.
// - The repeater lists inside a MeshTrax DM or ACK are sealed and are not
//   replayed.
// - Whether a route the phone never sent would have arrived is not known.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/helpers/path_helper.dart';
import 'package:meshtrax/services/path_graph/frame_adapter.dart';
import 'package:path_graph/path_graph.dart';

const _width = 2;
const _heardLately = Duration(minutes: 2);

Uint8List _hex(String s) => Uint8List.fromList([
      for (var i = 0; i + 1 < s.length; i += 2)
        int.parse(s.substring(i, i + 2), radix: 16),
    ]);

String _toHex(List<int> b) =>
    b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

class _Entry {
  _Entry(this.t, this.kind, this.frame, this.tag, this.text);
  final int t;
  final String kind;
  final Uint8List? frame;
  final String? tag;
  final String? text;
}

class _Recording {
  _Recording(this.name, this.key, this.entries);
  final String name;
  final String key;
  final List<_Entry> entries;

  static _Recording read(File file) {
    var name = '', key = '';
    final seen = <String>{};
    final entries = <_Entry>[];
    for (final line in file.readAsLinesSync()) {
      Map<String, dynamic> e;
      try {
        e = jsonDecode(line) as Map<String, dynamic>;
      } on FormatException {
        continue;
      }
      if (e['k'] == 'hello') {
        name = e['name'] as String? ?? name;
        key = (e['key'] as String? ?? key).toLowerCase();
        continue;
      }
      final t = e['t'] as int?;
      if (t == null || !seen.add('${e['n']}:$t')) continue;
      entries.add(_Entry(
          t,
          e['k'] as String,
          e['f'] == null ? null : _hex(e['f'] as String),
          e['tag'] as String?,
          e['m'] as String?));
    }
    return _Recording(name, key, entries);
  }
}

/// A packet on the air as the radio logged or was given it.
class _Air {
  _Air(this.flood, this.type, this.width, this.path, this.payload, this.snr);
  final bool flood;
  final int type;
  final int width;
  final Uint8List path;
  final Uint8List payload;
  final int snr;

  /// The radio's log of a packet it heard (frame 0x88).
  static _Air? heard(Uint8List f) {
    if (f.length < 6 || f[0] != 0x88) return null;
    final p = Uint8List.sublistView(f, 3);
    final route = p[0] & 3, type = (p[0] >> 2) & 15;
    final at = 1 + (route == 0 || route == 3 ? 4 : 0);
    if (at >= p.length) return null;
    final hops = p[at] & 63, width = (p[at] >> 6) + 1;
    final end = at + 1 + hops * width;
    if (end > p.length) return null;
    return _Air(route <= 1, type, width, Uint8List.sublistView(p, at + 1, end),
        Uint8List.sublistView(p, end), f[1]);
  }

  /// A packet the app gave the radio to send as it is (command 0x41).
  static _Air? sent(Uint8List f) {
    if (f.length < 7 || f[0] != 0x41) return null;
    final route = f[2] & 3, type = (f[2] >> 2) & 15;
    final hops = f[3] & 63, width = (f[3] >> 6) + 1;
    final end = 4 + hops * width;
    if (end > f.length) return null;
    return _Air(route <= 1, type, width, Uint8List.sublistView(f, 4, end),
        Uint8List.sublistView(f, end), 0);
  }
}

class _Ask {
  _Ask(this.t, this.actualFlood, this.actual, this.reached, this.best,
      this.routes, this.heardFirst, this.actualHeardFirst);
  final int t;
  final bool actualFlood;
  final String actual;
  final bool reached;
  final PathResult best;
  final List<String> routes;
  final bool? heardFirst;
  final bool actualHeardFirst;
}

final _routeLine = RegExp(
    r'^(delivered|failed) to (.+?) via (\S*) \((\w+)\)(.*)$');
final _arrivedLine = RegExp(r'^the try to (.+?) via (\S*) arrived after all');
final _ackLine =
    RegExp(r'^ACK to (.+?) via (\S*) (did not reach them|reached them)');
final _replyLine = RegExp(r'^path reply from (.+?): (\S*) — (.*)$');
final _endsLine = RegExp(
    r'^flood to (.+?) arrived, by their ACK: (\S+) heard me, (\S+) reached them');
final _echoLine = RegExp(r'^own echo via (\S+) — first hop credited');
final _hopsHeard = RegExp(r'heard passed on for (\d+) of');

Uint8List _route(String text) =>
    RegExp(r'^[0-9A-Fa-f,]+$').hasMatch(text) ? _hex(text.replaceAll(',', '')) : Uint8List(0);

Future<List<_Ask>> _replay(_Recording mine, _Recording theirs, int from) async {
  var now = DateTime.fromMillisecondsSinceEpoch(mine.entries.first.t);
  final graph = PathGraph(NativeDatabase.memory(), now: () => now);
  await graph.init();
  final adapter = PathLabAdapter(graph, now: () => now);
  graph
    ..setRadioIdentity(mine.key, _width)
    ..ingestContact(theirs.key, theirs.name)
    // The other phone runs MeshTrax: it picks its own way back.
    ..setPicksOwnWayBack(theirs.key, true);
  final me = int.parse(mine.key.substring(0, 2), radix: 16);
  final them = int.parse(theirs.key.substring(0, 2), radix: 16);

  // What the other phone gave its radio, and what its radio heard, by the
  // packet's bytes, which are the same on the air at both ends.
  final theirSends = <String, _Air>{};
  final theirHeard = <String, List<int>>{};
  for (final e in theirs.entries) {
    final f = e.frame;
    if (f == null) continue;
    if (e.kind == 'tx') {
      final a = _Air.sent(f);
      if (a != null && a.type == 6) theirSends[_toHex(a.payload)] = a;
    } else if (e.kind == 'rx') {
      final a = _Air.heard(f);
      if (a != null && a.type == 6) {
        (theirHeard[_toHex(a.payload)] ??= []).add(e.t);
      }
    }
  }

  final names = <String, String>{theirs.name: theirs.key};
  String keyOf(String name) => names.putIfAbsent(name, () {
        // A contact known by name only: any key will do, away from the two
        // phones' first bytes.
        final key = (_toHex(utf8.encode(name)) + '0' * 64).substring(0, 62);
        final full = '01$key';
        graph.ingestContact(full, name);
        return full;
      });

  final heardAt = <String, int>{};
  bool lately(String hop, int t) =>
      t - (heardAt[hop.toUpperCase()] ?? 0) <= _heardLately.inMilliseconds;
  final mySends = <String, ({Uint8List route, bool passed, int t})>{};
  final failedTries = <String, int?>{};
  var lastFromThem = 0;
  var attempt = 0;
  final asks = <_Ask>[];

  for (final e in mine.entries) {
    now = DateTime.fromMillisecondsSinceEpoch(e.t);
    final f = e.frame;
    if (e.kind == 'rx' && f != null) {
      final a = _Air.heard(f);
      if (a != null && a.type == 6 && a.payload.length > 2) {
        final id = _toHex(a.payload);
        final own = mySends[id];
        if (a.payload[0] == me && a.payload[1] == them) {
          lastFromThem = e.t;
          if (a.flood) {
            adapter.attributeOpenedCopy(
                theirs.key, a.path, a.width, a.snr, a.payload);
          } else {
            final sent = theirSends[id];
            if (sent != null && sent.path.isNotEmpty) {
              adapter.attributeOpenedCopy(
                  theirs.key, sent.path, sent.width, a.snr, a.payload,
                  routed: true);
              graph.observePath(
                  sent.path, sent.width, const ObservationOrigin.anonymous());
            }
          }
        } else if (own != null && a.payload[1] == me) {
          if (a.flood && a.path.isNotEmpty) {
            adapter.observeOwnMeshTraxEcho(them, a.path, a.width);
          } else if (!a.flood && !own.passed && own.route.isNotEmpty) {
            mySends[id] = (route: own.route, passed: true, t: own.t);
            graph.observePassedOn(own.route, _width);
          }
        }
      }
      if (a != null && a.flood && a.path.isNotEmpty) {
        heardAt[_toHex(a.path.sublist(a.path.length - a.width))
            .toUpperCase()] = e.t;
      }
      adapter.handleFrame(f);
    } else if (e.kind == 'tx' && f != null) {
      if (f[0] == 0x37 && f.length >= 7) {
        adapter.expectedDiscoverTag =
            ByteData.sublistView(f, 3, 7).getUint32(0, Endian.little);
      } else if (f[0] == 0x02 && f.length > 13) {
        adapter.noteAttempt(f[7], f[2]);
      }
      final a = _Air.sent(f);
      if (a != null &&
          a.type == 6 &&
          a.payload.length > 2 &&
          a.payload[0] == them &&
          a.payload[1] == me) {
        final id = _toHex(a.payload);
        final again = mySends[id];
        final repeat = again != null && e.t - again.t < 60000;
        // An answer follows a packet of theirs within seconds; a try does
        // not. The answer's way is not the chooser's to give.
        final answer = e.t - lastFromThem <= 6000;
        if (!repeat && !answer && e.t >= from) {
          final found = graph.findRoutes(theirs.key, count: 3);
          final routes = [
            if (found.best case RouteResult r) _toHex(r.pathBytes),
            for (final r in found.alternatives) _toHex(r.pathBytes),
          ];
          final best = found.best;
          asks.add(_Ask(
            e.t,
            a.flood,
            _toHex(a.path),
            (theirHeard[id] ?? const []).any((t) => (t - e.t).abs() < 60000),
            best,
            routes,
            best is RouteResult && best.pathBytes.isNotEmpty
                ? lately(_toHex(best.pathBytes.sublist(0, _width)), e.t)
                : null,
            a.path.isNotEmpty &&
                lately(_toHex(a.path.sublist(0, a.width)), e.t),
          ));
        }
        mySends[id] = (
          route: Uint8List.fromList(a.path),
          passed: again?.passed ?? false,
          t: e.t
        );
        if (a.flood) adapter.noteAttempt(them, attempt++);
      }
    } else if (e.kind == 'log' && e.tag == 'PathGraph') {
      final m = e.text ?? '';
      RegExpMatch? x;
      if ((x = _routeLine.firstMatch(m)) != null) {
        final key = keyOf(x!.group(2)!);
        final route = _route(x.group(3)!);
        final delivered = x.group(1) == 'delivered';
        final rest = x.group(5)!;
        final hopsHeard = rest.contains('was not heard passing it on')
            ? 0
            : int.tryParse(_hopsHeard.firstMatch(rest)?.group(1) ?? '');
        final passed = mySends.values.any((s) =>
            s.passed && _toHex(s.route) == _toHex(route) && e.t - s.t < 60000);
        graph.reportSendResult(route, delivered,
            contactPubkey: key,
            stride: _width,
            proveEgress: !(delivered && passed),
            hopsHeard: hopsHeard);
        final tryKey = '$key|${_toHex(route)}';
        if (delivered) {
          failedTries.remove(tryKey);
        } else {
          failedTries[tryKey] = hopsHeard;
        }
      } else if ((x = _arrivedLine.firstMatch(m)) != null) {
        final key = keyOf(x!.group(1)!);
        final route = _route(x.group(2)!);
        final tryKey = '$key|${_toHex(route)}';
        if (failedTries.containsKey(tryKey)) {
          graph.reportArrivedAfterAll(route,
              contactPubkey: key,
              stride: _width,
              hopsHeard: failedTries.remove(tryKey));
        }
      } else if ((x = _ackLine.firstMatch(m)) != null) {
        final key = keyOf(x!.group(1)!);
        final route = _route(x.group(2)!);
        final tryKey = '$key|${_toHex(route)}';
        if (x.group(3) == 'reached them') {
          if (failedTries.containsKey(tryKey)) {
            graph.reportArrivedAfterAll(route,
                contactPubkey: key,
                stride: _width,
                hopsHeard: failedTries.remove(tryKey));
          } else {
            graph.reportSendResult(route, true,
                contactPubkey: key, stride: _width);
          }
        } else {
          graph.reportSendResult(route, false,
              contactPubkey: key, stride: _width, chargeDoorstep: false);
          failedTries[tryKey] = null;
        }
      } else if ((x = _replyLine.firstMatch(m)) != null) {
        final route = _route(x!.group(2)!);
        if (route.isNotEmpty) {
          graph.reportSendResult(route, true,
              contactPubkey: keyOf(x.group(1)!),
              stride: _width,
              tally: false,
              proveEgress: !x.group(3)!.contains('already proved'));
        }
      } else if ((x = _endsLine.firstMatch(m)) != null) {
        final key = keyOf(x!.group(1)!);
        final first = _route(x.group(2)!), last = _route(x.group(3)!);
        final hop = PathHelper.firstHopHex(first, stride: _width) ?? '';
        if (!adapter.echoAlreadyProved(key, hop)) {
          graph.reportSendResult(first, true, stride: _width);
        }
        graph.reportSendResult(last, true,
            contactPubkey: key, stride: _width, proveEgress: false);
      } else if ((x = _echoLine.firstMatch(m)) != null) {
        final route = _route(x!.group(1)!);
        if (route.isNotEmpty) graph.observeOwnEcho(route, _width);
      }
    }
  }
  await graph.dispose();
  return asks;
}

String _share(int part, int whole) =>
    '$part of $whole${whole == 0 ? '' : ' (${(100 * part / whole).round()}%)'}';

void _report(String who, List<_Ask> asks, bool rows) {
  final routed = asks.where((a) => a.best is RouteResult).toList();
  final floods = asks.where((a) => a.best is FloodResult).toList();
  final direct = asks.where((a) => a.best is DirectResult).length;
  final sentRouted = asks.where((a) => !a.actualFlood).toList();
  // ignore: avoid_print
  void say(String s) => print(s);
  say('\n=== $who: ${asks.length} moments the phone sent a DM try '
      '(${sentRouted.length} routed, ${asks.length - sentRouted.length} flooded)');
  say('  the chooser says: direct $direct, a route ${routed.length}, '
      'flood ${floods.length}');
  final reasons = <String, int>{};
  for (final a in floods) {
    final r = (a.best as FloodResult).reason.name;
    reasons[r] = (reasons[r] ?? 0) + 1;
  }
  if (reasons.isNotEmpty) {
    say('  flood because: '
        '${reasons.entries.map((e) => '${e.key} ${e.value}').join(', ')}');
  }
  say('  its route starts at a repeater heard in the 2 min before: '
      '${_share(routed.where((a) => a.heardFirst == true).length, routed.length)}');
  say('  (the route the phone sent did: '
      '${_share(sentRouted.where((a) => a.actualHeardFirst).length, sentRouted.length)})');
  say('  its first route is the one the phone sent: '
      '${_share(sentRouted.where((a) => a.routes.isNotEmpty && a.routes.first == a.actual).length, sentRouted.length)}');
  say('  the one the phone sent is among its three: '
      '${_share(sentRouted.where((a) => a.routes.contains(a.actual)).length, sentRouted.length)}');
  final arrived = sentRouted.where((a) => a.reached).toList();
  say('  routed sends that reached the other phone: ${arrived.length}; the '
      'chooser has that route first for '
      '${arrived.where((a) => a.routes.isNotEmpty && a.routes.first == a.actual).length}, '
      'among its three for ${arrived.where((a) => a.routes.contains(a.actual)).length}, '
      'and says flood for ${arrived.where((a) => a.best is FloodResult).length}');
  say('  the phone flooded and the chooser has a route: '
      '${_share(asks.where((a) => a.actualFlood && a.best is! FloodResult).length, asks.length - sentRouted.length)}');
  if (!rows) return;
  for (final a in asks) {
    final t = DateTime.fromMillisecondsSinceEpoch(a.t);
    final best = switch (a.best) {
      DirectResult() => 'direct',
      RouteResult r => _toHex(r.pathBytes),
      FloodResult f => 'flood(${f.reason.name})',
    };
    say('${t.toIso8601String().substring(11, 19)} sent '
        '${a.actualFlood ? 'flood' : a.actual} '
        '${a.reached ? 'REACHED' : 'lost'} | chooser $best '
        '${a.heardFirst == null ? '' : a.heardFirst! ? 'heard' : 'not heard'} '
        '| then ${a.routes.skip(1).join(' ')}');
  }
}

void main() {
  final folder = Platform.environment['PATHFINDER_REPLAY'];
  test('replay a drive through the chooser', () async {
    final dir = Directory(folder!);
    final day = Platform.environment['PATHFINDER_REPLAY_DAY'] ?? '2026-11-30';
    final phone = _Recording.read(File('${dir.path}/phone-bench-$day.jsonl'));
    final desk = _Recording.read(File('${dir.path}/s20-bench-day.jsonl'));
    final from = DateTime.parse('$day 09:15:00').millisecondsSinceEpoch;
    final rows = Platform.environment['PATHFINDER_REPLAY_ROWS'] == '1';
    _report('his phone', await _replay(phone, desk, from), rows);
    _report('the desk phone', await _replay(desk, phone, from), rows);
  },
      skip: folder == null ? 'set PATHFINDER_REPLAY to a recordings folder' : null,
      timeout: const Timeout(Duration(minutes: 10)));
}
