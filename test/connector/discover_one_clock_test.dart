import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// dm-rules.md:172: every ask is on one clock, "never two at once". A
// Discover the user starts from Nearby Repeaters is an ask too: a try's ask
// in the minute after it is held (round 4 review, 2026-12-16).

class _Radio extends MeshCoreConnector {
  @override
  bool get isConnected => true;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  test("a Discover the user starts is on the tries' clock: an ask right "
      'after it is held, one a minute later goes', () {
    fakeAsync((async) {
      final retry = MessageRetryService(
        clock: () => DateTime(2026, 12, 16, 9).add(async.elapsed),
      );
      final radio = _Radio()..initialize(retryService: retry);
      radio.sendRepeaterDiscovery();
      async.flushMicrotasks();
      expect(radio.askWhoHearsMe(), isFalse, reason: 'that call is the ask');

      async.elapse(const Duration(minutes: 1));
      expect(radio.askWhoHearsMe(), isTrue);
      radio.dispose();
    });
  });
}
