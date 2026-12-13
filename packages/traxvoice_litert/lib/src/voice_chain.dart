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
  }) : _packer = VoicePacker(
         codebooks: codebooks,
         tables: tables,
         maxPackets: maxPackets,
       );

  final RnnoiseDenoiser denoiser;
  final VoiceEncoder encoder;
  final int codebooks;
  final int maxPackets;
  final bool filter;
  final VoicePacker _packer;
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
    if (_packer.full) return;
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
      if (!_packer.add(frame)) return;
    }
  }

  /// Where the recording is.
  VoiceProgress get progress {
    final filled = _packer.filled;
    final perPacket = filled.packets > 0
        ? filled.frames / filled.packets
        : voiceTypicalFramesPerPacket[codebooks]!;
    final frames = _speech / _frame48;
    final leftFrames = _packer.full ? 0 : perPacket * maxPackets - frames;
    return (
      speech: voiceFrame * frames,
      left: leftFrames <= 0 ? Duration.zero : voiceFrame * leftFrames,
      packets: _packer.packets,
      full: _packer.full,
    );
  }

  /// Ends the recording: the audio still held goes through (a partial
  /// RNNoise frame is dropped, as is the quiet at the end), Mimi codes the
  /// rest, and the bodies of the note's packets come back; none for a
  /// recording with no speech.
  List<Uint8List> finish() {
    if (_finished) throw StateError('recording already finished');
    _finished = true;
    if (!_packer.full) {
      _code(_trimmer.finish());
      // no speech at all: nothing for Mimi, which would load for nothing
      if (_speech > 0) {
        _pack([...encoder.add(_halver.finish()), ...encoder.finish()]);
      }
    }
    return _packer.finish();
  }
}
