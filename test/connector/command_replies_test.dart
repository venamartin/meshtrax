import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/channel_datagram.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Every write the radio answers with OK or ERR is tracked, so each answer
// goes to its own write; a contact's flags are written under the route
// lock; a channel post made while the channels are read again waits for
// the read to end.
class _Connector extends MeshCoreConnector {
  final written = <Uint8List>[];
  bool answerContactWrites = true;

  /// The route the radio holds for the contact: the last one written.
  List<int>? route;

  @override
  bool get isConnected => true;

  @override
  Future<void> writeToTransport(Uint8List data) async {
    written.add(data);
    if (data[0] == cmdAddUpdateContact) {
      // [cmd][key x32][type][flags][path length][path]
      final length = data[35];
      route = length == 0xFF
          ? null
          : data.sublist(36, 36 + (length & 0x3F) * 2);
    }
    if (data[0] == cmdGetContactByKey) {
      scheduleMicrotask(() => handleFrameForTest(_contactFrame(route: route)));
    } else if (data[0] == cmdSyncNextMessage) {
      scheduleMicrotask(() => handleFrameForTest([respCodeNoMoreMessages]));
    } else if (data[0] == cmdAddUpdateContact && answerContactWrites) {
      scheduleMicrotask(() => handleFrameForTest([respCodeOk]));
    }
  }

  List<Uint8List> of(int command) =>
      written.where((f) => f[0] == command).toList();
}

final _key = Uint8List.fromList(List.generate(32, (i) => 0x5B + i));
final _tripPsk = Channel.derivePskFromHashtag('#trip');

Uint8List _contactFrame({List<int>? route}) {
  final w = BytesBuilder();
  w.addByte(respCodeContact);
  w.add(_key);
  w.addByte(advTypeChat);
  w.addByte(0);
  // Two-byte hashes: the hop count with the width in the top bits.
  w.addByte(route == null ? 0xFF : (1 << 6) | route.length ~/ 2);
  w.add(Uint8List(maxPathSize)..setRange(0, route?.length ?? 0, route ?? []));
  final name = Uint8List(maxNameSize);
  name.setRange(0, 5, 'ALICE'.codeUnits);
  w.add(name);
  w.add(Uint8List.fromList([1, 0, 0, 0]));
  w.add(Uint8List(8));
  w.add(Uint8List(4));
  return w.toBytes();
}

Uint8List _selfInfo() {
  final w = BytesBuilder();
  w.add([respCodeSelfInfo, advTypeChat, 20, 22]);
  w.add(List.generate(32, (i) => 0xAB + i));
  w.add(Uint8List(8));
  w.add([0, 0, 0, 1]);
  w.add(
    (ByteData(8)
          ..setUint32(0, 910525, Endian.little)
          ..setUint32(4, 62500, Endian.little))
        .buffer
        .asUint8List(),
  );
  w.add([7, 5]);
  w.add('GWQ'.codeUnits);
  return w.toBytes();
}

Uint8List _channelInfo(int index, String name, Uint8List psk) =>
    Uint8List.fromList([
      respCodeChannelInfo,
      ...buildSetChannelFrame(index, name, psk).sublist(1),
    ]);

