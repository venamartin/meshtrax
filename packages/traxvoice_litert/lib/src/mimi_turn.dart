import 'dart:async';

/// Mimi's encoder and decoder are never loaded at once (owner, 2026-12-12):
/// a recording holds Mimi's turn from its start until its worker has
/// exited, and decoding a note holds it while it decodes. Each waits for
/// the one before it to finish.
abstract final class MimiTurn {
  static Future<void> _last = Future<void>.value();

  /// Waits for Mimi's turn; the function it returns gives it back (once;
  /// calling it again does nothing).
  static Future<void Function()> take() async {
    final before = _last;
    final mine = Completer<void>();
    _last = mine.future;
    await before;
    return () {
      if (!mine.isCompleted) mine.complete();
    };
  }
}
