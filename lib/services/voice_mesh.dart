import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:traxdtp/traxdtp.dart';
import 'package:traxvoice/traxvoice.dart';

import '../connector/meshcore_connector.dart';
import '../models/channel.dart';
import '../models/channel_message.dart';
import '../models/channel_request.dart';
import 'dtp_chat.dart';
import 'photo_mesh.dart' show PhotoMesh;
import 'photo_rules.dart' show photoRulesApply;

/// Voice notes over the radio (docs/technical/voice-plan.md): a note goes as
/// MeshTrax packets of kind 6 on a channel and comes in as a chat row whose
/// card plays it. traxvoice makes the packets' bodies and reads them, and
/// [DtpChat] takes the packets to and from the chat, as it does a Trex's:
/// paced and checked as a photo's, one lost packet rebuilt from the repair
/// packet, the rest asked for under the same rules ([PhotoMesh.rules]), and
/// what is still coming in or can still be asked for kept across a restart.
class VoiceMesh {
  VoiceMesh(
    this.connector, {
    VoiceStore? notes,
    DtpRules Function()? rules,
    Duration lostFor = const Duration(hours: 1),
  }) : notes = notes ?? VoiceStore() {
    _chat = DtpChat(
      connector,
      layout: voiceLayout,
      requestKind: ChannelRequestKind.voicePackets,
      name: 'voice',
      tag: 'Voice',
      keptFile: 'voice_packets.json',
      sending: sending,
      receiving: receiving,
      file: (bodies, id, _) =>
          (text: _text(voiceLength(bodies), id), read: true),
      keep: this.notes.save,
      forget: this.notes.delete,
      rules: rules,
      lostFor: lostFor,
    );
  }

  final MeshCoreConnector connector;
  final VoiceStore notes;
  late final DtpChat _chat;

  /// The data packets a note may take on a radio on [freqKhz], the repair
  /// packet not counted: 5 on a MeshCore preset's frequency, where the air
  /// is shared ([photoRulesApply]); 15 off-grid and in TRAX mode.
  static int maxPackets(int? freqKhz) => photoRulesApply(freqKhz) ? 5 : 15;

  /// The notes being sent, by chat row.
  static final sending = ValueNotifier<Map<String, DtpSendState>>({});

  /// The notes coming in, for the strip in their chat.
  static final receiving = ValueNotifier<List<DtpChatIncoming>>(const []);

  void start() => _chat.start();

  void dispose() => _chat.dispose();

  /// Whether the radio can carry a note ([DtpChat.radioSupported]).
  bool get radioSupported => _chat.radioSupported;

  /// What was kept across the last restart has been read.
  @visibleForTesting
  Future<void> get loaded => _chat.loaded;

  /// Every few seconds ([DtpChat.sweep]).
  @visibleForTesting
  Future<void> sweep() => _chat.sweep();

  /// Whether a chat row is a voice note's: its packet hash says so.
  static bool isVoiceMessage(ChannelMessage m) =>
      m.packetHash?.startsWith('voice:') ?? false;

  /// Sends the note in [bodies] on [channel]: files it in the chat at once,
  /// then sends its packets one at a time, as a photo's go. Returns the chat
  /// row, or null when no radio is connected, or its firmware is too old to
  /// carry one.
  Future<String?> send(Channel channel, List<Uint8List> bodies) =>
      _chat.send(channel, bodies, text: (id) => _text(voiceLength(bodies), id));

  /// Whether my note [messageId], not sent, can go again.
  bool canSendAgain(String messageId) => _chat.canSendAgain(messageId);

  /// Sends my note [messageId] again after it failed ([DtpChat.sendAgain]).
  Future<void> sendAgain(String messageId) => _chat.sendAgain(messageId);

  /// Asks the sender of [incoming] for the packets known lost.
  Future<bool> askForRest(DtpChatIncoming incoming) =>
      _chat.askForRest(incoming);

  /// Puts away a note that didn't all arrive: it leaves its strip. Its
  /// packets stay kept, and it is still filed if the rest comes.
  void dismiss(DtpChatIncoming incoming) => _chat.dismiss(incoming);

  /// The packets of [incoming] that came so far, in order, a lost one null:
  /// every packet plays on its own, so a note that didn't all arrive plays
  /// what came.
  List<Uint8List?> heard(DtpChatIncoming incoming) {
    final held = _chat.held(incoming.key);
    return [for (var i = 0; i < incoming.total; i++) held[i]];
  }

  /// The row's text, for the chat list and notifications: the note's length
  /// and its id, which keeps two of the same length apart (same-text rows
  /// within five minutes are merged). As a photo's, it has no "#" before it,
  /// which the chat would draw as a hashtag channel.
  static String _text(Duration length, int id) =>
      '🎙 ${clock(length)} ${PhotoMesh.idText(id)}';

  /// [length] as a note's length is shown: 0:37, 1:52.
  static String clock(Duration length) {
    final s = (length.inMilliseconds / 1000).round();
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }
}

/// The packet bodies of every voice note in the chats, by chat row: a note
/// is decoded again each time it plays, never kept as audio. A lost packet
/// is kept as nothing, so a note that didn't all arrive still plays what
/// came. Files in the app's support folder.
class VoiceStore {
  VoiceStore({Future<Directory> Function()? folder})
    : _folder = folder ?? (() async => getApplicationSupportDirectory());

  final Future<Directory> Function() _folder;

  Future<File> _file(String id) async {
    final dir = Directory('${(await _folder()).path}/voice_notes');
    await dir.create(recursive: true);
    return File('${dir.path}/${id.replaceAll(RegExp(r'[^A-Za-z0-9_]'), '_')}');
  }

  /// Keeps the [bodies] of the note of chat row [id], a lost one null.
  Future<void> save(String id, List<Uint8List?> bodies) async {
    final b = BytesBuilder();
    for (final body in bodies) {
      b
        ..addByte(body?.length ?? 0)
        ..add(body ?? const []);
    }
    await (await _file(id)).writeAsBytes(b.toBytes(), flush: true);
  }

  Future<void> delete(String id) async {
    final f = await _file(id);
    if (await f.exists()) await f.delete();
  }

  /// The bodies of the note of chat row [id], a lost one null; null when it
  /// isn't here.
  Future<List<Uint8List?>?> load(String id) async {
    final Uint8List bytes;
    try {
      bytes = await (await _file(id)).readAsBytes();
    } on FileSystemException {
      return null; // not here, or deleted meanwhile
    }
    final bodies = <Uint8List?>[];
    for (var o = 0; o < bytes.length;) {
      final n = bytes[o++];
      if (o + n > bytes.length) break;
      bodies.add(n == 0 ? null : Uint8List.sublistView(bytes, o, o + n));
      o += n;
    }
    return bodies;
  }
}
