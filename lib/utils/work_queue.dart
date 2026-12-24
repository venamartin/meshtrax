import 'app_logger.dart';

/// Steps run one after another, each once the one before it is over. A
/// step that fails is logged under [tag], and never stops the steps after
/// it (review, 2026-12-22: one failed install stopped every later install
/// and remove until the app started again).
class WorkQueue {
  WorkQueue(this.tag);

  final String tag;
  Future<void> _last = Future<void>.value();

  /// Runs [step] after the steps queued before it. Its own failure still
  /// reaches whoever awaits what this returns.
  Future<void> add(Future<void> Function() step) {
    final run = _last.then((_) => step());
    _last = run.catchError((Object e) {
      appLogger.warn('$tag: $e', tag: tag);
    });
    return run;
  }

  /// Completes once every step queued so far has run, those they queue
  /// included.
  Future<void> get idle async {
    Future<void>? seen;
    while (seen != _last) {
      seen = _last;
      await seen;
    }
  }
}
