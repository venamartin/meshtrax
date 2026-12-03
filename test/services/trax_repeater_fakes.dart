import 'dart:typed_data';

import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/radio_settings.dart';
import 'package:meshtrax/models/trax_repeater.dart';
import 'package:meshtrax/services/trax_repeaters.dart';

const home910 = LoRaParams(freqKhz: 910525, bwHz: 62500, sf: 7, cr: 5);
const trax918 = LoRaParams(freqKhz: 918000, bwHz: 62500, sf: 7, cr: 5);

Contact repeaterContact(int b, String name, {int pathLength = 1}) => Contact(
  publicKey: Uint8List(32)..fillRange(0, 32, b),
  name: name,
  type: advTypeRepeater,
  pathLength: pathLength,
  path: Uint8List(pathLength < 0 ? 0 : pathLength),
  pathHashSize: 1,
  lastSeen: DateTime(2026),
);

/// A repeater as its firmware runs tempradio (MyMesh.cpp): the OK first,
/// the move 2 s later, its own settings back when the loan runs out.
class FakeRepeater {
  FakeRepeater(
    this.contact, {
    this.home = home910,
    this.password = 'pw',
    this.firmware = 'v1.18.0 (Build: 15 Oct 2026)',
  }) : _current = home;

  final Contact contact;
  final LoRaParams home;
  final String password;
  final String firmware;

  /// Off, or out of reach: hears nothing.
  bool off = false;

  /// The next requests lost on the way, and the next command replies lost
  /// back.
  int loseRequests = 0;
  int loseReplies = 0;

  LoRaParams _current;
  LoRaParams? _pending;
  DateTime? _setAt, _revertAt;

  final commands = <String>[];

  LoRaParams at(DateTime now) {
    if (_setAt case final t? when !now.isBefore(t)) {
      _current = _pending!;
      _setAt = null;
    }
    if (_revertAt case final t? when !now.isBefore(t)) {
      _current = home;
      _revertAt = null;
    }
    return _current;
  }

  /// Whether a packet from a phone on [phone] reaches it now.
  bool hears(LoRaParams phone, DateTime now) {
    if (off || at(now) != phone) return false;
    if (loseRequests > 0) {
      loseRequests--;
      return false;
    }
    return true;
  }

  bool replyLost() {
    if (loseReplies > 0) {
      loseReplies--;
      return true;
    }
    return false;
  }

  String run(String command, DateTime now) {
    commands.add(command);
    if (command == 'ver') return firmware;
    if (command == 'get radio') {
      return '> ${home.mhzText}0244,${home.khzText},${home.sf},${home.cr}';
    }
    final m = RegExp(r'^tempradio ([\d.]+),([\d.]+),(\d+),(\d+),(\d+)$')
        .firstMatch(command);
    if (m == null) return 'Unknown command';
    final minutes = int.parse(m[5]!);
    _pending = LoRaParams(
      freqKhz: (double.parse(m[1]!) * 1000).round(),
      bwHz: (double.parse(m[2]!) * 1000).round(),
      sf: int.parse(m[3]!),
      cr: int.parse(m[4]!),
    );
    _setAt = now.add(TraxRepeaterCli.switchDelay);
    _revertAt = _setAt!.add(Duration(minutes: minutes));
    return 'OK - temp params for $minutes mins';
  }
}

/// Repeaters over the air from a phone on [phone]: each try waits
/// [perTry], as a reply's round trip.
class FakeRepeaterLink implements TraxRepeaterLink {
  FakeRepeaterLink(this.clock, this.phone, {List<String>? log})
    : log = log ?? [];

  final DateTime Function() clock;
  final LoRaParams? Function() phone;
  final repeaters = <String, FakeRepeater>{};
  final List<String> log;
  Duration perTry = const Duration(seconds: 3);

  void add(FakeRepeater r) => repeaters[r.contact.publicKeyHex] = r;

  @override
  Future<bool?> login(
    Contact repeater,
    String password, {
    required bool flood,
    required int attempts,
    void Function(int attempt)? onAttempt,
    bool Function()? stop,
  }) async {
    final r = repeaters[repeater.publicKeyHex]!;
    for (var a = 1; a <= attempts; a++) {
      if (a > 1 && (stop?.call() ?? false)) return null;
      onAttempt?.call(a);
      log.add('login ${repeater.name}${flood ? ' flood' : ''}');
      final heard = r.hears(phone()!, clock());
      await Future<void>.delayed(perTry);
      if (heard) return password == r.password;
    }
    return null;
  }

  @override
  Future<String?> command(
    Contact repeater,
    String command, {
    required bool flood,
    required int attempts,
    void Function(int attempt)? onAttempt,
    bool Function()? stop,
  }) async {
    final r = repeaters[repeater.publicKeyHex]!;
    for (var a = 1; a <= attempts; a++) {
      if (a > 1 && (stop?.call() ?? false)) return null;
      onAttempt?.call(a);
      log.add('${repeater.name}: $command${flood ? ' flood' : ''}');
      final heard = r.hears(phone()!, clock());
      final reply = heard ? r.run(command, clock()) : null;
      final lost = heard && r.replyLost();
      await Future<void>.delayed(perTry);
      if (reply != null && !lost) return reply;
    }
    return null;
  }

  @override
  void dispose() {}
}
