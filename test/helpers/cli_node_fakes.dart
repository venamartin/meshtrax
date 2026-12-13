import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/path_selection.dart';

/// A repeater or room server answering CLI commands as MeshCore's firmware
/// does: `> value` for a get, `<version> (Build: <date>)` for ver, as CLI
/// data with the command's "XX|" token reflected first, 300 ms after it
/// went out. A command with no answer listed gets none, and times out.
/// [onSent] sees each command, and its token, as it goes out.
class FakeCliNode extends MeshCoreConnector {
  FakeCliNode(this.key, this.answers);

  final Uint8List key;
  final Map<String, String> answers;
  final frames = StreamController<Uint8List>.broadcast();
  final sent = <String>[];
  void Function(String command, String token)? onSent;

  @override
  bool get isConnected => true;

  @override
  Stream<Uint8List> get receivedFrames => frames.stream;

  @override
  List<PathSelection> planRequestAttempts(
    Contact contact,
    int attempts, {
    bool floodOnly = false,
  }) => List.filled(attempts, const PathSelection.flood(1));

  // Three tries wait 3 s, 3 s, then 8 s; five wait 3, 3, 3, 4, then 8 s
  // (TimeoutHelper.attemptMs).
  @override
  int calculateRoundTripTimeout({
    required int pathLength,
    int messageBytes = 100,
    Contact? contact,
  }) => 1000;

  @override
  Future<void> sendOnRoute(
    Contact contact,
    PathSelection selection,
    Future<void> Function() send,
  ) => send();

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    if (data[0] != cmdSendTxtMsg || data[1] != txtTypeCliData) return;
    var text = utf8.decode(data.sublist(13));
    if (text.endsWith('\u0000')) text = text.substring(0, text.length - 1);
    final token = text.substring(0, 3);
    final command = text.substring(3);
    sent.add(command);
    onSent?.call(command, token);
    final answer = answers[command];
    if (answer == null) return;
    Timer(const Duration(milliseconds: 300), () => deliver('$token$answer'));
  }

  /// A text from the node, as the companion hands it on: CLI data, or with
  /// [txtType] signed plain text, which carries its author's key prefix.
  void deliver(String text, {int txtType = txtTypeCliData}) {
    frames.add(
      Uint8List.fromList([
        respCodeContactMsgRecvV3,
        0,
        0,
        0,
        ...key.sublist(0, 6),
        0xFF,
        txtType,
        0,
        0,
        0,
        0,
        if (txtType == txtTypeSigned) ...[0xAB, 0xCD, 0xEF, 0x01],
        ...utf8.encode(text),
        0,
      ]),
    );
  }

  /// A room's post, pushed to everyone logged in.
  void post(String text) => deliver(text, txtType: txtTypeSigned);
}
