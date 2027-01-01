import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/app_settings.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';

// Builds a valid contact frame with the given pathLen and optional overrides.
// Frame layout: [respCode(1)][pubKey(32)][type(1)][flags(1)][pathLen(1)][path(64)][name(32)][timestamp(4)][lat(4)][lon(4)]
Uint8List _buildContactFrame({
  int pathLen = 0,
  List<int> path = const [],
  Uint8List? pubKey,
  String name = 'TestNode',
}) {
  final writer = BytesBuilder();
  writer.addByte(respCodeContact); // 3
  writer.add(
    pubKey ?? Uint8List.fromList(List.generate(32, (i) => i + 1)),
  ); // valid pubkey
  writer.addByte(1); // type
  writer.addByte(0); // flags
  writer.addByte(pathLen);
  writer.add(
    Uint8List(64)..setRange(0, path.length, path),
  ); // path, zero padded
  // name (32 bytes, null-padded)
  final nameBytes = Uint8List(32);
  final encoded = name.codeUnits;
  for (var i = 0; i < encoded.length && i < 31; i++) {
    nameBytes[i] = encoded[i];
  }
  writer.add(nameBytes);
  // timestamp (4 bytes LE) - some nonzero value
  writer.add(Uint8List.fromList([0x01, 0x00, 0x00, 0x00]));
  // lat, lon (4 bytes each)
  writer.add(Uint8List(4)); // lat
  writer.add(Uint8List(4)); // lon
  return Uint8List.fromList(writer.toBytes());
}

