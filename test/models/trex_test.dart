import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/models/trex.dart';
import 'package:traxtrex/traxtrex.dart';

void main() {
  const at = (lat: 36.40, lon: -116.80);
  TrexWaypoint waypoint(String name, String note) =>
      TrexWaypoint(position: at, alongM: 0, offM: 0, name: name, note: note);
  Trex trex(String notes) => Trex(
    id: 't',
    name: 'Ridge road',
    colour: trexColours[0],
    source: TrexSource.gpx,
    line: TrexLine([
      [at, (lat: 36.42, lon: -116.80)],
    ]),
    createdAt: DateTime(2026, 12, 5),
    notes: notes,
  );

  test("a waypoint's note that only repeats the Trex's notes isn't shown", () {
    const rights = 'Copyright © by Some Maps, Inc.';
    expect(trex(rights).noteOf(waypoint('V1', rights)), '');
    expect(trex(rights).noteOf(waypoint('V1', ' $rights\n')), '');
    // One of its lines.
    expect(trex('A dusty road\n$rights').noteOf(waypoint('V1', rights)), '');
    // A note of its own stays, and so does one the Trex only has part of.
    expect(
      trex(rights).noteOf(waypoint('V1', 'Gate, close it')),
      'Gate, close it',
    );
    expect(
      trex('Spring road, 2026').noteOf(waypoint('V1', 'Spring')),
      'Spring',
    );
    // With nothing at the bottom, the waypoint's is the only one.
    expect(trex('').noteOf(waypoint('V1', rights)), rights);
  });

  test("a waypoint's note that only says its name isn't shown", () {
    expect(trex('').noteOf(waypoint('Spring', 'Spring')), '');
    expect(trex('').noteOf(waypoint('Spring', '')), '');
  });
}
