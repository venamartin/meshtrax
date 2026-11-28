import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/services/trax_repeaters.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'trax_repeater_fakes.dart';

// The link through the radio: a repeater command goes out as CLI text with
// a reply token, and the repeater's reply, matched by its sender and token,
// is the answer. Another repeater's reply is not.
class _Radio extends MeshCoreConnector {
  _Radio(this.repeaters);
  final List<Contact> repeaters;
  final sentCommands = <String>[];

  /// Replies as each repeater would; null: no reply.
  String? Function(Contact to, String command)? reply;

  @override
  bool get isConnected => true;
  @override
  List<Contact> get contacts => repeaters;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    if (data[0] != cmdSendTxtMsg) {
      scheduleMicrotask(() => handleFrameForTest([respCodeOk]));
      return;
    }
    final text = latin1.decode(data, allowInvalid: true);
    final m = RegExp(r'([0-9A-F]{2}\|)([^\x00]*)').firstMatch(text)!;
    sentCommands.add(m[2]!);
    final to = repeaters.firstWhere(
      (r) => _same(r.publicKey.sublist(0, 6), data.sublist(7, 13)),
    );
    final answer = reply?.call(to, m[2]!);
    if (answer == null) return;
    scheduleMicrotask(() {
      // Another repeater's reply with the same token comes first.
      for (final r in repeaters) {
        if (r != to) handleFrameForTest(_cli(r, '${m[1]}not yours'));
      }
      handleFrameForTest(_cli(to, '${m[1]}$answer'));
    });
  }

  static bool _same(List<int> a, List<int> b) =>
      a.length == b.length &&
      List.generate(a.length, (i) => a[i] == b[i]).every((x) => x);
}

/// A CLI reply as the companion hands it over (V3).
Uint8List _cli(Contact from, String text) {
  final w = BytesBuilder();
  w.add([respCodeContactMsgRecvV3, 0x14, 0, 0]);
  w.add(from.publicKey.sublist(0, 6));
  w.addByte(0);
  w.addByte(txtTypeCliData);
  w.add(Uint8List(4));
  w.add(utf8.encode(text));
  return w.toBytes();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  test('a command gets its own repeater\'s reply, by token', () async {
    final a = repeaterContact(0x41, 'A', pathLength: -1);
    final b = repeaterContact(0x42, 'B', pathLength: -1);
    final radio = _Radio([a, b])
      ..reply = (to, command) =>
          to == a ? 'OK - temp params for 60 mins' : null;
    final link = MeshCoreTraxRepeaterLink(radio);
    final attempts = <int>[];
    final out = await link.command(
      a,
      'tempradio 918.000,62.5,7,5,60',
      flood: true,
      attempts: 2,
      onAttempt: attempts.add,
    );
    expect(out, 'OK - temp params for 60 mins');
    expect(radio.sentCommands, ['tempradio 918.000,62.5,7,5,60']);
    expect(attempts, [1]);
    link.dispose();
  });

  test('a stop ends the tries before the next one goes', () async {
    final a = repeaterContact(0x41, 'A', pathLength: -1);
    final radio = _Radio([a]);
    final link = MeshCoreTraxRepeaterLink(radio);
    var stop = false;
    final out = link.command(
      a,
      'ver',
      flood: true,
      attempts: 4,
      onAttempt: (_) => stop = true,
      stop: () => stop,
    );
    expect(await out, isNull);
    expect(radio.sentCommands, ['ver'], reason: 'one try, then stopped');
    link.dispose();
  });
}
