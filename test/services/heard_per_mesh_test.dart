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

// The owner, 2026-12-01, after a photo on 920 MHz went out twice packet by
// packet because observers had heard the radio on the home mesh that
// morning: "No observer on 920, no point to check." What observers heard
// is kept per mesh (frequency, bandwidth, SF, CR), as Pathfinder keeps its
// graphs, and a mesh no observer heard this radio on goes quiet as a whole.
final _self = Uint8List.fromList(List.filled(32, 0x77));
final _key = Uint8List.fromList(List.generate(16, (i) => 0x30 + i));
const _home = 910525, _bench = 920000;

Uint8List _selfInfo(int freqKhz) {
  final w = BytesBuilder();
  w.add([respCodeSelfInfo, advTypeChat, 20, 22]);
  w.add(_self);
  w.add(Uint8List(8));
  w.add([0, 0, 0, 1]);
  w.add(
    (ByteData(8)
          ..setUint32(0, freqKhz, Endian.little)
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

  /// [earAgo]: an observer heard this radio on the home mesh that long ago.
  Future<void> attach({Duration? earAgo}) async {
    SharedPreferences.setMockInitialValues({
      'heard_check_enabled': true,
      'heard_check_server': 'https://corescope.stonekitty.net',
      if (earAgo != null)
        'heard_check_last_ear': jsonEncode({
          '${pubKeyToHex(_self)}@m${_home}_62500_7_5':
              DateTime.now().subtract(earAgo).millisecondsSinceEpoch,
        }),
    });
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    radio = MeshCoreConnector();
    addTearDown(radio.dispose);
    radio.handleFrameForTest(_selfInfo(_home));
    await pumpEventQueue(times: 200);
    HeardService.resetForTesting();
    HeardService.instance.attach(radio);
  }

  void tune(int freqKhz) => radio.handleFrameForTest(_selfInfo(freqKhz));

  var n = 0;
  String send() {
    final id = 'm${n++}';
    radio.onChannelSendStamped!((
      messageId: id,
      channelKey: _key,
      senderName: 'GWQ',
      text: 'hello $id',
      secs: 1795306877 + n,
      region: null,
    ));
    return id;
  }

  bool resendAllowed(String id) => radio.mayResendAfterOneRepeater!(id);

  void ear(String id) => HeardService.instance
      .heardForTest(id, const [Sighting(observer: 'Ridge')]);

  const unheard = Duration(seconds: 91);

  test('an ear on the home mesh does not count on another frequency',
      () async {
    await attach(earAgo: const Duration(hours: 3));
    fakeAsync((async) {
      expect(resendAllowed(send()), isTrue, reason: 'home mesh, heard');
      tune(_bench);
      expect(resendAllowed(send()), isFalse, reason: 'no observer on 920');
      tune(_home);
      expect(resendAllowed(send()), isTrue, reason: 'back home');
    });
  });

  test('an ear on another frequency counts there only', () async {
    await attach();
    fakeAsync((async) {
      tune(_bench);
      ear(send());
      expect(resendAllowed(send()), isTrue);
      tune(_home);
      expect(resendAllowed(send()), isFalse);
    });
  });

  test('a frequency no observer hears goes quiet after 3 sends', () async {
    await attach(earAgo: const Duration(hours: 3));
    fakeAsync((async) {
      tune(_bench);
      for (var i = 0; i < 3; i++) {
        final id = send();
        expect(HeardService.instance.checkingForTest(id), isTrue,
            reason: '${i + 1} of 3');
        async.elapse(unheard);
      }
      expect(HeardService.instance.meshQuietForTest(), isTrue);
      expect(HeardService.instance.checkingForTest(send()), isFalse,
          reason: 'no point to check');

      tune(_home);
      expect(HeardService.instance.meshQuietForTest(), isFalse);
      expect(HeardService.instance.checkingForTest(send()), isTrue,
          reason: 'the home mesh is checked as before');
    });
  });

  test('the home mesh, heard lately, never goes quiet as a whole', () async {
    await attach(earAgo: const Duration(hours: 3));
    fakeAsync((async) {
      for (var i = 0; i < 4; i++) {
        send();
        async.elapse(unheard);
      }
      expect(HeardService.instance.meshQuietForTest(), isFalse);
      expect(HeardService.instance.checkingForTest(send()), isTrue);
    });
  });

  test('misses on another frequency leave the home mesh alone', () async {
    await attach(earAgo: const Duration(hours: 3));
    fakeAsync((async) {
      tune(_bench);
      for (final id in ['b1', 'b2', 'b3']) {
        radio.onResentAfterOneRepeater!(id);
        async.elapse(unheard);
      }
      tune(_home);
      expect(resendAllowed(send()), isTrue);
    });
  });
}
