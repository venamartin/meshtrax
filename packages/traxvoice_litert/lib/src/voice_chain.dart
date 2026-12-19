import 'dart:typed_data';

import 'package:traxvoice/traxvoice.dart';
import 'package:traxvoice_rnnoise/traxvoice_rnnoise.dart';

import 'mimi_encoder.dart';

/// Samples of 48 kHz audio in one Mimi frame.
const int _frame48 = mimiFrameSamples * 2;

/// Speech one packet typically holds, in frames, by codebooks: the means of
/// the 400 h tables on speech through the chain
/// (`tool/mimi_entropy/RESULTS.md`): 7.4, 4.3 and 3.1 s. A recording counts
/// on it until its first packet is full.
const Map<int, int> voiceTypicalFramesPerPacket = {2: 92, 3: 54, 4: 39};

/// Where a recording is: the [speech] kept so far (pauses shortened), about
/// how much more its packets hold ([left]), the [packets] begun, and
/// whether they are [full], when the rest is dropped and it must stop.
typedef VoiceProgress = ({
  Duration speech,
  Duration left,
  int packets,
  bool full,
});

/// The sender's chain for one recording, as `pauses.py`'s `sender_chain`
/// and `encode.py` run it: 48 kHz 16-bit microphone samples in; RNNoise
/// (the noise [filter], when on); pauses found by RNNoise's speech
/// probability, removed at the ends and shortened inside ([VoiceTrimmer]);
/// halved to 24 kHz ([VoiceHalver]); Mimi's codes ([VoiceEncoder]); packet
/// bodies ([VoicePacker]), until [maxPackets] are full.
///
/// A note that won't fit at [codebooks] drops to fewer, down to 2, so more
/// fits: a frame's first codebooks are the same codes as a note coded with
/// fewer, so the same frames are packed at every level as they come, and
/// the note keeps the most codebooks that still hold all of it.
///
/// With the filter off, RNNoise still finds the pauses, and the original
/// audio goes on [rnnoiseDelay] samples late so it lines up with them.
///
/// It runs in the recording's worker ([VoiceRecording]); nothing in it waits.
/// The [denoiser] and [encoder] are the caller's to dispose.
class VoiceChain {
  VoiceChain({
    required this.denoiser,
    required this.encoder,
    required VoiceTables tables,
    required this.codebooks,
    required this.maxPackets,
    this.filter = true,
  }) : _packers = [
         for (var c = codebooks; c >= 2; c--)
           VoicePacker(codebooks: c, tables: tables, maxPackets: maxPackets),
       ];

  final RnnoiseDenoiser denoiser;
  final VoiceEncoder encoder;
  final int codebooks;
  final int maxPackets;
  final bool filter;

  /// One per level, from [codebooks] down to 2. One that isn't full has
  /// taken every frame.
  final List<VoicePacker> _packers;
  final _trimmer = VoiceTrimmer();
  final _halver = VoiceHalver();

  final _in = Float32List(rnnoiseFrame);
  final _out = Float32List(rnnoiseFrame);
  int _have = 0; // samples in _in
  int? _oddByte; // the first byte of a sample split between two chunks

  // the original audio, rnnoiseDelay samples late (filter off)
  final _late = Float32List(rnnoiseDelay);
  int _lateAt = 0;

  int _speech = 0; // 48 kHz samples kept
  bool _finished = false;

  bool get _full => _packers.every((p) => p.full);

  /// Adds 16-bit little-endian samples at 48 kHz, mono, as the microphone
  /// gives them. Once [VoiceProgress.full], the rest is dropped.
  VoiceProgress add(Uint8List pcm16) {
    if (_finished) throw StateError('recording already finished');
    var i = 0;
    if (_oddByte != null && pcm16.isNotEmpty) {
      _sample(_oddByte! | pcm16[0] << 8);
      _oddByte = null;
      i = 1;
    }
    for (; i + 1 < pcm16.length; i += 2) {
      _sample(pcm16[i] | pcm16[i + 1] << 8);
    }
    if (i < pcm16.length) _oddByte = pcm16[i];
    return progress;
  }

  void _sample(int u16) {
    if (_full) return;
    _in[_have++] = (u16 >= 0x8000 ? u16 - 0x10000 : u16) / 32768;
    if (_have == rnnoiseFrame) {
      _have = 0;
      _frame();
    }
  }

  void _frame() {
    final p = denoiser.processFrame(_in, _out);
    if (!filter) {
      for (var k = 0; k < rnnoiseFrame; k++) {
        _out[k] = _late[_lateAt];
        _late[_lateAt] = _in[k];
        _lateAt = (_lateAt + 1) % rnnoiseDelay;
      }
    }
    _code(_trimmer.add(_out, p));
  }

  void _code(Float32List kept48) {
    if (kept48.isEmpty) return;
    _speech += kept48.length;
    _pack(encoder.add(_halver.add(kept48)));
  }

  void _pack(List<List<int>> codes) {
    for (final frame in codes) {
      for (final p in _packers) {
        if (!p.full) p.add(frame.sublist(0, p.codebooks));
      }
      if (_full) return;
    }
  }

  /// The level the note is at: the most codebooks still holding all of it,
  /// or the fewest once every level is full.
  VoicePacker get _now =>
      _packers.firstWhere((p) => !p.full, orElse: () => _packers.last);

  /// Where the recording is; [VoiceProgress.left] is what the fewest
  /// codebooks still hold.
  VoiceProgress get progress {
    final frames = _speech / _frame48;
    final open = _packers.where((p) => !p.full);
    var leftFrames = 0.0;
    if (open.isNotEmpty) {
      final filled = open.last.filled;
      final perPacket = filled.packets > 0
          ? filled.frames / filled.packets
          : voiceTypicalFramesPerPacket[open.last.codebooks]!;
      leftFrames = perPacket * maxPackets - frames;
    }
    return (
      speech: voiceFrame * frames,
      left: leftFrames <= 0 ? Duration.zero : voiceFrame * leftFrames,
      packets: _now.packets,
      full: _full,
    );
  }

  /// Ends the recording: the audio still held goes through (a partial
  /// RNNoise frame is dropped, as is the quiet at the end), Mimi codes the
  /// rest, and the bodies of the note's packets come back, at the most
  /// codebooks that hold it all; none for a recording with no speech.
  List<Uint8List> finish() {
    if (_finished) throw StateError('recording already finished');
    _finished = true;
    if (!_full) {
      _code(_trimmer.finish());
      // no speech at all: nothing for Mimi, which would load for nothing
      if (_speech > 0) {
        _pack([...encoder.add(_halver.finish()), ...encoder.finish()]);
      }
    }
    return _now.finish();
  }
}
