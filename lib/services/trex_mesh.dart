import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:traxdtp/traxdtp.dart';
import 'package:traxtrex/traxtrex.dart';

import '../connector/meshcore_connector.dart';
import '../models/channel.dart';
import '../models/channel_message.dart';
import '../models/channel_request.dart';
import '../models/trex.dart';
import '../utils/app_logger.dart';
import 'dtp_chat.dart';
import 'photo_mesh.dart' show PhotoMesh;

/// Trex over the radio (docs/technical/trex-plan.md, R5): a Trex goes as
/// MeshTrax packets of kind 5 on a channel and comes in as a chat row whose
/// card can save it. traxtrex makes the packets' bodies and reads them, and
/// [DtpChat] takes the packets to and from the chat, as it does a voice
/// note's: paced and checked as a photo's, one lost packet rebuilt from the
/// repair packet, the rest asked for under the same rules
/// ([PhotoMesh.rules]), and what is still coming in or can still be asked
/// for kept across a restart.
class TrexMesh {
  /// A Trex can go on a private or a hashtag channel, never Public. On a
  /// hashtag channel the sender is warned first: anyone can join it.
  static bool canShareOn(Channel channel) =>
      !channel.isEmpty && !channel.isPublicChannel;

  TrexMesh(
    this.connector, {
    TrexShareStore? shares,
    DtpRules Function()? rules,
    Duration lostFor = const Duration(hours: 1),
  }) : shares = shares ?? TrexShareStore() {
    _chat = DtpChat(
      connector,
      layout: trexLayout,
      requestKind: ChannelRequestKind.trexParts,
      name: 'trex',
      tag: 'Trex',
      keptFile: 'trex_packets.json',
      sending: sending,
      receiving: receiving,
      file: (bodies, id, sender) {
        final share = readTrexBodies(bodies);
        if (share == null) {
          appLogger.warn('a Trex from $sender could not be read', tag: 'Trex');
        }
        return (text: _text(share?.name ?? '', id), read: share != null);
      },
      keep: this.shares.save,
      forget: this.shares.delete,
      rules: rules,
      lostFor: lostFor,
    );
  }

  final MeshCoreConnector connector;
  final TrexShareStore shares;
  late final DtpChat _chat;

  /// The Trex being sent, by chat row.
  static final sending = ValueNotifier<Map<String, DtpSendState>>({});

  /// The Trex coming in, for the strip in their chat.
  static final receiving = ValueNotifier<List<DtpChatIncoming>>(const []);

  void start() => _chat.start();

  void dispose() => _chat.dispose();

  /// Whether the radio can carry a Trex ([DtpChat.radioSupported]).
  bool get radioSupported => _chat.radioSupported;

  /// What was kept across the last restart has been read.
  @visibleForTesting
  Future<void> get loaded => _chat.loaded;

  /// Every few seconds ([DtpChat.sweep]).
  @visibleForTesting
  Future<void> sweep() => _chat.sweep();

  /// Whether a chat row is a Trex's: its packet hash says so.
  static bool isTrexMessage(ChannelMessage m) =>
      m.packetHash?.startsWith('trex:') ?? false;

  /// [t] as a share would send it: the bodies of its packets.
  static TrexBodies bodiesFor(Trex t) => trexBodies(
    name: t.name,
    line: t.line,
    waypoints: [
      for (final w in t.waypoints)
        TrexEditWaypoint(w.position, name: w.name, symbol: w.symbol),
    ],
  );

  /// Sends [t] on [channel]: files it in the chat at once, then sends its
  /// packets one at a time, as a photo's go. Returns the chat row, or null
  /// when no radio is connected, or its firmware is too old to carry one.
  Future<String?> send(Channel channel, Trex t) {
    final bodies = bodiesFor(t).bodies;
    return _chat.send(
      channel,
      bodies,
      text: (id) => _text(t.name, id),
      save: (messageId) => shares.save(messageId, bodies, from: t.id),
    );
  }

  /// Whether my Trex [messageId], not sent, can go again.
  bool canSendAgain(String messageId) => _chat.canSendAgain(messageId);

  /// Sends my Trex [messageId] again after it failed ([DtpChat.sendAgain]).
  Future<void> sendAgain(String messageId) => _chat.sendAgain(messageId);

  /// Asks the sender of [incoming] for the parts known lost.
  Future<bool> askForRest(DtpChatIncoming incoming) =>
      _chat.askForRest(incoming);

  /// Puts away a Trex that didn't all arrive: it leaves its strip. Its
  /// parts stay kept, and it is still filed if the rest comes.
  void dismiss(DtpChatIncoming incoming) => _chat.dismiss(incoming);

  /// The row's text, for the chat list and notifications; the share's id
  /// keeps two of the same name apart (same-text rows within five minutes
  /// are merged). As a photo's, it has no "#" before it, which the chat
  /// would draw as a hashtag channel.
  static String _text(String name, int shareId) => name.isEmpty
      ? '🗺 TREX ${PhotoMesh.idText(shareId)}'
      : '🗺 TREX: $name ${PhotoMesh.idText(shareId)}';
}

/// The bodies of the packets of every Trex shared in chats, by chat row:
/// enough to show its card and save it, and for a row of mine the Trex it
/// was made from. Files in the app's support folder.
class TrexShareStore {
  TrexShareStore({Future<Directory> Function()? folder})
    : _folder = folder ?? (() async => getApplicationSupportDirectory());

  final Future<Directory> Function() _folder;
  final _cache = <String, TrexShare?>{};
  final _sentFrom = <String, String?>{};

  Future<File> _file(String id) async {
    final dir = Directory('${(await _folder()).path}/trex_shares');
    await dir.create(recursive: true);
    return File('${dir.path}/${id.replaceAll(RegExp(r'[^A-Za-z0-9_]'), '_')}');
  }

  /// [from]: the Trex of mine that the row sends. What goes over the radio
  /// is a thinned line, so it can't be matched to that Trex afterwards.
  Future<void> save(String id, List<Uint8List> bodies, {String? from}) async {
    final b = BytesBuilder();
    for (final body in bodies) {
      b
        ..addByte(body.length)
        ..add(body);
    }
    final f = await _file(id);
    await f.writeAsBytes(b.toBytes(), flush: true);
    if (from != null) await _from(f).writeAsString(from, flush: true);
    _cache.remove(id);
    _sentFrom[id] = from;
  }

  Future<void> delete(String id) async {
    final f = await _file(id);
    for (final file in [f, _from(f)]) {
      if (await file.exists()) await file.delete();
    }
    _cache.remove(id);
    _sentFrom.remove(id);
  }

  File _from(File share) => File('${share.path}.from');

  /// The id of the Trex of mine that the chat row [id] sent; null for one
  /// that came in.
  Future<String?> sentFrom(String id) async {
    if (_sentFrom.containsKey(id)) return _sentFrom[id];
    final f = _from(await _file(id));
    return _sentFrom[id] = await f.exists() ? await f.readAsString() : null;
  }

  /// The Trex of the chat row [id]; null when it isn't here, or can't be
  /// read.
  Future<TrexShare?> load(String id) async {
    if (_cache.containsKey(id)) return _cache[id];
    final f = await _file(id);
    TrexShare? share;
    if (await f.exists()) {
      final bytes = await f.readAsBytes();
      final bodies = <Uint8List>[];
      for (var o = 0; o < bytes.length;) {
        final n = bytes[o++];
        if (o + n > bytes.length) break;
        bodies.add(Uint8List.sublistView(bytes, o, o + n));
        o += n;
      }
      share = readTrexBodies(bodies);
    }
    return _cache[id] = share;
  }
}