Future<void> _until(bool Function() done) async {
  for (var i = 0; i < 500 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Connector c;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    c = _Connector()..initialize(retryService: MessageRetryService());
    c.handleFrameForTest(_selfInfo());
    // SELF_INFO starts a contact download of its own a moment later.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await c.getContacts();
    c.handleFrameForTest([respCodeContactsStart, 1, 0, 0, 0]);
    c.handleFrameForTest(_contactFrame());
    c.handleFrameForTest([respCodeEndOfContacts, 0, 0, 0, 0]);
    await _until(() => c.contacts.isNotEmpty);
    c.written.clear();
  });

  tearDown(() => c.dispose());

  test("a contact write's ERR is its own, not the next command's", () async {
    c.answerContactWrites = false;
    final flags = c.setContactFlags(c.contacts.single, isFavorite: true);
    await _until(() => c.of(cmdAddUpdateContact).isNotEmpty);
    final next = c.sendAndAwaitReply(
      Uint8List.fromList([cmdSetDeviceTime, 1, 2, 3, 4]),
    );
    await _until(() => c.of(cmdSetDeviceTime).isNotEmpty);

    c.handleFrameForTest([respCodeErr, 3]);
    c.handleFrameForTest([respCodeOk]);

    expect(await next, [respCodeOk]);
    await flags;
  });

  test("a flags change waits for a send on its route, and doesn't undo "
      'the route', () async {
    final gate = Completer<void>();
    final send = c.sendOnRoute(
      c.contacts.single,
      const PathSelection(
        pathBytes: [0xA2, 0x77],
        hopCount: 1,
        hashSize: 2,
        useFlood: false,
        source: RouteSource.custom,
      ),
      () => gate.future,
    );
    await _until(() => c.of(cmdAddUpdateContact).isNotEmpty);
    final flags = c.setContactFlags(c.contacts.single, teleBase: true);
    await Future<void>.delayed(const Duration(milliseconds: 300));

    expect(
      c
          .of(cmdAddUpdateContact)
          .where((w) => w[contactFlagsOffset] & contactFlagTeleBase != 0),
      isEmpty,
      reason: 'the DM is still going on the route written for it',
    );

    gate.complete();
    await send;
    await flags;
    final last = c.of(cmdAddUpdateContact).last;
    expect(last[contactFlagsOffset] & contactFlagTeleBase, contactFlagTeleBase);
    expect(c.route, [0xA2, 0x77], reason: "the DM's route stays");
  });

  // Review, 2026-12-22: a reply lost for a write nobody waits on stayed at
  // the head, and every later command got the reply before its own.
  test(
    'a lost reply puts later commands out of step only for a while',
    () async {
      final window = MeshCoreConnector.givenUpAckWindow;
      MeshCoreConnector.givenUpAckWindow = const Duration(milliseconds: 50);
      addTearDown(() => MeshCoreConnector.givenUpAckWindow = window);
      c.answerContactWrites = false;
      await c.clearContactPath(c.contacts.single);
      await Future<void>.delayed(const Duration(milliseconds: 100));

      final next = c.sendAndAwaitReply(
        Uint8List.fromList([cmdSetDeviceTime, 1, 2, 3, 4]),
      );
      await _until(() => c.of(cmdSetDeviceTime).isNotEmpty);
      c.handleFrameForTest([respCodeErr, 6]);
      expect(await next, [respCodeErr, 6]);
    },
  );

  test(
    'datagrams heard while the channels are read again come after it',
    () async {
      await c.getChannels(maxChannels: 1);
      await _until(() => c.of(cmdGetChannel).isNotEmpty);
      c.handleFrameForTest(_channelInfo(0, '#trip', _tripPsk));
      await _until(() => c.channels.isNotEmpty && !c.isSyncingChannels);
      final heard = <ChannelDatagram>[];
      final sub = c.channelDatagrams.listen(heard.add);
      addTearDown(sub.cancel);
      c.written.clear();

      await c.getChannels(maxChannels: 1, force: true);
      await _until(() => c.of(cmdGetChannel).isNotEmpty);
      // [code][snr][res x2][slot][path len][type x2][length][payload]
      c.handleFrameForTest([
        respCodeChannelDataRecv,
        0,
        0,
        0,
        0,
        1,
        0x34,
        0x12,
        3,
        7,
        8,
        9,
      ]);
      await pumpEventQueue();
      expect(heard, isEmpty);

      c.handleFrameForTest(_channelInfo(0, '#trip', _tripPsk));
      await _until(() => heard.isNotEmpty);
      expect(heard.single.channel.name, '#trip');
      expect(heard.single.dataType, 0x1234);
      expect(heard.single.payload, [7, 8, 9]);
    },
  );

  test('a post made while the channels are read again goes when the read '
      'ends', () async {
    await c.getChannels(maxChannels: 1);
    await _until(() => c.of(cmdGetChannel).isNotEmpty);
    c.handleFrameForTest(_channelInfo(0, '#trip', _tripPsk));
    await _until(() => c.channels.isNotEmpty && !c.isSyncingChannels);
    final trip = c.channels.single;
    c.written.clear();

    await c.getChannels(maxChannels: 1, force: true);
    await _until(() => c.of(cmdGetChannel).isNotEmpty);
    expect(c.isSyncingChannels, isTrue);
    final id = await c.sendChannelMessage(trip, 'hello');
    expect(id, isNotNull, reason: 'filed, not dropped');
    expect(c.of(cmdSendChannelTxtMsg), isEmpty);

    c.handleFrameForTest(_channelInfo(0, '#trip', _tripPsk));
    await _until(() => c.of(cmdSendChannelTxtMsg).isNotEmpty);
    expect(c.of(cmdSendChannelTxtMsg), hasLength(1));
  });
}
