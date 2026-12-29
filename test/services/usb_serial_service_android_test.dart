import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/services/usb_serial_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('meshtrax/android_usb_serial');
  final calls = <String>[];

  setUp(() {
    calls.clear();
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) {
          calls.add(call.method);
          // Android's "Allow access?" is left up: connect never answers.
          if (call.method == 'connect') return Completer<Object?>().future;
          return Future.value();
        });
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('a connect whose access ask times out drops the ask on Android', () {
    fakeAsync((async) {
      final service = UsbSerialService();
      Object? failure;
      service
          .connect(portName: '/dev/bus/usb/001/002')
          .catchError((Object error) => failure = error);

      async.elapse(const Duration(seconds: 59));
      expect(calls, ['connect']);

      async.elapse(const Duration(seconds: 2));
      expect(failure, isA<TimeoutException>());
      expect(calls, ['connect', 'disconnect']);
      expect(service.status, UsbSerialStatus.disconnected);
    });
  });
}
