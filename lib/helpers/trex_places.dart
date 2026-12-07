import 'package:traxmap/core.dart' show LatLng, WorldPlaces, worldPlacesText;
import 'package:traxtrex/traxtrex.dart' show TrexLine;

/// The states [line] passes through, as a Trex's card says them:
/// "California • Nevada", and with their countries when it crosses a
/// border: "California USA • Baja California MX". '' at sea.
///
/// The line is looked at every 500 m (further apart past 200 km), and a
/// state counts once two of those points are in it, about a kilometre of
/// the line: [places]' outlines are right to about 700 m.
String trexPlacesText(WorldPlaces places, TrexLine line) {
  if (line.isEmpty) return '';
  final steps = (line.lengthM / 500).ceil().clamp(1, 400);
  return worldPlacesText(
    places.along([for (final p in line.evenly(steps)) LatLng(p.lat, p.lon)]),
  );
}
