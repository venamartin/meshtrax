import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/models/trex.dart';
import 'package:meshtrax/utils/trex_export.dart';
import 'package:traxtrex/traxtrex.dart';

void main() {
  test('only photos going in the zip are linked', () {
    TrexPhoto photo(String id, double lat) => TrexPhoto(
      id: id,
      file: '$id.jpg',
      position: (lat: lat, lon: -116.80),
      alongM: 0,
      offM: 0,
      createdAt: DateTime(2026, 12, 4),
      caption: id,
    );
    final t = Trex(
      id: 't',
      name: 'Ridge road',
      colour: trexColours.first,
      source: TrexSource.gpx,
      line: TrexLine([
        [(lat: 36.40, lon: -116.80), (lat: 36.41, lon: -116.80)],
      ]),
      createdAt: DateTime(2026, 12, 4),
      photos: [photo('here', 36.402), photo('restored', 36.404)],
      coverPhotoId: 'here',
    );

    expect(trexGpx(t).waypoints, isEmpty);
    final linked = trexGpx(t, photos: {'photos/here.jpg'}).waypoints;
    expect(linked.map((w) => w.photo), ['photos/here.jpg']);
    expect(linked.single.time, DateTime(2026, 12, 4));
    expect(linked.single.cover, isTrue);
  });
}
