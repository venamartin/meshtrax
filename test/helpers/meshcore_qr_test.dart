import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/helpers/meshcore_qr.dart';

final _key = List.generate(32, (i) => 0x70 + i);
final _keyHex =
    _key.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

/// A raw advert packet (Packet.h): header, transport codes for the
/// transport route types, path_len, path, then pubkey, timestamp,
/// signature and app_data (AdvertDataHelpers.h).
String card({
  int header = 0x11, // flood, advert
  List<int> transport = const [],
  int pathLen = 0,
  List<int> path = const [],
  int flags = 0x81, // chat, has name
  List<int> latLon = const [],
  String name = '¿🟦?',
}) {
  final bytes = [
    header,
    ...transport,
    pathLen,
    ...path,
    ..._key,
    0x93, 0x64, 0xE7, 0x6A, // timestamp
    ...List.filled(64, 0x5A), // signature: never checked
    flags,
    ...latLon,
    ...utf8.encode(name),
  ];
  return 'meshcore://${bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join()}';
}

void main() {
  group('parseAdvertCard', () {
    test('reads the key, type and name, emoji and all', () {
      final c = MeshCoreQr.parseAdvertCard(card())!;
      expect(c.pubKeyHex, _keyHex);
      expect(c.type, 1);
      expect(c.name, '¿🟦?');
      expect(c.latitude, isNull);
    });

    test('reads a position when the advert carries one', () {
      final ll = ByteData(8)
        ..setInt32(0, 36974000, Endian.little)
        ..setInt32(4, -122030000, Endian.little);
      final c = MeshCoreQr.parseAdvertCard(card(
          flags: 0x93, latLon: ll.buffer.asUint8List(), name: 'Hill'))!;
      expect(c.type, 3);
      expect(c.latitude, 36.974);
      expect(c.longitude, -122.03);
      expect(c.name, 'Hill');
    });

    test('an exported contact keeps the path and transport codes it was heard with', () {
      final c = MeshCoreQr.parseAdvertCard(card(
          header: 0x10, // transport flood, advert
          transport: [1, 2, 3, 4],
          pathLen: 0x42, // two 2-byte hops
          path: [0xA2, 0x77, 0xBE, 0xEF]))!;
      expect(c.pubKeyHex, _keyHex);
      expect(c.name, '¿🟦?');
    });

    test('hex case, a trailing newline and wrapped lines do not matter', () {
      final link = card();
      final hex = link.substring('meshcore://'.length).toUpperCase();
      final wrapped = 'MeshCore://${hex.substring(0, 60)}\n'
          '${hex.substring(60)}\n';
      expect(MeshCoreQr.parseAdvertCard(wrapped)?.pubKeyHex, _keyHex);
    });

    test('anything else is not a card', () {
      expect(MeshCoreQr.parseAdvertCard(card(header: 0x09)), isNull,
          reason: 'a DM packet');
      final full = card();
      expect(
          MeshCoreQr.parseAdvertCard(
              full.substring(0, 'meshcore://'.length + 120)),
          isNull,
          reason: 'cut short');
      expect(MeshCoreQr.parseAdvertCard('meshcore://zz$_keyHex'), isNull);
      expect(MeshCoreQr.parseAdvertCard(_keyHex), isNull,
          reason: 'a bare key has its own path');
      expect(
          MeshCoreQr.parseAdvertCard(
              'meshcore://contact/add?name=A&public_key=$_keyHex&type=1'),
          isNull);
    });
  });

  group('a malformed % escape', () {
    final secret = 'ab' * 16;

    test('is not a channel code', () {
      for (final data in [
        'meshcore://channel/add?name=%FF&secret=$secret',
        'meshcore://channel/add?name=%E2%82&secret=$secret',
        'meshcore://channel/add?name=Hike&secret=$secret&region_scope=%FF',
      ]) {
        expect(MeshCoreQr.isChannelQr(data), isFalse, reason: data);
        expect(MeshCoreQr.parseChannelQr(data), isNull, reason: data);
      }
      // A good code still reads.
      final good = MeshCoreQr.parseChannelQr(
        MeshCoreQr.encodeChannel('Hike 🥾', secret),
      )!;
      expect(good.name, 'Hike 🥾');
      expect(good.pskHex, secret);
    });

    test('is not a contact code', () {
      final data = 'meshcore://contact/add?name=%FF&public_key=${'cd' * 32}';
      expect(MeshCoreQr.isContactQr(data), isFalse);
    });
  });

  group('parseContactText', () {
    final key = 'F00DFACE' * 8;

    test('key, type and name, with the key in lowercase', () {
      final c = MeshCoreQr.parseContactText('  <$key:1:Owl>  ')!;
      expect(c.pubKeyHex, key.toLowerCase());
      expect(c.type, 1);
      expect(c.name, 'Owl');
    });

    test('only the whole text, only node types', () {
      expect(MeshCoreQr.parseContactText('hi <$key:1:Owl>'), isNull);
      expect(MeshCoreQr.parseContactText('<$key:0:Owl>'), isNull);
      expect(MeshCoreQr.parseContactText('<$key:5:Owl>'), isNull);
      expect(MeshCoreQr.parseContactText('<${key}0:1:Owl>'), isNull);
      expect(MeshCoreQr.parseContactText('<$key:1: >'), isNull);
    });
  });

  // Review, 2026-12-22.
  test('a channel secret is 32 hex digits, upper- or lowercase', () {
    final bad = 'meshcore://channel/add?name=Hike&secret=${'z' * 32}';
    expect(MeshCoreQr.parseChannelQr(bad), isNull);
    expect(MeshCoreQr.isChannelQr(bad), isFalse);
    final upper = MeshCoreQr.parseChannelQr(
      'meshcore://channel/add?name=Hike&secret=${'AB' * 16}',
    );
    expect(upper?.pskHex, 'AB' * 16);
  });

  test('a contact link of no node type adds a companion', () {
    String link(int type) =>
        'https://example.com/p?public_key=${'cd' * 32}&name=Ann&type=$type';
    expect(MeshCoreQr.parseContactParams(link(2))!.type, 2);
    expect(MeshCoreQr.parseContactParams(link(9))!.type, 1);
    expect(MeshCoreQr.parseContactParams(link(0))!.type, 1);
  });
}
