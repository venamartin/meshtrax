import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/meshcore_qr.dart';
import 'package:meshtrax/helpers/structured_message.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/services/notification_service.dart';

void main() {
  const graz = '47.070123, 15.440123';

  group('SVG drawings', () {
    const box = 'M10 10h80v80H10z';

    test('read with no space after the colon', () {
      final m = StructuredMessage.parse('SVG:$box');
      expect(m, isA<SvgMessage>());
      expect((m as SvgMessage).drawing.pathData, box);
      expect(m.summary, 'Drawing');
      expect(m.position, isNull);
      expect(m.toWire(), 'SVG:$box');
    });

    test('any case, and spaces after the colon, read too', () {
      for (final text in ['svg:$box', 'Svg: $box', 'SVG:\t$box']) {
        expect(StructuredMessage.parse(text), isA<SvgMessage>(), reason: text);
      }
    });

    test('a line break after the colon is not a drawing', () {
      expect(StructuredMessage.parse('SVG:\n$box'), isNull);
    });

    test('a caption line comes along and goes back out', () {
      final m = StructuredMessage.parse('SVG:$box\nOur camp') as SvgMessage;
      expect(m.drawing.caption, 'Our camp');
      expect(m.toWire(), 'SVG:$box\nOur camp');
    });

    test('reply and mention markup may come first', () {
      for (final text in ['@[Gus] SVG:$box', '@[Gus]\n>Heading to..\nSVG:$box']) {
        expect(StructuredMessage.parse(text), isA<SvgMessage>(), reason: text);
      }
    });

    test('markup and other text under the keyword stay ordinary text', () {
      for (final text in [
        'SVG:<svg><path d="$box"/></svg>',
        'SVG: is a vector format',
        'SVG:',
        'svg:hello',
      ]) {
        expect(StructuredMessage.parse(text), isNull, reason: text);
        expect(SvgMessage.isDrawing(text), isFalse, reason: text);
      }
    });

    test('the examples in docs/message-format.md read, at their sizes', () {
      for (final (text, bytes) in [
        ('SVG:M5 5h0', 10),
        ('SVG:M10 10 90 90', 16),
        ('SVG:M10 10h80v80H10z', 20),
        ('SVG:M10 50h70m-8-6 8 6-8 6', 26),
        ('SVG:M10 50h70m-8-6 8 6-8 6\nTo the hut', 37),
        ('SVG:M90 50a40 40 0 1 1 0-.1z', 28),
        (
          'SVG:M58 18a8 8 0 1 1 0-.1zM50 26v34l-14 30m14-30 14 30'
              'M26 44l12 6 12-6 12 6 12-6',
          80,
        ),
        ('SVG:M55 33l8 8m0-8-8 8\nmap=16/36.9695/-121.9525/c\nAnchored here', 63),
        ('SVG:M30 64l27-21m-7 1 7-1-3 6\nmap=18/36.9643/-122.0177\nMeet at the carousel', 75),
      ]) {
        final m = StructuredMessage.parse(text);
        expect(m, isA<SvgMessage>(), reason: text);
        expect(m!.toWire(), text);
        expect(utf8.encode(text).length, bytes, reason: text);
      }
      expect(StructuredMessage.parse('SVG :$box'), isA<SvgMessage>());
      expect(StructuredMessage.parse('SVG: coming soon'), isNull);
      expect(StructuredMessage.parse('SVG:M10 10 M20 20'), isNull);
      final wrapped = StructuredMessage.parse('SVG:M10 10 90 90\n10 20') as SvgMessage;
      expect(wrapped.drawing.pathData, 'M10 10 90 90 10 20');
      expect(wrapped.drawing.caption, '');
    });

    test('a drawing over a map carries its map line, and is no map pin', () {
      const text = 'SVG:M55 33l8 8m0-8-8 8\nmap=16/36.9695/-121.9525/c\nAnchored here';
      final m = StructuredMessage.parse(text) as SvgMessage;
      expect(m.drawing.map!.zoom, 16);
      expect(m.drawing.caption, 'Anchored here');
      expect(m.toWire(), text);
      expect(m.position, isNull);
      expect(
        (StructuredMessage.parse('SVG:M0 0 9 9\nmap=3/0/0') as SvgMessage).toWire(),
        'SVG:M0 0 9 9\nmap=3/0/0',
      );
    });

    test('keeps out of SMAZ compression, as cards do', () {
      expect(StructuredMessage.hasPrefix('SVG:$box'), isTrue);
    });

    test('a channel frame gives the sender and a drawing', () {
      final frame = Uint8List.fromList([
        respCodeChannelMsgRecv, 0, 0, txtTypePlain, 1, 0, 0, 0,
        ...utf8.encode('Gus: SVG:$box'),
      ]);
      final message = ChannelMessage.fromFrame(frame)!;
      expect(message.senderName, 'Gus');
      expect(StructuredMessage.parse(message.text), isA<SvgMessage>());
    });

    test('the chat list says what it is', () {
      expect(
        NotificationService.formatNotificationText('SVG:$box'),
        'Sent a drawing',
      );
      expect(
        NotificationService.formatNotificationText('SVG: is a vector format'),
        'SVG: is a vector format',
      );
    });
  });

  group('Location', () {
    test('coordinates only', () {
      final m = StructuredMessage.parse('Location: $graz');
      expect(m, isA<LocationMessage>());
      final loc = m as LocationMessage;
      expect(loc.position, const LatLng(47.070123, 15.440123));
      expect(loc.label, isNull);
      expect(loc.toWire(), 'Location: $graz');
      expect(loc.summary, 'Location');
    });

    test('label then coordinates, newline separated', () {
      final loc = StructuredMessage.parse('Location: SCCARC Picnic\n$graz')
          as LocationMessage;
      expect(loc.label, 'SCCARC Picnic');
      expect(loc.toWire(), 'Location: SCCARC Picnic\n$graz');
      expect(loc.summary, 'Location: SCCARC Picnic');
    });

    test('pipe separated and reordered fields', () {
      final loc = StructuredMessage.parse(
        'location: $graz | Water tap | behind the hut',
      ) as LocationMessage;
      expect(loc.label, 'Water tap');
      expect(loc.note, 'behind the hut');
      expect(loc.toWire(), 'Location: Water tap\n$graz\nbehind the hut');
    });

    test('POI alias and mixed separators', () {
      final loc = StructuredMessage.parse('POI: Pub | $graz\nnote')
          as LocationMessage;
      expect(loc.label, 'Pub');
      expect(loc.note, 'note');
    });

    test('needs a position', () {
      expect(StructuredMessage.parse('Location: home'), isNull);
    });

    test('rejects out-of-range coordinates', () {
      expect(StructuredMessage.parse('Location: 91.000, 15.000'), isNull);
      expect(StructuredMessage.parse('Location: 47.000, 181.000'), isNull);
    });

    test('maps link as the position field', () {
      final loc = StructuredMessage.parse(
        'Location: Hauptplatz\nhttps://www.google.com/maps?q=47.0707,15.4395',
      ) as LocationMessage;
      expect(loc.position, const LatLng(47.0707, 15.4395));
      expect(loc.label, 'Hauptplatz');
    });

    test('sanitises pipes and newlines in free text when building', () {
      const loc = LocationMessage(
        position: LatLng(47.070123, 15.440123),
        label: 'A | B\nC',
      );
      expect(loc.toWire(), 'Location: A / B C\n$graz');
      expect(StructuredMessage.parse(loc.toWire()), isA<LocationMessage>());
    });
  });

  // Owner, 2026-12-08: My location and Point on map can carry a time, past
  // or future, with the sender's offset in it, as the weather format's
  // expires= does; Now adds nothing.
  group('Location: a time', () {
    LocationMessage parse(String wire) =>
        StructuredMessage.parse(wire)! as LocationMessage;

    test('at= is read as a moment, whatever the sender\'s zone', () {
      expect(
        parse('Location: Camp\n$graz\nat=2026-12-08 14:30-08:00').at,
        DateTime.utc(2026, 12, 8, 22, 30),
      );
      expect(
        parse('Location: Camp\n$graz\nat=2026-12-08T14:30+05:30').at,
        DateTime.utc(2026, 12, 8, 9, 0),
      );
      expect(
        parse('Location: Camp\n$graz\nat=2026-12-08 14:30Z').at,
        DateTime.utc(2026, 12, 8, 14, 30),
      );
      expect(
        parse('Location: Camp\n$graz\nat=2026-12-08 14:30-08:00').extensions,
        isEmpty,
      );
    });

    test('goes out in this phone\'s time with its offset, and back', () {
      final at = DateTime.utc(2026, 7, 4, 18, 5);
      final wire = LocationMessage(
        position: const LatLng(47.070123, 15.440123),
        label: 'Camp',
        at: at,
      ).toWire();
      final line = wire.split('\n').last;
      expect(
        line,
        matches(RegExp(r'^at=\d{4}-\d{2}-\d{2} \d{2}:\d{2}[+-]\d{2}:\d{2}$')),
      );
      expect(line, 'at=${ZonedTime.format(at)}');
      expect(parse(wire).at, at);
    });

    test('a time it can\'t read stays as sent', () {
      for (final raw in [
        'yesterday',
        '2026-12-08 14:30',
        '2026-02-30 10:00Z',
        '2026-12-08 24:00Z',
        '2026-12-08 10:00+15:00',
      ]) {
        final loc = parse('Location: Camp\n$graz\nat=$raw');
        expect(loc.at, isNull, reason: raw);
        expect(loc.extensions['at'], raw, reason: raw);
      }
    });

    test('none: no line', () {
      expect(
        const LocationMessage(
          position: LatLng(47.070123, 15.440123),
          label: 'Camp',
        ).toWire(),
        'Location: Camp\n$graz',
      );
    });
  });

  // Issue #621: a place can stop applying, as a notice does; its pin then
  // leaves the map. Times are built in this phone's time, or compared as
  // moments, so any time zone reads them the same.
  group('Location: expires=', () {
    LocationMessage parse(String fields) =>
        StructuredMessage.parse('Location: Road closed\n$graz\n$fields')!
            as LocationMessage;
    final sent = DateTime(2026, 12, 8, 9);

    test("a notice's shapes, as moments", () {
      expect(
        parse('expires=2026-12-08 18:30-08:00').expiresFor(sent)!.toUtc(),
        DateTime.utc(2026, 12, 9, 2, 30),
      );
      expect(
        parse('expires=2026-12-08T18:30Z').expiresFor(sent)!.toUtc(),
        DateTime.utc(2026, 12, 8, 18, 30),
      );
      final zoned = DateTime(2026, 12, 8, 16, 45);
      expect(
        parse('expires=${ZonedTime.format(zoned)}').expiresFor(sent),
        zoned,
      );
      expect(
        parse('expires=2026-12-08 18:30').expiresFor(sent),
        DateTime(2026, 12, 8, 18, 30),
      );
      // A date alone lasts to the end of that day.
      expect(
        parse('expires=2026-12-08').expiresFor(sent),
        DateTime(2026, 12, 9),
      );
    });

    test('a time alone: the first such time after it was sent', () {
      for (final (raw, expected) in [
        ('18:30', DateTime(2026, 12, 8, 18, 30)),
        ('6pm', DateTime(2026, 12, 8, 18)),
        ('6:30 p.m.', DateTime(2026, 12, 8, 18, 30)),
        ('9:00', DateTime(2026, 12, 9, 9)),
        ('7:05am', DateTime(2026, 12, 9, 7, 5)),
      ]) {
        expect(parse('expires=$raw').expiresFor(sent), expected, reason: raw);
      }
      // With its offset: 18:30 where it was sent at 09:00.
      expect(
        parse('expires=18:30-08:00')
            .expiresFor(DateTime.utc(2026, 12, 8, 17))!
            .toUtc(),
        DateTime.utc(2026, 12, 9, 2, 30),
      );
    });

    test("a time alone after the place's own at= when it has one", () {
      final at = DateTime(2026, 12, 8, 20);
      final loc = parse('at=${ZonedTime.format(at)}\nexpires=18:30');
      expect(loc.expiresFor(sent), DateTime(2026, 12, 9, 18, 30));
      expect(
        parse('expires=18:30').expiresFor(sent),
        DateTime(2026, 12, 8, 18, 30),
        reason: 'without at=, after it was sent',
      );
    });

    test('one before at= still decides', () {
      final at = DateTime(2026, 12, 8, 20);
      expect(
        parse('at=${ZonedTime.format(at)}\nexpires=2026-12-08 12:00')
            .expiresFor(sent),
        DateTime(2026, 12, 8, 12),
      );
    });

    test("none, or one it can't read: no expiry, and the line as sent", () {
      expect(parse('at=2026-12-08 14:30Z').expiresFor(sent), isNull);
      for (final raw in [
        'soon',
        '',
        '25:00',
        '2026-02-30',
        '2026-12-08 14:00-16:00',
        '18:30-20:00',
      ]) {
        final loc = parse('expires=$raw');
        expect(loc.expiresFor(sent), isNull, reason: raw);
        expect(loc.extensions, {'expires': raw}, reason: raw);
      }
    });

    test('the card and the wire keep it as sent; MeshTrax writes none', () {
      const wire = 'Location: Road closed\n$graz\nexpires=18:30';
      final loc = StructuredMessage.parse(wire)! as LocationMessage;
      expect(loc.extensions, {'expires': '18:30'});
      expect(loc.toWire(), wire);
      expect(
        const LocationMessage(
          position: LatLng(47.070123, 15.440123),
          label: 'Road closed',
        ).toWire(),
        isNot(contains('expires=')),
      );
    });
  });

  // Martin, 2026-11-26: My location can also send heading, speed and
  // altitude, as short key=value lines, metric on the air.
  group('Location: heading, speed and altitude', () {
    LocationMessage parse(String wire) =>
        StructuredMessage.parse(wire)! as LocationMessage;

    test('go out after the note as alt=, hdg= and spd=, metric', () {
      const loc = LocationMessage(
        position: LatLng(47.070123, 15.440123),
        label: LocationMessage.myLocationLabel,
        note: 'at the trailhead',
        altitude: 35.4,
        heading: 269.6,
        speed: 15 / 3.6,
      );
      expect(
        loc.toWire(),
        'Location: My location\n$graz\nat the trailhead\n'
        'alt=35m\nhdg=270\nspd=15km/h',
      );
    });

    test('read back, and nothing is left over', () {
      final loc = parse('Location: My location\n$graz\nalt=35m\nhdg=270\n'
          'spd=15km/h');
      expect(loc.isSendersOwn, isTrue);
      expect(loc.altitude, 35);
      expect(loc.heading, 270);
      expect(loc.speed, closeTo(15 / 3.6, 1e-9));
      expect(loc.isStill, isFalse);
      expect(loc.extensions, isEmpty);
    });

    test('standing still: a speed of 0 and no heading', () {
      final loc = parse('Location: My location\n$graz\nspd=0km/h');
      expect(loc.speed, 0);
      expect(loc.isStill, isTrue);
      expect(loc.toWire(), 'Location: My location\n$graz\nspd=0km/h');
    });

    test('other units, any case, spaces and no unit read too', () {
      LocationMessage read(String fields) => parse('Location: $graz\n$fields');
      expect(read('alt=115ft').altitude, closeTo(35.05, 0.01));
      expect(read('alt=-86').altitude, -86);
      expect(read('alt=35 M').altitude, 35);
      expect(read('spd=9mph').speed, closeTo(4.023, 0.001));
      expect(read('spd=8kn').speed, closeTo(4.116, 0.001));
      expect(read('spd=4.2m/s').speed, 4.2);
      expect(read('spd=15').speed, closeTo(15 / 3.6, 1e-9));
      expect(read('hdg=90°').heading, 90);
      expect(read('hdg=360').heading, 0);
    });

    test("a value it can't read stays, shown as sent", () {
      final loc = parse('Location: $graz\nalt=high\nhdg=400\nspd=-3km/h\n'
          'spd2=fast');
      expect(loc.altitude, isNull);
      expect(loc.heading, isNull);
      expect(loc.speed, isNull);
      expect(loc.extensions, {
        'alt': 'high',
        'hdg': '400',
        'spd': '-3km/h',
        'spd2': 'fast',
      });
    });

    test('an SOS keeps them as it always did (not now, 2026-11-26)', () {
      final sos = StructuredMessage.parse('SOS: Help\n$graz\nalt=35m')!
          as SosMessage;
      expect(sos.extensions, {'alt': '35m'});
    });
  });

  group('SOS', () {
    test('round trip', () {
      const sos = SosMessage(
        position: LatLng(47.070123, 15.440123),
        text: 'Broken leg, need help',
      );
      expect(sos.toWire(), 'SOS: Broken leg, need help\n$graz');
      final back = StructuredMessage.parse(sos.toWire()) as SosMessage;
      expect(back.text, 'Broken leg, need help');
      expect(back.position, sos.position);
      expect(back.summary, 'SOS: Broken leg, need help');
    });

    test('needs a position', () {
      expect(StructuredMessage.parse('SOS: help'), isNull);
    });

    // The cancel and the Got it are plain English text on the air, so any
    // app shows them and anyone can type them.
    test('"SOS cancelled" as anyone may type it is a cancel', () {
      expect(SosMessage.cancelText, 'SOS cancelled');
      expect(SosMessage.gotItText, 'Got it');
      for (final text in [
        'SOS cancelled',
        'sos cancelled.',
        'SOS canceled!',
        'SOS CANCELLED\nall good, back at the car',
        '@[Gus]\n>SOS: Broke..\nSOS cancelled',
      ]) {
        expect(SosMessage.isCancel(text), isTrue, reason: text);
      }
      for (final text in [
        'SOS cancelled? are you ok',
        'Is the SOS cancelled',
        'SOS: cancelled',
        'cancelled',
        'SOS',
      ]) {
        expect(SosMessage.isCancel(text), isFalse, reason: text);
      }
      expect(StructuredMessage.parse('SOS cancelled'), isNull,
          reason: 'a cancel is no SOS card');
    });

    test('a repeat is the same SOS with the latest position', () {
      const first = SosMessage(
        position: LatLng(36.460000, -116.870000),
        text: 'Broken leg',
      );
      const repeat = SosMessage(
        position: LatLng(36.461234, -116.870000),
        text: 'Broken leg',
      );
      expect(first.toWire(), 'SOS: Broken leg\n36.460000, -116.870000');
      expect(repeat.toWire(), 'SOS: Broken leg\n36.461234, -116.870000');
    });
  });

  group('Event', () {
    test('full event round trip', () {
      final e = EventMessage(
        title: 'Mesh meetup',
        when: EventWhen(
          start: DateTime(2026, 10, 18, 14, 0),
          end: DateTime(2026, 10, 18, 16, 0),
        ),
        place: 'Hauptplatz',
        position: const LatLng(47.070123, 15.440123),
      );
      expect(
        e.toWire(),
        'Event: Mesh meetup\n2026-10-18 14:00-16:00\nHauptplatz\n$graz',
      );
      final back = StructuredMessage.parse(e.toWire()) as EventMessage;
      expect(back.title, 'Mesh meetup');
      expect(back.when.start, DateTime(2026, 10, 18, 14));
      expect(back.when.end, DateTime(2026, 10, 18, 16));
      expect(back.when.allDay, isFalse);
      expect(back.place, 'Hauptplatz');
      expect(back.position, e.position);
      expect(back.summary, 'Event: Mesh meetup');
    });

    test('every when shape', () {
      final cases = <String, EventWhen>{
        '2026-10-18': EventWhen(start: DateTime(2026, 10, 18), allDay: true),
        '2026-10-18 - 2026-10-19': EventWhen(
          start: DateTime(2026, 10, 18),
          end: DateTime(2026, 10, 19),
          allDay: true,
        ),
        '2026-10-18 14:00': EventWhen(start: DateTime(2026, 10, 18, 14)),
        '2026-10-18 14:00-16:00': EventWhen(
          start: DateTime(2026, 10, 18, 14),
          end: DateTime(2026, 10, 18, 16),
        ),
        '2026-10-18 22:00 - 2026-10-19 02:00': EventWhen(
          start: DateTime(2026, 10, 18, 22),
          end: DateTime(2026, 10, 19, 2),
        ),
      };
      cases.forEach((wire, expected) {
        final parsed = EventWhen.parse(wire);
        expect(parsed, isNotNull, reason: wire);
        expect(parsed!.start, expected.start, reason: wire);
        expect(parsed.end, expected.end, reason: wire);
        expect(parsed.allDay, expected.allDay, reason: wire);
        expect(parsed.toWire(), wire);
      });
    });

    test('tolerant when forms', () {
      expect(EventWhen.parse('2026-10-18T14:00')!.start,
          DateTime(2026, 10, 18, 14));
      expect(EventWhen.parse('2026-10-18 14:00 – 16:00')!.end,
          DateTime(2026, 10, 18, 16));
      expect(EventWhen.parse('2026-10-18 9:05')!.start,
          DateTime(2026, 10, 18, 9, 5));
      expect(EventWhen.parse('2026-13-18'), isNull);
      expect(EventWhen.parse('2026-02-30'), isNull);
      expect(EventWhen.parse('2026-10-18 25:00'), isNull);
    });

    test('reordered and partial lines', () {
      final a = StructuredMessage.parse('Event: 2026-10-18 14:00\nMesh meetup')
          as EventMessage;
      expect(a.title, 'Mesh meetup');
      expect(a.place, isNull);
      final b = StructuredMessage.parse(
        'Event: Fieldday | 2026-10-18 - 2026-10-19 | Schöckl',
      ) as EventMessage;
      expect(b.when.allDay, isTrue);
      expect(b.place, 'Schöckl');
    });

    test('a casual sentence stays plain', () {
      expect(StructuredMessage.parse('Event: see you at 5'), isNull);
    });

    test('link, unknown extension and extra text are kept', () {
      final e = StructuredMessage.parse(
        'Event: Meetup\n2026-10-18\nalt=420\nhttps://example.org/x\nbring cake\nand chairs',
      ) as EventMessage;
      expect(e.link, 'https://example.org/x');
      expect(e.extensions, {'alt': '420'});
      expect(e.place, 'bring cake');
      expect(e.extraText, ['and chairs']);
      expect(
        e.toWire(),
        'Event: Meetup\n2026-10-18\nbring cake\nhttps://example.org/x\nalt=420\nand chairs',
      );
    });

    test('effectiveEnd for pinning', () {
      expect(
        EventWhen(start: DateTime(2026, 10, 18, 14)).effectiveEnd,
        DateTime(2026, 10, 18, 15),
      );
      expect(
        EventWhen(start: DateTime(2026, 10, 18), allDay: true).effectiveEnd,
        DateTime(2026, 10, 19),
      );
    });
  });

  group('Notice', () {
    test('headline and further lines', () {
      final n = StructuredMessage.parse(
        'Notice: Repeater F857 down Saturday\nBack Sunday noon',
      ) as NoticeMessage;
      expect(n.headline, 'Repeater F857 down Saturday');
      expect(n.lines, ['Repeater F857 down Saturday', 'Back Sunday noon']);
      expect(n.summary, 'Notice: Repeater F857 down Saturday');
      expect(n.toWire(), 'Notice: Repeater F857 down Saturday\nBack Sunday noon');
    });

    test('empty notice is plain', () {
      expect(StructuredMessage.parse('Notice:'), isNull);
    });

    test('expires with a time round-trips', () {
      final n = StructuredMessage.parse(
        'Notice: Road closed\nexpires=2026-10-30 18:00',
      ) as NoticeMessage;
      expect(n.expires, DateTime(2026, 10, 30, 18));
      expect(n.extensions, isEmpty);
      expect(n.isExpired(DateTime(2026, 10, 30, 17, 59), null), isFalse);
      expect(n.isExpired(DateTime(2026, 10, 30, 18), null), isTrue);
      expect(n.toWire(), 'Notice: Road closed\nexpires=2026-10-30 18:00');
    });

    test('a date alone expires at the end of that day', () {
      final n = StructuredMessage.parse('Notice: Net tonight\nexpires=2026-10-30')
          as NoticeMessage;
      expect(n.expires, DateTime(2026, 10, 31));
      expect(n.expiresAtDayEnd, isTrue);
      expect(n.expiryDay, DateTime(2026, 10, 30));
      expect(n.toWire(), 'Notice: Net tonight\nexpires=2026-10-30');
    });

    test('a malformed expires is kept as an extension', () {
      final n = StructuredMessage.parse('Notice: Hi\nexpires=soon')
          as NoticeMessage;
      expect(n.expires, isNull);
      expect(n.extensions, {'expires': 'soon'});
    });

    test('a time alone expires at the first such time after it was sent', () {
      final n = StructuredMessage.parse(
        'Notice: 🕕 Thursday Night Net\n'
        'Tonight at 6 pm on Channel 7\n'
        'expires=18:30',
      ) as NoticeMessage;
      expect(n.lines, ['🕕 Thursday Night Net', 'Tonight at 6 pm on Channel 7']);
      expect(n.expires, isNull);
      expect(n.extensions, isEmpty);
      final sent = DateTime(2026, 12, 10, 17);
      expect(n.expiresFor(sent), DateTime(2026, 12, 10, 18, 30));
      expect(n.isExpired(DateTime(2026, 12, 10, 18, 29), sent), isFalse);
      expect(n.isExpired(DateTime(2026, 12, 10, 18, 30), sent), isTrue);
      // With no send time to go by, no expiry.
      expect(n.expiresFor(null), isNull);
      expect(n.toWire(), endsWith('\nexpires=18:30'));
      final back = StructuredMessage.parse(n.toWire()) as NoticeMessage;
      expect(back.expiresFor(sent), DateTime(2026, 12, 10, 18, 30));
    });

    test('a time alone past midnight is the next day', () {
      final n = StructuredMessage.parse('Notice: Late net\nexpires=01:00')
          as NoticeMessage;
      expect(
        n.expiresFor(DateTime(2026, 12, 10, 23)),
        DateTime(2026, 12, 11, 1),
      );
    });

    test('a time alone reads 12-hour times too', () {
      final sent = DateTime(2026, 12, 10, 0, 0);
      for (final (raw, hour, minute) in const [
        ('6:30pm', 18, 30),
        ('6pm', 18, 0),
        ('6:30 PM', 18, 30),
        ('6 p.m.', 18, 0),
        ('9am', 9, 0),
        ('12am', 0, 0),
        ('12:15pm', 12, 15),
        ('7:05', 7, 5),
      ]) {
        final n = StructuredMessage.parse('Notice: Net\nexpires=$raw')
            as NoticeMessage;
        final at = n.expiresFor(sent)!;
        expect((at.hour, at.minute), (hour, minute), reason: raw);
        expect(n.toWire(), endsWith(
          'expires=${hour.toString().padLeft(2, '0')}:'
          '${minute.toString().padLeft(2, '0')}',
        ), reason: raw);
      }
    });

    test('a time alone with its offset from UTC', () {
      final n = StructuredMessage.parse('Notice: Net\nexpires=18:30-08:00')
          as NoticeMessage;
      // Sent at 17:00 at -08:00.
      expect(
        n.expiresFor(DateTime.utc(2026, 12, 11, 1)),
        DateTime.utc(2026, 12, 11, 2, 30).toLocal(),
      );
      expect(n.toWire(), endsWith('expires=18:30-08:00'));
    });

    test('a time alone that is no time stays an extension', () {
      for (final raw in ['25:00', '18:60', '13pm', '0am', '18:30-20:00']) {
        final n = StructuredMessage.parse('Notice: Net\nexpires=$raw')
            as NoticeMessage;
        expect(n.expiryClock, isNull, reason: raw);
        expect(n.extensions, {'expires': raw}, reason: raw);
      }
    });

    test('a weather report with a time alone goes stale then', () {
      final w = StructuredMessage.parse(
        'Weather: Now\nt=12C\nexpires=18:30',
      ) as WeatherMessage;
      expect(
        w.staleAt(DateTime(2026, 12, 10, 17)),
        DateTime(2026, 12, 10, 18, 30),
      );
      expect(w.toWire(), endsWith('expires=18:30'));
    });

    test('a date line stays in the text', () {
      final n = StructuredMessage.parse('Notice: Field day\n2026-10-30\nBring food')
          as NoticeMessage;
      expect(n.lines, ['Field day', '2026-10-30', 'Bring food']);
      expect(n.expires, isNull);
    });
  });

  group('Alerts and weather (docs/proposals/weather-format.md)', () {
    const tornado = 'Alert: Tornado Warning till 4:45 PM\n'
        'Take shelter now. Norman, Moore\n'
        '35.220, -97.440\n'
        'expires=2026-11-18 16:45-06:00\n'
        'wx=TO.W\n'
        'id=K7Q2';

    test("the proposal's warning: an alert notice with its keys taken out",
        () {
      final n = StructuredMessage.parse(tornado)! as NoticeMessage;
      expect(n.alert, isTrue);
      expect(n.isAlert, isTrue);
      expect(n.keyword, 'Alert');
      expect(n.summary, 'Alert: Tornado Warning till 4:45 PM');
      expect(n.lines,
          ['Tornado Warning till 4:45 PM', 'Take shelter now. Norman, Moore']);
      expect(n.position, const LatLng(35.220, -97.440));
      expect(n.wx.toString(), 'TO.W');
      expect(n.level, WxLevel.warning);
      expect(n.alertId, 'K7Q2');
      expect(n.act, AlertAct.issue);
      expect(n.expires, DateTime.utc(2026, 11, 18, 22, 45).toLocal());
      expect(n.zonedExpiry, isTrue);
      expect(n.expiresAtDayEnd, isFalse);
      expect(n.extensions, isEmpty);
      expect(n.notifies, isTrue);
    });

    test('an alert goes back out as Alert:, the same moment and keys', () {
      final n = StructuredMessage.parse(tornado)! as NoticeMessage;
      final wire = n.toWire();
      expect(wire, startsWith('Alert: Tornado Warning till 4:45 PM\n'));
      expect(wire, contains('expires=${ZonedTime.format(n.expires!)}'));
      expect(wire, contains('wx=TO.W\nid=K7Q2'));
      final back = StructuredMessage.parse(wire)! as NoticeMessage;
      expect(back.expires, n.expires);
      expect(back.zonedExpiry, isTrue);
      expect(back.toWire(), wire);
    });

    test('a Notice: with wx= stays a notice, at its level', () {
      final n = StructuredMessage.parse(
        'Notice: Winter Storm Watch Fri-Sat\n'
        '30-60cm above 1500m, gusts 80 km/h\n'
        'expires=2026-11-21 18:00-07:00\n'
        'wx=WS.A\n'
        'id=WS31',
      )! as NoticeMessage;
      expect(n.alert, isFalse);
      expect(n.isAlert, isTrue);
      expect(n.keyword, 'Notice');
      expect(n.summary, 'Notice: Winter Storm Watch Fri-Sat');
      expect(n.level, WxLevel.watch);
      expect(n.toWire(), startsWith('Notice: '));
    });

    test('an Alert: without wx= is a general alert, pinned as a warning', () {
      final n = StructuredMessage.parse('Alert: Boil water\nexpires=2026-11-19')!
          as NoticeMessage;
      expect(n.isAlert, isTrue);
      expect(n.wx, isNull);
      expect(n.level, WxLevel.warning);
      expect(n.expiresAtDayEnd, isTrue);
      expect(n.toWire(), 'Alert: Boil water\nexpires=2026-11-19');
    });

    test('act=, src= and id= on any notice; r= stays as sent', () {
      NoticeMessage read(String keys) =>
          StructuredMessage.parse('Notice: Net\n$keys')! as NoticeMessage;
      expect(read('act=upd').act, AlertAct.update);
      expect(read('act=CAN').act, AlertAct.cancel);
      expect(read('act=test').act, AlertAct.test);
      expect(read('act=new').act, AlertAct.issue);
      final n = read('id=N1\nsrc=NWS Norman\nr=25km');
      expect(n.alertId, 'N1');
      expect(n.source, 'NWS Norman');
      expect(n.isAlert, isFalse);
      expect(n.extensions, {'r': '25km'});
      expect(n.toWire(), 'Notice: Net\nid=N1\nsrc=NWS Norman\nr=25km');
      expect(read('id=N1\nact=can').toWire(), 'Notice: Net\nid=N1\nact=can');
    });

    test("a value it can't read stays as sent, and reads as new", () {
      final n = StructuredMessage.parse(
        'Alert: Storm\nwx=tornado\nid=TOOLONGID9\nact=maybe\nsrc=',
      )! as NoticeMessage;
      expect(n.wx, isNull);
      expect(n.alertId, isNull);
      expect(n.act, AlertAct.issue);
      expect(n.source, isNull);
      expect(n.extensions, {
        'wx': 'tornado',
        'id': 'TOOLONGID9',
        'act': 'maybe',
        'src': '',
      });
    });

    test('an event code it does not know keeps its level; any case', () {
      final n = StructuredMessage.parse('Notice: Odd\nwx=qq.y')!
          as NoticeMessage;
      expect(n.wx!.event, 'QQ');
      expect(n.level, WxLevel.advisory);
      expect(n.extensions, isEmpty);
    });

    test('cancels, tests and reports never notify', () {
      NoticeMessage read(String act) => StructuredMessage.parse(
            'Alert: Tornado Warning cancelled\nwx=TO.W\nid=K7Q2\nact=$act',
          )! as NoticeMessage;
      expect(read('upd').notifies, isTrue);
      expect(read('can').notifies, isFalse);
      expect(read('test').notifies, isFalse);
      expect(StructuredMessage.parse('Weather: KOKC now\nt=14C')!.notifies,
          isFalse);
      expect(StructuredMessage.parse('Notice: hi')!.notifies, isTrue);
    });

    test('expires= offsets: whole, half and quarter hours', () {
      for (final (offset, utc) in [
        ('-06:00', DateTime.utc(2026, 11, 18, 22, 45)),
        ('+05:30', DateTime.utc(2026, 11, 18, 11, 15)),
        ('+05:45', DateTime.utc(2026, 11, 18, 11, 0)),
        ('+00:00', DateTime.utc(2026, 11, 18, 16, 45)),
      ]) {
        final n = StructuredMessage.parse(
          'Alert: x\nexpires=2026-11-18 16:45$offset',
        )! as NoticeMessage;
        expect(n.expires, utc.toLocal(), reason: offset);
        expect(n.expires!.isUtc, isFalse, reason: 'shown in local time');
      }
    });

    test('a zoned midnight is a time, not the end of a day', () {
      final n = StructuredMessage.parse(
        'Notice: Net\nexpires=2026-11-18 00:00+01:00',
      )! as NoticeMessage;
      expect(n.expiresAtDayEnd, isFalse);
      expect(n.expires, DateTime.utc(2026, 11, 17, 23).toLocal());
      final local = StructuredMessage.parse('Notice: Net\nexpires=2026-11-18 00:00')!
          as NoticeMessage;
      expect(local.expiresAtDayEnd, isFalse);
      expect(local.toWire(), 'Notice: Net\nexpires=2026-11-18 00:00');
    });

    test('hasPrefix: Alert, Weather and Wx stay out of compression', () {
      expect(StructuredMessage.hasPrefix('Alert: x'), isTrue);
      expect(StructuredMessage.hasPrefix('Weather: x'), isTrue);
      expect(StructuredMessage.hasPrefix('wx: x'), isTrue);
      expect(StructuredMessage.hasPrefix('@[Bob] WX : x'), isTrue);
    });

    test("the proposal's report: its readings kept in order, as sent", () {
      final w = StructuredMessage.parse(
        'Weather: KOKC now\n'
        't=14C|rh=82%|w=NW 18kmh g30\n'
        'p=1012hPa falling|sky=overcast\n'
        'id=OBS',
      )! as WeatherMessage;
      expect(w.keyword, 'Weather');
      expect(w.summary, 'Weather: KOKC now');
      expect(w.headline, 'KOKC now');
      expect(w.values.keys, ['t', 'rh', 'w', 'p', 'sky']);
      expect(w.values['w'], 'NW 18kmh g30');
      expect(w.values['p'], '1012hPa falling');
      expect(w.alertId, 'OBS');
      expect(w.period, isNull);
      expect(w.extensions, isEmpty);
      final back = StructuredMessage.parse(w.toWire())! as WeatherMessage;
      expect(back.values, w.values);
      expect(back.alertId, 'OBS');
    });

    test('Wx: is read; Weather: is written', () {
      final w = StructuredMessage.parse('Wx: nice day\nt=21C')!;
      expect(w, isA<WeatherMessage>());
      expect(w.toWire(), 'Weather: nice day\nt=21C');
    });

    test("a forecast's date line is its period; other keys stay", () {
      final w = StructuredMessage.parse(
        'Weather: Tonight\n'
        'Rain, heavy at times. Low 7C\n'
        '2026-11-18\n'
        'lo=7C|pop=90%|rain=15mm\n'
        'id=FC1\n'
        'src=NWS',
      )! as WeatherMessage;
      expect(w.lines, ['Tonight', 'Rain, heavy at times. Low 7C']);
      expect(w.period!.start, DateTime(2026, 11, 18));
      expect(w.period!.allDay, isTrue);
      expect(w.values, {'lo': '7C', 'pop': '90%', 'rain': '15mm'});
      expect(w.extensions, {'src': 'NWS'});
      expect(
        w.toWire(),
        'Weather: Tonight\nRain, heavy at times. Low 7C\n2026-11-18\n'
        'lo=7C|pop=90%|rain=15mm\nid=FC1\nsrc=NWS',
      );
    });

    test('"Weather:" with no readings or id= is a person talking', () {
      expect(StructuredMessage.parse('Weather: looks great, hike?'), isNull);
      expect(StructuredMessage.parse('Wx: nice day'), isNull);
      expect(StructuredMessage.parse('Weather: KOKC\nid=OBS'), isNotNull);
    });

    test('a report goes stale at its expiry, its period, or 3 hours on', () {
      final sent = DateTime(2026, 11, 18, 9);
      WeatherMessage read(String extra) =>
          StructuredMessage.parse('Weather: x\n$extra')! as WeatherMessage;
      expect(read('t=1C').staleAt(sent), DateTime(2026, 11, 18, 12));
      expect(read('2026-11-18\nt=1C').staleAt(sent), DateTime(2026, 11, 19));
      expect(read('expires=2026-11-18 10:30\nt=1C').staleAt(sent),
          DateTime(2026, 11, 18, 10, 30));
    });

    test('sun= says when it is night', () {
      final w = StructuredMessage.parse('Weather: x\nt=1C|sun=07:12-16:45')!
          as WeatherMessage;
      expect(w.isNightAt(DateTime(2026, 11, 18, 7, 11)), isTrue);
      expect(w.isNightAt(DateTime(2026, 11, 18, 12)), isFalse);
      expect(w.isNightAt(DateTime(2026, 11, 18, 16, 45)), isTrue);
      expect(
        (StructuredMessage.parse('Weather: x\nt=1C')! as WeatherMessage)
            .isNightAt(DateTime(2026, 11, 18, 23)),
        isFalse,
      );
    });

    test('a headline is required, as on a notice', () {
      expect(StructuredMessage.parse('Weather: t=14C'), isNull);
      expect(StructuredMessage.parse('Alert:'), isNull);
    });
  });

  group('room announcements', () {
    test('a post in the format is its own type', () {
      expect(
        StructuredMessage.parseAnnouncement('Event: Meetup\n2026-10-30 18:00'),
        isA<EventMessage>(),
      );
      final n = StructuredMessage.parseAnnouncement(
        'Notice: Road closed\nexpires=2026-10-30',
      ) as NoticeMessage;
      expect(n.announcement, isFalse);
      expect(n.expires, DateTime(2026, 10, 31));
    });

    test('anything else is an announcement with every line kept', () {
      final n = StructuredMessage.parseAnnouncement(
        'Welcome!\nRules: https://example.com/rules\nEvent: soon',
      ) as NoticeMessage;
      expect(n.announcement, isTrue);
      expect(n.lines, [
        'Welcome!',
        'Rules: https://example.com/rules',
        'Event: soon',
      ]);
      expect(n.summary, 'Welcome!');
    });

    test('an empty post is nothing', () {
      expect(StructuredMessage.parseAnnouncement('  \n '), isNull);
    });
  });

  group('markup and prefixes', () {
    test('parses after a mention and after reply markup', () {
      expect(StructuredMessage.parse('@[Bob] Location: $graz'),
          isA<LocationMessage>());
      expect(StructuredMessage.parse('@[Bob]\n>hi there..\nLocation: $graz'),
          isA<LocationMessage>());
      expect(StructuredMessage.parse('@[Bob] re:hi there…Location: $graz'),
          isA<LocationMessage>());
    });

    test('hasPrefix looks past a mention', () {
      expect(StructuredMessage.hasPrefix('@[Bob] Event: x'), isTrue);
      expect(StructuredMessage.hasPrefix('m:47.1,15.4|x|poi'), isTrue);
      expect(StructuredMessage.hasPrefix('hello'), isFalse);
      expect(StructuredMessage.hasPrefix(graz), isFalse);
    });

    test('unknown keyword stays plain', () {
      expect(StructuredMessage.parse('Bulletin: $graz'), isNull);
      expect(StructuredMessage.parse('Bulletin: Road closed'), isNull);
    });
  });

  group('inbound without keyword', () {
    test('legacy m: markers from meshcore-open and MeshTrax', () {
      final a = StructuredMessage.parse('m:47.070123,15.440123|Parking|poi')
          as LocationMessage;
      expect(a.label, 'Parking');
      expect(a.position, const LatLng(47.070123, 15.440123));
      final b = StructuredMessage.parse('m:47.070123,15.440123||poi')
          as LocationMessage;
      expect(b.label, isNull);
      expect(StructuredMessage.parse('m:91,0|x|poi'), isNull);
    });

    test('bare coordinates, with and without a label line', () {
      final a = StructuredMessage.parse(graz) as LocationMessage;
      expect(a.label, isNull);
      final b = StructuredMessage.parse('Hauptplatz\n$graz') as LocationMessage;
      expect(b.label, 'Hauptplatz');
    });

    test('maps links and geo URIs', () {
      final g = StructuredMessage.parse(
        'https://www.google.com/maps/place/Hauptplatz/@47.0707,15.4395,17z',
      ) as LocationMessage;
      expect(g.label, 'Hauptplatz');
      final geo = StructuredMessage.parse('geo:47.0707,15.4395') as LocationMessage;
      expect(geo.position, const LatLng(47.0707, 15.4395));
    });

    test('a maps link with a malformed % escape is plain text', () {
      for (final text in [
        'geo:1,1?q=%zz',
        'geo:0,0?q=%',
        'https://www.google.com/maps?q=%FF',
        'https://maps.apple.com/?q=%FF&ll=1,1',
        'https://www.google.com/maps/place/%FF/@1,1',
        'Location: Hut | geo:1,1?q=%zz',
        'Hut\nhttps://www.google.com/maps/place/%FF/@1,1',
      ]) {
        expect(StructuredMessage.parse(text), isNull, reason: text);
      }
    });

    test('a short link carries no position: plain text, or just a link', () {
      expect(StructuredMessage.parse('https://maps.app.goo.gl/AbCdEf'), isNull);
      expect(StructuredMessage.parse('Hut\ngoo.gl/maps/AbCdEf'), isNull);
      expect(
        StructuredMessage.parse(
          'Location: Hut | https://maps.app.goo.gl/AbCdEf',
        ),
        isNull,
      );
      final event = StructuredMessage.parse(
        'Event: Net\n2026-10-18 19:00\nhttps://maps.app.goo.gl/AbCdEf',
      ) as EventMessage;
      expect(event.position, isNull);
      expect(event.link, 'https://maps.app.goo.gl/AbCdEf');
    });

    test('ordinary text with inline coordinates in a long message is plain', () {
      expect(
        StructuredMessage.parse('a\nb\nc\nmeet at $graz'),
        isNull,
      );
    });

    test('Google Calendar share', () {
      final e = StructuredMessage.parse(
        'SCCARC Board Zoom\nOct 15  •  5 – 6 PM  •  View details & RSVP https://calendar.app.google/nsnPfzPVoxmm3DBDA',
        now: DateTime(2026, 10, 1),
      ) as EventMessage;
      expect(e.title, 'SCCARC Board Zoom');
      expect(e.when.start, DateTime(2026, 10, 15, 17));
      expect(e.when.end, DateTime(2026, 10, 15, 18));
      expect(e.link, 'https://calendar.app.google/nsnPfzPVoxmm3DBDA');
      expect(
        e.toWire(),
        'Event: SCCARC Board Zoom\n2026-10-15 17:00-18:00\nhttps://calendar.app.google/nsnPfzPVoxmm3DBDA',
      );
    });

    test('plain text is plain', () {
      expect(StructuredMessage.parse('hello there'), isNull);
      expect(StructuredMessage.parse(''), isNull);
    });
  });

  test('coordinatePattern finds standalone tokens only', () {
    final found = StructuredMessage.coordinatePattern
        .allMatches('see $graz and 1.5,2.5 and v47.070123, 15.440123')
        .map((m) => m.group(0))
        .toList();
    expect(found, [graz]);
  });

  test('EventWhen.dayCount', () {
    int days(String field) => EventWhen.parse(field)!.dayCount;
    expect(days('2026-10-20'), 1);
    expect(days('2026-10-20 18:00-20:00'), 1);
    expect(days('2026-10-20 - 2026-10-22'), 3);
    expect(days('2026-10-30 - 2026-11-02'), 4);
    // Across the end of daylight saving time (US, Nov 1 2026).
    expect(days('2026-10-31 - 2026-11-02'), 3);
    // Overnight but shorter than a day stays one day.
    expect(days('2026-10-20 22:00-02:00'), 1);
    expect(days('2026-10-20 18:00 - 2026-10-22 09:00'), 3);
  });

  group('meshcore:// share links', () {
    final secret = 'a1' * 16;
    final key = 'C0FFEE${'ab' * 29}';
    final channel = 'meshcore://channel/add?name=%23hike&secret=$secret';
    String contact(int type, [String name = 'Watsonville%20BBS']) =>
        'meshcore://contact/add?name=$name&public_key=$key&type=$type';

    test('a channel link alone', () {
      final m = StructuredMessage.parse(channel) as ShareMessage;
      expect(m.kind, ShareKind.channel);
      expect(m.name, '#hike');
      expect(m.keyHex, secret);
      expect(m.url, channel);
      expect(m.note, isNull);
      expect(m.summary, 'Channel: #hike');
      expect(m.toWire(), channel);
    });

    test('contact types map to kinds', () {
      final kinds = {
        1: ShareKind.contact,
        2: ShareKind.repeater,
        3: ShareKind.room,
        4: ShareKind.sensor,
        9: ShareKind.contact,
      };
      kinds.forEach((type, kind) {
        final m = StructuredMessage.parse(contact(type)) as ShareMessage;
        expect(m.kind, kind, reason: 'type $type');
        expect(m.name, 'Watsonville BBS');
        expect(m.keyHex, key);
      });
      expect(
        (StructuredMessage.parse(contact(3)) as ShareMessage).summary,
        'Room: Watsonville BBS',
      );
    });

    test('text around the link becomes the note', () {
      final m = StructuredMessage.parse(
        'Join our hike channel!\n$channel\nsee you there',
      ) as ShareMessage;
      expect(m.note, 'Join our hike channel!');
      expect(m.extraText, ['see you there']);
      expect(m.toWire(), 'Join our hike channel!\n$channel\nsee you there');
    });

    test('a reply mention in front still makes a card', () {
      expect(StructuredMessage.parse('@[Bob] ${contact(1)}'), isA<ShareMessage>());
    });

    test('emoji names decode', () {
      final m = StructuredMessage.parse(
        contact(1, Uri.encodeComponent('🚲 Ride')),
      ) as ShareMessage;
      expect(m.name, '🚲 Ride');
    });

    test('a bad escape keeps the contact without a name', () {
      final m = StructuredMessage.parse(contact(1, '%E0%A4%A')) as ShareMessage;
      expect(m.name, '');
      expect(m.summary, 'Contact');
    });

    test('invalid or embedded links stay text', () {
      // Secret is not 32 hex characters.
      expect(
        StructuredMessage.parse('meshcore://channel/add?name=x&secret=abcd'),
        isNull,
      );
      expect(
        StructuredMessage.parse('meshcore://contact/add?name=x&public_key=ab'),
        isNull,
      );
      // A bad % escape in a channel name.
      expect(
        StructuredMessage.parse(
            'meshcore://channel/add?name=%E0%A4%A&secret=$secret'),
        isNull,
      );
      // Inside a sentence, or more than two lines of text around it.
      expect(StructuredMessage.parse('join $channel tonight'), isNull);
      expect(StructuredMessage.parse('a\nb\nc\n$channel'), isNull);
      // Two links.
      expect(StructuredMessage.parse('$channel\n${contact(1)}'), isNull);
    });
  });


  // As people posted them in November 2026, on Public and in a room: the key
  // in either case, the type, the node name. Made-up keys and names.
  group('contacts as text', () {
    final key = 'A1B2C3D4' * 8;
    const name = 'TRAIL HANDHELD | 2 💯';
    final line = '<$key:1:$name>';

    test('becomes a contact card that reads as it came', () {
      final m = StructuredMessage.parse(line) as ShareMessage;
      expect(m.kind, ShareKind.contact);
      expect(m.name, name);
      expect(m.keyHex, key.toLowerCase());
      expect(m.note, isNull);
      expect(m.toWire(), line);
      // The Add button hands this link to the import code.
      final link = MeshCoreQr.parseContactQr(m.url)!;
      expect(link.pubKeyHex, key.toLowerCase());
      expect(link.name, name);
      expect(link.type, 1);
    });

    test('lowercase hex, and a repeater', () {
      final m = StructuredMessage.parse(
        '<${key.toLowerCase()}:2:Ridge Top Repeater>',
      ) as ShareMessage;
      expect(m.kind, ShareKind.repeater);
      expect(m.name, 'Ridge Top Repeater');
    });

    test('a line of text with it becomes the note', () {
      final m = StructuredMessage.parse('add me\n$line') as ShareMessage;
      expect(m.note, 'add me');
      expect(m.toWire(), 'add me\n$line');
    });

    test('after a mention', () {
      expect(StructuredMessage.parse('@[Bob] $line'), isA<ShareMessage>());
    });

    test('text beside it on its line becomes the note', () {
      // As seen on Public: the code pasted, then a word typed after it.
      const repeater = '4000💥 RIDGE & VALLEY';
      final code = '<${key.toLowerCase()}:2:$repeater>';
      final after =
          StructuredMessage.parse('$code more testing') as ShareMessage;
      expect(after.kind, ShareKind.repeater);
      expect(after.name, repeater);
      expect(after.keyHex, key.toLowerCase());
      expect(after.note, 'more testing');
      expect(after.textForm, code);
      final again = StructuredMessage.parse(after.toWire()) as ShareMessage;
      expect((again.name, again.note), (repeater, 'more testing'));

      expect(
        (StructuredMessage.parse('our repeater: $code') as ShareMessage).note,
        'our repeater:',
      );
      final inside = StructuredMessage.parse(
        'add me $line thanks\nsee you',
      ) as ShareMessage;
      expect(inside.name, name);
      expect(inside.note, 'add me thanks');
      expect(inside.extraText, ['see you']);
    });

    test('anything else stays text', () {
      // Two in one line.
      expect(StructuredMessage.parse('$line or $line'), isNull);
      // A type that is not a node.
      expect(StructuredMessage.parse('<$key:7:$name>'), isNull);
      // A short key, or no name.
      expect(StructuredMessage.parse('<${key.substring(2)}:1:$name>'), isNull);
      expect(StructuredMessage.parse('<$key:1:>'), isNull);
      // Two of them.
      expect(StructuredMessage.parse('$line\n$line'), isNull);
    });
  });

  // Martin, 2026-11-26: another firmware's position lines make cards.
  // "loc: lat,lon" is a quick message filled with the sender's GPS position
  // and "[LOC]lat,lon" a live share: both are where the sender is.
  // "[WAY]lat,lon label" is a waypoint: a place. MeshTrax never sends them.
  group('loc:, [LOC] and [WAY] from other apps', () {
    const here = LatLng(36.67759, -121.785);

    LocationMessage? read(String text) =>
        StructuredMessage.parse(text) as LocationMessage?;

    test('loc: is where the sender is', () {
      final loc = read('loc: 36.67759,-121.78500')!;
      expect(loc.position, here);
      expect(loc.isSendersOwn, isTrue);
      expect(loc.note, isNull);
    });

    test('any case, spaces and decimals', () {
      expect(read('LOC:36.67759, -121.785')?.position, here);
      expect(read('Loc:  36.67759 ,-121.785 ')?.position, here);
      expect(read('loc: 36,-121')?.position, const LatLng(36, -121));
      expect(read('[loc]36.67759 , -121.78500')?.position, here);
    });

    test('lines around it are its note', () {
      final loc = read('loc: 36.67759,-121.78500\nTrailhead\nby the gate')!;
      expect(loc.isSendersOwn, isTrue);
      expect(loc.note, 'Trailhead');
      expect(loc.extraText, ['by the gate']);
      expect(read('Trailhead\nloc: 36.67759,-121.78500')!.note, 'Trailhead');
    });

    test("[LOC] is where the sender is; a DM's name after it is left out",
        () {
      for (final text in [
        '[LOC]36.67759,-121.78500',
        '[LOC]36.67759,-121.78500 Anna',
      ]) {
        final loc = read(text)!;
        expect(loc.position, here, reason: text);
        expect(loc.isSendersOwn, isTrue, reason: text);
        expect(loc.note, isNull, reason: text);
      }
    });

    test('[WAY] is a place with its label', () {
      final hut = read('[WAY]36.67759,-121.78500 Hut')!;
      expect(hut.position, here);
      expect(hut.label, 'Hut');
      expect(hut.isSendersOwn, isFalse);
      expect(read('[WAY]36.67759,-121.78500')!.label, isNull);
      final noted = read('[WAY]36.67759,-121.78500 Hut\nby the gate')!;
      expect(noted.label, 'Hut');
      expect(noted.note, 'by the gate');
    });

    test('after a mention', () {
      expect(read('@[Ann] loc: 36.67759,-121.78500')?.position, here);
      expect(read('@[Ann] [WAY]36.67759,-121.78500 Hut')?.label, 'Hut');
    });

    test('out of range, in a sentence, too long, or an SOS: plain text', () {
      expect(read('loc: 91.0,0.0'), isNull);
      expect(read('loc: 36.6,-181.0'), isNull);
      expect(read('[WAY]91.0,0.0 Hut'), isNull);
      expect(read('I am at loc: 36.67759,-121.78500'), isNull);
      expect(read('here [LOC]36.67759,-121.78500'), isNull);
      expect(read('loc: 36.67759,-121.78500 now'), isNull);
      expect(read('loc: 36.67759,-121.78500\na\nb\nc'), isNull);
      expect(read('[SOS] 36.67759,-121.78500 212m 14:32'), isNull);
    });

    test('never written: MeshTrax writes its own format', () {
      expect(
        read('loc: 36.67759,-121.78500')!.toWire(),
        'Location: My location\n36.677590, -121.785000',
      );
      expect(
        read('[WAY]36.67759,-121.78500 Hut')!.toWire(),
        'Location: Hut\n36.677590, -121.785000',
      );
      for (final text in ['loc: 36.67759,-121.78500', '[LOC]36.6,-121.7']) {
        expect(StructuredMessage.hasPrefix(text), isFalse, reason: text);
      }
    });
  });
}
