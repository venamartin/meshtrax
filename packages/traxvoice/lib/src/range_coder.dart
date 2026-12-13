import 'dart:typed_data';

const int _top = 1 << 24;
const int _two24 = 1 << 24;
const int _two32 = 0x100000000;
const int _mask32 = 0xFFFFFFFF;

/// Integer range coder (LZMA-style carry handling, any alphabet), the Dart
/// twin of `tool/mimi_entropy/rangecoder.py`: the same bytes for the same
/// symbols. No floating point; the state stays below 2^34 and is kept with
/// arithmetic, not shifts, so it is exact on the web as well (where Dart's
/// bit operators are 32-bit).
///
/// A symbol is its interval [cum, cum + freq) of [total], at most 2^16.
/// [finish] gives the shortest tail that still decodes: the always-zero first
/// byte of LZMA's stream is not sent, and trailing zero bytes are dropped,
/// because [RangeDecoder] reads zeros past the end.
class RangeEncoder {
  int _low = 0;
  int _range = _mask32;
  int _cache = 0;
  int _cacheSize = 1;
  bool _skipFirst = true;
  final BytesBuilder _out;

  RangeEncoder() : _out = BytesBuilder(copy: false);

  RangeEncoder._copy(RangeEncoder o)
    : _low = o._low,
      _range = o._range,
      _cache = o._cache,
      _cacheSize = o._cacheSize,
      _skipFirst = o._skipFirst,
      _out = BytesBuilder(copy: false)..add(o._out.toBytes());

  /// An independent copy, to try a symbol and keep or drop the result.
  RangeEncoder copy() => RangeEncoder._copy(this);

  void _emit(int b) {
    if (_skipFirst) {
      assert(b == 0);
      _skipFirst = false;
    } else {
      _out.addByte(b);
    }
  }

  void _shiftLow() {
    if (_low < 0xFF000000 || _low >= _two32) {
      final carry = _low >= _two32 ? 1 : 0;
      var temp = _cache;
      do {
        _emit((temp + carry) & 0xFF);
        temp = 0xFF;
      } while (--_cacheSize != 0);
      _cache = (_low ~/ _two24) % 256;
    }
    _cacheSize++;
    _low = (_low % _two24) * 256;
  }

  void encode(int cum, int freq, int total) {
    assert(total > 0 && total <= 1 << 16 && freq > 0 && cum + freq <= total);
    final r = _range ~/ total;
    _low += r * cum;
    _range = r * freq;
    while (_range < _top) {
      _range *= 256;
      _shiftLow();
    }
  }

  /// The coded bytes. The encoder can't be used afterwards.
  Uint8List finish() {
    // the value in [low, low + range) with the most trailing zero bytes
    var v = _low;
    for (var keep = 1; keep <= 4; keep++) {
      final step = 1 << (32 - 8 * keep);
      v = ((_low + step - 1) ~/ step) * step;
      if (v < _low + _range) break;
    }
    _low = v;
    for (var i = 0; i < 5; i++) {
      _shiftLow();
    }
    final out = _out.toBytes();
    var n = out.length;
    while (n > 0 && out[n - 1] == 0) {
      n--;
    }
    return Uint8List.sublistView(out, 0, n);
  }
}

/// Decodes what [RangeEncoder] wrote; reads zero bytes past the end.
class RangeDecoder {
  final Uint8List _data;
  int _pos = 0;
  int _range = _mask32;
  int _code = 0;
  int _r = 0;

  RangeDecoder(this._data) {
    for (var i = 0; i < 4; i++) {
      _code = _code * 256 + _next();
    }
  }

  int _next() => _pos < _data.length ? _data[_pos++] : (_pos++ & 0);

  /// The value to look up for a symbol of [total]: the symbol is the one with
  /// cum <= target < cum + freq. Then call [consume] with its interval.
  int target(int total) {
    _r = _range ~/ total;
    final t = _code ~/ _r;
    return t < total - 1 ? t : total - 1;
  }

  void consume(int cum, int freq) {
    _code -= _r * cum;
    _range = _r * freq;
    while (_range < _top) {
      _code = (_code % _two24) * 256 + _next();
      _range *= 256;
    }
  }
}
