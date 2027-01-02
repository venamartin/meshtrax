import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'helpers/snack_bar_builder.dart';
import 'l10n/app_localizations.dart';
import 'l10n/l10n.dart';

import 'package:provider/provider.dart';

import 'screens/chrome_required_screen.dart';
import 'utils/platform_info.dart';

import 'connector/meshcore_connector.dart';
import 'services/chat_icon_photos.dart';
import 'services/photo_mesh.dart';
import 'services/photo_model_downloads.dart';
import 'services/photo_reports.dart';
import 'services/photo_store.dart';
import 'models/channel.dart';
import 'models/contact.dart';
import 'screens/chat_screen.dart';
import 'screens/channel_chat_screen.dart';
import 'screens/scanner_screen.dart';
import 'services/storage_service.dart';
import 'services/message_retry_service.dart';
import 'services/path_graph/path_graph_service.dart';
import 'services/app_settings_service.dart';
import 'services/heard_service.dart';
import 'services/self_motion.dart';
import 'services/notification_service.dart';
import 'services/companion_cli_service.dart';
import 'services/ble_debug_log_service.dart';
import 'services/app_debug_log_service.dart';
import 'services/background_service.dart';
import 'services/map_packs_service.dart';
import 'services/map_storage.dart';
import 'services/poi_service.dart';
import 'services/routing_service.dart';
import 'services/trax_service.dart';
import 'services/trip_service.dart';
import 'services/trip_positions.dart';
import 'services/trax_beacon_service.dart';
import 'services/radio_ask_service.dart';
import 'services/nearby_regions_asker.dart';
import 'services/region_service.dart';
import 'services/sos_service.dart';
import 'services/chat_text_scale_service.dart';
import 'services/dev_remote_service_web.dart'
    if (dart.library.io) 'services/dev_remote_service.dart';
