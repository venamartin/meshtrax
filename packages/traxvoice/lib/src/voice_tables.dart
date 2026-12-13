import 'dart:typed_data';

import 'range_coder.dart';

/// Indices in one Mimi codebook.
const int mimiCodebookSize = 2048;

/// What every order-0 (parent) table sums to.
const int _parentTotal = 1 << 15;

/// The entropy-coding tables of one table id: a sparse context model per
/// codebook (`tool/mimi_entropy/sparse.py`), read from the table file
/// (`mimi_sparse_v1.bin` is table id 1). Codebook 1's context is its own
/// index in the previous frame of the same packet; codebook 2 and up take
/// the codebook below in the same frame. A context lists the symbols seen
/// after it in training with their counts, plus an escape; a symbol not
/// listed codes the escape, then itself with the codebook's order-0 table.
///
/// File (little-endian): "MXS1", a codebook count byte, then per codebook a
/// source byte (0 = previous frame, 1 = codebook below), 2,048 u16 order-0
/// frequencies (summing to 32,768), 2,048 u16 escape counts, 2,049 u32 entry
/// offsets, and the entries as (u16 symbol, u16 count), sorted by symbol
/// within each context.
class VoiceTables {
  final List<_CodebookTable> _codebooks;

  VoiceTables._(this._codebooks);

  /// Codebooks the file covers: a note can use the first 2 to this many.
  int get codebooks => _codebooks.length;

  /// Reads a table file. Throws [FormatException] for anything that isn't one.
  factory VoiceTables.parse(Uint8List bytes) {
    final data = ByteData.sublistView(bytes);
    if (bytes.length < 5 ||
        String.fromCharCodes(bytes.sublist(0, 4)) != 'MXS1') {
      throw const FormatException('not a voice table file (no MXS1)');
    }
    final count = bytes[4];
    var p = 5;
    int u16() {
      final v = data.getUint16(p, Endian.little);
      p += 2;
      return v;
    }

    int u32() {
      final v = data.getUint32(p, Endian.little);
      p += 4;
      return v;
    }

    final codebooks = <_CodebookTable>[];
    try {
      for (var k = 0; k < count; k++) {
        final source = bytes[p++];
        final parent = Uint16List(mimiCodebookSize);
        for (var i = 0; i < mimiCodebookSize; i++) {
          parent[i] = u16();
        }
        final escape = Uint16List(mimiCodebookSize);
        for (var i = 0; i < mimiCodebookSize; i++) {
          escape[i] = u16();
        }
        final offsets = Uint32List(mimiCodebookSize + 1);
        for (var i = 0; i <= mimiCodebookSize; i++) {
          offsets[i] = u32();
        }
        final n = offsets[mimiCodebookSize];
        final syms = Uint16List(n);
        final counts = Uint16List(n);
        for (var i = 0; i < n; i++) {
          syms[i] = u16();
          counts[i] = u16();
        }
        codebooks.add(
          _CodebookTable(source, parent, escape, offsets, syms, counts),
        );
      }
    } on RangeError {
      throw const FormatException('voice table file is cut short');
    }
    if (p != bytes.length) {
      throw const FormatException('voice table file has bytes left over');
    }
    if (count < 2 || codebooks[0].source != 0) {
      throw const FormatException('voice table file: unexpected layout');
    }
    return VoiceTables._(codebooks);
  }

  /// Codes symbol [s] of codebook [k]. [prev]: this codebook's index in the
  /// previous frame, null on a packet's first frame. [lower]: codebook k-1's
  /// index in this frame (unused for codebook 1).
  void encode(RangeEncoder enc, int k, int s, int? prev, int lower) =>
      _codebooks[k].encode(enc, s, prev, lower);

  /// Reads a symbol of codebook [k]; the contexts as for [encode].
  int decode(RangeDecoder dec, int k, int? prev, int lower) =>
      _codebooks[k].decode(dec, prev, lower);
}

class _CodebookTable {
  final int source;
  final Uint16List parent;
  final Uint32List parentCum; // 2049 entries
  final Uint16List escape;
  final Uint32List offsets;
  final Uint16List syms;
  final Uint16List counts;
  final Uint32List before; // counts of the earlier entries in the context
  final Uint32List listed; // a context's counts, escape left out

  _CodebookTable._(
    this.source,
    this.parent,
    this.parentCum,
    this.escape,
    this.offsets,
    this.syms,
    this.counts,
    this.before,
    this.listed,
  );

  factory _CodebookTable(
    int source,
    Uint16List parent,
    Uint16List escape,
    Uint32List offsets,
    Uint16List syms,
    Uint16List counts,
  ) {
    final parentCum = Uint32List(mimiCodebookSize + 1);
    for (var i = 0; i < mimiCodebookSize; i++) {
      if (parent[i] == 0) {
        throw const FormatException('voice table: a zero order-0 frequency');
      }
      parentCum[i + 1] = parentCum[i] + parent[i];
    }
    if (parentCum[mimiCodebookSize] != _parentTotal) {
      throw const FormatException(
        'voice table: order-0 table must sum to 2^15',
      );
    }
    final before = Uint32List(syms.length);
    final listed = Uint32List(mimiCodebookSize);
    for (var x = 0; x < mimiCodebookSize; x++) {
      var sum = 0;
      for (var i = offsets[x]; i < offsets[x + 1]; i++) {
        before[i] = sum;
        sum += counts[i];
      }
      listed[x] = sum;
      if (sum + escape[x] > 1 << 16 || escape[x] == 0) {
        throw const FormatException('voice table: a context over 2^16');
      }
    }
    return _CodebookTable._(
      source,
      parent,
      parentCum,
      escape,
      offsets,
      syms,
      counts,
      before,
      listed,
    );
  }

  int? _context(int? prev, int lower) => source == 0 ? prev : lower;

  void encode(RangeEncoder enc, int s, int? prev, int lower) {
    final x = _context(prev, lower);
    if (x != null) {
      final a = offsets[x], b = offsets[x + 1];
      final total = listed[x] + escape[x];
      final i = _find(a, b, s);
      if (i >= 0) {
        enc.encode(before[i], counts[i], total);
        return;
      }
      enc.encode(listed[x], escape[x], total);
    }
    enc.encode(parentCum[s], parent[s], _parentTotal);
  }

  int decode(RangeDecoder dec, int? prev, int lower) {
    final x = _context(prev, lower);
    if (x != null) {
      final total = listed[x] + escape[x];
      final t = dec.target(total);
      if (t < listed[x]) {
        // the last entry of the context with before <= t
        var lo = offsets[x], hi = offsets[x + 1] - 1;
        while (lo < hi) {
          final mid = (lo + hi + 1) >> 1;
          if (before[mid] <= t) {
            lo = mid;
          } else {
            hi = mid - 1;
          }
        }
        dec.consume(before[lo], counts[lo]);
        return syms[lo];
      }
      dec.consume(listed[x], escape[x]);
    }
    final t = dec.target(_parentTotal);
    var lo = 0, hi = mimiCodebookSize - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (parentCum[mid] <= t) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    dec.consume(parentCum[lo], parent[lo]);
    return lo;
  }

  /// Index of [s] among syms[a..b), or -1.
  int _find(int a, int b, int s) {
    var lo = a, hi = b - 1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      final v = syms[mid];
      if (v == s) return mid;
      if (v < s) {
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return -1;
  }
}
