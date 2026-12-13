import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:traxdtp/traxdtp.dart';
import 'package:traxvoice/traxvoice.dart';

import '../connector/meshcore_connector.dart';
import '../models/channel.dart';
import '../models/channel_message.dart';
import '../models/channel_request.dart';
import 'body_files.dart';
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
/// A note that didn't all arrive in its time is filed with the packets that
/// came, which play; the rest can be asked for from its row, and fills it
/// in.
class VoiceMesh {
  VoiceMesh(this.connector, {VoiceStore? notes, DtpRules Function()? rules})
    : notes = notes ?? VoiceStore() {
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
      // one that didn't all arrive leaves its strip for its row in the chat
      lostFor: Duration.zero,
      incomplete: (
        keep: this.notes.save,
        has: (id) async => await this.notes.load(id) != null,
        text: (bodies, id) => _text(voiceLength(bodies), id),
      ),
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

  /// What came of the note filed incomplete as chat row [messageId], while
  /// the rest can still be asked for ([DtpChat.incomingOf]).
  DtpChatIncoming? incompleteOf(String messageId) =>
      _chat.incomingOf(messageId);

  /// Something about the notes coming in changed, for a row filed
  /// incomplete.
  Listenable get changed => _chat.changed;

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
/// came. [saved] says which row's note was kept last, so its card can read
/// it again when the rest came.
class VoiceStore {
  VoiceStore({Future<Directory> Function()? folder})
    : _files = BodyFiles('voice_notes', folder: folder);

  final BodyFiles _files;

  /// The chat row whose note was kept last.
  final saved = ValueNotifier<String?>(null);

  /// Keeps the [bodies] of the note of chat row [id], a lost one null.
  Future<void> save(String id, List<Uint8List?> bodies) async {
    await _files.write(id, bodies);
    saved.value = null;
    saved.value = id;
  }

  Future<void> delete(String id) => _files.delete(id);

  /// The bodies of the note of chat row [id], a lost one null; null when it
  /// isn't here.
  Future<List<Uint8List?>?> load(String id) => _files.read(id);
}
