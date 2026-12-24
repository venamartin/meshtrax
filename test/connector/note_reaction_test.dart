import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/helpers/reaction_helper.dart';
import 'package:meshtrax/models/channel_message.dart';

// A voice note or a Trex carries no send time, as a photo: the sender files
// it when it goes, each receiver when its last packet comes. Its reactions
// hash who sent it and its id instead, which every phone holds, also for
// one that didn't all arrive.
void main() {
  const prefix = 0xeced;
  const id = 0xa3;
  final voiceHash = ReactionHelper.computeTransferHash('voice', prefix, id);
  // When I filed it, when it came whole on the other phone, and when what
  // came of it was filed there incomplete.
  final sentMs = DateTime.now().millisecondsSinceEpoch - 180000;
  final cameMs = sentMs + 40000;
  final lateMs = sentMs + 130000;

  ChannelMessage row({
    required String sender,
    required bool outgoing,
    required int filedMs,
    required String packetHash,
    String text = '🎙 0:02 a3',
  }) => ChannelMessage(
    senderName: sender,
    text: text,
    timestamp: DateTime.fromMillisecondsSinceEpoch(filedMs),
    isOutgoing: outgoing,
    messageId: '${filedMs}_x_voice$id',
    packetHash: packetHash,
  );

  ChannelMessage mine({String kind = 'voice', String? hash}) => row(
    sender: 'GWQ∆🍓',
    outgoing: true,
    filedMs: sentMs,
    packetHash: '$kind:own:$id:$sentMs:${hash ?? voiceHash}',
  );

  test("a receiver's reaction lands on my voice note filed 40 s earlier", () {
    final theirs = row(
      sender: 'GWQ∆🍓',
      outgoing: false,
      filedMs: cameMs,
      packetHash: 'voice:$prefix:$id:$cameMs',
    );
    final wire = MeshCoreConnector.channelReactionText(theirs, '🍻');
    expect(wire, '@[GWQ∆🍓]🍻\n$voiceHash');
    final info = ReactionHelper.parseIncomingReaction(wire)!;
    expect(MeshCoreConnector.channelReactionTargetIndex([mine()], info), 0);
  });

  test("my reaction lands on the receiver's copy, and on theirs to mine", () {
    final theirs = row(
      sender: 'Node eced',
      outgoing: false,
      filedMs: cameMs,
      packetHash: 'voice:$prefix:$id:$cameMs',
    );
    final wire = MeshCoreConnector.channelReactionText(mine(), '👍');
    final info = ReactionHelper.parseIncomingReaction(wire)!;
    expect(MeshCoreConnector.channelReactionTargetIndex([theirs], info), 0);
  });

  test('a note that did not all arrive is reacted to as the whole one', () {
    // Its text has only the length that came.
    final partial = row(
      sender: 'GWQ∆🍓',
      outgoing: false,
      filedMs: lateMs,
      packetHash: 'voice:incomplete:$prefix:$id:$lateMs',
      text: '🎙 0:01 a3',
    );
    final wire = MeshCoreConnector.channelReactionText(partial, '👍');
    expect(wire, '@[GWQ∆🍓]👍\n$voiceHash');
    final info = ReactionHelper.parseIncomingReaction(wire)!;
    expect(MeshCoreConnector.channelReactionTargetIndex([mine()], info), 0);
  });

  test("a receiver's reaction lands on my Trex", () {
    final trexHash = ReactionHelper.computeTransferHash('trex', prefix, id);
    expect(trexHash, isNot(voiceHash));
    final theirs = row(
      sender: 'GWQ∆🍓',
      outgoing: false,
      filedMs: cameMs,
      packetHash: 'trex:$prefix:$id:$cameMs',
      text: '🧭 Rubicon a3',
    );
    final wire = MeshCoreConnector.channelReactionText(theirs, '🔥');
    expect(wire, '@[GWQ∆🍓]🔥\n$trexHash');
    final info = ReactionHelper.parseIncomingReaction(wire)!;
    expect(
      MeshCoreConnector.channelReactionTargetIndex([
        mine(kind: 'trex', hash: trexHash),
      ], info),
      0,
    );
  });

  test('a note of mine filed before the hash was kept reacts by text+time', () {
    final old = row(
      sender: 'GWQ∆🍓',
      outgoing: true,
      filedMs: sentMs,
      packetHash: 'voice:own:$id:$sentMs',
    );
    expect(ReactionHelper.fixedHashOf(old.packetHash), isNull);
    expect(
      MeshCoreConnector.channelReactionText(old, '👍'),
      '@[GWQ∆🍓]👍\n'
      '${ReactionHelper.computeMeshCoreOneHash('🎙 0:02 a3', sentMs ~/ 1000)}',
    );
  });

  // The id comes round again after 256 transfers: an old note with the same
  // sender and id is another one.
  group('a note filed longer ago than the reaction window', () {
    final oldMs = sentMs - const Duration(days: 5).inMilliseconds;
    final old = row(
      sender: 'GWQ∆🍓',
      outgoing: false,
      filedMs: oldMs,
      packetHash: 'voice:$prefix:$id:$oldMs',
    );
    final recent = row(
      sender: 'GWQ∆🍓',
      outgoing: false,
      filedMs: cameMs,
      packetHash: 'voice:$prefix:$id:$cameMs',
    );
    final info = ReactionHelper.parseIncomingReaction(
      '@[GWQ∆🍓]🍻\n$voiceHash',
    )!;

    test('is not taken for a reaction that comes now', () {
      expect(MeshCoreConnector.channelReactionTargetIndex([old], info), -1);
    });

    test('is passed over for the recent one, whichever comes first', () {
      expect(
        MeshCoreConnector.channelReactionTargetIndex([old, recent], info),
        1,
      );
      expect(
        MeshCoreConnector.channelReactionTargetIndex([recent, old], info),
        0,
      );
    });

    test('was its reaction\'s target while the reaction was new', () {
      expect(
        MeshCoreConnector.channelReactionTargetIndex(
          [old],
          info,
          at: DateTime.fromMillisecondsSinceEpoch(oldMs + 3600000),
        ),
        0,
      );
    });

    test('is not taken for a reaction parked long before it either', () {
      expect(
        MeshCoreConnector.channelReactionTargetIndex(
          [recent],
          info,
          at: DateTime.fromMillisecondsSinceEpoch(oldMs),
        ),
        -1,
      );
    });

    test('is still the one I tapped: my own reaction is not held to the '
        'window', () {
      expect(
        MeshCoreConnector.channelReactionTargetIndex([old], info, anyAge: true),
        0,
      );
    });

    test('a photo that old is still its reaction\'s target', () {
      final photo = row(
        sender: 'GWQ∆🍓',
        outgoing: false,
        filedMs: oldMs,
        packetHash: 'photo:eced:222:$oldMs:abcdefgh',
        text: '📷 Photo #de',
      );
      final toPhoto = ReactionHelper.parseIncomingReaction(
        '@[GWQ∆🍓]🐳\nabcdefgh',
      )!;
      expect(MeshCoreConnector.channelReactionTargetIndex([photo], toPhoto), 0);
    });
  });

  test('only photos, voice notes and Trex have a fixed hash', () {
    expect(ReactionHelper.fixedHashOf(null), isNull);
    expect(ReactionHelper.fixedHashOf('abcd1234'), isNull);
    expect(ReactionHelper.fixedHashOf('photo-incomplete:eced:222:1:x'), isNull);
    expect(ReactionHelper.fixedHashOf('photo:eced:222:1:abcdefgh'), 'abcdefgh');
    expect(ReactionHelper.fixedHashOf('voice:own:163:1:$voiceHash'), voiceHash);
    expect(ReactionHelper.fixedHashOf('voice:$prefix:$id:1'), voiceHash);
    expect(
      ReactionHelper.fixedHashOf('voice:incomplete:$prefix:$id:1'),
      voiceHash,
    );
    expect(ReactionHelper.fixedHashOf('voice:nonsense:$id:1'), isNull);
  });
}
