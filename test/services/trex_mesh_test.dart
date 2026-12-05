import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/channel_datagram.dart';
import 'package:meshtrax/models/channel_request.dart';
import 'package:meshtrax/services/channel_requests.dart';
import 'package:meshtrax/models/trex.dart';
import 'package:meshtrax/services/trex_mesh.dart';
import 'package:traxproto/traxproto.dart' show meshTraxDataType;
import 'package:traxtrex/traxtrex.dart';

const _perM = 1 / 111195.0;

TrailPoint east(double m, [double n = 0]) =>
    (lat: 36.4 + n * _perM, lon: -116.8 + m * _perM / cos(36.4 * pi / 180));

final _channel = Channel(index: 2, name: 'Trip', psk: Uint8List(16));

typedef Filed = ({
  String id,
  String text,
  bool outgoing,
  String hash,
  int channel,
  TrexShare? readable,
});

class _Radio extends MeshCoreConnector {
  final filed = <Filed>[];

  /// The Trex as its chat card would read it the moment its row is filed.
  late Future<TrexShare?> Function(String id) cardReads;
  final sent = <List<Uint8List>>[];
  final groups = <String>[];

  /// The retry byte of every copy handed over.
  final retries = <int>[];
  bool? delivered;

  /// Each packet sent is heard back through one repeater.
  var repeated = false;

  /// The next sending stops with the radio gone, after its first packet.
  var failNext = false;
  final markedSent = <String>[];
  Uint8List? Function(Uint8List, int)? again;
  bool Function(Uint8List, Uint8List)? same;
  final datagrams = StreamController<ChannelDatagram>.broadcast();

  @override
  Stream<ChannelDatagram> get channelDatagrams => datagrams.stream;
  @override
  List<Channel> get channels => [_channel];
  @override
  Uint8List? get selfPublicKey => Uint8List.fromList([0xAA, 0xBB, 1, 2]);
  @override
  String? get selfName => 'Me';
  @override
  bool get isConnected => true;
  @override
  bool isNearbyOnlyChannel(int channelIndex) => false;
  @override
  int estimatePacketAirtimeMs(int bytes) => 400;
  @override
  void waitForRepeats(String messageId, {required bool waiting}) {}

  @override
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
    final id = messageId ?? 'row${filed.length + 1}';
    filed.add((
      id: id,
      text: text,
      outgoing: isOutgoing,
      hash: packetHash,
      channel: channelIndex,
      readable: await cardReads(id),
    ));
    return id;
  }

  @override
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
  }) async {
    if (failNext) {
      failNext = false;
      onPacket?.call(0, ChannelPacketStep.sending);
      throw const ChannelPacketsFailed(connected: false);
    }
    sent.add(packets);
    groups.add(groupId);
    this.again ??= again;
    this.same ??= same;
    for (var i = 0; i < packets.length; i++) {
      if (again?.call(packets[i], 0) case final copy?) retries.add(copy[8]);
      onPacket?.call(i, ChannelPacketStep.sending);
      if (repeated) onCopy?.call(i, Uint8List.fromList([0x42]), 1);
      onPacket?.call(i, ChannelPacketStep.done);
    }
  }

  @override
  Future<void> failOwnSend(String messageId) async {}

  @override
  Future<void> markOwnSent(String messageId) async => markedSent.add(messageId);

  @override
  Future<void> recordOwnRepeats(
    String messageId, {
    required int copies,
    required List<Uint8List> paths,
    required int pathHashSize,
    required bool delivered,
  }) async => this.delivered = delivered;
}

