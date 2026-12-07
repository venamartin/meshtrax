import 'package:test/test.dart';
import 'package:traxtrex/traxtrex.dart';
import 'package:xml/xml.dart';

void main() {
  final line = TrexLine([
    [(lat: 36.4570, lon: -116.8660), (lat: 36.4580, lon: -116.8650)],
    [(lat: 36.4600, lon: -116.8600), (lat: 36.4610, lon: -116.8590)],
  ]);
  final heights = TrexHeights(
    List.generate(
      TrexHeights.sampleCount(line.lengthM, 30),
      (i) => i == 2 ? double.nan : 100.0 + i,
    ),
    30,
    line.lengthM,
  );
  final trex = TrexGpx(
    name: 'Poker Flat & back',
    notes: 'Rocky <in> places',
    sourceText: 'poker.gpx\n© Guide Co',
    line: line,
    heights: heights,
    waypoints: const [
      TrexGpxWaypoint(
        (lat: 36.4575, lon: -116.8655),
        name: 'V0701',
        note: 'Gate',
        symbol: 'Information',
      ),
    ],
  );
  final time = DateTime.utc(2026, 12, 4, 14, 2);

  test('GPX 1.1: namespace, and elements in the schema order', () {
    final doc = XmlDocument.parse(writeGpx([trex], time: time));
    final gpx = doc.rootElement;
    expect(gpx.name.local, 'gpx');
    expect(gpx.getAttribute('version'), '1.1');
    expect(gpx.getAttribute('xmlns'), 'http://www.topografix.com/GPX/1/1');
    expect(gpx.childElements.map((e) => e.name.local), [
      'metadata',
      'wpt',
      'trk',
    ]);
    expect(gpx.getElement('metadata')!.childElements.map((e) => e.name.local), [
      'name',
      'time',
    ]);
    expect(
      gpx.getElement('metadata')!.getElement('time')!.innerText,
      '2026-12-04T14:02:00.000Z',
    );
    expect(gpx.getElement('wpt')!.childElements.map((e) => e.name.local), [
      'name',
      'desc',
      'sym',
    ]);
    final trk = gpx.getElement('trk')!;
    expect(trk.childElements.map((e) => e.name.local), [
      'name',
      'desc',
      'trkseg',
      'trkseg',
    ]);
    expect(
      trk.getElement('desc')!.innerText,
      'Rocky <in> places\n\npoker.gpx\n© Guide Co',
    );
  });

  test('ele from our heights, left out where unknown', () {
    final doc = XmlDocument.parse(writeGpx([trex], time: time));
    final pts = doc.findAllElements('trkpt').toList();
    expect(pts, hasLength(4));
    expect(pts.first.getElement('ele')!.innerText, '100.0');
    final along = line.alongOfPoints().expand((a) => a).toList();
    for (var i = 0; i < pts.length; i++) {
      final h = heights.at(along[i]);
      expect(pts[i].getElement('ele') == null, h.isNaN, reason: 'point $i');
    }
  });

  test('reads back as the same Trex, one per trk', () {
    final second = TrexGpx(
      name: 'Other',
      line: TrexLine([
        [(lat: 37.0, lon: -117.0), (lat: 37.01, lon: -117.0)],
      ]),
    );
    final f = readGpx(writeGpx([trex, second], time: time));
    final drafts = draftsFrom(f, fileName: 'export.gpx');
    expect(drafts.map((d) => d.name), ['Poker Flat & back', 'Other']);
    final back = drafts.first.line;
    expect(back.segments.length, 2);
    for (var s = 0; s < 2; s++) {
      for (var i = 0; i < 2; i++) {
        expect(back.segments[s][i].lat, closeTo(line.segments[s][i].lat, 1e-7));
        expect(back.segments[s][i].lon, closeTo(line.segments[s][i].lon, 1e-7));
      }
    }
    expect(drafts.first.waypoints.single.name, 'V0701');
    expect(drafts.first.waypoints.single.symbol, 'Information');
    expect(drafts.first.notes, contains('Rocky <in> places'));
  });

  test('several Trex take the title given', () {
    final doc = XmlDocument.parse(
      writeGpx([trex, trex], time: time, title: 'Death Valley'),
    );
    expect(doc.findAllElements('name').first.innerText, 'Death Valley');
  });
}
