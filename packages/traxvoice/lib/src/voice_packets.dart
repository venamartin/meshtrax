import 'dart:typed_data';

import 'package:traxdtp/traxdtp.dart' show DtpLayout;
import 'package:traxproto/traxproto.dart' show MeshTraxKind;

import 'range_coder.dart';
import 'voice_tables.dart';

/// The packets a voice note goes as: traxdtp's, of MeshTrax's kind for a
/// voice note. traxdtp makes the packets and the repair packet, puts them
/// together again and asks for the lost ones; what is here is what their
/// bodies hold.
const voiceLayout = DtpLayout(MeshTraxKind.voice);

/// Bytes at the start of every voice body: the metadata and the frame count.
const int voiceHeadBytes = 2;

/// Table id 0: no entropy coding, each index in 11 bits. Every version can
/// play it.
const int voiceUncoded = 0;

/// The table id of `mimi_sparse_v1.bin`.
const int voiceTablesV1 = 1;

/// Most frames one packet holds (the frame count is a byte).
const int voiceMaxFramesPerPacket = 255;

/// One Mimi frame: 80 ms of speech.
const Duration voiceFrame = Duration(milliseconds: 80);

/// Frames in [body], from its head alone (no tables needed); 0 for one too
/// short to be a voice body.
int voiceBodyFrames(Uint8List body) =>
    body.length < voiceHeadBytes ? 0 : body[1];

/// How long the speech in [bodies] lasts; a lost packet (null) counts
/// nothing.
Duration voiceLength(Iterable<Uint8List?> bodies) =>
    voiceFrame *
    bodies.fold<int>(0, (n, b) => n + (b == null ? 0 : voiceBodyFrames(b)));

/// Bits of one Mimi index.
const int _indexBits = 11;

/// A voice body's first byte: which tables coded it and how many codebooks
/// each frame has. Bits 6-7 are spare and must be 0.
class VoiceMeta {
  final int tableId;
  final int codebooks;

  const VoiceMeta(this.tableId, this.codebooks);

  int get byte {
    if (tableId < 0 || tableId > 15 || codebooks < 2 || codebooks > 4) {
      throw ArgumentError('table id 0-15 and 2-4 codebooks');
    }
    return tableId | (codebooks - 2) << 4;
  }

  /// Throws [FormatException] for a byte a newer format wrote.
  factory VoiceMeta.read(int byte) {
    if (byte >> 6 != 0 || (byte >> 4) & 3 == 3) {
      throw const FormatException('voice body of a newer format');
    }
    return VoiceMeta(byte & 0x0F, ((byte >> 4) & 3) + 2);
  }

  @override
  bool operator ==(Object other) =>
      other is VoiceMeta &&
      other.tableId == tableId &&
      other.codebooks == codebooks;

  @override
  int get hashCode => Object.hash(tableId, codebooks);

  @override
  String toString() => 'VoiceMeta(table $tableId, $codebooks codebooks)';
}

/// Packs a note's frames into packet bodies as they come: every body has the
/// metadata and its frame count, and its own coder from a fresh start, so any
/// body decodes on its own. Each body holds as many frames as fit in
/// [DtpLayout.bodyBytes]. With [maxPackets], [add] refuses a frame once the
/// last packet is full, which is where a recording stops.
class VoicePacker {
  final int codebooks;
  final int tableId;
  final int? maxPackets;
  final VoiceTables? _tables;
  final List<Uint8List> _bodies = [];
  RangeEncoder _enc = RangeEncoder();
  final List<List<int>> _uncoded = [];
  List<int>? _prev;
  int _n = 0;
  bool _full = false;

  VoicePacker({
    required this.codebooks,
    VoiceTables? tables,
    this.tableId = voiceTablesV1,
    this.maxPackets,
  }) : _tables = tables {
    VoiceMeta(tableId, codebooks).byte; // checks the pair
    if (tableId != voiceUncoded && tables == null) {
      throw ArgumentError('table id $tableId needs its tables');
    }
    if (tables != null && codebooks > tables.codebooks) {
      throw ArgumentError('the tables cover ${tables.codebooks} codebooks');
    }
  }

  int get _meta => VoiceMeta(tableId, codebooks).byte;

  static int _uncodedFrames(int codebooks) =>
      (DtpLayout.bodyBytes - voiceHeadBytes) * 8 ~/ (_indexBits * codebooks);

  /// Packets finished or begun.
  int get packets => _bodies.length + (_n > 0 ? 1 : 0);

  /// The packets already full and the frames in them: how much speech a
  /// packet holds, as this note goes.
  ({int packets, int frames}) get filled => (
    packets: _bodies.length,
    frames: _bodies.fold(0, (n, b) => n + b[1]),
  );

  /// Whether the last of [maxPackets] packets is full: [add] takes no more.
  bool get full => _full;