import 'services/ui_view_state_service.dart';
import 'services/water_routing_service.dart';
import 'storage/app_debug_log_store.dart';
import 'storage/channel_message_store.dart';
import 'storage/prefs_manager.dart';
import 'utils/app_logger.dart';
import 'utils/app_theme.dart';
import 'utils/format_bytes.dart';
import 'utils/scroll_jank_reporter.dart';
import 'widgets/app_scroll_behavior.dart';
import 'widgets/legacy_material_bridge.dart';
import 'widgets/remote_bench_pill.dart';
import 'widgets/repair_offer.dart';
import 'widgets/trax_dialogs.dart';
import 'services/trex_follow_service.dart';
import 'services/trex_heights_queue.dart';
import 'services/trex_mesh.dart';
import 'services/trex_store.dart';
import 'services/voice_mesh.dart';
import 'services/voice_model_downloads.dart';
import 'services/world_places_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SharedPreferences cache
  await PrefsManager.initialize();
  if (!PlatformInfo.isWeb) await ChatIconPhotos.initialize();

  // Initialize services
  final storage = StorageService();
  final connector = MeshCoreConnector();
  // Where maps and the photo model are kept: the SD card or the phone. A
  // move left for this start finishes here, before anything opens them.
  if (!PlatformInfo.isWeb) MapStorage.instance = await MapStorage.open();
  // Photos: listen for them from the start.
  await checkPhotoMemory();
  if (photosSupported) {
    PhotoMesh.of(connector);
    unawaited(PhotoStore.instance.load());
    unawaited(PhotoReports.instance.sendWaiting());
  }
  final pathGraphService = PathGraphService();
  final retryService = MessageRetryService();
  // A developer's build only (--dart-define=MESHTRAX_REMOTE_KEY): see
  // DevRemoteService.
  if (DevRemoteService.builtIn) unawaited(DevRemoteService(connector).start());
  final appSettingsService = AppSettingsService();
  final bleDebugLogService = BleDebugLogService();
  final appDebugLogService = AppDebugLogService(
    store: await AppDebugLogStore.open(),
  );
  final backgroundService = BackgroundService();
  final chatTextScaleService = ChatTextScaleService();
  final uiViewStateService = UiViewStateService();

  // Load settings
  await appSettingsService.loadSettings();

  // Initialize app logger
  appLogger.initialize(
    appDebugLogService,
    enabled: appSettingsService.settings.appDebugLogEnabled,
  );
  // The lines of earlier runs come back while the app starts.
  unawaited(appDebugLogService.restore());

  // UI stall reporter: a debug-log line for every frame that took 50 ms or
  // longer (three dropped frames), at most two a second so one long stall
  // cannot flood the ring buffer. Flutter collects these timings anyway;
  // this only reads them. Perf builds only (AppLogger.perfEnabled).
  if (AppLogger.perfEnabled) {
    var lastStallLog = DateTime.fromMillisecondsSinceEpoch(0);
    SchedulerBinding.instance.addTimingsCallback((timings) {
      if (!appLogger.isEnabled) return;
      for (final t in timings) {
        final total = t.totalSpan.inMilliseconds;
        if (total < 50) continue;
        final now = DateTime.now();
        if (now.difference(lastStallLog).inMilliseconds < 500) continue;
        lastStallLog = now;
        appLogger.info(
          'UI stall $total ms (build ${t.buildDuration.inMilliseconds}, '
          'raster ${t.rasterDuration.inMilliseconds})',
          tag: 'Perf',
          noNotify: true,
        );
      }
    });
    // A scroll stutters on frames well under 50 ms: one line per scroll
    // that dropped any (the app is wrapped in its listener below).
    SchedulerBinding.instance
        .addTimingsCallback(ScrollJankReporter.instance.onTimings);
  }

  // Initialize notification service
  final notificationService = NotificationService();
  await notificationService.initialize();
  await backgroundService.initialize();
  // Clear any orphaned foreground service from a previously killed instance
  await backgroundService.stop();
  _registerThirdPartyLicenses();

  await chatTextScaleService.initialize();
  await uiViewStateService.initialize();

  // Wire up connector with services
  connector.initialize(
    retryService: retryService,
    appSettingsService: appSettingsService,
    bleDebugLogService: bleDebugLogService,
    appDebugLogService: appDebugLogService,
    backgroundService: backgroundService,
  );

  // "Check sends with observers" (opt-in) hears about every channel send.
  HeardService.instance.attach(connector);
  // Which way and how fast the radio goes, for a shared My location.
  SelfMotion.instance.attach(connector);

  // The path graph is an observe-only hook on the raw frame stream; it
  // runs only while its debug setting is on.
  Future<void> syncPathGraph() => appSettingsService.settings.pathGraphEnabled
      ? pathGraphService.start(connector)
      : pathGraphService.stop();
  appSettingsService.addListener(syncPathGraph);
  await syncPathGraph();

  final traxService = TraxService(connector, background: backgroundService);
  // A member's TRAX message gets Switch too or Leave too on its notification.
  connector.traxActionFor = traxService.notificationAction;

  // Offline map packs: cached catalogue, installed packs, and downloads
  // restored from the last run. Pack storage doesn't exist on the web.
  final mapPacksService = PlatformInfo.isWeb
      ? null
      : await MapPacksService.create(
          appSettingsService,
          root: MapStorage.instance?.mapsRoot,
          worldDir: MapStorage.instance?.worldDir,
          storageOut: () => MapStorage.instance?.mapsUnavailable ?? false,
          freeBytes: MapStorage.instance?.freeForMaps,
        );
  // Offline routing and points of interest, per region, beside the packs.
  final routingService = mapPacksService == null
      ? null
      : await RoutingService.create(mapPacksService);
  final poiService = mapPacksService == null
      ? null
      : await PoiService.create(mapPacksService);
  // Water routing, per chart area, beside the charts.
  final waterRoutingService = mapPacksService == null
      ? null
      : WaterRoutingService.create(mapPacksService);
  // The photo model downloads through the map downloader; this installs what
  // it handed over while the app was closed.
  if (photosSupported && mapPacksService != null) {
    await PhotoModelDownloads.start(
      mapPacksService,
      dir: MapStorage.instance?.modelDir,
    );
    // Voice notes run where photos do (LiteRT); their model sits in the
    // photo model's folder.
    VoiceModelDownloads.start(
      mapPacksService,
      modelDir: PhotoModelDownloads.instance!.dir,
    );
  }
  // An old copy from a finished move goes, or the move asked for starts.
  // A card that goes out takes its maps off the map until it's back.
  if (MapStorage.instance case final mapStorage?) {
    unawaited(mapStorage.follow());
    mapStorage.watchCard(
      onChange: () => unawaited(mapPacksService?.reloadInstalled()),
    );
  }

  await connector.loadContactCache();
  // Channel settings and messages are keyed by channel identity, so the
  // cached channel list must load first.
  await connector.loadCachedChannels();
  await connector.loadChannelSettings();

  // The user's own SOS outlives every screen, and a restart picks it up.
  final sosService = SosService(connector);
  await sosService.restore();

  final regionService = RegionService();
  await regionService.load();

  // Trex: the routes people follow, and their heights from the contours.
  final trexStore = TrexStore();
  await trexStore.load();
  TrexHeightsQueue(
    store: trexStore,
    maps: mapPacksService,
    settings: appSettingsService,
  ).start();
  final trexMesh = TrexMesh(connector)..start();
  // Voice notes come in on every platform; phones and Macs record and play.
  final voiceMesh = VoiceMesh(connector)..start();
  final trexFollow = TrexFollowService(
    store: trexStore,
    connector: connector,
    settings: appSettingsService,
  )..start();
  connector.regionService = regionService;
  final nearbyRegions = NearbyRegionsAsker(connector, regionService);
  connector.onManualDiscoverDone = nearbyRegions.askAll;
  // A repeat of an SOS stops alerting once its pin is dismissed.
  connector.isPinDismissed = (chatId, messageId) =>
      uiViewStateService.dismissedPins(chatId).contains(messageId);

  // Channel messages live in the database and reach the UI through watched
  // queries — nothing to preload (Phase 3d).

  runApp(
    MeshTraxApp(
      connector: connector,
      pathGraphService: pathGraphService,
      traxService: traxService,
      retryService: retryService,
      storage: storage,
      appSettingsService: appSettingsService,
      bleDebugLogService: bleDebugLogService,
      appDebugLogService: appDebugLogService,
      mapPacksService: mapPacksService,
      routingService: routingService,
      poiService: poiService,
      waterRoutingService: waterRoutingService,
      chatTextScaleService: chatTextScaleService,
      uiViewStateService: uiViewStateService,
      sosService: sosService,
      regionService: regionService,
      trexStore: trexStore,
      trexFollow: trexFollow,
      trexMesh: trexMesh,
      voiceMesh: voiceMesh,
    ),
  );
  // Rows from before v12 get their match columns, once the app is drawn.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(ChannelMessageStore().backfillMatchColumns().catchError((Object e) {
      appLogger.warn('Match column backfill stopped: $e');
      return 0;
    }));
  });
}

