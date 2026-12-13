import 'dart:convert';

/// [s] cut between characters to at most [maxBytes] of UTF-8: the longest
/// start of it that fits. A name or a text sent with a cap in bytes is cut
/// so.
String cutUtf8(String s, int maxBytes) {
  final out = StringBuffer();
  var bytes = 0;
  for (final rune in s.runes) {
    final char = String.fromCharCode(rune);
    bytes += utf8.encode(char).length;
    if (bytes > maxBytes) break;
    out.write(char);
  }
  return out.toString();
}