void main() {
  group('Contact.fromFrame — pathLen mapping', () {
    test('pathLen == 0 → pathLength == 0 (direct, NOT flood)', () {
      final frame = _buildContactFrame(pathLen: 0);
      final contact = Contact.fromFrame(frame);
      expect(contact, isNotNull);
      expect(contact!.pathLength, equals(0));
    });

    test('pathLen == 1 → pathLength == 1', () {
      final frame = _buildContactFrame(pathLen: 1);
      final contact = Contact.fromFrame(frame);
      expect(contact, isNotNull);
      expect(contact!.pathLength, equals(1));
    });

    test('pathLen == 63 (max hops) → pathLength == 63', () {
      final frame = _buildContactFrame(pathLen: 63);
      final contact = Contact.fromFrame(frame);
      expect(contact, isNotNull);
      expect(contact!.pathLength, equals(63));
    });

    test('pathLen == 0xFF → pathLength == -1 (flood)', () {
      final frame = _buildContactFrame(pathLen: 0xFF);
      final contact = Contact.fromFrame(frame);
      expect(contact, isNotNull);
      expect(contact!.pathLength, equals(-1));
    });

    test('pathLen == 65 (hash size 2, hop count 1) → pathLength == 1', () {
      final frame = _buildContactFrame(pathLen: 65);
      final contact = Contact.fromFrame(frame);
      expect(contact, isNotNull);
      expect(contact!.pathLength, equals(1));
    });
  });

  group('Contact.fromFrame — corrupt contact guards', () {
    test('pathLen == 0x42 with 4 path bytes → 2 hops of 2 bytes', () {
      final frame = _buildContactFrame(
        pathLen: 0x42,
        path: const [0xA2, 0x77, 0xBE, 0xEF],
      );
      final contact = Contact.fromFrame(frame);
      expect(contact, isNotNull);
      expect(contact!.pathHashSize, equals(2));
      expect(contact.pathLength, equals(2));
      expect(contact.path, equals([0xA2, 0x77, 0xBE, 0xEF]));
      expect(contact.displayPathString, 'A277,BEEF');
    });

    test('all-zero public key → returns null', () {
      final zeroPubKey = Uint8List(32); // all zeros
      final frame = _buildContactFrame(pubKey: zeroPubKey);
      final contact = Contact.fromFrame(frame);
      expect(contact, isNull);
    });

    test('mostly-zero public key (>16 zeros out of 32) → returns null', () {
      // 17 zeros out of 32 bytes exceeds pubKeySize ~/ 2 == 16
      final pubKey = Uint8List(32);
      pubKey[0] = 0xAB;
      pubKey[1] = 0xCD;
      pubKey[2] = 0xEF;
      pubKey[3] = 0x12;
      pubKey[4] = 0x34;
      pubKey[5] = 0x56;
      pubKey[6] = 0x78;
      pubKey[7] = 0x9A;
      pubKey[8] = 0xBC;
      pubKey[9] = 0xDE;
      pubKey[10] = 0xF0;
      pubKey[11] = 0x11;
      pubKey[12] = 0x22;
      pubKey[13] = 0x33;
      pubKey[14] = 0x44;
      // bytes 15–31 are zero: that is 17 zeros (indices 15..31 inclusive)
      final frame = _buildContactFrame(pubKey: pubKey);
      final contact = Contact.fromFrame(frame);
      expect(contact, isNull);
    });

    test('valid public key (few zeros) → returns Contact', () {
      // Only 1 zero → well below the threshold
      final pubKey = Uint8List.fromList(List.generate(32, (i) => i + 1));
      pubKey[5] = 0; // one zero byte
      final frame = _buildContactFrame(pubKey: pubKey);
      final contact = Contact.fromFrame(frame);
      expect(contact, isNotNull);
    });

    test('name with all non-printable characters → returns null', () {
      // Build frame with a name composed entirely of control characters (< 0x20)
      final nameBytes = Uint8List(32);
      nameBytes[0] = 0x01;
      nameBytes[1] = 0x02;
      nameBytes[2] = 0x03;
      // remaining are 0x00 (null terminator ends the string after index 2,
      // so readCStringGreedy returns a 3-char string of non-printables)
      final writer = BytesBuilder();
      writer.addByte(respCodeContact);
      writer.add(Uint8List.fromList(List.generate(32, (i) => i + 1)));
      writer.addByte(1); // type
      writer.addByte(0); // flags
      writer.addByte(0); // pathLen
      writer.add(Uint8List(64)); // path
      writer.add(nameBytes);
      writer.add(Uint8List.fromList([0x01, 0x00, 0x00, 0x00])); // timestamp
      writer.add(Uint8List(4)); // lat
      writer.add(Uint8List(4)); // lon
      final frame = Uint8List.fromList(writer.toBytes());
      final contact = Contact.fromFrame(frame);
      expect(contact, isNull);
    });

    test('name with valid printable characters → returns Contact', () {
      final frame = _buildContactFrame(name: 'Alice');
      final contact = Contact.fromFrame(frame);
      expect(contact, isNotNull);
      expect(contact!.name, equals('Alice'));
    });

    test('name with mix of printable and replacement chars → returns Contact (not all bad)', () {
      // Build a name with mostly printable chars and one replacement char (0xFFFD in codeUnits).
      // utf8 allowMalformed: true maps invalid sequences to U+FFFD.
      // We embed one invalid UTF-8 byte (0x80) among valid ASCII bytes.
      // The decoded string will be "Hi\uFFFDThere" — not ALL bad, so should be accepted.
      final nameBytes = Uint8List(32);
      nameBytes[0] = 0x48; // 'H'
      nameBytes[1] = 0x69; // 'i'
      nameBytes[2] = 0x80; // invalid UTF-8 → decoded as U+FFFD
      nameBytes[3] = 0x54; // 'T'
      nameBytes[4] = 0x68; // 'h'
      nameBytes[5] = 0x65; // 'e'
      nameBytes[6] = 0x72; // 'r'
      nameBytes[7] = 0x65; // 'e'
      // rest are 0x00 (null terminator)
      final writer = BytesBuilder();
      writer.addByte(respCodeContact);
      writer.add(Uint8List.fromList(List.generate(32, (i) => i + 1)));
      writer.addByte(1); // type
      writer.addByte(0); // flags
      writer.addByte(0); // pathLen
      writer.add(Uint8List(64)); // path
      writer.add(nameBytes);
      writer.add(Uint8List.fromList([0x01, 0x00, 0x00, 0x00])); // timestamp
      writer.add(Uint8List(4)); // lat
      writer.add(Uint8List(4)); // lon
      final frame = Uint8List.fromList(writer.toBytes());
      final contact = Contact.fromFrame(frame);
      expect(contact, isNotNull);
    });
  });

  group('AppSettings — maxMessageRetries', () {
    test('defaults to 4', () {
      expect(AppSettings().maxMessageRetries, equals(4));
    });

    test('round-trips through JSON', () {
      final json = AppSettings().copyWith(maxMessageRetries: 5).toJson();
      expect(json['max_message_retries'], equals(5));
      expect(AppSettings.fromJson(json).maxMessageRetries, equals(5));
    });

    test('saved settings without the key keep the old value', () {
      expect(AppSettings.fromJson({}).maxMessageRetries, equals(3));
    });
  });

  group('AppSettings — health check state', () {
    test('nothing is hidden and the prompt is unseen by default', () {
      for (final settings in [AppSettings(), AppSettings.fromJson({})]) {
        expect(settings.dismissedHealthRules, isEmpty);
        expect(settings.healthCheckPromptSeen, isFalse);
      }
    });

    test('round-trips through JSON', () {
      final json = AppSettings()
          .copyWith(
            dismissedHealthRules: {'radio_name'},
            healthCheckPromptSeen: true,
          )
          .toJson();
      final back = AppSettings.fromJson(json);
      expect(back.dismissedHealthRules, {'radio_name'});
      expect(back.healthCheckPromptSeen, isTrue);
    });
  });

  group('AppSettings — defaults chosen with the health check', () {
    test('Pathfinder is on and guessed locations are off', () {
      final settings = AppSettings();
      expect(settings.pathGraphEnabled, isTrue);
      expect(settings.mapShowGuessedLocations, isFalse);
    });

    test('saved settings without the key keep the old value', () {
      final saved = AppSettings.fromJson({});
      expect(saved.pathGraphEnabled, isFalse);
      expect(saved.mapShowGuessedLocations, isTrue);
      expect(saved.mutedChannels, isEmpty);
    });

    test('a saved choice wins over the default', () {
      final saved = AppSettings.fromJson({
        'path_graph_enabled': false,
        'map_show_guessed_locations': true,
      });
      expect(saved.pathGraphEnabled, isFalse);
      expect(saved.mapShowGuessedLocations, isTrue);
    });
  });

  group('AppSettings — incrementalContactSync', () {
    test('defaults to on', () {
      expect(AppSettings().incrementalContactSync, isTrue);
      expect(AppSettings.fromJson({}).incrementalContactSync, isFalse);
    });

    test('round-trips through JSON', () {
      final json = AppSettings()
          .copyWith(incrementalContactSync: true)
          .toJson();
      expect(json['incremental_contact_sync'], isTrue);
      expect(AppSettings.fromJson(json).incrementalContactSync, isTrue);
    });
  });

  group('AppSettings — mapDownloadsWifiOnly', () {
    test('defaults to on', () {
      expect(AppSettings().mapDownloadsWifiOnly, isTrue);
      expect(AppSettings.fromJson({}).mapDownloadsWifiOnly, isTrue);
    });

    test('round-trips through JSON', () {
      final json = AppSettings().copyWith(mapDownloadsWifiOnly: false).toJson();
      expect(json['map_downloads_wifi_only'], isFalse);
      expect(AppSettings.fromJson(json).mapDownloadsWifiOnly, isFalse);
    });
  });

  group('AppSettings — map choice', () {
    test('a new install: OSM, contours and hill shading off, parks, places '
        'and areas on, only chat nodes, a light map', () {
      final s = AppSettings();
      expect(s.mapType, 'osm');
      expect(s.mapContours, isFalse);
      expect(s.mapHillShading, isFalse);
      expect(s.mapParks, isTrue);
      expect(s.mapPlaces, isTrue);
      expect(s.mapDownloadedAreas, isTrue);
      expect(s.mapShowChatNodes, isTrue);
      expect(s.mapShowRepeaters, isFalse);
      expect(s.mapShowOtherNodes, isFalse);
      expect(s.mapShowMarkers, isFalse);
      expect(s.mapShowGuessedLocations, isFalse);
      expect(s.mapTheme, 'light');
    });

    test('an older install keeps contours, hill shading and every node '
        'type on', () {
      for (final s in [AppSettings.olderInstall(), AppSettings.fromJson({})]) {
        expect(s.mapContours, isTrue);
        expect(s.mapHillShading, isTrue);
        expect(s.mapShowRepeaters, isTrue);
        expect(s.mapShowOtherNodes, isTrue);
        expect(s.mapShowMarkers, isTrue);
        expect(s.mapShowGuessedLocations, isTrue);
      }
    });

    test('round-trips through JSON', () {
      final json = AppSettings()
          .copyWith(
            mapType: 'charts',
            mapContours: false,
            mapHillShading: false,
            mapDownloadedAreas: false,
            mapTheme: 'dark',
          )
          .toJson();
      final s = AppSettings.fromJson(json);
      expect(s.mapType, 'charts');
      expect(s.mapContours, isFalse);
      expect(s.mapHillShading, isFalse);
      expect(s.mapDownloadedAreas, isFalse);
      expect(s.mapTheme, 'dark');
    });

    test('the old Online | Offline setting is dropped', () {
      final s = AppSettings.fromJson({'map_source': 'online'});
      expect(s.toJson(), isNot(contains('map_source')));
    });
  });

  group('AppSettings — mapTimeFilterHours', () {
    test(
      'a fresh install and a saved file without the key agree: all time',
      () {
        expect(AppSettings().mapTimeFilterHours, 0);
        expect(AppSettings.fromJson({}).mapTimeFilterHours, 0);
      },
    );
  });

  // Issue #621: "Hide pins older than Last Seen Time", under the map
  // filter's slider.
  group('AppSettings — mapTimeFilterPins', () {
    test('off for a new install, an older one and a file without the key', () {
      expect(AppSettings().mapTimeFilterPins, isFalse);
      expect(AppSettings.olderInstall().mapTimeFilterPins, isFalse);
      expect(AppSettings.fromJson({}).mapTimeFilterPins, isFalse);
    });

    test('round-trips through JSON and survives other changes', () {
      final json = AppSettings().copyWith(mapTimeFilterPins: true).toJson();
      expect(json['map_time_filter_pins'], isTrue);
      final back = AppSettings.fromJson(json);
      expect(back.mapTimeFilterPins, isTrue);
      expect(back.copyWith(mapTimeFilterHours: 2).mapTimeFilterPins, isTrue);
      expect(
        back
            .copyWith(mapTimeFilterPins: false)
            .toJson()['map_time_filter_pins'],
        isFalse,
      );
    });
  });
}