void _registerThirdPartyLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield const LicenseEntryWithLineBreaks(
      <String>['GeoNames'],
      '''
The town names and positions in the base map that comes with the app are
from GeoNames (cities1000): https://www.geonames.org/

Creative Commons Attribution 4.0 International (CC BY 4.0)
https://creativecommons.org/licenses/by/4.0/
''',
    );
    yield const LicenseEntryWithLineBreaks(
      <String>['Natural Earth'],
      '''
The base map that comes with the app, and the outlines of states, provinces
and countries that places are named from, are made with Natural Earth:
https://www.naturalearthdata.com/

Public domain.
''',
    );
    yield LicenseEntryWithLineBreaks(
      <String>['JetBrains Mono'],
      await rootBundle.loadString('assets/fonts/JetBrainsMono-OFL.txt'),
    );
    for (final file in [
      'LiteRT-LICENSE.txt',
      'LiteRT-THIRD_PARTY_NOTICE.txt',
    ]) {
      yield LicenseEntryWithLineBreaks(
        <String>['LiteRT'],
        await rootBundle.loadString('assets/licenses/$file'),
      );
    }
    yield LicenseEntryWithLineBreaks(
      <String>['BlazeFace (MediaPipe)'],
      await rootBundle.loadString('assets/licenses/BlazeFace-NOTICE.txt'),
    );
    yield LicenseEntryWithLineBreaks(
      <String>['Interactive Segmenter (MediaPipe)'],
      await rootBundle.loadString('assets/licenses/MagicTouch-NOTICE.txt'),
    );
  });
}

