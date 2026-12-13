import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:traxpix_litert/traxpix_litert.dart'
    show LiteRtApi, LiteRtEnvironment;
import 'package:traxvoice/traxvoice.dart';

import 'mimi_decoder.dart';
import 'mimi_encoder.dart' show mimiFrameSamples;
import 'mimi_turn.dart';
import 'voice_model_files.dart';

/// The table ids this build can read: none (uncoded) and the 400 h tables.
bool voiceTablesKnown(int tableId) =>
    tableId == voiceUncoded || tableId == voiceTablesV1;

/// Whether this build can play the note in [bodies]: every packet that came
/// names tables it has. A note from a newer MeshTrax may not.
bool voiceNotePlayable(Iterable<Uint8List?> bodies) => bodies.every((b) {
  if (b == null) return true;
  try {
    return b.length >= voiceHeadBytes &&
        voiceTablesKnown(VoiceMeta.read(b[0]).tableId);
  } on FormatException {
    return false;
  }
});

/// The note in [bodies] (a lost packet null) as 24 kHz audio, -1..1, made
/// in a worker isolate that loads Mimi's decoder, the quantizer and the
/// tables, and frees them before it returns: nothing stays loaded. It waits
/// for Mimi's turn ([MimiTurn]). Every packet decodes on its own, so a note
/// missing packets plays what came, with silence as long as an average
/// packet where each lost one was.
/// Throws [FormatException] for a packet this build can't read
/// ([voiceNotePlayable]).
Future<Float32List> decodeVoiceNote(
  String dir,
  List<Uint8List?> bodies, {
  int threads = 4,
  String? libraryPath,
}) async {
  // never beside a recording's encoder, nor another decoder
  final giveBack = await MimiTurn.take();
  try {
    return await Isolate.run(
      () => _decode(dir, bodies, threads, libraryPath),
      debugName: 'voice-decoding',
    );
  } finally {
    giveBack();
  }
}

Float32List _decode(
  String dir,
  List<Uint8List?> bodies,
  int threads,
  String? libraryPath,
) {
  Uint8List read(String name) => File('$dir/$name').readAsBytesSync();
  if (!voiceNotePlayable(bodies)) {
    throw const FormatException('a voice packet this build can\'t read');
  }
  final needsTables = bodies.any(
    (b) => b != null && VoiceMeta.read(b[0]).tableId != voiceUncoded,
  );
  final tables = needsTables
      ? VoiceTables.parse(read(kVoiceTablesV1File))
      : null;
  // runs of packets that came, each decoded as one; a lost packet between
  final runs = <List<List<int>>>[];
  var lost = 0;
  var heard = 0;
  var frames = 0;
  List<List<int>>? run;
  for (final body in bodies) {
    if (body == null) {
      lost++;
      run = null;
      continue;
    }
    final codes = readVoiceBody(body, tables: tables);
    heard++;
    frames += codes.length;
    if (run == null) runs.add(run = []);
    run.addAll(codes);
  }
  if (frames == 0) return Float32List(0);
  final gapFrames = (frames / heard).round();
  final out = Float32List((frames + lost * gapFrames) * mimiFrameSamples);
  final env = LiteRtEnvironment.create(LiteRtApi.open(libraryPath));
  MimiDecoder? decoder;
  try {
    decoder = MimiDecoder.load(
      env,
      dir,
      quantizer: VoiceQuantizer.parse(read(kMimiQuantizerFile)),
      threads: threads,
    );
    var at = 0;
    var r = 0;
    var inRun = false;
    for (final body in bodies) {
      if (body == null) {
        at += gapFrames * mimiFrameSamples; // silence
        inRun = false;
      } else if (!inRun) {
        inRun = true;
        final audio = decoder.decode(runs[r++]);
        out.setRange(at, at + audio.length, audio);
        at += audio.length;
      }
    }
    return out;
  } finally {
    decoder?.dispose();
    env.dispose();
  }
}
