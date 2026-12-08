/// The Bluetooth connection the app is making, so a second request for the
/// same radio waits for it instead of starting another. Two at once make
/// both fail with Android's 133: on the owner's phone (2026-12-08) the
/// launch auto-connect was still at work when a tap in the scanner, whose
/// scan had hidden it, started a second one.
///
/// A tap that joins an attempt makes it the user's ([tapped]): it then asks
/// to pair, and a failure stops and shows, as any tap's does.
class BleAttempts {
  Future<void>? _running;
  String? _deviceId;
  bool _tapped = false;

  /// The running attempt was started by a tap, or a tap has joined it.
  bool get tapped => _tapped;

  /// [start] an attempt to [deviceId], unless one to it is running: then
  /// that one, now the user's if this request is a [tap].
  Future<void> run(
    String deviceId, {
    required bool tap,
    required Future<void> Function() start,
  }) {
    final running = _running;
    if (running != null && _deviceId == deviceId) {
      if (tap) _tapped = true;
      return running;
    }
    _tapped = tap;
    _deviceId = deviceId;
    final attempt = start();
    _running = attempt;
    void done() {
      if (!identical(_running, attempt)) return;
      _running = null;
      _deviceId = null;
    }

    attempt.then((_) => done(), onError: (Object _) => done());
    return attempt;
  }
}