class MeshTraxApp extends StatefulWidget {
  final MeshCoreConnector connector;
  final PathGraphService pathGraphService;
  final TraxService traxService;
  final MessageRetryService retryService;
  final StorageService storage;
  final AppSettingsService appSettingsService;
  final BleDebugLogService bleDebugLogService;
  final AppDebugLogService appDebugLogService;

  /// Null on the web, where offline maps aren't available.
  final MapPacksService? mapPacksService;
  final RoutingService? routingService;
  final PoiService? poiService;
  final WaterRoutingService? waterRoutingService;
  final ChatTextScaleService chatTextScaleService;
  final UiViewStateService uiViewStateService;
  final SosService sosService;
  final RegionService regionService;
  final TrexStore? trexStore;
  final TrexFollowService? trexFollow;
  final TrexMesh? trexMesh;
  final VoiceMesh? voiceMesh;

  const MeshTraxApp({
    super.key,
    required this.connector,
    required this.pathGraphService,
    required this.traxService,
    required this.retryService,
    required this.storage,
    required this.appSettingsService,
    required this.bleDebugLogService,
    required this.appDebugLogService,
    required this.mapPacksService,
    this.routingService,
    this.poiService,
    this.waterRoutingService,
    required this.chatTextScaleService,
    required this.uiViewStateService,
    required this.sosService,
    required this.regionService,
    this.trexStore,
    this.trexFollow,
    this.trexMesh,
    this.voiceMesh,
  });

  @override
  State<MeshTraxApp> createState() => _MeshTraxAppState();
}

