/// The Bluetooth connection the app is making, so a second request for the
/// same radio waits for it instead of starting another. Two at once make
/// both fail with Android's 133: on the owner's phone (2026-12-08) the
/// launch auto-connect was still at work when a tap in the scanner, whose
/// scan had hidden it, started a second one.
///
/// A tap that joins an attempt makes it the user's ([tappedFor]): it then
/// asks to pair, and a failure stops and shows, as any tap's does.
class BleAttempts {
  Future<void>? _running;
  String? _deviceId;
  bool _tapped = false;

  // One radio, whatever the case its id was written in.
  static String _key(String deviceId) => deviceId.toUpperCase();

  /// An attempt to [deviceId] is running.
  bool runningFor(String deviceId) =>
      _running != null && _deviceId == _key(deviceId);

  /// The running attempt to [deviceId] was started by a tap, or a tap has
  /// joined it. False for an attempt to any other radio, or none.
  bool tappedFor(String deviceId) => runningFor(deviceId) && _tapped;

  /// An attempt is running, to any radio.
  bool get running => _running != null;

  /// [start] an attempt to [deviceId], unless one to it is running: then
  /// that one, now the user's if this request is a [tap].
  Future<void> run(
    String deviceId, {
    required bool tap,
    required Future<void> Function() start,
  }) {
    final key = _key(deviceId);
    final running = _running;
    if (running != null && _deviceId == key) {
      if (tap) _tapped = true;
      return running;
    }
    _tapped = tap;
    _deviceId = key;
    final attempt = start();
    _running = attempt;
    void done() {
      if (!identical(_running, attempt)) return;
      forget();
    }

    attempt.then((_) => done(), onError: (Object _) => done());
    return attempt;
  }

  /// The running attempt was cancelled: the next request starts afresh
  /// rather than waiting for what is left of it.
  void forget() {
    _running = null;
    _deviceId = null;
    _tapped = false;
  }
}
