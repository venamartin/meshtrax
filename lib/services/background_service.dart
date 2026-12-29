import 'dart:ui' show Locale;

import '../l10n/app_localizations.dart';
import '../utils/app_logger.dart';
import '../utils/platform_info.dart';
import 'notification_service.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

class BackgroundService {
  bool _initialized = false;
  bool _wifiLock = false;
  Locale? _locale;
  ({String title, String text})? _traxNote;

  static AppLocalizations get _l10n =>
      lookupAppLocalizations(NotificationService().locale);
  static String get _title => _l10n.background_title;
  static String get _text => _l10n.background_text;

  /// [wifiLock] holds the WiFi radio awake while the service runs. TCP needs
  /// it: without it the socket stalls once the screen is off. BLE does not,
  /// and the lock costs battery, so it is off by default.
  Future<void> initialize({bool wifiLock = false}) async {
    if (!PlatformInfo.isAndroid) return;
    final locale = NotificationService().locale;
    if (_initialized && _wifiLock == wifiLock && _locale == locale) return;
    final l10n = _l10n;
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'meshtrax_background',
        channelName: l10n.background_channelName,
        channelDescription: l10n.background_channelDescription,
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(5000),
        autoRunOnBoot: false,
        allowWifiLock: wifiLock,
      ),
    );
    _initialized = true;
    _wifiLock = wifiLock;
    _locale = locale;
  }

  Future<void> start({bool wifiLock = false}) async {
    if (!PlatformInfo.isAndroid) return;
    final running = await FlutterForegroundTask.isRunningService;
    if (running && _wifiLock == wifiLock) return;
    // A BLE→TCP switch without a manual disconnect leaves the service up
    // without the lock; restart it with the right options.
    if (running) await FlutterForegroundTask.stopService();
    await initialize(wifiLock: wifiLock);
    final result = await FlutterForegroundTask.startService(
      notificationTitle: _traxNote?.title ?? _title,
      notificationText: _traxNote?.text ?? _text,
      notificationIcon: const NotificationIcon(metaDataName: 'com.meshtrax.notification.icon'),
      callback: startCallback,
    );
    if (result is ServiceRequestFailure) {
      appLogger.warn('Background service did not start: ${result.error}',
          tag: 'Background');
    }
  }

  /// While TRAX mode is on, the running notification says so; null puts
  /// the usual text back.
  Future<void> setTraxNote(({String title, String text})? note) async {
    if (!PlatformInfo.isAndroid || note == _traxNote) return;
    _traxNote = note;
    if (!await FlutterForegroundTask.isRunningService) return;
    await FlutterForegroundTask.updateService(
      notificationTitle: note?.title ?? _title,
      notificationText: note?.text ?? _text,
    );
  }

  Future<void> stop() async {
    if (!PlatformInfo.isAndroid) return;
    final running = await FlutterForegroundTask.isRunningService;
    if (!running) return;
    await FlutterForegroundTask.stopService();
  }
}

@pragma('vm:entry-point')
void startCallback() {
  FlutterForegroundTask.setTaskHandler(_MeshTraxTaskHandler());
}

class _MeshTraxTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {}

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}

  @override
  void onNotificationButtonPressed(String id) {}

  @override
  void onNotificationPressed() {
    FlutterForegroundTask.launchApp('/');
  }
}
