import 'dart:convert';
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/services/heard_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxheard/traxheard.dart';

// The owner, 2026-11-21: a region needs to know whether observers hear
// it. Learned from my own sends: after 3 in a row in a region that no
// observer heard, its channels get no observer check and no resend after
// one repeater, for a day; then one send is checked again.
final _self = Uint8List.fromList(List.filled(32, 0x77));
final _key = Uint8List.fromList(List.generate(16, (i) => 0x30 + i));

Uint8List _selfInfo() {
  final w = BytesBuilder();
  w.add([respCodeSelfInfo, advTypeChat, 20, 22]);
  w.add(_self);
  w.add(Uint8List(8));
  w.add([0, 0, 0, 1]);
  w.add(
    (ByteData(8)
          ..setUint32(0, 910525, Endian.little)
          ..setUint32(4, 62500, Endian.little))
        .buffer
        .asUint8List(),
  );
  w.add([7, 5]);
  w.add(utf8.encode('GWQ'));
  return w.toBytes();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MeshCoreConnector radio;

  Future<void> attach({Map<String, Object> prefs = const {}}) async {
    SharedPreferences.setMockInitialValues({
      'heard_check_enabled': true,
      'heard_check_server': 'https://corescope.stonekitty.net',
      ...prefs,
    });
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    radio = MeshCoreConnector();
    addTearDown(radio.dispose);
    radio.handleFrameForTest(_selfInfo());
    await pumpEventQueue(times: 200);
    HeardService.resetForTesting();
    HeardService.instance.attach(radio);
  }

  var n = 0;
  String send({String? region}) {
    final id = 'm${n++}';
    radio.onChannelSendStamped!((
      messageId: id,
      channelKey: _key,
      senderName: 'GWQ',
      text: 'hello $id',
      secs: 1795306877 + n,
      region: region,
    ));
    return id;
  }

  void ear(String messageId) =>
      HeardService.instance.heardForTest(messageId, const [Sighting(observer: 'Ridge')]);

  const unheard = Duration(seconds: 91);

  /// A photo of mine in [region], its [packets] going out [gap] apart.
  String photo(
    FakeAsync async, {
    String? region,
    int packets = 4,
    Duration gap = const Duration(seconds: 16),
    int? heardPacket,
  }) {
    final id = 'p${n++}_photo';
    if (!HeardService.instance.startPhoto(id, region: region)) return id;
    for (var i = 0; i < packets; i++) {
      HeardService.instance.trackPhotoPacket(
        id,
        i,
        _key,
        0xFF00,
        Uint8List.fromList([n, i]),
      );
      if (i == heardPacket) {
        HeardService.instance.heardForTest(
          HeardService.photoPacketId(id, i),
          const [Sighting(observer: 'Ridge')],
        );
      }
      if (i < packets - 1) async.elapse(gap);
    }
    return id;
  }

  test('a send in a region is checked while the region is unknown',
      () async {
    await attach();
    fakeAsync((async) {
      final id = send(region: 'sf');
      expect(HeardService.instance.checkingForTest(id), isTrue);
      async.elapse(unheard);
      expect(HeardService.instance.regionQuietForTest('sf'), isFalse, reason: '1 of 3');
    });
  });

  test('3 unheard in a row: no checks and no resend there for a day',
      () async {
    await attach();
    fakeAsync((async) {
      for (var i = 0; i < 3; i++) {
        send(region: 'sf');
        async.elapse(unheard);
      }
      expect(HeardService.instance.regionQuietForTest('sf'), isTrue);
      final id = send(region: 'sf');
      expect(HeardService.instance.checkingForTest(id), isFalse);
      expect(radio.mayResendAfterOneRepeater!(id), isFalse);

      final plain = send();
      expect(HeardService.instance.checkingForTest(plain), isTrue,
          reason: 'sends with no region are not affected');
    });
  });

  test('an ear in the region starts it over', () async {
    await attach();
    fakeAsync((async) {
      send(region: 'sf');
      async.elapse(unheard);
      send(region: 'sf');
      async.elapse(unheard);
      final id = send(region: 'sf');
      ear(id);
      async.elapse(unheard);
      for (var i = 0; i < 2; i++) {
        send(region: 'sf');
        async.elapse(unheard);
      }
      expect(HeardService.instance.regionQuietForTest('sf'), isFalse);
    });
  });

  test('after a day one send is checked; unheard, another quiet day',
      () async {
    await attach();
    final start = DateTime.now();
    addTearDown(() => HeardService.now = DateTime.now);
    fakeAsync((async) {
      HeardService.now = () => start.add(async.elapsed);
      for (var i = 0; i < 3; i++) {
        send(region: 'sf');
        async.elapse(unheard);
      }
      async.elapse(HeardService.regionQuietFor);
      expect(HeardService.instance.regionQuietForTest('sf'), isFalse);
      final probe = send(region: 'sf');
      expect(HeardService.instance.checkingForTest(probe), isTrue);
      async.elapse(unheard);
      expect(HeardService.instance.regionQuietForTest('sf'), isTrue);
    });
  });

  test('an ear proves only its own region for a resend', () async {
    await attach();
    final inSf = send(region: 'sf');
    final plain = send();
    final inLa = send(region: 'la');
    ear(inSf);
    expect(radio.mayResendAfterOneRepeater!(inSf), isTrue);
    expect(radio.mayResendAfterOneRepeater!(plain), isFalse,
        reason: 'observers hearing sf say nothing about no region');
    expect(radio.mayResendAfterOneRepeater!(inLa), isFalse);
  });

  test('a quiet region stays quiet after a restart', () async {
    await attach();
    fakeAsync((async) {
      for (var i = 0; i < 3; i++) {
        send(region: 'sf');
        async.elapse(unheard);
      }
    });
    await pumpEventQueue();
    HeardService.resetForTesting();
    HeardService.instance.attach(radio);
    expect(HeardService.instance.regionQuietForTest('sf'), isTrue);
  });

  test('a new server learns its regions again', () async {
    await attach();
    fakeAsync((async) {
      for (var i = 0; i < 3; i++) {
        send(region: 'sf');
        async.elapse(unheard);
      }
    });
    await HeardService.instance.setServer('https://live.chattamesh.com');
    expect(HeardService.instance.regionQuietForTest('sf'), isFalse);
  });

  // Owner, 2026-12-04: photo #07 in "vena" sent each packet twice; the
  // region had only taught the app from texts, and photos never.
  group('photos', () {
    test('3 photos in a row no observer heard make the region quiet',
        () async {
      await attach();
      fakeAsync((async) {
        for (var i = 0; i < 3; i++) {
          photo(async, region: 'vena');
          async.elapse(unheard);
        }
        expect(HeardService.instance.regionQuietForTest('vena'), isTrue);
        expect(
          HeardService.instance.startPhoto('next', region: 'vena'),
          isFalse,
          reason: 'not asked about',
        );
      });
    });

    test('a photo counts once, by the last ask of its last packet', () async {
      await attach();
      fakeAsync((async) {
        // 10 packets, a minute apart: longer than one packet's asks.
        photo(async, region: 'vena', packets: 10, gap: const Duration(minutes: 1));
        photo(async, region: 'vena', packets: 10, gap: const Duration(minutes: 1));
        async.elapse(unheard);
        expect(
          HeardService.instance.regionQuietForTest('vena'),
          isFalse,
          reason: '2 photos, not 20 packets',
        );
      });
    });

    test('a photo an observer heard any packet of starts the region over',
        () async {
      await attach();
      fakeAsync((async) {
        photo(async, region: 'vena');
        async.elapse(unheard);
        photo(async, region: 'vena');
        async.elapse(unheard);
        photo(async, region: 'vena', heardPacket: 1);
        async.elapse(unheard);
        photo(async, region: 'vena');
        async.elapse(unheard);
        expect(HeardService.instance.regionQuietForTest('vena'), isFalse);
      });
    });
  });

  test('a quiet region is tried again after 48 hours, not 1', () async {
    await attach();
    final start = DateTime.now();
    addTearDown(() => HeardService.now = DateTime.now);
    fakeAsync((async) {
      HeardService.now = () => start.add(async.elapsed);
      for (var i = 0; i < 3; i++) {
        send(region: 'sf');
        async.elapse(unheard);
      }
      async.elapse(const Duration(hours: 25));
      expect(HeardService.instance.regionQuietForTest('sf'), isTrue);
      expect(HeardService.instance.regionQuietUntil('sf'), isNotNull);
      async.elapse(const Duration(hours: 23));
      expect(HeardService.instance.regionQuietForTest('sf'), isFalse);
      expect(HeardService.instance.regionQuietUntil('sf'), isNull);
      // An observer added meanwhile: the region is checked again.
      ear(send(region: 'sf'));
      expect(HeardService.instance.regionQuietForTest('sf'), isFalse);
    });
  });

  group('the switch', () {
    test('off: no checks and no resend in that region, and it lasts',
        () async {
      await attach();
      ear(send(region: 'vena'));
      await HeardService.instance.setChecksRegion('vena', false);
      expect(HeardService.instance.checksRegion('vena'), isFalse);
      final id = send(region: 'vena');
      expect(HeardService.instance.checkingForTest(id), isFalse);
      expect(radio.mayResendAfterOneRepeater!(id), isFalse,
          reason: 'though an observer heard this radio there');
      expect(HeardService.instance.startPhoto('ph', region: 'vena'), isFalse);
      expect(HeardService.instance.checkingForTest(send(region: 'sf')), isTrue,
          reason: 'other regions as before');

      HeardService.resetForTesting();
      HeardService.instance.attach(radio);
      expect(HeardService.instance.checksRegion('vena'), isFalse);
      await HeardService.instance.setServer('https://live.chattamesh.com');
      expect(HeardService.instance.checksRegion('vena'), isFalse,
          reason: "the owner's choice, not learned from a server");
    });

    test('on again: checked as before', () async {
      await attach(prefs: {'heard_check_regions_off': ['vena']});
      expect(HeardService.instance.checksRegion('vena'), isFalse);
      await HeardService.instance.setChecksRegion('vena', true);
      expect(HeardService.instance.checkingForTest(send(region: 'vena')), isTrue);
    });
  });
}