  /// Adds one frame ([codebooks] indices). False when it doesn't fit: the
  /// last of [maxPackets] packets is full, and the note ends before it.
  bool add(List<int> frame) {
    if (_full) return false;
    if (frame.length != codebooks) {
      throw ArgumentError('a frame has $codebooks indices');
    }
    if (tableId == voiceUncoded) return _addUncoded(frame);
    final trial = _enc.copy();
    _encodeFrame(trial, frame, _n == 0 ? null : _prev);
    final over =
        _n == voiceMaxFramesPerPacket ||
        voiceHeadBytes + trial.copy().finish().length > DtpLayout.bodyBytes;
    if (_n > 0 && over) {
      if (maxPackets != null && _bodies.length + 1 >= maxPackets!) {
        _full = true;
        return false;
      }
      _bodies.add(_body(_enc.finish()));
      _enc = RangeEncoder();
      _n = 0;
      _encodeFrame(_enc, frame, null);
    } else {
      _enc = trial;
    }
    _prev = frame;
    _n++;
    return true;
  }

  bool _addUncoded(List<int> frame) {
    if (_uncoded.length == _uncodedFrames(codebooks)) {
      if (maxPackets != null && _bodies.length + 1 >= maxPackets!) {
        _full = true;
        return false;
      }
      _bodies.add(_uncodedBody(_uncoded));
      _uncoded.clear();
    }
    _uncoded.add(List.of(frame));
    _n = _uncoded.length;
    return true;
  }

  void _encodeFrame(RangeEncoder enc, List<int> frame, List<int>? prev) {
    for (var k = 0; k < codebooks; k++) {
      _tables!.encode(enc, k, frame[k], prev?[k], k > 0 ? frame[k - 1] : 0);
    }
  }

  Uint8List _body(Uint8List coded) => Uint8List(voiceHeadBytes + coded.length)
    ..[0] = _meta
    ..[1] = _n
    ..setRange(voiceHeadBytes, voiceHeadBytes + coded.length, coded);

  Uint8List _uncodedBody(List<List<int>> frames) {
    final bits = frames.length * codebooks * _indexBits;
    final body = Uint8List(voiceHeadBytes + (bits + 7) ~/ 8)
      ..[0] = _meta
      ..[1] = frames.length;
    var pos = 0;
    for (final f in frames) {
      for (final v in f) {
        for (var b = _indexBits - 1; b >= 0; b--) {
          if ((v >> b) & 1 == 1) {
            body[voiceHeadBytes + (pos >> 3)] |= 0x80 >> (pos & 7);
          }
          pos++;
        }
      }
    }
    return body;
  }

  /// The bodies, the last one closed. The packer can't be used afterwards.
  List<Uint8List> finish() {
    if (tableId == voiceUncoded) {
      if (_uncoded.isNotEmpty) _bodies.add(_uncodedBody(_uncoded));
    } else if (_n > 0) {
      _bodies.add(_body(_enc.finish()));
    }
    _full = true;
    return List.unmodifiable(_bodies);
  }
}

/// A whole note's frames as packet bodies (see [VoicePacker]).
List<Uint8List> voiceBodies(
  List<List<int>> frames, {
  required int codebooks,
  VoiceTables? tables,
  int tableId = voiceTablesV1,
}) {
  final packer = VoicePacker(
    codebooks: codebooks,
    tables: tables,
    tableId: tableId,
  );
  for (final f in frames) {
    packer.add(f);
  }
  return packer.finish();
}

/// The frames in one body, on its own. [tables] are the ones its metadata
/// names (look them up with [VoiceMeta.read] on `body[0]`); not needed for
/// [voiceUncoded]. Throws [FormatException] for a body that isn't one.
List<List<int>> readVoiceBody(Uint8List body, {VoiceTables? tables}) {
  if (body.length < voiceHeadBytes) {
    throw const FormatException('voice body too short');
  }
  final meta = VoiceMeta.read(body[0]);
  final n = body[1];
  final cbs = meta.codebooks;
  if (meta.tableId == voiceUncoded) {
    final bits = body.length * 8 - voiceHeadBytes * 8;
    if (n * cbs * _indexBits > bits) {
      throw const FormatException('voice body cut short');
    }
    var pos = 0;
    int read() {
      var v = 0;
      for (var b = 0; b < _indexBits; b++) {
        final byte = body[voiceHeadBytes + (pos >> 3)];
        v = (v << 1) | ((byte >> (7 - (pos & 7))) & 1);
        pos++;
      }
      return v;
    }

    return [
      for (var i = 0; i < n; i++) [for (var k = 0; k < cbs; k++) read()],
    ];
  }
  if (tables == null) {
    throw ArgumentError('this body needs table id ${meta.tableId}');
  }
  if (cbs > tables.codebooks) {
    throw const FormatException(
      'voice body has more codebooks than its tables',
    );
  }
  final dec = RangeDecoder(Uint8List.sublistView(body, voiceHeadBytes));
  final frames = <List<int>>[];
  List<int>? prev;
  for (var i = 0; i < n; i++) {
    final frame = List<int>.filled(cbs, 0);
    for (var k = 0; k < cbs; k++) {
      frame[k] = tables.decode(dec, k, prev?[k], k > 0 ? frame[k - 1] : 0);
    }
    frames.add(frame);
    prev = frame;
  }
  return frames;
}
