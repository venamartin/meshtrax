import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/models/channel_datagram.dart';
import 'package:meshtrax/models/channel_request.dart';
import 'package:meshtrax/services/channel_requests.dart';
import 'package:traxproto/traxproto.dart' show meshTraxDataType;

import 'dtp_chat_radio.dart';

// A request comes live in the radio's raw log, the moment it is heard, with
// how far it came; and again as a channel datagram from the radio's queue,
// which says neither (local repair, 2026-12-15:
// docs/technical/local-repair.md).
void main() {
  late ChatRadio radio;
  late List<(ChannelRequest, ChannelRequestHeard)> overheard;
  late List<(ChannelRequest, ChannelRequestHeard)> asked;

  setUp(() {
    ChannelRequests.resetForTest();
    radio = ChatRadio();
    overheard = [];
    asked = [];
    ChannelRequests.of(radio)
      ..register(2, (_, request, heard) => asked.add((request, heard)))
      ..overhear(2, (_, request, heard) => overheard.add((request, heard)));
  });

  tearDown(ChannelRequests.resetForTest);

  /// [asker]'s request [id] of [of] (this radio is AABB).
  Uint8List request({int id = 7, int asker = 0x5678, int of = 0x1234}) =>
      ChannelRequest(
        kind: 2,
        id: id,
        asker: asker,
        asked: of,
        body: Uint8List.fromList([1, 2, 3, 4]),
      ).encode();

  /// [bytes] in the raw log, through [hops] repeaters with 2-byte codes.
  void live(
    Uint8List bytes, {
    int hops = 0,
    bool matches = true,
    DateTime? at,
  }) {
    for (final listener in [...radio.rawChannelDataListeners]) {
      listener(
        RawChannelDatagram(
          channelIndex: chatChannel.index,
          dataType: meshTraxDataType,
          blob: bytes,
          path: Uint8List(hops * 2),
          pathHashSize: 2,
          flood: hops > 0,
          sendModeMatches: matches,
          heardAt: at,
        ),
      );
    }
  }

  /// [bytes] as the radio's queue hands it over, at [at].
  Future<void> queued(Uint8List bytes, {DateTime? at}) async {
    radio.datagrams.add(
      ChannelDatagram(
        channel: chatChannel,
        dataType: meshTraxDataType,
        payload: bytes,
        receivedAt: at ?? DateTime.now(),
        fromBacklog: false,
      ),
    );
    await pumpEventQueue();
  }

  test('heard live, it says how far it came and whether this radio sends as '
      'it came; its other copies are that request again', () async {
    live(request(), hops: 3);
    expect(overheard, hasLength(1));
    final (got, heard) = overheard.single;
    expect((got.id, got.asker, got.asked), (7, 0x5678, 0x1234));
    expect((heard.live, heard.hops, heard.sendModeMatches), (true, 3, true));

    live(request(), hops: 4, matches: false);
    await queued(request());
    expect(overheard, hasLength(1), reason: 'another repeater, the queue');
  });

  // Review of 2026-12-15 (A3): the queue's copy came more than 2 minutes
  // after the live one, and the sender answered the ask twice.
  test('its copy from the radio\'s queue minutes after it was heard live is '
      'that request again, for 10 minutes', () async {
    final heard = DateTime.now();
    live(request(), hops: 1, at: heard);
    await queued(request(), at: heard.add(const Duration(minutes: 5)));
    expect(overheard, hasLength(1));
    await queued(request(), at: heard.add(ChannelRequests.sameFor));
    expect(overheard, hasLength(2), reason: 'ids come round again');
  });

  test('only as a datagram it goes on, not live; a live copy after it goes '
      'on too', () async {
    await queued(request());
    expect(overheard.single.$2.live, isFalse);
    expect(overheard.single.$2.sendModeMatches, isFalse);

    live(request(), hops: 1, matches: false);
    expect(overheard, hasLength(2));
    expect(overheard.last.$2.live, isTrue);
    expect(overheard.last.$2.sendModeMatches, isFalse);
  });

  test('two asks only as datagrams both go on, as before', () async {
    await queued(request());
    await queued(request());
    await queued(request(id: 8));
    expect(overheard, hasLength(3));
  });

  test('one asked of this radio goes to its kind\'s handler, live too; my '
      'own heard back goes to no one', () async {
    live(request(of: 0xAABB), hops: 2);
    expect(asked.single.$2.live, isTrue);
    expect(asked.single.$2.hops, 2);
    live(request(asker: 0xAABB, id: 9));
    await queued(request(asker: 0xAABB, id: 10));
    expect(asked, hasLength(1));
    expect(overheard, isEmpty);
  });
}
