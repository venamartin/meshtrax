import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart' show advTypeChat;
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/channel_datagram.dart';
import 'package:meshtrax/models/channel_request.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/services/channel_requests.dart';
import 'package:meshtrax/models/trex.dart';
import 'package:meshtrax/services/photo_rules.dart' show isOpenChannel;
import 'package:meshtrax/services/trex_mesh.dart';
import 'package:traxdtp/traxdtp.dart';
import 'package:traxproto/traxproto.dart' show meshTraxDataType;
import 'package:traxtrex/traxtrex.dart';

const _perM = 1 / 111195.0;

TrailPoint east(double m, [double n = 0]) =>
    (lat: 36.4 + n * _perM, lon: -116.8 + m * _perM / cos(36.4 * pi / 180));

final _channel = Channel(index: 2, name: 'Trip', psk: Uint8List(16));

/// Bob, a saved contact whose key starts as the sender's of their Trex.
final _bob = Contact(
  publicKey: Uint8List.fromList([0x12, 0x34, ...List.filled(30, 0)]),
  name: 'Bob',
  type: advTypeChat,
  pathLength: 0,
  path: Uint8List(0),
  pathHashSize: 1,
  lastSeen: DateTime(2026, 12, 1),
);

typedef Filed = ({
  String id,
  String sender,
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

  /// The retry count of every copy handed over.
  final retries = <int>[];
  bool? delivered;

  /// Each packet sent is heard back through one repeater.
  var repeated = false;

  /// The next sending stops with the radio gone, after its first packet.
  var failNext = false;
  final markedSent = <String>[];

  /// Rows filed without a notification.
  final quiet = <String>[];
  final blocked = <String>{};
  var saved = <Contact>[];
  var radioName = 'Me';
  var firmware = 11;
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
  String get selfPublicKeyHex => 'aabb0102';
  @override
  int? get firmwareVerCode => firmware;
  @override
  bool isSenderBlocked(String senderName) => blocked.contains(senderName);
  @override
  List<Contact> get contacts => saved;
  @override
  String? get selfName => radioName;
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
    if (!notify) quiet.add(id);
    filed.add((
      id: id,
      sender: senderName,
      text: text,
      outgoing: isOutgoing,
      hash: packetHash,
      channel: channelIndex,
      readable: await cardReads(id),
    ));
    return id;
  }

  /// The rows filed so far stand for the chat's: a Trex's sender prefix is
  /// the second field of its packet hash.
  @override
  Future<int> renameUnknownSenders(
    Iterable<String> likes,
    String? Function(int prefix, String filedAs) rename,
  ) async {
    var renamed = 0;
    for (var i = 0; i < filed.length; i++) {
      final row = filed[i];
      final prefix = int.tryParse(row.hash.split(':')[1]);
      final name = prefix == null ? null : rename(prefix, row.sender);
      if (name == null) continue;
      filed[i] = (
        id: row.id,
        sender: name,
        text: row.text,
        outgoing: row.outgoing,
        hash: row.hash,
        channel: row.channel,
        readable: row.readable,
      );
      renamed++;
    }
    return renamed;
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
      if (again?.call(packets[i], 0) case final copy?) {
        retries.add(copy[DtpLayout.retryByteOffset] >> 4);
      }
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

/// The store, counting what it still has to do ([busy]): a share's row is
/// filed only once its packets were written to the disk and read back, and
/// a deleted row's leave it later still.
class _Store extends TrexShareStore {
  _Store({super.folder});

  /// The saves, reads and deletes not done yet.
  var busy = 0;

  Future<T> _counted<T>(Future<T> work) {
    busy++;
    return work.whenComplete(() => busy--);
  }

  @override
  Future<void> save(String id, List<Uint8List> bodies, {String? from}) =>
      _counted(super.save(id, bodies, from: from));

  @override
  Future<void> delete(String id) => _counted(super.delete(id));

  @override
  Future<TrexShare?> load(String id) => _counted(super.load(id));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const folders = MethodChannel('plugins.flutter.io/path_provider');
  late Directory dir;
  late _Radio radio;
  late TrexMesh mesh;

  /// The store of each time the app was opened in a test.
  late List<_Store> stores;

  test('a Trex goes on private and hashtag channels, never Public', () {
    final hashtag = Channel(
      index: 2,
      name: '#trails',
      psk: Channel.derivePskFromHashtag('#trails'),
    );
    expect(TrexMesh.canShareOn(hashtag), isTrue);
    expect(isOpenChannel(hashtag), isTrue, reason: 'it warns first');
    final private = Channel.fromHex(
      3,
      'Crew',
      '00112233445566778899aabbccddeeff',
    );
    expect(TrexMesh.canShareOn(private), isTrue);
    expect(isOpenChannel(private), isFalse);
    expect(
      TrexMesh.canShareOn(
        Channel.fromHex(0, 'Public', Channel.publicChannelPsk),
      ),
      isFalse,
    );
    expect(TrexMesh.canShareOn(Channel.empty(4)), isFalse);
  });

  /// The photo's times, but for the waits a test would sit through.
  DtpRules rules({
    Duration window = const Duration(minutes: 20),
    Duration keepFor = const Duration(hours: 24, minutes: 20),
  }) => DtpRules(
    window: window,
    askWithin: const Duration(hours: 24),
    keepFor: keepFor,
    askSilence: const Duration(minutes: 3),
    askRest: const Duration(minutes: 2),
    askWaitLeast: const Duration(milliseconds: 10),
    askWaitMost: const Duration(milliseconds: 20),
    askGather: const Duration(milliseconds: 50),
    askRounds: 6,
  );
  late DtpRules times;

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

  void open() {
    stores.add(_Store(folder: () async => dir));
    mesh = TrexMesh(
      radio,
      shares: stores.last,
      rules: () => times,
      lostFor: const Duration(milliseconds: 300),
    )..start();
    radio.cardReads = mesh.shares.load;
  }

  setUp(() {
    ChannelRequests.resetForTest();
    dir = Directory.systemTemp.createTempSync('trexmesh');
    // Where the packets kept across a restart go.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(folders, (call) async => dir.path);
    radio = _Radio();
    times = rules();
    stores = [];
    open();
  });

  tearDown(() {
    mesh.dispose();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(folders, null);
    dir.deleteSync(recursive: true);
  });

  /// Waits until what was just heard, sent or deleted is through, the disk's
  /// part included, however long the disk takes. A fixed number of turns
  /// was enough on this PC and not on GitHub's runner (2026-12-07: five
  /// tests looked for a row that was still being written).
  Future<void> settled() async {
    final clock = Stopwatch()..start();
    do {
      await pumpEventQueue();
      if (clock.elapsed > const Duration(seconds: 10)) {
        fail('the Trex store is still busy after 10 s');
      }
    } while (stores.any((s) => s.busy > 0));
  }

  /// Closes the app as far as Trex go, what it keeps written, and opens it
  /// again.
  Future<void> restart() async {
    await mesh.loaded;
    await mesh.sweep();
    mesh.dispose();
    TrexMesh.receiving.value = const [];
    open();
    await mesh.loaded;
    await mesh.sweep();
  }

  /// Someone else's share, as heard in the radio's log.
  void hear(Uint8List blob) {
    for (final l in radio.rawChannelDataListeners) {
      l(_channel.index, meshTraxDataType, blob, Uint8List(0), 1);
    }
  }

  /// Their packets: a part each, the repair packet last; with the sender's
  /// [name] when given.
  List<Uint8List> theirs({TrexLine? of, String? name, int id = 77}) =>
      trexLayout.build(
        bodies: withSenderName(
          trexBodies(
            name: 'Canyon loop',
            line: of ?? line,
            waypoints: [TrexEditWaypoint(east(1000), name: 'Spring')],
          ).bodies,
          name,
        ),
        senderPrefix: 0x1234,
        id: id,
      );

  test('a deleted row takes its packets, and stops answering', () async {
    final id = (await mesh.send(_channel, trex))!;
    await settled();
    expect(await mesh.shares.load(id), isNotNull);
    expect(mesh.canSendAgain(id), isTrue);
    for (final listener in radio.channelMessageDeletedListeners) {
      listener(id);
    }
    await settled();
    expect(mesh.canSendAgain(id), isFalse);
    expect(await mesh.shares.load(id), isNull);
    expect(dir.listSync(recursive: true).whereType<File>(), isEmpty);
  });

  test('a share from someone else is filed once, packets kept', () async {
    final p = theirs();
    for (final b in p.skip(1).take(p.length - 2)) {
      hear(b);
    }
    expect(radio.filed, isEmpty, reason: 'one part still missing');
    hear(p.last);
    await settled();
    expect(radio.filed, hasLength(1));
    final row = radio.filed.single;
    expect(row.outgoing, isFalse);
    expect(row.channel, 2);
    expect(row.hash, startsWith('trex:${0x1234}:77:'));
    expect(row.text, '🗺 TREX: Canyon loop 4d');
    expect(row.sender, 'Node 1234', reason: 'no node known by its key');

    expect(row.readable, isNotNull, reason: 'packets saved before the row');
    final share = await mesh.shares.load(row.id);
    expect(share!.name, 'Canyon loop');
    expect(share.waypoints.single.name, 'Spring');
    expect(await mesh.shares.sentFrom(row.id), isNull);

    for (final b in p) {
      hear(b);
    }
    await settled();
    expect(radio.filed, hasLength(1), reason: 'late copies are ignored');
  });

  test('live datagrams count too; my own packets heard back do not', () async {
    final p = theirs();
    for (final b in p) {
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
    await settled();
    expect(radio.filed, hasLength(1));

    final mine = trexLayout.build(
      bodies: trexBodies(name: 'Mine', line: line, waypoints: const []).bodies,
      senderPrefix: 0xAABB,
      id: 5,
    );
    for (final b in mine) {
      hear(b);
    }
    await settled();
    expect(radio.filed, hasLength(1));
  });

  test('a share is filed under the name it carried, before a saved '
      "contact's", () async {
    radio.saved = [_bob];
    for (final b in theirs(name: 'Ann')) {
      hear(b);
    }
    await settled();
    expect(radio.filed.single.sender, 'Ann');
  });

  // Field, 2026-12-04, for photos: the sender's advert came after their
  // photo, which kept "Node xxxx". A Trex's row takes the name too, by the
  // Trex's own sweep, so on a phone without photos as well.
  test('a share filed under "Node 1234" takes the name once a later one '
      'carries it', () async {
    for (final b in theirs()) {
      hear(b);
    }
    await settled();
    await mesh.sweep();
    await settled();
    expect(radio.filed.single.sender, 'Node 1234');

    for (final b in theirs(name: 'Canyon crew', id: 78)) {
      hear(b);
    }
    await settled();
    await mesh.sweep();
    await settled();
    expect(radio.filed.map((r) => r.sender), ['Canyon crew', 'Canyon crew']);
  });

  test('a share whose name is blocked is not filed, though the saved '
      'contact of its key is not blocked', () async {
    radio
      ..saved = [_bob]
      ..blocked.add('Ann');
    final learned = radio.senderNames.revision;
    for (final b in theirs(name: 'Ann')) {
      hear(b);
    }
    await settled();
    expect(radio.filed, isEmpty);
    expect(
      radio.senderNames.revision,
      learned + 1,
      reason: 'it came whole: the name it carried was learned',
    );
  });

  test('sending files my row, then every packet as a photo goes', () async {
    final id = await mesh.send(_channel, trex);
    await settled();
    expect(id, isNotNull);
    expect(radio.filed.single.outgoing, isTrue);
    expect(radio.filed.single.hash, startsWith('trex:own:'));
    expect(radio.filed.single.readable, isNotNull);
    final packets = radio.sent.single;
    expect(packets, hasLength(TrexMesh.bodiesFor(trex).packets));
    expect(radio.retries, everyElement(0), reason: 'first copies');
    expect(
      radio.again!(packets[0], 0)![DtpLayout.retryByteOffset] >> 4,
      1,
      reason: 'the next copy',
    );
    expect(radio.same!(radio.again!(packets[0], 0)!, packets[0]), isTrue);
    expect(TrexMesh.sending.value.containsKey(id), isFalse);
    final share = await mesh.shares.load(id!);
    expect(share!.name, 'Ridge road');
    expect(share.waypoints.single.symbol, 'Flag');
    expect(await mesh.shares.sentFrom(id), trex.id);
    // The radio's name went after a part's content, in no packet more.
    final sent = readTrexBodies([
      for (final p in packets.take(packets.length - 1))
        Uint8List.sublistView(p, DtpLayout.headerBytes),
    ])!;
    expect(sent.senderName, 'Me');
    expect(sent.line.segments, share.line.segments);
  });

  // The app holds the radio's name as it was typed until it reads the
  // radio's info again: 31 characters, of any length in bytes.
  test('a long radio name goes cut between characters to 31 bytes', () async {
    radio.radioName = 'é' * 31;
    await mesh.send(_channel, trex);
    await settled();
    final packets = radio.sent.single;
    final sent = readTrexBodies([
      for (final p in packets.take(packets.length - 1))
        Uint8List.sublistView(p, DtpLayout.headerBytes),
    ])!;
    expect(sent.senderName, 'é' * 15);
  });

  test('my row still knows its Trex after the app was closed', () async {
    final id = (await mesh.send(_channel, trex))!;
    await settled();
    await restart();
    expect(await mesh.shares.sentFrom(id), trex.id);
  });

  test(
    'a Trex coming in shows its parts; the lost ones are asked for',
    () async {
      final p = theirs(
        of: TrexLine([
          [
            for (var m = 0.0; m <= 40000; m += 50)
              east(m, 300 * sin(m / 700) + 80 * sin(m / 130)),
          ],
        ]),
      );
      final parts = p.length - 1;
      expect(parts, greaterThan(3));
      hear(p[0]);
      await settled();
      var incoming = TrexMesh.receiving.value.single;
      expect(incoming.key.senderPrefix, 0x1234);
      expect(incoming.received, 1);
      expect(incoming.total, parts);
      expect(incoming.canAsk, isFalse, reason: 'the rest may still be coming');

      // A later part came: the two between are lost.
      hear(p[3]);
      await settled();
      incoming = TrexMesh.receiving.value.single;
      expect(incoming.lost, 2);
      expect(incoming.canAsk, isTrue);
      expect(await mesh.askForRest(incoming), isTrue);
      final request = ChannelRequest.decode(radio.sent.last.single)!;
      expect(request.kind, ChannelRequestKind.trexParts);
      expect(request.asked, 0x1234);
      final asked = DtpRequest.decode(request.body)!;
      expect(asked.id, 77);
      expect(asked.total, parts);
      expect(packetIndexes(asked.missing), [1, 2]);
      incoming = TrexMesh.receiving.value.single;
      expect(incoming.asked, 2);
      expect(incoming.canAsk, isFalse, reason: 'asked: it rests');
    },
  );

  test('asked for parts of mine, those parts go again', () async {
    await mesh.send(_channel, trex);
    await settled();
    final mine = radio.sent.single;
    radio.datagrams.add(
      ChannelDatagram(
        channel: _channel,
        dataType: meshTraxDataType,
        payload: ChannelRequest(
          kind: ChannelRequestKind.trexParts,
          id: 1,
          asker: 0x1234,
          asked: 0xAABB,
          body: DtpRequest(
            id: trexLayout.read(mine[0])!.id,
            total: mine.length - 1,
            missing: 1 << 1,
          ).encode(),
        ).encode(),
        receivedAt: DateTime.now(),
        fromBacklog: false,
      ),
    );
    await Future<void>.delayed(
      times.askGather + const Duration(milliseconds: 300),
    );
    expect(radio.groups.last, endsWith('-asked1'));
    expect(radio.sent.last, [mine[1]]);
  });

  test('every part carried by a repeater: Delivered', () async {
    radio.repeated = true;
    await mesh.send(_channel, trex);
    await settled();
    expect(radio.delivered, isTrue);
  });

  test(
    'a Trex that never all arrives stays, said so, until put away',
    () async {
      // The window is taken when the reassembler is made, as the app opens.
      mesh.dispose();
      times = rules(window: const Duration(milliseconds: 100));
      open();
      final p = theirs();
      hear(p[0]);
      await settled();
      expect(TrexMesh.receiving.value.single.incompleteSince, isNull);
      await Future<void>.delayed(const Duration(milliseconds: 150));
      await mesh.sweep();
      final lost = TrexMesh.receiving.value.single;
      expect(lost.incompleteSince, isNotNull);
      expect(lost.received, 1);
      mesh.dismiss(lost);
      expect(TrexMesh.receiving.value, isEmpty);
      await mesh.sweep();
      expect(TrexMesh.receiving.value, isEmpty, reason: 'it stays put away');

      // Its parts are kept: the rest still makes it whole.
      for (final b in p.skip(1)) {
        hear(b);
      }
      await settled();
      expect(radio.filed.single.text, contains('Canyon loop'));
    },
  );

  test('one that is not put away leaves its strip after a while', () async {
    // The window is taken when the reassembler is made, as the app opens.
    mesh.dispose();
    times = rules(window: const Duration(milliseconds: 100));
    open();
    hear(theirs()[0]);
    await Future<void>.delayed(const Duration(milliseconds: 150));
    await mesh.sweep();
    expect(TrexMesh.receiving.value.single.incompleteSince, isNotNull);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    await mesh.sweep();
    expect(TrexMesh.receiving.value, isEmpty);
  });

  test('not sent says why, and goes again as new copies', () async {
    times = rules(keepFor: const Duration(milliseconds: 400));
    radio.failNext = true;
    final id = (await mesh.send(_channel, trex))!;
    await settled();
    final failed = TrexMesh.sending.value[id]!;
    expect(failed.failed, isTrue);
    expect(failed.error, isNotNull);
    expect(mesh.canSendAgain(id), isTrue);

    await mesh.sendAgain(id);
    await settled();
    expect(radio.markedSent, [id]);
    expect(radio.retries.first, 1, reason: 'went once: a new copy');
    expect(radio.retries.skip(1), everyElement(0));
    expect(TrexMesh.sending.value.containsKey(id), isFalse);

    await Future<void>.delayed(const Duration(milliseconds: 450));
    await mesh.sweep();
    expect(mesh.canSendAgain(id), isFalse);
  });

  test('a failed one that can no longer go again stops saying so', () async {
    times = rules(keepFor: const Duration(milliseconds: 200));
    radio.failNext = true;
    final id = (await mesh.send(_channel, trex))!;
    await settled();
    expect(TrexMesh.sending.value[id]!.failed, isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    await mesh.sweep();
    expect(TrexMesh.sending.value.containsKey(id), isFalse);
  });

  test('what came of a Trex is kept while the app is closed, and the rest '
      'still makes it whole', () async {
    final p = theirs();
    hear(p[0]);
    await restart();
    final incoming = TrexMesh.receiving.value.single;
    expect((incoming.received, incoming.total), (1, p.length - 1));
    expect(radio.filed, isEmpty);

    for (final b in p.skip(1)) {
      hear(b);
    }
    await settled();
    expect(radio.filed.single.text, contains('Canyon loop'));
    expect(TrexMesh.receiving.value, isEmpty);

    // Closed again: the one it has whole is remembered too, so a packet of
    // it that goes again for another receiver starts nothing.
    await restart();
    hear(trexLayout.again(p[1], 1));
    await settled();
    expect(TrexMesh.receiving.value, isEmpty);
    expect(radio.filed, hasLength(1));
  });

  test('a Trex of mine still answers after the app was closed; my next one '
      'takes the next number', () async {
    await mesh.send(_channel, trex);
    await settled();
    final mine = radio.sent.single;
    final id = trexLayout.read(mine[0])!.id;

    await restart();
    radio.datagrams.add(
      ChannelDatagram(
        channel: _channel,
        dataType: meshTraxDataType,
        payload: ChannelRequest(
          kind: ChannelRequestKind.trexParts,
          id: 1,
          asker: 0x1234,
          asked: 0xAABB,
          body: DtpRequest(
            id: id,
            total: mine.length - 1,
            missing: 1 << 1,
          ).encode(),
        ).encode(),
        receivedAt: DateTime.now(),
        fromBacklog: false,
      ),
    );
    await Future<void>.delayed(
      times.askGather + const Duration(milliseconds: 300),
    );
    expect(radio.groups.last, endsWith('-asked1'));
    expect(radio.sent.last, [mine[1]]);
    expect(radio.retries.last, 1, reason: 'its copies count on');

    await mesh.send(_channel, trex);
    await settled();
    expect(trexLayout.read(radio.sent.last[0])!.id, (id + 1) & 0xFF);
  });

  test('what is kept goes in a file of its own, by radio', () async {
    hear(theirs()[0]);
    await mesh.loaded;
    await mesh.sweep();
    final file = File('${dir.path}/trex_packets.json');
    expect(file.readAsStringSync(), contains('"aabb0102"'));
    expect(File('${dir.path}/photo_packets.json').existsSync(), isFalse);
  });

  // Blocked before any name of theirs was known: as "Node 1234", or as 1.14
  // filed their Trex, "1234". The block holds once their Trex carry a name,
  // and the rows it hides keep theirs.
  for (final standIn in ['Node 1234', '1234']) {
    test('a sender blocked as "$standIn": their Trex has no strip and is not '
        'filed, though it carries a name', () async {
      radio.blocked.add(standIn);
      radio.filed.add((
        id: 'hidden',
        sender: standIn,
        text: '🗺 TREX: Old road 01',
        outgoing: false,
        hash: 'trex:${0x1234}:1:1',
        channel: 2,
        readable: null,
      ));
      final p = theirs(name: 'Bob');
      hear(p[0]);
      await settled();
      expect(TrexMesh.receiving.value, isEmpty);
      for (final b in p.skip(1)) {
        hear(b);
      }
      await settled();
      expect(radio.filed.map((r) => r.id), ['hidden']);
      expect(dir.listSync(recursive: true).whereType<File>(), isEmpty);
      expect(radio.senderNames.known(0x1234), 'Bob', reason: 'it came whole');
      await mesh.sweep();
      await settled();
      expect(radio.filed.single.sender, standIn, reason: 'still hidden');
    });
  }

  test('a Trex that came whole but cannot be read is filed quietly', () async {
    // A part of a type this version does not know, and no line.
    final p = trexLayout.build(
      bodies: [
        Uint8List.fromList([9, 1, 2, 3]),
      ],
      senderPrefix: 0x1234,
      id: 78,
    );
    for (final b in p) {
      hear(b);
    }
    await settled();
    final row = radio.filed.single;
    expect(row.text, '🗺 TREX 4e');
    expect(row.readable, isNull, reason: 'its card says it cannot be read');
    expect(radio.quiet, [row.id]);
    expect(TrexMesh.receiving.value, isEmpty);
  });

  test(
    'Send again says it waits at once, and a second tap does nothing',
    () async {
      radio.failNext = true;
      final id = (await mesh.send(_channel, trex))!;
      await settled();
      expect(TrexMesh.sending.value[id]!.failed, isTrue);

      final again = mesh.sendAgain(id);
      expect(TrexMesh.sending.value[id]!.waiting, isTrue);
      await mesh.sendAgain(id);
      await again;
      await settled();
      expect(radio.markedSent, [id]);
      expect(radio.groups, [id], reason: 'it went once');
      expect(TrexMesh.sending.value.containsKey(id), isFalse);
    },
  );

  test('a radio whose firmware cannot carry one sends none', () async {
    radio.firmware = 10;
    expect(mesh.radioSupported, isFalse);
    expect(await mesh.send(_channel, trex), isNull);
    expect(radio.filed, isEmpty);
    radio.firmware = 11;
    expect(mesh.radioSupported, isTrue);
  });
}
