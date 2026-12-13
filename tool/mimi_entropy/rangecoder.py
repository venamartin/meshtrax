"""Integer range coder (LZMA-style carry handling, multi-symbol), no floating point.

Every value stays below 2^40, so a Dart port works on native and on the web.

  encode(cum, freq, total): code a symbol whose interval is [cum, cum + freq) of total
  finish() -> bytes:        shortest tail that still decodes; trailing zero bytes dropped

The decoder reads zero bytes past the end of its input, so a packet body is
exactly the bytes finish() returns. The always-zero first byte of LZMA's
stream is not sent. total must be <= 2^16.
"""

TOP = 1 << 24
MASK32 = (1 << 32) - 1


class Encoder:
    def __init__(self):
        self.low = 0
        self.range = MASK32
        self.cache = 0
        self.cache_size = 1
        self.out = bytearray()
        self.skip_first = True

    def copy(self):
        e = Encoder.__new__(Encoder)
        e.low, e.range, e.cache, e.cache_size = self.low, self.range, self.cache, self.cache_size
        e.out, e.skip_first = bytearray(self.out), self.skip_first
        return e

    def _emit(self, b):
        if self.skip_first:
            assert b == 0
            self.skip_first = False
        else:
            self.out.append(b)

    def _shift_low(self):
        if self.low < 0xFF000000 or self.low > MASK32:
            carry = self.low >> 32
            temp = self.cache
            while True:
                self._emit((temp + carry) & 0xFF)
                temp = 0xFF
                self.cache_size -= 1
                if self.cache_size == 0:
                    break
            self.cache = (self.low >> 24) & 0xFF
        self.cache_size += 1
        self.low = (self.low << 8) & MASK32

    def encode(self, cum, freq, total):
        r = self.range // total
        self.low += r * cum
        self.range = r * freq
        while self.range < TOP:
            self.range <<= 8
            self._shift_low()

    def finish(self):
        # pick the value in [low, low + range) with the most trailing zero bits
        for keep in range(1, 5):
            mask = (1 << (32 - 8 * keep)) - 1
            v = (self.low + mask) & ~mask
            if v < self.low + self.range:  # the decoder pads with zeros, so it reads exactly v
                break
        self.low = v
        for _ in range(5):
            self._shift_low()
        out = bytes(self.out)
        return out.rstrip(b"\0")


class Decoder:
    def __init__(self, data: bytes):
        self.data = data
        self.pos = 0
        self.range = MASK32
        self.code = 0
        for _ in range(4):
            self.code = (self.code << 8) | self._next()

    def _next(self):
        b = self.data[self.pos] if self.pos < len(self.data) else 0
        self.pos += 1
        return b

    def target(self, total):
        """The value to look up: cum[s] <= target < cum[s] + freq[s]."""
        self._r = self.range // total
        return min(self.code // self._r, total - 1)

    def consume(self, cum, freq):
        self.code -= self._r * cum
        self.range = self._r * freq
        while self.range < TOP:
            self.code = ((self.code << 8) | self._next()) & MASK32
            self.range <<= 8
