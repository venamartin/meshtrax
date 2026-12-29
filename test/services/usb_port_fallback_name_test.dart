import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/services/usb_serial_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('meshtrax/android_usb_serial');

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method != 'listPorts') return null;
          // A radio whose USB descriptor names no product.
          return ['/dev/bus/usb/001/002 -  - VID:303A PID:1001'];
        });
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test(
    'a USB radio with no product name is listed in the app language',
    () async {
      final service = UsbSerialService();
      service.setFallbackDeviceName('Serielles USB-Gerät');

      expect(await service.listPorts(), [
        '/dev/bus/usb/001/002 - Serielles USB-Gerät - VID:303A PID:1001',
      ]);
    },
  );
}
