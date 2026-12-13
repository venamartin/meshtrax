import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:traxpix_litert/traxpix_litert.dart'
    show LiteRtApi, LiteRtEnvironment;
import 'package:traxvoice/traxvoice.dart';
import 'package:traxvoice_rnnoise/traxvoice_rnnoise.dart';

import 'mimi_encoder.dart';
import 'voice_chain.dart';
import 'voice_model_files.dart';

typedef _Boot = ({
  SendPort reply,
  String dir,
  int codebooks,
  int maxPackets,
  bool filter,
  int threads,
  String? libraryPath,
});

/// One voice note being recorded, its chain ([VoiceChain]) in a worker
/// isolate of its own, so the UI and the radio's notifications never wait
/// for RNNoise or Mimi. The worker loads RNNoise's weights, Mimi's quantizer
/// and the tables when the recording starts, Mimi's encoder only while a
/// window runs, and frees everything before it exits: when the recording is
/// [finish]ed or [cancel]led, or fails. Nothing stays loaded between notes.
class VoiceRecording {
  VoiceRecording._(this._toWorker, this._fromWorker);

  final SendPort _toWorker;
  final ReceivePort _fromWorker;
  final _progress = StreamController<VoiceProgress>.broadcast();
  final _done = Completer<List<Uint8List>>();

  /// Starts the worker with the voice files in [dir] (`kVoiceModelFiles`).
  /// [maxPackets]: data packets the note may take; [filter]: RNNoise's
  /// noise filter on. Throws when the files can't be loaded.
  static Future<VoiceRecording> start({
    required String dir,
    required int codebooks,
    required int maxPackets,
    bool filter = true,
    int threads = 4,
    String? libraryPath,
  }) async {
    final from = ReceivePort();
    final ready = Completer<SendPort>();
    VoiceRecording? recording;
    void failed(Object error) {
      if (!ready.isCompleted) ready.completeError(error);
      recording?._end(error: error);
    }

    from.listen((message) {
      // onError gives [error, stack], onExit null
      if (message is! Map) {
        failed(
          StateError(
            message is List && message.isNotEmpty
                ? 'voice recording failed: ${message.first}'
                : 'voice recording stopped',
          ),
        );
        return;
      }
      switch (message['type']) {
        case 'ready':
          ready.complete(message['port'] as SendPort);
        case 'progress':
          recording?._progress.add((
            speech: Duration(microseconds: message['speech'] as int),
            left: Duration(microseconds: message['left'] as int),
            packets: message['packets'] as int,
            full: message['full'] as bool,
          ));
        case 'done':
          recording?._end(
            bodies: (message['bodies'] as List).cast<Uint8List>(),
          );
        case 'error':
          failed(StateError('voice recording failed: ${message['error']}'));
      }
    });
    final Isolate worker;
    try {
      worker = await Isolate.spawn<_Boot>(
        _main,
        (
          reply: from.sendPort,
          dir: dir,
          codebooks: codebooks,
          maxPackets: maxPackets,
          filter: filter,
          threads: threads,
          libraryPath: libraryPath,
        ),
        onExit: from.sendPort,
        onError: from.sendPort,
        debugName: 'voice-recording',
      );
    } catch (_) {
      from.close();
      rethrow;
    }
    try {
      return recording = VoiceRecording._(await ready.future, from);
    } catch (_) {
      worker.kill(priority: Isolate.immediate);
      from.close();
      rethrow;
    }
  }

  /// Where the recording is: once at the start, then after each chunk the
  /// worker took.
  Stream<VoiceProgress> get progress => _progress.stream;

  /// Adds 16-bit little-endian mono samples at 48 kHz, as the microphone
  /// gives them.
  void add(Uint8List pcm16) {
    if (_done.isCompleted) return;
    _toWorker.send(TransferableTypedData.fromList([pcm16]));
  }

  /// Ends the recording: the rest is coded, and the note's packet bodies
  /// come back (none when no speech was heard). The worker then exits.
  Future<List<Uint8List>> finish() {
    if (!_done.isCompleted) _toWorker.send('finish');
    return _done.future;
  }

  /// Drops the recording: the worker frees what it holds and exits.
  void cancel() {
    if (_done.isCompleted) return;
    _toWorker.send('cancel');
    _end(error: StateError('voice recording cancelled'));
  }

  void _end({List<Uint8List>? bodies, Object? error}) {
    if (_done.isCompleted) return;
    if (bodies != null) {
      _done.complete(bodies);
    } else {
      _done.completeError(error!);
      // nobody may be waiting for it
      unawaited(_done.future.then((_) {}, onError: (_) {}));
    }
    unawaited(_progress.close());
    // the worker exits by itself, its native memory freed: killing it could
    // stop it between loading the encoder and freeing it
    _fromWorker.close();
  }
}

void _main(_Boot boot) {
  LiteRtEnvironment? env;
  RnnoiseWeights? weights;
  RnnoiseDenoiser? denoiser;
  MimiEncoder? encoder;
  final port = ReceivePort();
  void free() {
    port.close();
    encoder?.dispose();
    denoiser?.dispose();
    weights?.dispose();
    env?.dispose();
  }

  late final VoiceChain chain;
  try {
    Uint8List read(String name) => File('${boot.dir}/$name').readAsBytesSync();
    final quantizer = VoiceQuantizer.parse(read(kMimiQuantizerFile));
    final tables = VoiceTables.parse(read(kVoiceTablesV1File));
    weights = RnnoiseWeights.fromBytes(read(kRnnoiseWeightsFile));
    denoiser = RnnoiseDenoiser(weights);
    env = LiteRtEnvironment.create(LiteRtApi.open(boot.libraryPath));
    encoder = MimiEncoder.open(
      env,
      boot.dir,
      quantizer: quantizer,
      codebooks: boot.codebooks,
      threads: boot.threads,
    );
    chain = VoiceChain(
      denoiser: denoiser,
      encoder: encoder,
      tables: tables,
      codebooks: boot.codebooks,
      maxPackets: boot.maxPackets,
      filter: boot.filter,
    );
  } on Object catch (e) {
    free();
    Isolate.exit(boot.reply, {'type': 'error', 'error': '$e'});
  }
  void say(VoiceProgress p) => boot.reply.send({
    'type': 'progress',
    'speech': p.speech.inMicroseconds,
    'left': p.left.inMicroseconds,
    'packets': p.packets,
    'full': p.full,
  });
  boot.reply.send({'type': 'ready', 'port': port.sendPort});
  say(chain.progress);
  port.listen((message) {
    try {
      if (message is TransferableTypedData) {
        say(chain.add(message.materialize().asUint8List()));
      } else if (message == 'finish') {
        final bodies = chain.finish();
        free();
        Isolate.exit(boot.reply, {'type': 'done', 'bodies': bodies});
      } else if (message == 'cancel') {
        free();
        Isolate.exit();
      }
    } on Object catch (e) {
      free();
      Isolate.exit(boot.reply, {'type': 'error', 'error': '$e'});
    }
  });
}
