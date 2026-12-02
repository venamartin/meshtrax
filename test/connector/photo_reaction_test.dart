import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/helpers/reaction_helper.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:traxpix/traxpix.dart';

// A photo carries no send time: the sender files it when it goes, each
// receiver when its last packet comes, often a minute or more apart. Its
// reactions hash the payload instead, which every phone holds byte for byte.
void main() {
  final payload = photoPayload(
    Uint8List.fromList([for (var i = 0; i < 400; i++) (i * 31 + 7) & 0xFF]),
    const PhotoExtras(tag: 'Orcas'),
  );
  final photoHash = ReactionHelper.computePhotoHash(payload);

  ChannelMessage row({
    required String sender,
    required bool outgoing,
    required int filedMs,
    required String packetHash,
  }) => ChannelMessage(
    senderName: sender,
    text: '📷 Photo #de',
    timestamp: DateTime.fromMillisecondsSinceEpoch(filedMs),
    isOutgoing: outgoing,
    messageId: '${filedMs}_x_photode',
    packetHash: packetHash,
  );

  test('resending packets leaves the rebuilt payload, so the hash, alone', () {
    final set = buildImageChunks(
      payload: payload,
      metadata: const ImageStreamMetadata(
        rate: ImageCodecRatePoint.ft8,
        hasExtras: true,
      ),
      senderPrefix: 0xeced,
      imgId: 0xde,
    );
    final packets = ImagePackets(total: set.dataChunkCount);
    for (final (i, b) in set.blobs.indexed) {
      // Every packet as it goes the third time: retry byte bumped.
      final again = i.isEven ? photoPacketAgain(b, 3) : b;
      final header = parseImageChunkHeader(again)!;
      packets.add(header, Uint8List.sublistView(again, header.bodyOffset));
    }
    expect(ReactionHelper.computePhotoHash(packets.rebuild()!.data), photoHash);
  });

  test("a receiver's reaction lands on my photo 75 s off, under another name",
      () {
    // The 2026-12-01 #mtdebug case: the reactor filed the photo 75 s after
    // it went and, with no contact for my key, named me "Node eced".
    final mine = row(
      sender: 'GWQ∆🍓',
      outgoing: true,
      filedMs: 1796154307000,
      packetHash: 'photo:own:222:1796154307000:$photoHash',
    );
    final theirs = row(
      sender: 'Node eced',
      outgoing: false,
      filedMs: 1796154382000,
      packetHash: 'photo:eced:222:1796154382000:$photoHash',
    );
    final wire = MeshCoreConnector.channelReactionText(theirs, '🐳');
    expect(wire, '@[Node eced]🐳\n$photoHash');
    final info = ReactionHelper.parseIncomingReaction(wire)!;
    expect(MeshCoreConnector.channelReactionTargetIndex([mine], info), 0);
  });

  test('a photo filed before the hash was kept still reacts by text+time', () {
    final old = row(
      sender: 'Bob',
      outgoing: false,
      filedMs: 1796154382000,
      packetHash: 'photo:eced:222:1796154382000',
    );
    expect(ReactionHelper.photoHashOf(old.packetHash), isNull);
    final wire = MeshCoreConnector.channelReactionText(old, '👍');
    expect(
      wire,
      '@[Bob]👍\n'
      '${ReactionHelper.computeMeshCoreOneHash('📷 Photo #de', 1796154382)}',
    );
  });

  test('only photo rows have a photo hash', () {
    expect(ReactionHelper.photoHashOf(null), isNull);
    expect(ReactionHelper.photoHashOf('abcd1234'), isNull);
    expect(ReactionHelper.photoHashOf('photo-incomplete:eced:222:1:x'), isNull);
    expect(ReactionHelper.photoHashOf('photo:eced:222:1:$photoHash'), photoHash);
  });
}
