import 'dart:typed_data';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/path_helper.dart';
import 'package:meshtrax/models/contact.dart';

Contact _contact({
  required int firstByte,
  required String name,
  required int type,
}) {
  final key = Uint8List(32)..[0] = firstByte;
  return Contact(
    publicKey: key,
    name: name,
    type: type,
    pathLength: 0,
    path: Uint8List(0),

    pathHashSize: 1,
    lastSeen: DateTime.now(),
  );
}

// A 2-hop route at 2-byte width: A277 → BEEF. Read at 1-byte width the same
// bytes look like four hops, which is the mislabel this helper exists to end.
const _twoByteRoute = [0xA2, 0x77, 0xBE, 0xEF];

void main() {
  group('path_len byte codec', () {
    test('decodes hop count and width', () {
      expect(PathHelper.pathLenHops(0x42), 2);
      expect(PathHelper.pathLenWidth(0x42), 2);
      expect(PathHelper.pathLenBytes(0x42), 4);

      expect(PathHelper.pathLenHops(0x04), 4);
      expect(PathHelper.pathLenWidth(0x04), 1);
      expect(PathHelper.pathLenBytes(0x04), 4);

      expect(PathHelper.pathLenHops(0x00), 0);
      expect(PathHelper.pathLenWidth(0x00), 1);
    });

    test('0xFF is no route, also when read signed', () {
      for (final b in [0xFF, -1]) {
        expect(PathHelper.pathLenHops(b), -1);
        expect(PathHelper.pathLenWidth(b), 1);
      }
    });

    test('encodes and round-trips every width and hop count', () {
      expect(PathHelper.encodePathLen(2, 2), 0x42);
      expect(PathHelper.encodePathLen(4, 1), 0x04);
      expect(PathHelper.encodePathLen(-1, 2), 0xFF);
      // Review, 2026-12-22: 64 hops masked to 0, a direct route.
      expect(PathHelper.encodePathLen(64, 1), 0xFF);
      for (var width = 1; width <= 3; width++) {
        for (var hops = 0; hops <= 63; hops++) {
          final b = PathHelper.encodePathLen(hops, width);
          expect(PathHelper.pathLenHops(b), hops);
          expect(PathHelper.pathLenWidth(b), width);
          expect(PathHelper.pathLenBytes(b), hops * width);
        }
      }
    });

    test('trace flags are log2 of the width; 3 bytes cannot be traced', () {
      expect(PathHelper.traceFlags(1), 0);
      expect(PathHelper.traceFlags(2), 1);
      expect(PathHelper.traceFlags(3), isNull);
      expect(PathHelper.traceFlags(4), 2);
    });

    test('hash mode is width minus one', () {
      expect(PathHelper.hashModeFromWidth(1), 0);
      expect(PathHelper.hashModeFromWidth(2), 1);
    });

    test('editor limits follow the width', () {
      expect(PathHelper.maxHops(1), 63, reason: 'six bits of hop count');
      expect(PathHelper.maxHops(2), 32);
      expect(PathHelper.maxPathInputChars(1), 188);
      expect(PathHelper.maxPathInputChars(2), 159);
    });
  });

  group('formatPathHex', () {
    test('groups bytes per hop at the given width', () {
      expect(PathHelper.formatPathHex(_twoByteRoute, stride: 2), 'A277,BEEF');
      expect(
        PathHelper.formatPathHex(_twoByteRoute, stride: 1),
        'A2,77,BE,EF',
      );
      expect(PathHelper.formatPathHex([], stride: 2), '');
    });

    test('stops at a slot whose first byte is zero, keeps 0xAA00', () {
      expect(
        PathHelper.formatPathHex([0xA2, 0x77, 0x00, 0x11], stride: 2),
        'A277',
      );
      expect(
        PathHelper.formatPathHex([0xAA, 0x00, 0xBE, 0xEF], stride: 2),
        'AA00,BEEF',
      );
    });
  });

  group('wrapBetweenHops', () {
    test('adds a break chance after each comma and nowhere else', () {
      expect(
        PathHelper.wrapBetweenHops('A1B2,C3D4,8F90'),
        'A1B2,\u200BC3D4,\u200B8F90',
      );
      expect(PathHelper.wrapBetweenHops('A2'), 'A2');
      expect(PathHelper.wrapBetweenHops(''), '');
    });

    testWidgets('a long path wraps between hops, never inside one', (
      tester,
    ) async {
      const path = 'A1B2,C3D4,E5F6,0718,293A,4B5C,6D7E,8F90';
      final hops = path.split(',').toSet();
      final text = 'via ${PathHelper.wrapBetweenHops(path)}';
      // The test font draws each character 10 px wide: from two hops
      // wide up to one line for all of it.
      for (var width = 100.0; width <= 450; width += 5) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: const TextStyle(fontSize: 10)),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: width);
        for (final line in _lines(painter, text)) {
          for (final word in line.split(RegExp('[ ,\u200B]'))) {
            if (word.isEmpty || word == 'via') continue;
            expect(hops, contains(word), reason: 'at $width px: "$line"');
          }
        }
        painter.dispose();
      }
    });
  });

  group('hop count and arrows', () {
    test('hopsIn counts the hops formatPathHex shows', () {
      expect(PathHelper.hopsIn(''), 0);
      expect(PathHelper.hopsIn('A2'), 1);
      expect(PathHelper.hopsIn('A277,BEEF'), 2);
      expect(
        PathHelper.hopsIn(
          PathHelper.formatPathHex([0xA2, 0x77, 0xBE, 0xEF, 0x41, 0xB1], stride: 2),
        ),
        3,
      );
    });

    test('arrowHops puts arrows between hops', () {
      expect(PathHelper.arrowHops('A277,BEEF,41B1'), 'A277 › BEEF › 41B1');
      expect(PathHelper.arrowHops('A2'), 'A2');
    });

    testWidgets('the count after a via line stays with the last hop', (
      tester,
    ) async {
      const path = 'A1B2,C3D4,E5F6,0718,293A,4B5C,6D7E,8F90';
      final text =
          'via ${PathHelper.wrapBetweenHops(path)}'
          ' (${PathHelper.hopsIn(path)})';
      for (var width = 100.0; width <= 500; width += 5) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: const TextStyle(fontSize: 10)),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: width);
        for (final line in _lines(painter, text)) {
          expect(line.trim(), isNot(startsWith('(')), reason: 'at $width px');
        }
        painter.dispose();
      }
    });
  });

  group('getHopCount / getHops / lastHop', () {
    test('counts hops at the given width', () {
      expect(PathHelper.getHopCount(_twoByteRoute, stride: 2), 2);
      expect(PathHelper.getHopCount(_twoByteRoute, stride: 1), 4);
      expect(PathHelper.getHopCount([], stride: 2), 0);
    });

    test('splits into hops and finds the last one', () {
      final hops = PathHelper.getHops(_twoByteRoute, stride: 2);
      expect(hops.map(PathHelper.hopHex), ['A277', 'BEEF']);
      expect(PathHelper.lastHop(_twoByteRoute, stride: 2), [0xBE, 0xEF]);
      expect(PathHelper.lastHopHex(_twoByteRoute, stride: 1), 'EF');
      expect(PathHelper.lastHop([], stride: 2), isNull);
    });
  });

  group('keepHeardPaths', () {
    final a277 = Uint8List.fromList([0xA2, 0x77]);
    final route = Uint8List.fromList(_twoByteRoute);
    // The same route after a repeater rewrote its length as a count of
    // bytes and a 1-byte repeater added itself.
    final rewritten = Uint8List.fromList([..._twoByteRoute, 0x67]);

    test('adds a copy in the same codes once, first heard first', () {
      final kept = PathHelper.keepHeardPaths([a277], 2, [route, a277], 2);
      expect(kept.paths, [a277, route]);
      expect(kept.width, 2);
    });

    test('leaves out a copy in narrower codes', () {
      final kept = PathHelper.keepHeardPaths([a277], 2, [rewritten], 1);
      expect(kept.paths, [a277]);
      expect(kept.width, 2);
      expect(PathHelper.keepHeardPaths([], 2, [rewritten], 1).paths, isEmpty);
    });

    test('a copy in wider codes takes the place of what was kept', () {
      final kept = PathHelper.keepHeardPaths([rewritten], 1, [route], 2);
      expect(kept.paths, [route]);
      expect(kept.width, 2);
    });

    test('a copy with no path still says which codes the sender used', () {
      final same = PathHelper.keepHeardPaths([a277], 2, [], 2);
      expect(same.paths, [a277]);
      expect(same.width, 2);
      final narrower = PathHelper.keepHeardPaths([a277], 2, [], 1);
      expect(narrower.paths, [a277]);
      expect(narrower.width, 2);
      final wider = PathHelper.keepHeardPaths([rewritten], 1, [], 2);
      expect(wider.paths, isEmpty);
      expect(wider.width, 2);
    });
  });

  group('parsePathHex', () {
    test('parses tokens at the given width', () {
      final parsed = PathHelper.parsePathHex('A277, BEEF', stride: 2);
      expect(parsed.path, Uint8List.fromList(_twoByteRoute));
      expect(parsed.invalid, isEmpty);
    });

    test('rejects tokens that are too short or not hex', () {
      final parsed = PathHelper.parsePathHex('A2, BEEF, ZZZZ', stride: 2);
      expect(parsed.path, Uint8List.fromList([0xBE, 0xEF]));
      expect(parsed.invalid, ['A2', 'ZZZZ']);
    });
  });

  test('resolvePathNames ignores chat nodes and keeps repeater/room nodes', () {
    final contacts = [
      _contact(firstByte: 0xF2, name: 'MunTui', type: advTypeChat),
      _contact(firstByte: 0x7E, name: 'zrepeater', type: advTypeRepeater),
      _contact(firstByte: 0xBA, name: 'USS Ronald Reagan', type: advTypeRoom),
    ];

    final resolved = PathHelper.resolvePathNames(
      [0xF2, 0x7E, 0xBA],
      contacts,
      stride: 1,
    );

    expect(resolved, equals('F2 → zrepeater → USS Ronald Reagan'));
  });

  group('isRoundTrip', () {
    test('flags a symmetric 3-hop route as already round trip', () {
      // A2 → F5 → A2
      expect(PathHelper.isRoundTrip([0xA2, 0xF5, 0xA2], stride: 1), isTrue);
    });

    test('rejects a one-way path', () {
      // A2 → F5
      expect(PathHelper.isRoundTrip([0xA2, 0xF5], stride: 1), isFalse);
    });

    test('rejects a single hop', () {
      expect(PathHelper.isRoundTrip([0xA2], stride: 1), isFalse);
      expect(PathHelper.isRoundTrip([], stride: 1), isFalse);
    });

    test('honors 2-byte hop stride', () {
      // AA77 → BB88 → AA77
      expect(
        PathHelper.isRoundTrip(
          [0xAA, 0x77, 0xBB, 0x88, 0xAA, 0x77],
          stride: 2,
        ),
        isTrue,
      );
      // AA77 → BB88 (one way) is not a round trip
      expect(
        PathHelper.isRoundTrip([0xAA, 0x77, 0xBB, 0x88], stride: 2),
        isFalse,
      );
    });
  });

  group('roundTripPath', () {
    test('expands a one-way path and back', () {
      // A2 → F5  becomes  A2 → F5 → A2
      expect(
        PathHelper.roundTripPath([0xA2, 0xF5], stride: 1),
        equals(Uint8List.fromList([0xA2, 0xF5, 0xA2])),
      );
    });

    test('doubles an already-round-trip path (the bug the guard prevents)', () {
      // Without the isRoundTrip guard in buildPath, re-expanding a complete
      // round trip appends a second return leg.
      expect(
        PathHelper.roundTripPath([0xA2, 0xF5, 0xA2], stride: 1),
        equals(Uint8List.fromList([0xA2, 0xF5, 0xA2, 0xF5, 0xA2])),
      );
    });
  });

  group('hopsBefore', () {
    test('the hops in front of a tail, at the stride', () {
      final path = [0xA2, 0x77, 0xAD, 0x77, 0xBE, 0xEF];
      expect(PathHelper.hopsBefore(path, [0xBE, 0xEF], stride: 2),
          [0xA2, 0x77, 0xAD, 0x77]);
      expect(PathHelper.hopsBefore(path, [], stride: 2), path);
      expect(PathHelper.hopsBefore(path, path, stride: 2), isEmpty);
    });

    test('null when the tail is not its last hops', () {
      final path = [0xA2, 0x77, 0xBE, 0xEF];
      expect(PathHelper.hopsBefore(path, [0xA2, 0x77], stride: 2), isNull);
      expect(PathHelper.hopsBefore(path, [0x77, 0xBE, 0xEF], stride: 2),
          isNull, reason: 'a byte suffix is not a hop suffix');
      expect(PathHelper.hopsBefore([0xBE, 0xEF], path, stride: 2), isNull);
    });
  });
}

/// The text of each line [painter] laid [text] out on.
List<String> _lines(TextPainter painter, String text) {
  final lines = <String>[];
  var start = 0;
  while (start < text.length) {
    final line = painter.getLineBoundary(TextPosition(offset: start));
    lines.add(text.substring(line.start, line.end));
    start = line.end > start ? line.end : start + 1;
  }
  return lines;
}