void main() {
  late Directory dir;
  late _Radio radio;
  late TrexMesh mesh;
  var now = DateTime(2026, 12, 4, 14);

  final line = TrexLine([
    [for (var m = 0.0; m <= 6000; m += 100) east(m, 200 * sin(m / 500))],
  ]);
  final trex = Trex(
    id: 't',
    name: 'Ridge road',
    colour: trexColours[0],
    source: TrexSource.gpx,
    line: line,
    createdAt: DateTime(2026, 12, 4),
    waypoints: [
      TrexWaypoint(
        position: east(3000),
        alongM: 3000,
        offM: 0,
        name: 'Gate',
        symbol: 'Flag',
      ),
    ],
  );

  setUp(() {
    ChannelRequests.resetForTest();
    dir = Directory.systemTemp.createTempSync('trexmesh');
    radio = _Radio();
    now = DateTime(2026, 12, 4, 14);
    mesh = TrexMesh(
      radio,
      shares: TrexShareStore(folder: () async => dir),
      clock: () => now,
    )..start();
    radio.cardReads = mesh.shares.load;
  });

  tearDown(() {
    mesh.dispose();
    dir.deleteSync(recursive: true);
  });

  /// Someone else's share, as heard in the radio's log.
  void hear(Uint8List blob) {
    for (final l in radio.rawChannelDataListeners) {
      l(_channel.index, meshTraxDataType, blob, Uint8List(0), 1);
    }
  }

  TrexPackets theirs() => buildTrexPackets(
    name: 'Canyon loop',
    line: line,
    waypoints: [TrexEditWaypoint(east(1000), name: 'Spring')],
    senderPrefix: 0x1234,
    shareId: 77,
  );

  test('a deleted row takes its packets, and stops answering', () async {
    final id = (await mesh.send(_channel, trex))!;
    await pumpEventQueue();
    expect(await mesh.shares.load(id), isNotNull);
    expect(mesh.canSendAgain(id), isTrue);
    for (final listener in radio.channelMessageDeletedListeners) {
      listener(id);
    }
    await pumpEventQueue();
    expect(mesh.canSendAgain(id), isFalse);
    expect(await mesh.shares.load(id), isNull);
    expect(dir.listSync(recursive: true).whereType<File>(), isEmpty);
  });

  test('a share from someone else is filed once, packets kept', () async {
    final p = theirs();
    for (final b in p.parts.skip(1)) {
      hear(b);
    }
    expect(radio.filed, isEmpty, reason: 'one part still missing');
    hear(p.repair);
    await pumpEventQueue();
    expect(radio.filed, hasLength(1));
    final row = radio.filed.single;
    expect(row.outgoing, isFalse);
    expect(row.channel, 2);
    expect(row.hash, startsWith('trex:${0x1234}:77:'));
    expect(row.text, contains('Canyon loop'));

    expect(row.readable, isNotNull, reason: 'packets saved before the row');
    final share = await mesh.shares.load(row.id);
    expect(share!.name, 'Canyon loop');
    expect(share.waypoints.single.name, 'Spring');

    for (final b in p.all) {
      hear(b);
    }
    await pumpEventQueue();
    expect(radio.filed, hasLength(1), reason: 'late copies are ignored');
  });

  test('live datagrams count too; my own packets heard back do not', () async {
    final p = theirs();
    for (final b in p.all) {
      radio.datagrams.add(
        ChannelDatagram(
          channel: _channel,
          dataType: meshTraxDataType,
          payload: b,
          receivedAt: DateTime.now(),
          fromBacklog: false,
        ),
      );
    }
    await pumpEventQueue();
    expect(radio.filed, hasLength(1));

    final mine = buildTrexPackets(
      name: 'Mine',
      line: line,
      waypoints: const [],
      senderPrefix: 0xAABB,
      shareId: 5,
    );
    for (final b in mine.all) {
      hear(b);
    }
    await pumpEventQueue();
    expect(radio.filed, hasLength(1));
  });

  test('sending files my row, then every packet as a photo goes', () async {
    final id = await mesh.send(_channel, trex);
    await pumpEventQueue();
    expect(id, isNotNull);
    expect(radio.filed.single.outgoing, isTrue);
    expect(radio.filed.single.hash, startsWith('trex:own:'));
    expect(radio.filed.single.readable, isNotNull);
    final packets = radio.sent.single;
    expect(packets, hasLength(TrexMesh.packetsFor(trex).all.length));
    expect(radio.retries, everyElement(0), reason: 'first copies');
    expect(radio.again!(packets[0], 0)![8], 1, reason: 'the next copy');
    expect(radio.same!(radio.again!(packets[0], 0)!, packets[0]), isTrue);
    expect(TrexMesh.sending.value.containsKey(id), isFalse);
    final share = await mesh.shares.load(id!);
    expect(share!.name, 'Ridge road');
    expect(share.waypoints.single.symbol, 'Flag');
  });

  test('a Trex coming in shows its parts; the rest can be asked for', () async {
    final p = theirs();
    hear(p.parts[0]);
    await pumpEventQueue();
    final incoming = TrexMesh.receiving.value.single;
    expect(incoming.sender, 0x1234);
    expect(incoming.have, 1);
    expect(incoming.count, p.parts.length);
    await mesh.askForRest(incoming);
    final request = ChannelRequest.decode(radio.sent.last.single)!;
    expect(request.kind, ChannelRequestKind.trexParts);
    expect(request.asked, 0x1234);
    final asked = readTrexPartsRequest(request.body)!;
    expect(asked.shareId, 77);
    expect(asked.missing, [for (var i = 1; i < p.parts.length; i++) i]);
    expect(TrexMesh.receiving.value.single.asked, isTrue);
  });

  test('asked for parts of mine, those parts go again', () async {
    await mesh.send(_channel, trex);
    await pumpEventQueue();
    final mine = radio.sent.single;
    final shareId = mine[0][4] | mine[0][5] << 8;
    radio.datagrams.add(
      ChannelDatagram(
        channel: _channel,
        dataType: meshTraxDataType,
        payload: ChannelRequest(
          kind: ChannelRequestKind.trexParts,
          id: 1,
          asker: 0x1234,
          asked: 0xAABB,
          body: trexPartsRequest(shareId, mine.length - 1, [1]),
        ).encode(),
        receivedAt: DateTime.now(),
        fromBacklog: false,
      ),
    );
    await Future<void>.delayed(
      TrexMesh.askGather + const Duration(milliseconds: 300),
    );
    expect(radio.groups.last, endsWith('-asked1'));
    expect(radio.sent.last, [mine[1]]);
  });

  test('every part carried by a repeater: Delivered', () async {
    radio.repeated = true;
    await mesh.send(_channel, trex);
    await pumpEventQueue();
    expect(radio.delivered, isTrue);
  });

  test(
    'a Trex that never all arrives stays, said so, until put away',
    () async {
      final p = theirs();
      hear(p.parts[0]);
      await pumpEventQueue();
      now = now.add(TrexMesh.window + const Duration(minutes: 1));
      mesh.forgetOld();
      final lost = TrexMesh.receiving.value.single;
      expect(lost.lost, isTrue);
      expect(lost.have, 1);
      mesh.dismiss(lost);
      expect(TrexMesh.receiving.value, isEmpty);

      hear(p.parts[1]);
      now = now.add(TrexMesh.lostFor + const Duration(minutes: 1));
      mesh.forgetOld();
      expect(TrexMesh.receiving.value, isEmpty, reason: 'gone after an hour');
    },
  );

  test('not sent says why, and goes again as new copies', () async {
    radio.failNext = true;
    final id = (await mesh.send(_channel, trex))!;
    await pumpEventQueue();
    final failed = TrexMesh.sending.value[id]!;
    expect(failed.failed, isTrue);
    expect(failed.error, isNotNull);
    expect(mesh.canSendAgain(id), isTrue);

    await mesh.sendAgain(id);
    await pumpEventQueue();
    expect(radio.markedSent, [id]);
    expect(radio.sent.single.first[8], 1, reason: 'went once: a new copy');
    expect(radio.sent.single.skip(1).map((p) => p[8]), everyElement(0));
    expect(TrexMesh.sending.value.containsKey(id), isFalse);

    now = now.add(TrexMesh.window + const Duration(minutes: 1));
    mesh.forgetOld();
    expect(mesh.canSendAgain(id), isFalse);
  });
}
