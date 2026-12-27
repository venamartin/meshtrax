import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:meshtrax/utils/calendar_export.dart';

void main() {
  test('timed event uses floating local time', () {
    final ics = CalendarExport.buildIcs(
      title: 'Mesh meetup',
      start: DateTime(2026, 10, 18, 14, 0),
      end: DateTime(2026, 10, 18, 16, 30),
      allDay: false,
      location: 'Hauptplatz, Graz',
      description: 'https://example.org',
      position: const LatLng(47.070123, 15.440123),
    );
    expect(ics, contains('DTSTART:20261018T140000\r\n'));
    expect(ics, contains('DTEND:20261018T163000\r\n'));
    expect(ics, contains('SUMMARY:Mesh meetup\r\n'));
    expect(ics, contains('LOCATION:Hauptplatz\\, Graz\r\n'));
    expect(ics, contains('GEO:47.070123;15.440123\r\n'));
    expect(ics, startsWith('BEGIN:VCALENDAR\r\n'));
    expect(ics, endsWith('END:VCALENDAR\r\n'));
  });

  test('all-day event uses DATE values', () {
    final ics = CalendarExport.buildIcs(
      title: 'Fieldday',
      start: DateTime(2026, 10, 18),
      end: DateTime(2026, 10, 20),
      allDay: true,
    );
    expect(ics, contains('DTSTART;VALUE=DATE:20261018\r\n'));
    expect(ics, contains('DTEND;VALUE=DATE:20261020\r\n'));
    expect(ics, isNot(contains('LOCATION')));
  });

  test('line breaks in a field are written as \\n, whichever kind', () {
    final ics = CalendarExport.buildIcs(
      title: 'Meetup\rat noon',
      start: DateTime(2026, 10, 18, 14, 0),
      end: DateTime(2026, 10, 18, 16, 0),
      allDay: false,
      location: 'Hall\r\nBack door',
      description: 'Bring\na radio',
    );
    expect(ics, contains('SUMMARY:Meetup\\nat noon\r\n'));
    expect(ics, contains('LOCATION:Hall\\nBack door\r\n'));
    expect(ics, contains('DESCRIPTION:Bring\\na radio\r\n'));
    expect(
      ics.split('\r\n').where((line) => line.contains(RegExp('[\r\n]'))),
      isEmpty,
      reason: 'every line ends where the format says, and only there',
    );
  });

  test('Unicode line breaks are written as \\n, other controls left out', () {
    final ics = CalendarExport.buildIcs(
      title: 'A\vB\fC\u0085D\u2028E\u2029F',
      start: DateTime(2026, 10, 18, 14, 0),
      end: DateTime(2026, 10, 18, 16, 0),
      allDay: false,
      description: 'Bell\u0007, nul\u0000, bs\u0008, so\u000E, us\u001F, del\u007F and\ttab',
    );
    expect(ics, contains('SUMMARY:A\\nB\\nC\\nD\\nE\\nF\r\n'));
    expect(
      ics,
      contains('DESCRIPTION:Bell\\, nul\\, bs\\, so\\, us\\, del and\ttab\r\n'),
    );
  });
}