class _MeshTraxAppState extends State<MeshTraxApp> {
  late final AppLifecycleListener _lifecycleListener;
  late final StreamSubscription<BlockedCliCommand> _blockedCliSubscription;
  late final StreamSubscription<TraxPrompt> _traxPrompts;
  StreamSubscription<DownloadRefused>? _refusedDownloads;
  late final TraxQuestions _trax;
  late final RepairOffers _repairOffers;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: () => NotificationService().cancelAll(),
      onDetach: () => widget.connector.disconnect(manual: true),
    );
    // Notifications don't show on Windows; the snackbar covers every
    // platform while the app is open.
    _blockedCliSubscription = widget.connector.blockedCliCommands.listen((
      blocked,
    ) {
      final context = NotificationService.navigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      showDismissibleSnackBar(
        context,
        content: Text(
          context.l10n.companionCli_blocked(
            blocked.contactName,
            blocked.command,
          ),
        ),
      );
    });

    // A download that can't start (the SD card with the maps is out, or
    // there isn't room) says why, from whatever screen asked.
    _refusedDownloads = widget.mapPacksService?.downloadsRefused.listen((why) {
      final context = NotificationService.navigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      final l10n = context.l10n;
      showDismissibleSnackBar(
        context,
        content: Text(switch (why) {
          DownloadsWaitForCard() => l10n.offlineMaps_downloadsWaitCard,
          NoRoomToDownload(:final needed, :final free) =>
            l10n.offlineMaps_downloadNoRoom(
              formatBytes(needed),
              formatBytes(free),
            ),
        }),
      );
    });

    // TRAX mode asks over whatever screen is open; nothing switches by itself.
    _trax = TraxQuestions(widget.traxService, NotificationService.navigatorKey);
    _traxPrompts = widget.traxService.prompts.listen(_trax.ask);

    // Local repair asks once, over whatever screen is open, after an ask
    // this phone could have answered.
    _repairOffers = RepairOffers(NotificationService.navigatorKey)..start();

    // Route notification taps to the relevant chat, and handle a notification
    // that cold-started the app once the first frame is ready.
    NotificationService().onNotificationTap = _handleNotificationTap;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pending = NotificationService().consumePendingLaunchPayload();
      if (pending != null) _handleNotificationTap(pending);
    });
  }

  void _handleNotificationTap(String tapped) {
    final navigator = NotificationService.navigatorKey.currentState;
    if (navigator == null) return;
    final connector = widget.connector;
    // TRAX mode's reminder, and Switch too or Leave too on a member's TRAX
    // message, ask their question again while it still fits.
    final untrax = _trax.onTap(tapped);
    if (untrax == null) return;
    // An SOS notification's Got it: its chat opens as for a tap and sends
    // it, or says the radio is away.
    final gotIt = untrax.startsWith('gotit:');
    final payload = gotIt ? untrax.substring('gotit:'.length) : untrax;

    if (payload.startsWith('mention:')) {
      // mention:<channelIndex>:<messageId> — open the channel AND land on
      // the message the user was mentioned in.
      final rest = payload.substring('mention:'.length);
      final cut = rest.indexOf(':');
      if (cut <= 0) return;
      final index = int.tryParse(rest.substring(0, cut));
      final messageId = rest.substring(cut + 1);
      if (index == null || messageId.isEmpty) return;
      Channel? channel;
      for (final c in connector.channels) {
        if (c.index == index) {
          channel = c;
          break;
        }
      }
      if (channel == null) return;
      // Even over the same channel: the new page lands on the message.
      NotificationService.openChat(
        navigator,
        ChannelChatScreen(
          channel: channel,
          scrollToMessageId: messageId,
          gotIt: gotIt,
        ),
      );
    } else if (payload.startsWith('channel:')) {
      final index = int.tryParse(payload.substring('channel:'.length));
      if (index == null) return;
      // Already on screen, and catching up on what it missed.
      if (connector.activeChannelIndex == index) return;
      Channel? channel;
      for (final c in connector.channels) {
        if (c.index == index) {
          channel = c;
          break;
        }
      }
      if (channel == null) return;
      NotificationService.openChat(
          navigator, ChannelChatScreen(channel: channel));
    } else {
      if (connector.activeContactKey == payload) return;
      // allContacts: the radio may have overwritten the sender since, and the
      // messages are still here.
      Contact? contact;
      for (final c in connector.allContacts) {
        if (c.publicKeyHex == payload) {
          contact = c;
          break;
        }
      }
      if (contact == null) return;
      NotificationService.openChat(navigator, ChatScreen(contact: contact));
    }
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _blockedCliSubscription.cancel();
    _refusedDownloads?.cancel();
    _traxPrompts.cancel();
    _repairOffers.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: widget.connector),
        ChangeNotifierProvider.value(value: widget.pathGraphService),
        ChangeNotifierProvider.value(value: widget.traxService),
        ChangeNotifierProvider.value(value: widget.retryService),
        ChangeNotifierProvider.value(value: widget.appSettingsService),
        ChangeNotifierProvider.value(value: widget.bleDebugLogService),
        ChangeNotifierProvider.value(value: widget.appDebugLogService),
        ChangeNotifierProvider.value(value: widget.chatTextScaleService),
        ChangeNotifierProvider.value(value: widget.uiViewStateService),
        ChangeNotifierProvider.value(value: widget.sosService),
        ChangeNotifierProvider.value(value: widget.regionService),
        if (widget.trexStore case final trex?)
          ChangeNotifierProvider.value(value: trex),
        ChangeNotifierProvider(create: (_) => WorldPlacesService()),
        if (widget.trexFollow case final follow?)
          ChangeNotifierProvider.value(value: follow),
        if (widget.trexMesh case final mesh?) Provider.value(value: mesh),
        if (widget.voiceMesh case final mesh?) Provider.value(value: mesh),
        ChangeNotifierProvider(
          create: (_) => RadioAskService(
            widget.connector,
            repeaterHeardRecently: () =>
                widget.retryService.repeaterHeardRecently,
          ),
        ),
        // Not lazy: they keep the trip's locations with no screen open.
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => TripPositions(widget.connector, widget.traxService),
        ),
        // Not lazy: it grants the trip members with no screen open.
        ChangeNotifierProvider(
          lazy: false,
          create: (context) => TripService(
            widget.connector,
            widget.traxService,
            context.read<RadioAskService>(),
            positions: context.read<TripPositions>(),
          ),
        ),
        ChangeNotifierProvider(
          lazy: false,
          create: (context) => TraxBeaconService(
            widget.connector,
            widget.traxService,
            context.read<TripService>(),
          ),
        ),
        Provider.value(value: widget.storage),
        if (widget.mapPacksService case final maps?)
          ChangeNotifierProvider.value(value: maps),
        if (widget.routingService case final routing?)
          ChangeNotifierProvider.value(value: routing),
        if (widget.poiService case final poi?)
          ChangeNotifierProvider.value(value: poi),
        if (widget.waterRoutingService case final water?)
          ChangeNotifierProvider.value(value: water),
      ],
      child: Consumer<AppSettingsService>(
        builder: (context, settingsService, child) {
          return MaterialApp(
            navigatorKey: NotificationService.navigatorKey,
            navigatorObservers: [NotificationService.routeObserver],
            title: 'MeshTrax',
            debugShowCheckedModeBanner: false,
            scrollBehavior: const AppScrollBehavior(),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: _localeFromSetting(
              settingsService.settings.languageOverride,
            ),
            theme: appTheme(Brightness.light),
            darkTheme: appTheme(Brightness.dark),
            themeMode: _themeModeFromSetting(
              settingsService.settings.themeMode,
            ),
            builder: (context, child) {
              // Update notification service with resolved locale
              final locale = Localizations.localeOf(context);
              NotificationService().setLocale(locale);
              final l10n = AppLocalizations.of(context);
              widget.traxService.setNotificationTexts(
                title: l10n.trax_isOn,
                text: l10n.trax_notificationText,
                meshTitle: l10n.trax_meshIsOn,
                meshText: l10n.trax_meshNotificationText,
              );
              widget.mapPacksService?.setNotificationTitles(
                running: l10n.offlineMaps_notificationRunning,
                paused: l10n.offlineMaps_notificationPaused,
                failed: l10n.offlineMaps_notificationFailed,
              );
              if (child == null) return const SizedBox.shrink();
              final Widget app = DevRemoteService.builtIn
                  ? RemoteBenchCorner(child: LegacyMaterialBridge(child: child))
                  : LegacyMaterialBridge(child: child);
              return AppLogger.perfEnabled
                  ? ScrollJankReporter.instance.wrap(app)
                  : app;
            },
            home: (PlatformInfo.isWeb && !PlatformInfo.isChrome)
                ? const ChromeRequiredScreen()
                : const ScannerScreen(),
          );
        },
      ),
    );
  }

  ThemeMode _themeModeFromSetting(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Locale? _localeFromSetting(String? languageCode) {
    if (languageCode == null) return null;
    return Locale(languageCode);
  }
}
