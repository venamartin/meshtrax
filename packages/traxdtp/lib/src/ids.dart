import 'dart:math' as math;

/// Hands out a sender's ids for its transfers of one kind, avoiding
/// immediate reuse.
///
/// The id is only 8 bits, so it wraps; a receiver keys a transfer on the
/// kind, the sender prefix and the channel too, and gives a transfer up
/// after a while, which bounds the damage of a wrap.
class DtpIdAllocator {
  int _next;

  DtpIdAllocator({int? seed, math.Random? random})
    : _next = seed ?? (random ?? math.Random()).nextInt(256);

  int next() {
    final id = _next & 0xFF;
    _next = (_next + 1) & 0xFF;
    return id;
  }
}
