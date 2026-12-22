import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/screens/trex_editor_screen.dart';
import 'package:traxtrex/traxtrex.dart';

/// Counts its thinnings, and stops a loop that would never end.
class _Counted extends TrexEditor {
  _Counted(super.line, super.waypoints);
  int calls = 0;

  @override
  List<TrexPointRef> handles({double toleranceM = 20}) {
    if (++calls > 64) throw StateError('the thinning never ends');
    return super.handles(toleranceM: toleranceM);
  }
}

// Review, 2026-12-22: a Trex of over 200 segments froze the editor: every
// segment keeps its two ends, so no thinning got it under 400 handles, and
// the loop doubled the tolerance for ever.
void main() {
  test('a Trex of 300 segments gets its handles, its ends kept', () {
    final line = TrexLine([
      for (var s = 0; s < 300; s++)
        [
          (lat: 36.9 + s * 0.001, lon: -121.7),
          (lat: 36.9 + s * 0.001, lon: -121.699),
          (lat: 36.9 + s * 0.001, lon: -121.698),
        ],
    ]);
    final editor = _Counted(line, const []);
    final handles = thinnedHandles(editor, 20);
    expect(handles, hasLength(600));
    expect(editor.calls, lessThan(30));
  });
}
