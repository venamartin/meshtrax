import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart' as ll;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxcoords/traxcoords.dart';
import 'package:traxmap/traxmap.dart';
import 'package:traxroute/traxroute.dart';
import 'package:traxwater/traxwater.dart'
    show EndsShort, EndsShortReason, WaterRouteOptions, WaterRoutingProblem;

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/date_time_helper.dart';
import 'package:meshtrax/helpers/link_handler.dart';
import 'package:meshtrax/helpers/structured_message.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/helpers/path_helper.dart';
import 'package:meshtrax/models/map_focus.dart';
import 'package:meshtrax/widgets/thing_sheet.dart';
import 'package:meshtrax/services/path_trace_run.dart';
import 'package:meshtrax/models/message.dart';
import 'package:meshtrax/screens/chat_screen.dart';
import 'package:meshtrax/screens/map_screen.dart';
import 'package:meshtrax/screens/offline_maps_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/map_packs_service.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/services/routing_service.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/services/water_routing_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/app_map.dart';
import 'package:meshtrax/widgets/icon_help.dart';
import 'package:meshtrax/widgets/map_controls.dart';
import 'package:meshtrax/widgets/map_layers_sheet.dart';
import 'package:meshtrax/widgets/node_marker.dart';
import 'package:meshtrax/widgets/path_trace_sheet.dart';
import 'package:meshtrax/widgets/repeater_ping_dialog.dart';
import 'package:meshtrax/widgets/trace_level_chip.dart';
import 'package:meshtrax/widgets/quick_switch_bar.dart';
import 'package:meshtrax/widgets/room_login_dialog.dart';
import 'package:meshtrax/widgets/route_sheet.dart';
import 'package:meshtrax/widgets/water_route_parts.dart';
import 'package:path_graph/path_graph.dart'
    as pg
    show ObservationOrigin, RouteResult;

import '../helpers/map_fakes.dart';
import '../helpers/water_fakes.dart';

class _FakeConnector extends MeshCoreConnector {
  _FakeConnector({required this.nodes, this.self, this.gps});

  final List<Contact> nodes;
  ll.LatLng? self;

  /// The radio reports a new position of its own.
  void moveSelf(ll.LatLng? position) {
    self = position;
    notifyListeners();
  }

  /// The radio's `gps` setting: null when it has no GPS module.
  String? gps;
  final gpsSets = <bool>[];

  @override
  bool get hasGps => gps != null;
  @override
  bool get gpsOn => gps == '1';

  /// Whether the GPS reading changed lately, and when it last did.
  bool fresh = true;
  DateTime? changedAt;
  @override
  bool get selfGpsIsFresh => fresh;
  @override
  DateTime? get selfGpsChangedAt => changedAt;
  @override
  Future<void> setGps(bool on) async {
    gpsSets.add(on);
    gps = on ? '1' : '0';
    notifyListeners();
  }

  void replaceNode(int index, Contact node) {
    nodes[index] = node;
    notifyListeners();
  }

  @override
  List<Contact> get allContacts => nodes;
  @override
  List<Contact> get contacts => nodes;
  @override
  List<Channel> get channels => const [];
  @override
  double? get selfLatitude => self?.latitude;
  @override
  double? get selfLongitude => self?.longitude;
  @override
  Future<void> getChannels({int? maxChannels, bool force = false}) async {}
  @override
  Future<Map<String, List<Message>>> loadPossiblePinMessages(
    Iterable<Contact> contacts,
  ) async => const {};
  @override
  Future<Map<String, List<ChannelMessage>>> loadPossiblePinChannelMessages(
    Iterable<Channel> channels,
  ) async => const {};
  @override
  Stream<Map<String, ({ChannelMessage message, int sortUs, ChannelMessage? unread})>>
  watchChannelLatest() => const Stream.empty();
}

// The values a real radio reports: frequency in kHz despite the getter's name.

/// A radio whose DMs hold location pins, and its one channel [channelPins].
class _PinConnector extends _FakeConnector {
  _PinConnector({
    required super.nodes,
    required this.pins,
    this.channelPins = const [],
  });

  final Map<String, List<Message>> pins;
  final List<ChannelMessage> channelPins;
  final hike = Channel(index: 1, name: '#hike', psk: Uint8List(16));

  @override
  List<Channel> get channels => channelPins.isEmpty ? const [] : [hike];
  @override
  Future<Map<String, List<Message>>> loadPossiblePinMessages(
    Iterable<Contact> contacts,
  ) async => pins;
  @override
  Future<Map<String, List<ChannelMessage>>> loadPossiblePinChannelMessages(
    Iterable<Channel> channels,
  ) async => {hike.idKey: channelPins};
}

/// A radio whose database is slow to hand over the messages that may hold
/// pins, from DMs and from its one channel.
class _SlowPinConnector extends _FakeConnector {
  _SlowPinConnector({required super.nodes});

  final direct = Completer<Map<String, List<Message>>>();
  final channel = Completer<Map<String, List<ChannelMessage>>>();
  final hike = Channel(index: 1, name: '#hike', psk: Uint8List(16));

  @override
  List<Channel> get channels => [hike];
  @override
  Future<Map<String, List<Message>>> loadPossiblePinMessages(
    Iterable<Contact> contacts,
  ) => direct.future;
  @override
  Future<Map<String, List<ChannelMessage>>> loadPossiblePinChannelMessages(
    Iterable<Channel> channels,
  ) => channel.future;
}

/// A radio that messaged some people lately and heard some repeaters
/// directly.
class _KnownConnector extends _FakeConnector {
  _KnownConnector({
    required super.nodes,
    required this.messaged,
    required List<Contact> heard,
  }) : heard = [
         for (final c in heard)
           DirectRepeater(
             pubkeyPrefix: c.publicKey.sublist(0, 1),
             publicKey: c.publicKey,
             snr: 5,
           ),
       ];

  final Set<String> messaged;
  final List<DirectRepeater> heard;

  @override
  Future<Set<String>> contactsWithMessagesSince(DateTime since) async =>
      messaged;
  @override
  List<DirectRepeater> get directRepeaters => heard;
}

class _RadioConnector extends _FakeConnector {
  _RadioConnector({required super.nodes});

  final written = <String>{};
  @override
  bool wroteContactPath(Contact contact) =>
      written.contains(contact.publicKeyHex);

  @override
  int? get currentFreqHz => 910525;
  @override
  int? get currentBwHz => 62500;
  @override
  int? get currentSf => 7;
  @override
  int? get currentTxPower => 22;
  /// Every frame handed to the radio.
  final sent = <Uint8List>[];

  /// The trace requests among them.
  List<Uint8List> get traces => [
    for (final frame in sent)
      if (frame.isNotEmpty && frame[0] == cmdSendTracePath) frame,
  ];

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    sent.add(data);
  }

  @override
  set pendingTraceTag(int? tag) {} // the real one starts a timer
}

/// A radio that is connected.
class _ConnectedRadio extends _RadioConnector {
  _ConnectedRadio({required super.nodes});

  @override
  bool get isConnected => true;
}

/// A radio that answers an add with [saves].
class _AddingConnector extends _FakeConnector {
  _AddingConnector({required super.nodes, required this.saves});

  final bool saves;
  final adds = <String>[];

  @override
  Future<bool> importDiscoveredContact(
    Contact contact, {
    int? lastAdvertEpochSeconds,
  }) async {
    adds.add(contact.publicKeyHex);
    return saves;
  }
}

class _NoDownloads implements PackDownloader {
  @override
  Stream<PackDownload> get updates => const Stream.empty();
  @override
  List<PackDownload> get downloads => const [];
  @override
  Future<void> start(DownloadItem item) async {}
  @override
  Future<void> pause(String packId) async {}
  @override
  Future<void> resume(String packId) async {}
  @override
  Future<void> cancel(String packId) async {}
  @override
  Future<void> finish(String id, {String? error}) async {}
}

/// Routing data on hand, and a straight line for every route.
class _Routing extends RoutingService {
  _Routing(
    MapPacksService maps, {
    this.elevations = const [10, 12],
    this.hasData = true,
    this.steps = const [],
  }) : super(
         maps: maps,
         store: RoutingStore(Directory('${maps.cacheDir.path}/routing')),
         engine: null,
       );

  final requests = <(PathType, RouteOptions)>[];
  final List<double> elevations;
  final bool hasData;
  final List<Maneuver> steps;

  /// Holds routes back until it completes.
  Completer<void>? gate;

  /// Where routes begin instead of at their start: the nearest path, off
  /// any path from the start.
  LatLon? snapStart;

  @override
  bool get available => true;
  @override
  bool get hasRoutingData => hasData;
  @override
  Future<RouteResult> route(
    LatLon from,
    LatLon to,
    PathType type, {
    RouteOptions options = const RouteOptions(),
    String language = 'en-US',
  }) async {
    requests.add((type, options));
    await gate?.future;
    return RouteResult(
      pathType: type,
      points: [snapStart ?? from, to],
      elevations: elevations,
      elevationIntervalM: 30,
      km: 1.1,
      seconds: 900,
      maneuvers: steps,
      kmShortOfDestination: 0,
      kmFromStart: snapStart == null ? 0 : kmBetween(from, snapStart!),
    );
  }
}

Contact _node(String name, int type, int seed, double lat, double lon) =>
    Contact(
      publicKey: Uint8List.fromList(List.filled(32, seed)),
      name: name,
      type: type,
      pathLength: 0,
      path: Uint8List(0),
      pathHashSize: 1,
      latitude: lat,
      longitude: lon,
      lastSeen: DateTime.now(),
    );

void main() {
  late Directory tmp;
  late MapPacksService maps;

  final systemFormats = DateTimeHelper.systemFormats;
  setUp(() async {
    // Times as a US phone writes them, whatever machine runs the tests.
    DateTimeHelper.systemFormats = () => null;
    addTearDown(() => DateTimeHelper.systemFormats = systemFormats);
    // The first route's one-time popup has its own tests.
    SharedPreferences.setMockInitialValues({RouteSheet.conditionsToldKey: true});
    PrefsManager.reset();
    await PrefsManager.initialize();
    tmp = await Directory.systemTemp.createTemp('mapscreen');
    maps = MapPacksService(
      manager: PackManager(Directory('${tmp.path}/packs')),
      downloader: _NoDownloads(),
      cacheDir: tmp,
      styles: StyleRegistry(MemoryStyles()),
    );
  });
  tearDown(() => tmp.delete(recursive: true));

  var guessedLocationsOn = false;

  Future<void> pumpMap(
    WidgetTester tester,
    MeshCoreConnector connector, {
    Widget screen = const MapScreen(),
    RoutingService? routing,
    WaterRoutingService? water,
    String mapType = 'osm',
    Size view = const Size(800, 900),
    UiViewStateService? viewState,
    PathGraphService? pathGraph,
    bool repeaters = true,
    Locale? locale,
  }) async {
    tester.view.physicalSize = view;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: connector),
          ChangeNotifierProvider(
            create: (_) =>
                AppSettingsService()
                  ..setMapShowRepeaters(repeaters)
                  ..setMapShowOtherNodes(true)
                  ..setMapShowMarkers(true)
                  ..setMapShowGuessedLocations(guessedLocationsOn)
                  ..setMapType(mapType),
          ),
          if (viewState != null)
            ChangeNotifierProvider.value(value: viewState)
          else
            ChangeNotifierProvider(create: (_) => UiViewStateService()),
          ChangeNotifierProvider<MapPacksService>.value(value: maps),
          ChangeNotifierProvider.value(value: pathGraph ?? PathGraphService()),
          if (routing != null) ChangeNotifierProvider.value(value: routing),
          if (water != null) ChangeNotifierProvider.value(value: water),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => screen)),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  List<MapOverlay> overlays(WidgetTester tester) =>
      tester.widget<AppMap>(find.byType(AppMap)).overlays;

  T overlay<T extends MapOverlay>(WidgetTester tester, String id) =>
      overlays(tester).whereType<T>().firstWhere((o) => o.id == id);

  // 2026-11-29: a tapped thing opens a sheet over the map, the same look
  // everywhere (CLAUDE.md, Look and feel).
  group('a tapped thing', () {
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Finder button<T>(String label) => find.ancestor(
      of: find.text(label),
      matching: find.byWidgetPredicate((w) => w is T),
    );

    testWidgets("a repeater's sheet: Line of sight first and shaded, the "
        'rest outlined, and its key to copy', (tester) async {
      final hill = _node('Hill', advTypeRepeater, 4, 41.82, -71.41);
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpMap(tester, _FakeConnector(nodes: [hill]));
      overlay<MapMarker>(tester, 'node:${hill.publicKeyHex}').onTap!();
      await settle(tester);

      expect(find.byType(AlertDialog), findsNothing);
      expect(
        tester.widget<BottomSheet>(find.byType(BottomSheet)).showDragHandle,
        isTrue,
      );
      expect(find.text('Repeater · Just now'), findsOneWidget);
      expect(button<FilledButton>('Line of sight'), findsOneWidget);
      expect(button<OutlinedButton>('Radio reach'), findsOneWidget);
      expect(button<OutlinedButton>('Manage Repeater'), findsOneWidget);
      expect(
        tester.widget<OutlinedButton>(button<OutlinedButton>('Ping')).onPressed,
        isNull,
        reason: 'no radio to ping with',
      );
      expect(find.text('Close'), findsNothing);

      expect(find.text(hill.shortPubKeyHex), findsOneWidget);
      await tester.tap(find.byTooltip('Copy key'));
      await settle(tester);
      expect(copied, [hill.publicKeyHex]);
    });

    testWidgets('a repeater is pinged from its sheet', (tester) async {
      final hill = _node('Hill', advTypeRepeater, 4, 41.82, -71.41);
      final radio = _ConnectedRadio(nodes: [hill]);
      await pumpMap(tester, radio);
      overlay<MapMarker>(tester, 'node:${hill.publicKeyHex}').onTap!();
      await settle(tester);

      await tester.tap(button<OutlinedButton>('Ping'));
      await settle(tester);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.byType(RepeaterPingDialog), findsOneWidget);
      expect(radio.traces.single.sublist(10), hill.publicKey.sublist(0, 1));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a pin from a message: who sent it and when, another app, '
        'Hide and Remove', (tester) async {
      final ana = _node('Ana', advTypeChat, 1, 41.82, -71.41);
      final sent = DateTime.now().subtract(const Duration(minutes: 5));
      final radio = _PinConnector(
        nodes: [ana],
        pins: {
          ana.publicKeyHex: [
            Message(
              senderKey: ana.publicKey,
              text: const LocationMessage(
                position: ll.LatLng(41.8, -71.4),
                label: 'Camp',
              ).toWire(),
              timestamp: sent,
              isOutgoing: false,
            ),
          ],
        },
      );
      await pumpMap(tester, radio);
      await settle(tester);
      MapMarker? pin() =>
          overlays(tester)
              .whereType<MapMarker>()
              .where((o) => o.id.startsWith('pin:'))
              .firstOrNull;
      pin()!.onTap!();
      await settle(tester);

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Camp'), findsOneWidget);
      final time = DateTimeHelper.time(tester.element(find.text('Camp')), sent);
      expect(find.text('Ana · Sent $time'), findsOneWidget);
      // No offline routing in this test: another app comes first.
      expect(button<FilledButton>('Open in another app'), findsOneWidget);
      expect(button<OutlinedButton>('Remove'), findsOneWidget);

      await tester.tap(find.text('Hide'));
      await settle(tester);
      expect(find.byType(BottomSheet), findsNothing);
      expect(pin(), isNull);
    });
  });

  // Review, 2026-12-22: a scan for pins that ended after the map had closed
  // named its pins from the closed map, and failed.
  group('a pin scan that ends after the map closed', () {
    final ana = _node('Ana', advTypeChat, 1, 41.82, -71.41);
    final pin = const LocationMessage(position: ll.LatLng(41.8, -71.4))
        .toWire();

    Future<void> openAndClose(
      WidgetTester tester,
      _SlowPinConnector radio,
    ) async {
      await pumpMap(tester, radio);
      Navigator.of(tester.element(find.byType(MapScreen))).pop();
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(MapScreen), findsNothing);
    }

    testWidgets('in DMs', (tester) async {
      final radio = _SlowPinConnector(nodes: [ana]);
      await openAndClose(tester, radio);
      radio.direct.complete({
        ana.publicKeyHex: [
          Message(
            senderKey: ana.publicKey,
            text: pin,
            timestamp: DateTime.now(),
            isOutgoing: false,
          ),
        ],
      });
      radio.channel.complete(const {});
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('in a channel', (tester) async {
      final radio = _SlowPinConnector(nodes: [ana]);
      radio.direct.complete(const {});
      await openAndClose(tester, radio);
      radio.channel.complete({
        radio.hike.idKey: [
          ChannelMessage(
            senderKey: null,
            senderName: 'Ana',
            text: pin,
            timestamp: DateTime.now(),
            isOutgoing: false,
            status: ChannelMessageStatus.sent,
            channelIndex: 1,
            messageId: 'p1',
          ),
        ],
      });
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  // 2026-11-29: nodes sized by the zoom and by how much they matter, and a
  // list when a tap covers more than one.
  group('node markers', () {
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> zoomTo(WidgetTester tester, double zoom) async {
      tester
          .widget<AppMap>(find.byType(AppMap))
          .controller!
          .move(const LatLng(41.81, -71.41), zoom: zoom);
      await settle(tester);
    }

    NodeMarker look(WidgetTester tester, Contact c) =>
        overlay<MapMarker>(tester, 'node:${c.publicKeyHex}').child!
            as NodeMarker;

    /// Where [c]'s marker is on the screen.
    Offset at(WidgetTester tester, Contact c) {
      final map = tester.widget<AppMap>(find.byType(AppMap));
      return tester.getTopLeft(find.byType(AppMap)) +
          map.controller!.toScreen(LatLng(c.latitude!, c.longitude!))!;
    }

    final hill = _node('Hill', advTypeRepeater, 4, 41.8, -71.4);
    final peak = _node('Peak', advTypeRepeater, 5, 41.80005, -71.40005);
    final room = _node('Den', advTypeRoom, 6, 41.803, -71.403);
    // Close in: offline with nothing downloaded, the map goes no closer than
    // it opened.
    const onHill = MapScreen(focus: MapFocusPoint(ll.LatLng(41.8, -71.4)));

    testWidgets('a dot far out, a small badge, then a full one; a repeater '
        'square, a room a diamond', (tester) async {
      await pumpMap(
        tester,
        _FakeConnector(nodes: [hill, room]),
        screen: onHill,
      );
      await zoomTo(tester, 7);
      expect(look(tester, hill).size, NodeMarker.dotSize);
      expect(look(tester, hill).shape, NodeShape.square);
      expect(look(tester, room).shape, NodeShape.diamond);
      // A finger's width to tap, whatever the size drawn.
      expect(
        overlay<MapMarker>(tester, 'node:${hill.publicKeyHex}').size,
        const Size(28, 28),
      );

      await zoomTo(tester, 10);
      expect(look(tester, hill).size, 22);
      await zoomTo(tester, 13);
      expect(look(tester, hill).size, 35);
      expect(
        overlay<MapMarker>(tester, 'node:${hill.publicKeyHex}').labelMinZoom,
        13,
      );
    });

    testWidgets('a favourite in full with its name, drawn on top; a repeater '
        'heard directly and a person messaged one size up', (tester) async {
      final fav = _node(
        'Fav',
        advTypeChat,
        7,
        41.81,
        -71.41,
      ).copyWith(flags: contactFlagFavorite);
      final ana = _node('Ana', advTypeChat, 8, 41.815, -71.415);
      final bo = _node('Bo', advTypeChat, 9, 41.816, -71.416);
      final radio = _KnownConnector(
        nodes: [fav, ana, bo, hill, room],
        messaged: {ana.publicKeyHex},
        heard: [hill],
      );
      await pumpMap(tester, radio, screen: onHill);
      await zoomTo(tester, 7);

      expect(look(tester, fav).size, 35);
      expect(
        overlay<MapMarker>(tester, 'node:${fav.publicKeyHex}').labelMinZoom,
        isNull,
      );
      expect(look(tester, ana).size, 22);
      expect(look(tester, hill).size, 22);
      expect(look(tester, bo).size, NodeMarker.dotSize);
      expect(look(tester, room).size, NodeMarker.dotSize);
      final ids = [
        for (final o in overlays(tester).whereType<MapMarker>())
          if (o.id.startsWith('node:')) o.id,
      ];
      expect(ids.last, 'node:${fav.publicKeyHex}');
      expect(
        ids.indexOf('node:${bo.publicKeyHex}'),
        lessThan(ids.indexOf('node:${ana.publicKeyHex}')),
      );
    });

    testWidgets('a tap on one node opens it; on two at once, a list that '
        'opens the one picked', (tester) async {
      await pumpMap(
        tester,
        _FakeConnector(nodes: [hill, peak, room]),
        screen: onHill,
      );
      await zoomTo(tester, 13);

      await tester.tapAt(at(tester, room));
      await settle(tester);
      expect(find.text('Which one?'), findsNothing);
      expect(find.text('Den'), findsWidgets);
      await tester.tapAt(const Offset(20, 20));
      await settle(tester);
      expect(find.byType(BottomSheet), findsNothing);

      await tester.tapAt(at(tester, hill));
      await settle(tester);
      expect(find.text('Which one?'), findsOneWidget);
      expect(find.text('Repeater · Just now'), findsNWidgets(2));
      expect(
        tester.widget<BottomSheet>(find.byType(BottomSheet)).showDragHandle,
        isTrue,
      );
      await tester.tap(find.widgetWithText(ListTile, 'Peak'));
      await settle(tester);
      expect(find.text('Which one?'), findsNothing);
      expect(find.text('Line of sight'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Peak'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('in a trace, the one picked from the list goes into the way', (
      tester,
    ) async {
      await pumpMap(
        tester,
        _RadioConnector(nodes: [hill, peak])
          ..self = const ll.LatLng(41.805, -71.405),
        screen: onHill,
      );
      await _startPathTrace(tester);
      // On the hill: the trace sheet, with its box, covers the map's lower
      // part.
      tester
          .widget<AppMap>(find.byType(AppMap))
          .controller!
          .move(const LatLng(41.8, -71.4), zoom: 13);
      await settle(tester);

      await tester.tapAt(at(tester, hill));
      await settle(tester);
      await tester.tap(find.widgetWithText(ListTile, 'Hill'));
      await settle(tester);
      expect(find.text('Which one?'), findsNothing);
      final line = overlay<MapLine>(tester, 'path-trace');
      expect(line.points.last, const LatLng(41.8, -71.4));
      await tester.pumpWidget(const SizedBox());
    });
  });

  // The chat or room login opened at once while the add ran behind it, so a
  // radio that refused the node (a full table with overwrite off) left a chat
  // whose DMs all failed with no reason given.
  group('a node not saved yet', () {
    const openChat = 'Chat';
    const joinRoom = 'Join Room';
    const refused = 'Failed to import contact.';

    Future<_AddingConnector> showNode(
      WidgetTester tester,
      Contact node, {
      required bool radioSaves,
    }) async {
      final radio = _AddingConnector(
        nodes: [node.copyWith(isActive: false)],
        saves: radioSaves,
      );
      await pumpMap(tester, radio);
      overlay<MapMarker>(tester, 'node:${node.publicKeyHex}').onTap!();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      return radio;
    }

    Future<void> press(WidgetTester tester, String button) async {
      await tester.tap(find.text(button));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets('Open chat says so when the radio cannot save it', (
      tester,
    ) async {
      final alice = _node('Alice', advTypeChat, 2, 41.82, -71.41);
      final radio = await showNode(tester, alice, radioSaves: false);

      await press(tester, openChat);

      expect(radio.adds, [alice.publicKeyHex]);
      expect(find.text(refused), findsOneWidget);
      expect(find.byType(ChatScreen), findsNothing);
    });

    testWidgets('Join room says so when the radio cannot save it', (
      tester,
    ) async {
      final room = _node('Clubhouse', advTypeRoom, 3, 41.82, -71.41);
      final radio = await showNode(tester, room, radioSaves: false);

      await press(tester, joinRoom);

      expect(radio.adds, [room.publicKeyHex]);
      expect(find.text(refused), findsOneWidget);
      expect(find.byType(RoomLoginDialog), findsNothing);
    });

    testWidgets('Join room asks for the password once the radio saved it', (
      tester,
    ) async {
      final room = _node('Clubhouse', advTypeRoom, 3, 41.82, -71.41);
      final radio = await showNode(tester, room, radioSaves: true);

      await press(tester, joinRoom);

      expect(radio.adds, [room.publicKeyHex]);
      expect(find.text(refused), findsNothing);
      expect(
        find.text(joinRoom),
        findsNothing,
        reason: 'the node dialog closed',
      );
      expect(find.byType(RoomLoginDialog), findsOneWidget);
    });
  });

  // On a phone the layers button straddled the route sheet's top edge and
  // covered its X, the only way to close the route.
  group("a point's sheet", () {
    Future<void> settle(WidgetTester tester, [int frames = 6]) async {
      for (var i = 0; i < frames; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    OfflineMapController map(WidgetTester tester) =>
        tester.widget<AppMap>(find.byType(AppMap)).controller!;

    Future<void> showMap(WidgetTester tester) => pumpMap(
      tester,
      _FakeConnector(nodes: const [], self: const ll.LatLng(41.81, -71.42)),
    );

    // A point a [share] of the way up the map, in the middle.
    LatLng up(WidgetTester tester, double share) {
      final b = map(tester).visibleBounds!;
      return LatLng(
        b.south + (b.north - b.south) * share,
        (b.west + b.east) / 2,
      );
    }

    Future<void> longPress(WidgetTester tester, LatLng at) async {
      tester.widget<AppMap>(find.byType(AppMap)).onLongPress!(at);
      await settle(tester);
    }

    // Where [point] is on the screen, and the middle of the map left above
    // the sheet.
    (double, double) whereAndMiddle(WidgetTester tester, LatLng point) {
      final top = tester.getTopLeft(find.byType(AppMap)).dy;
      final sheet = tester.getTopLeft(find.byType(BottomSheet)).dy;
      return (top + map(tester).toScreen(point)!.dy, (top + sheet) / 2);
    }

    testWidgets('leaves the map clear, with a pin while it is open', (
      tester,
    ) async {
      await showMap(tester);
      final point = up(tester, 0.8);
      final center = map(tester).camera!.center;
      await longPress(tester, point);
      expect(find.text('Share marker here'), findsOneWidget);
      expect(find.byType(AnimatedModalBarrier), findsNothing);
      expect(overlay<MapMarker>(tester, 'sheet-pin').position, point);
      // In clear view: the map stays where it was.
      expect(map(tester).camera!.center, center);

      // No Cancel row: a tap beside the sheet closes it.
      expect(find.text('Cancel'), findsNothing);
      await tester.tapAt(const Offset(20, 20));
      await settle(tester);
      expect(overlays(tester).where((o) => o.id == 'sheet-pin'), isEmpty);
    });

    testWidgets('moves a point it would cover to the middle above it', (
      tester,
    ) async {
      await showMap(tester);
      final point = up(tester, 0.1);
      await longPress(tester, point);
      final (at, middle) = whereAndMiddle(tester, point);
      expect(at, closeTo(middle, 1));
    });

    testWidgets('puts a search pick in the middle of the map above it', (
      tester,
    ) async {
      await showMap(tester);
      await tester.tap(mapButton('Search'));
      await settle(tester);
      await tester.enterText(find.byType(TextField), '41.85, -71.35');
      await settle(tester);
      await tester.tap(find.widgetWithIcon(ListTile, Icons.my_location));
      // The map gets there in a few tries while it learns what is downloaded.
      await settle(tester, 40);

      const point = LatLng(41.85, -71.35);
      expect(find.text('41.85, -71.35'), findsOneWidget);
      expect(overlay<MapMarker>(tester, 'sheet-pin').position, point);
      final (at, middle) = whereAndMiddle(tester, point);
      expect(at, closeTo(middle, 1));
    });

    // Owner, 2026-12-04: Show on map from Manage Repeater, with the
    // Repeaters layer off, showed no repeater, and the sheet came up over it.
    testWidgets('Show on map from a repeater: the repeater with its layer '
        'off, in the middle of the map above its sheet', (tester) async {
      final hill = _node('Hill', advTypeRepeater, 4, 41.82, -71.41);
      final ridge = _node('Ridge', advTypeRepeater, 5, 41.83, -71.40);
      await pumpMap(
        tester,
        _FakeConnector(nodes: [hill, ridge]),
        screen: MapScreen(
          focus: MapFocusNode(hill.publicKeyHex, const ll.LatLng(41.82, -71.41)),
        ),
        repeaters: false,
      );
      await settle(tester, 40);

      final ids = [for (final o in overlays(tester)) o.id];
      expect(ids, contains('node:${hill.publicKeyHex}'));
      expect(ids, isNot(contains('node:${ridge.publicKeyHex}')));
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Hill'),
        ),
        findsOneWidget,
      );
      final (at, middle) = whereAndMiddle(tester, const LatLng(41.82, -71.41));
      expect(at, closeTo(middle, 1));
    });
  });

  group('a route', () {
    late _Routing routing;
    const steps = [
      Maneuver('Walk north on Mill Lane', 0.4, 300, 0),
      Maneuver('Turn left onto Main Street', 0.7, 600, 1),
      Maneuver('You have arrived', 0, 0, 1),
    ];
    final header = find.textContaining('To 41.8');

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.tap(finder);
      await settle(tester);
    }

    Future<void> scrollTo(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pump();
    }

    Future<void> longPress(WidgetTester tester, LatLng at) async {
      tester.widget<AppMap>(find.byType(AppMap)).onLongPress!(at);
      await settle(tester);
    }

    Future<void> showMap(
      WidgetTester tester, {
      Widget screen = const MapScreen(),
      Size view = const Size(800, 900),
      _FakeConnector? radio,
    }) => pumpMap(
      tester,
      radio ??
          _FakeConnector(nodes: const [], self: const ll.LatLng(41.81, -71.42)),
      screen: screen,
      routing: routing,
      view: view,
    );

    Future<void> showRoute(
      WidgetTester tester, {
      List<double> heights = const [10, 12],
      List<Maneuver> steps = const [],
      Completer<void>? gate,
      Widget screen = const MapScreen(),
      Size view = const Size(800, 900),
      _FakeConnector? radio,
      LatLon? snapStart,
    }) async {
      routing = _Routing(maps, elevations: heights, steps: steps)
        ..gate = gate
        ..snapStart = snapStart;
      await showMap(tester, screen: screen, view: view, radio: radio);
      await longPress(tester, const LatLng(41.8, -71.4));
      await tap(tester, find.text('Route here'));
      expect(find.byType(RouteSheet), findsOneWidget);
    }

    double height(WidgetTester tester) =>
        tester.getSize(find.byType(RouteSheet)).height;

    Finder shown(String text) => find.text(text).hitTestable();

    // Where on the screen the middle of the route is.
    Offset routeMiddle(WidgetTester tester) {
      final map = tester.getRect(find.byType(AppMap));
      final b = tester
          .widget<AppMap>(find.byType(AppMap))
          .controller!
          .visibleBounds!;
      double y(double lat) => math.log(math.tan((90 + lat) * math.pi / 360));
      return Offset(
        map.left + map.width * (-71.41 - b.west) / (b.east - b.west),
        map.top +
            map.height *
                (y(b.north) - (y(41.81) + y(41.8)) / 2) /
                (y(b.north) - y(b.south)),
      );
    }

    testWidgets('without heights, says so instead of a climb', (tester) async {
      await showRoute(tester, heights: const []);
      expect(find.textContaining('↑'), findsNothing);
      expect(
        find.text('No heights for this area, so the time leaves out climbs.'),
        findsOneWidget,
      );

      await tap(tester, find.text('Paved'));
      expect(find.text('No heights for this area.'), findsOneWidget);
    });

    testWidgets('the first route ever says what the data can\'t know, once', (
      tester,
    ) async {
      await PrefsManager.instance.remove(RouteSheet.conditionsToldKey);
      await showRoute(tester);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(
        find.text(
          "MeshTrax doesn't know closures, washouts or which roads need 4x4. "
          'Check current conditions before you go.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('OK'));
      await settle(tester);

      await tap(tester, find.text('Paved'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.textContaining("doesn't know closures"), findsNothing);
    });

    testWidgets('slides between a bar, open and the whole map', (tester) async {
      await showRoute(tester, steps: steps);
      final map = tester.getRect(find.byType(AppMap));
      final open = height(tester);
      expect(open, lessThan(map.height * 0.6));
      expect(shown('Paved'), findsOneWidget);
      expect(shown('Directions'), findsOneWidget);
      expect(shown('Turn left onto Main Street'), findsNothing);

      // The bar: where to, how far, how long and how much climb.
      await tap(tester, header);
      final bar = height(tester);
      expect(bar, lessThan(100));
      expect(find.textContaining('↑').hitTestable(), findsOneWidget);
      expect(shown('Paved'), findsNothing);
      expect(overlay<MapLine>(tester, 'route').points, hasLength(2));

      await tap(tester, header);
      expect(height(tester), open);

      // The whole map: the directions, under the same header.
      await tap(tester, find.text('Directions'));
      expect(height(tester), map.height);
      expect(header.hitTestable(), findsOneWidget);
      expect(shown('From your location'), findsOneWidget);
      expect(shown('Turn left onto Main Street'), findsOneWidget);

      // Scaffold puts a sheet that was raised back at its first height.
      await tap(tester, find.text('Directions'));
      expect(height(tester), open);
      await tap(tester, header);
      expect(height(tester), bar);
    });

    testWidgets('dragged down, leaves the bar and the route', (tester) async {
      await showRoute(tester, steps: steps);
      final open = height(tester);

      await tester.drag(header, const Offset(0, 400));
      await settle(tester);
      expect(height(tester), lessThan(100));
      expect(overlay<MapLine>(tester, 'route').points, hasLength(2));

      await tester.drag(header, const Offset(0, -200));
      await settle(tester);
      expect(height(tester), open);
    });

    testWidgets('keeps its height while a route is found', (tester) async {
      final gate = Completer<void>();
      await showRoute(tester, steps: steps, gate: gate);
      final open = height(tester);
      expect(shown('Finding a route…'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      gate.complete();
      await settle(tester);
      expect(find.text('Finding a route…'), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(height(tester), open);

      // The last route stays in place while the next one is found.
      routing.gate = Completer();
      await tap(tester, find.text('Paved'));
      expect(shown('Finding a route…'), findsOneWidget);
      expect(shown('Directions'), findsOneWidget);
      expect(height(tester), open);

      routing.gate!.complete();
      await settle(tester);
      expect(find.text('Finding a route…'), findsNothing);
      expect(height(tester), open);
    });

    testWidgets('shows the whole route in the map left clear', (tester) async {
      await showRoute(tester);
      final map = tester.getRect(find.byType(AppMap));
      final sheet = tester.getRect(find.byType(RouteSheet));
      final middle = routeMiddle(tester);
      expect(
        middle.dx,
        closeTo((map.left + map.right - MapControls.width) / 2, 1),
      );
      expect(middle.dy, closeTo((map.top + sheet.top) / 2, 1));
    });

    testWidgets('starts as the bar on a screen too short for more', (
      tester,
    ) async {
      await showRoute(tester, steps: steps, view: const Size(500, 480));
      final map = tester.getRect(find.byType(AppMap));
      final sheet = tester.getRect(find.byType(RouteSheet));
      expect(sheet.height, lessThan(100));
      expect(shown('Paved'), findsNothing);
      expect(routeMiddle(tester).dy, closeTo((map.top + sheet.top) / 2, 1));

      await tap(tester, header);
      expect(shown('Paved'), findsOneWidget);
    });

    testWidgets('is a panel at the side of a wide screen', (tester) async {
      await showRoute(tester, steps: steps, view: const Size(1200, 800));
      final map = tester.getRect(find.byType(AppMap));
      final panel = tester.getRect(find.byType(RouteSheet));
      expect(panel.left, 0);
      expect(panel.width, RouteSheet.sideWidth);
      expect(panel.height, map.height);
      expect(map.left, greaterThan(panel.right));
      expect(map.right, 1200);
      final middle = routeMiddle(tester);
      expect(
        middle.dx,
        closeTo((map.left + map.right - MapControls.width) / 2, 1),
      );
      expect(middle.dy, closeTo(map.center.dy, 1));
      // Nothing to slide: the directions are listed.
      expect(shown('Turn left onto Main Street'), findsOneWidget);
      expect(mapButton('Map layers').hitTestable(), findsOneWidget);

      // Turned upright, the same map has the sheet over its bottom.
      final state = tester.state(find.byType(AppMap));
      tester.view.physicalSize = const Size(800, 1200);
      await settle(tester);
      expect(tester.state(find.byType(AppMap)), same(state));
      expect(
        tester.getRect(find.byType(RouteSheet)).bottom,
        tester.getRect(find.byType(AppMap)).bottom,
      );
      expect(shown('Turn left onto Main Street'), findsNothing);
    });

    testWidgets('keeps the map buttons clear of its X', (tester) async {
      await showRoute(tester, steps: steps);

      final close = tester.getRect(find.byTooltip('Clear route'));
      final layers = tester.getRect(mapButton('Map layers'));
      expect(layers.overlaps(close), isFalse);
      expect(
        tester.getRect(find.byType(MapControls)).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(RouteSheet)).top),
      );

      // Over the whole map it leaves them no room: they go.
      await tap(tester, find.text('Directions'));
      expect(mapButton('Map layers').hitTestable(), findsNothing);
      expect(find.byTooltip('Clear route').hitTestable(), findsOneWidget);
    });

    testWidgets('options re-route, are remembered, and reset', (tester) async {
      await showRoute(tester);
      await tap(tester, find.text('Dirt'));
      await tap(tester, find.byTooltip('Route options'));
      expect(find.text('Reset'), findsNothing);

      await tap(tester, find.text('Most direct'));
      expect(routing.requests.last.$1, PathType.dirt);
      expect(routing.requests.last.$2.dirt, DirtPreference.direct);
      expect(find.text('Reset'), findsOneWidget);
      final later = AppSettingsService();
      await later.loadSettings();
      expect(later.settings.routeOptions.dirt, DirtPreference.direct);

      await tap(tester, find.text('Reset'));
      expect(routing.requests.last.$2.dirt, DirtPreference.balanced);
      expect(find.text('Reset'), findsNothing);
    });

    // On a small screen the last options were cut off.
    testWidgets('its options scroll on a small screen', (tester) async {
      await showRoute(tester, view: const Size(360, 480));
      await tap(tester, find.byTooltip('Route options'));
      expect(shown('Fast'), findsNothing);

      await scrollTo(tester, find.text('Fast'));
      await tap(tester, find.text('Fast'));
      expect(routing.requests.last.$2.pace, HikingPace.fast);
    });

    // Every session started with Hiking.
    testWidgets('the path type is kept for the next route', (tester) async {
      await showRoute(tester);
      expect(routing.requests.last.$1, PathType.hiking);
      await tap(tester, find.text('Paved'));
      expect(routing.requests.last.$1, PathType.paved);
      final later = AppSettingsService();
      await later.loadSettings();
      expect(later.settings.routePathType, PathType.paved);

      await tap(tester, find.byTooltip('Clear route'));
      expect(find.byType(RouteSheet), findsNothing);
      await longPress(tester, const LatLng(41.9, -71.5));
      await tap(tester, find.text('Route here'));
      expect(routing.requests, hasLength(3));
      expect(routing.requests.last.$1, PathType.paved);
    });

    testWidgets('from a GPS position that may be old, says so', (tester) async {
      final radio =
          _FakeConnector(
              nodes: const [],
              self: const ll.LatLng(41.81, -71.42),
              gps: '1',
            )
            ..fresh = false
            ..changedAt = DateTime(2026, 11, 16, 14, 2);
      await showRoute(tester, steps: steps, radio: radio);
      await tap(tester, find.text('Directions'));
      expect(
        find
            .textContaining(
              RegExp(
                r'^From your last known location \(2:02\sPM\), may be old$',
              ),
            )
            .hitTestable(),
        findsOneWidget,
      );

      radio
        ..changedAt = null
        ..notifyListeners();
      await settle(tester);
      expect(
        shown('From your last known location, may be old'),
        findsOneWidget,
      );

      radio
        ..fresh = true
        ..notifyListeners();
      await settle(tester);
      expect(shown('From your location'), findsOneWidget);
    });

    testWidgets('the directions start where the route does', (tester) async {
      await showRoute(tester, steps: steps);
      await longPress(tester, const LatLng(41.7, -71.3));
      await tap(tester, find.text('Route from here'));
      expect(routing.requests, hasLength(2));
      await tap(tester, find.text('Directions'));
      expect(find.textContaining('From 41.7').hitTestable(), findsOneWidget);
      expect(
        overlay<MapMarker>(tester, 'route-start').position,
        const LatLng(41.7, -71.3),
      );

      await tap(tester, find.text('Use my location'));
      expect(shown('From your location'), findsOneWidget);
      expect(find.text('Use my location'), findsNothing);
      expect(
        overlay<MapMarker>(tester, 'route-start').position,
        const LatLng(41.81, -71.42),
      );
    });

    testWidgets('a start off any path: a dotted line to where the route '
        'begins, and the distance counts it', (tester) async {
      // About 2.2 km north of your position.
      await showRoute(tester, snapStart: (lat: 41.83, lon: -71.42));
      expect(
        overlay<MapLine>(tester, 'route-start-gap').points,
        [const LatLng(41.81, -71.42), const LatLng(41.83, -71.42)],
      );
      expect(
        overlay<MapLine>(tester, 'route-start-gap').pattern,
        MapLinePattern.dotted,
      );
      expect(
        find.text('Starts 2.2 km from where you start, off any mapped path'),
        findsOneWidget,
      );
      // 1.1 km of route and 2.2 km to reach it.
      expect(find.textContaining('3.3 km'), findsOneWidget);
    });

    testWidgets('a start on a path: no gap', (tester) async {
      await showRoute(tester);
      expect(
        tester
            .widget<AppMap>(find.byType(AppMap))
            .overlays
            .where((o) => o.id == 'route-start-gap'),
        isEmpty,
      );
      expect(find.textContaining('off any mapped path'), findsNothing);
    });

    testWidgets('moved away from where the route was found: it starts from '
        'where you were', (tester) async {
      final radio = _FakeConnector(
        nodes: const [],
        self: const ll.LatLng(41.81, -71.42),
        gps: '1',
      );
      await showRoute(tester, steps: steps, radio: radio);
      await tap(tester, find.text('Directions'));
      expect(shown('From your location'), findsOneWidget);

      // 50 m on: still from your position.
      radio.moveSelf(const ll.LatLng(41.8104, -71.42));
      await settle(tester);
      expect(shown('From your location'), findsOneWidget);

      // 250 m on: the route stays where it was found.
      radio.moveSelf(const ll.LatLng(41.8123, -71.42));
      await settle(tester);
      expect(
        find.textContaining(RegExp(r'^From where you were at ')).hitTestable(),
        findsOneWidget,
      );
      expect(routing.requests, hasLength(1));
    });

    testWidgets('the long-press sheet says what is set already', (
      tester,
    ) async {
      routing = _Routing(maps);
      await showMap(tester);
      await longPress(tester, const LatLng(41.7, -71.3));
      expect(find.textContaining('now:'), findsNothing);
      await tap(tester, find.text('Route from here'));

      await longPress(tester, const LatLng(41.8, -71.4));
      expect(find.textContaining('Start now: 41.7'), findsOneWidget);
      expect(find.textContaining('Destination now:'), findsNothing);
      await tap(tester, find.text('Route here'));
      expect(routing.requests, hasLength(1));

      await longPress(tester, const LatLng(41.9, -71.5));
      expect(find.textContaining('Start now: 41.7'), findsOneWidget);
      expect(find.textContaining('Destination now: 41.8'), findsOneWidget);
    });

    // With a route set, its last rows were cut off.
    testWidgets('the long-press sheet shows all its rows on a small phone', (
      tester,
    ) async {
      const last = 'Set as my location';
      routing = _Routing(maps);
      await showMap(tester, view: const Size(360, 640));
      await longPress(tester, const LatLng(41.7, -71.3));
      await tap(tester, find.text('Route from here'));
      await longPress(tester, const LatLng(41.8, -71.4));
      await tap(tester, find.text('Route here'));

      await longPress(tester, const LatLng(41.9, -71.5));
      expect(shown(last), findsOneWidget);
      await tester.tapAt(const Offset(20, 20));
      await settle(tester);
      expect(find.text('Route here'), findsNothing);

      // On its side, they scroll.
      tester.view.physicalSize = const Size(480, 320);
      await settle(tester);
      await longPress(tester, const LatLng(41.9, -71.5));
      expect(shown(last), findsNothing);
      await scrollTo(tester, find.text(last));
      expect(shown(last), findsOneWidget);
      // It fills the screen: Back closes it.
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.text('Route here'), findsNothing);
    });

    // "Route here" would only say to download routing that isn't offered.
    testWidgets('is not offered with no routing data on the device or in '
        'the catalogue', (tester) async {
      routing = _Routing(maps, hasData: false);
      await showMap(tester);
      await longPress(tester, const LatLng(41.8, -71.4));
      expect(find.text('Route here'), findsNothing);
      expect(find.text('Route from here'), findsNothing);
    });

    testWidgets('back lowers it, then closes it, then leaves the map', (
      tester,
    ) async {
      await showRoute(tester, steps: steps);
      final open = height(tester);
      await tap(tester, find.text('Directions'));
      expect(height(tester), greaterThan(open));

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(height(tester), open);

      // The sheet slides away.
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(RouteSheet), findsNothing);
      expect(find.byType(MapScreen), findsOneWidget);

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(MapScreen), findsNothing);
    });

    // The app bar changes colour over what scrolls, and keeps it once the
    // sheet is gone: the directions scroll under the sheet's own header.
    testWidgets('scrolled directions leave the app bar as it was', (
      tester,
    ) async {
      await showRoute(
        tester,
        steps: [for (var i = 0; i < 30; i++) Maneuver('Step $i', 0.1, 60, i)],
      );
      double barElevation() => tester
          .widget<Material>(
            find
                .descendant(
                  of: find.byType(AppBar),
                  matching: find.byType(Material),
                )
                .first,
          )
          .elevation;
      await tap(tester, find.text('Directions'));
      await tester.drag(find.text('Step 5'), const Offset(0, -400));
      await settle(tester);
      expect(shown('Step 0'), findsNothing);
      expect(barElevation(), 0);

      await tap(tester, find.byTooltip('Clear route'));
      expect(find.byType(RouteSheet), findsNothing);
      expect(barElevation(), 0);
    });

    // With no quick-switch bar under the map, the sheet reaches the bottom
    // of the screen, where the system has a bar of its own.
    testWidgets('stays above the system bar on a map opened from a chat', (
      tester,
    ) async {
      tester.view.padding = const FakeViewPadding(bottom: 34);
      tester.view.viewPadding = const FakeViewPadding(bottom: 34);
      await showRoute(
        tester,
        steps: steps,
        screen: const MapScreen(
          overScreen: true,
          focus: MapFocusPoint(ll.LatLng(41.83, -71.4)),
        ),
      );
      final map = tester.getRect(find.byType(AppMap));
      expect(map.bottom, 900);
      var sheet = tester.getRect(find.byType(RouteSheet));
      expect(sheet.bottom, 900);
      expect(tester.getRect(find.text('Directions')).bottom, lessThan(866));
      expect(routeMiddle(tester).dy, closeTo((map.top + sheet.top) / 2, 1));

      await tap(tester, header);
      sheet = tester.getRect(find.byType(RouteSheet));
      expect(sheet.height, lessThan(100 + 34));
      expect(
        tester.getRect(find.textContaining('↑')).bottom,
        lessThanOrEqualTo(866),
      );

      await tap(tester, header);
      await tap(tester, find.text('Directions'));
      expect(tester.getRect(find.byType(RouteSheet)).top, map.top);
    });

    // The quick switch puts another screen in the map's place, and a new map
    // in that one's: the route was gone.
    testWidgets('is still there after a visit to Chats', (tester) async {
      Future<void> go(
        Widget screen, {
        bool replace = true,
        bool wait = true,
      }) async {
        final navigator = Navigator.of(
          tester.element(find.byType(Scaffold).first),
        );
        final route = MaterialPageRoute<void>(builder: (_) => screen);
        unawaited(
          replace ? navigator.pushReplacement(route) : navigator.push(route),
        );
        if (!wait) return tester.pump(const Duration(milliseconds: 50));
        await settle(tester);
        await settle(tester);
      }

      await showRoute(tester, steps: steps);
      // Back at once: the map left is still on its way out.
      await go(const Scaffold(), wait: false);
      await go(const MapScreen());
      expect(shown('Directions'), findsOneWidget);

      await go(const Scaffold());
      expect(find.byType(RouteSheet), findsNothing);

      await go(const MapScreen());
      expect(shown('Directions'), findsOneWidget);
      expect(overlay<MapLine>(tester, 'route').points, hasLength(2));
      expect(routing.requests, hasLength(1));
      final map = tester.getRect(find.byType(AppMap));
      final sheet = tester.getRect(find.byType(RouteSheet));
      expect(routeMiddle(tester).dy, closeTo((map.top + sheet.top) / 2, 1));

      // One left while it was being found is found again.
      routing.gate = Completer();
      await tap(tester, find.text('Paved'));
      await go(const Scaffold());
      await go(const MapScreen());
      expect(shown('Finding a route…'), findsOneWidget);
      routing.gate!.complete();
      await settle(tester);
      expect(routing.requests, hasLength(3));
      expect(routing.requests.last.$1, PathType.paved);
      expect(find.text('Finding a route…'), findsNothing);
      expect(overlay<MapLine>(tester, 'route').points, hasLength(2));

      // Closed, it stays closed.
      await tap(tester, find.byTooltip('Clear route'));
      await go(const Scaffold());
      await go(const MapScreen());
      expect(find.byType(RouteSheet), findsNothing);
    });

    // Navigate on a card: the screen it opens from.
    Widget card() => Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => MapScreen.show(
            context,
            const MapFocusRoute(ll.LatLng(41.8, -71.4), label: 'Camp'),
          ),
          child: const Text('Navigate'),
        ),
      ),
    );

    // A route from a chat opens over it, and Back goes straight back to the
    // chat with the route kept for the Map tab.
    testWidgets('Navigate from a chat: over it, kept for the Map tab', (
      tester,
    ) async {
      routing = _Routing(maps, elevations: const [10, 12], steps: steps);
      await showMap(tester, screen: card());
      await tap(tester, find.text('Navigate'));
      await settle(tester);
      expect(find.textContaining('To Camp'), findsOneWidget);
      expect(shown('Directions'), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);
      expect(overlay<MapMarker>(tester, 'highlight').label, 'Camp');

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(MapScreen), findsNothing);
      expect(find.text('Navigate'), findsOneWidget);

      unawaited(
        Navigator.of(tester.element(find.text('Navigate'))).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const MapScreen()),
        ),
      );
      await settle(tester);
      await settle(tester);
      expect(find.textContaining('To Camp'), findsOneWidget);
      expect(shown('Directions'), findsOneWidget);
      expect(routing.requests, hasLength(1));
    });

    // The chat was opened from the Map tab, which was left far from Camp:
    // Back returns to the chat, then the Map tab shows the route whole.
    testWidgets('Navigate from a chat over the Map tab: the chat stays, and '
        'the Map tab shows the route', (tester) async {
      routing = _Routing(maps, elevations: const [10, 12], steps: steps);
      await showMap(tester);
      tester
          .widget<AppMap>(find.byType(AppMap))
          .controller!
          .move(const LatLng(45, -110), zoom: 10);
      await settle(tester);
      unawaited(
        Navigator.of(tester.element(find.byType(AppMap)))
            .push(MaterialPageRoute<void>(builder: (_) => card())),
      );
      await settle(tester);
      await tap(tester, find.text('Navigate'));
      await settle(tester);
      expect(find.byType(MapScreen, skipOffstage: false), findsNWidgets(2));
      expect(find.byType(BackButton), findsOneWidget);
      expect(find.textContaining('To Camp'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.text('Navigate'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(QuickSwitchBar), findsOneWidget);
      expect(shown('Directions'), findsOneWidget);
      expect(find.textContaining('To Camp'), findsOneWidget);
      expect(routing.requests, hasLength(1));
      final map = tester.getRect(find.byType(AppMap));
      final sheet = tester.getRect(find.byType(RouteSheet));
      expect(routeMiddle(tester).dy, closeTo((map.top + sheet.top) / 2, 1));
    });

    // A quick look over a chat leaves the Map tab's route where it was.
    testWidgets("a map over a chat starts without the Map tab's route", (
      tester,
    ) async {
      await showRoute(tester, steps: steps);
      unawaited(
        Navigator.of(tester.element(find.byType(AppMap))).push(
          MaterialPageRoute<void>(
            builder: (_) => Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => LinkHandler.openMapAt(
                    context,
                    const ll.LatLng(41.83, -71.4),
                    label: 'Spring',
                  ),
                  child: const Text('Card map'),
                ),
              ),
            ),
          ),
        ),
      );
      await settle(tester);
      await tap(tester, find.text('Card map'));
      await settle(tester);
      expect(overlay<MapMarker>(tester, 'highlight').label, 'Spring');
      expect(find.byType(RouteSheet), findsNothing);
      await tester.pump(const Duration(seconds: 3));

      await tester.binding.handlePopRoute();
      await settle(tester);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(header, findsOneWidget);
      expect(routing.requests, hasLength(1));
    });
  });

  // Charts show the trip on the water and the other maps the route on land:
  // the two never mix (owner, 2026-11-24).
  group('a trip on the water', () {
    late FakeWaterRouting water;
    late _Routing routing;

    setUp(() {
      maps = MapPacksService(
        manager: PackManager(Directory('${tmp.path}/packs')),
        downloader: _NoDownloads(),
        cacheDir: tmp,
        styles: StyleRegistry(MemoryStyles(maps: const ['osm', 'charts'])),
      );
    });

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    AppSettingsService settings(WidgetTester tester) =>
        tester.element(find.byType(MapScreen)).read<AppSettingsService>();

    Future<void> setMap(WidgetTester tester, String type) async {
      await settings(tester).setMapType(type);
      await settle(tester);
    }

    Future<void> routeHere(WidgetTester tester) async {
      tester.widget<AppMap>(find.byType(AppMap)).onLongPress!(
        const LatLng(41.8, -71.4),
      );
      await settle(tester);
      await tester.tap(find.text('Route here'));
      await settle(tester);
    }

    Future<void> showCharts(
      WidgetTester tester, {
      WaterRoutingProblem? problem,
      EndsShort? endsShort,
      UiViewStateService? viewState,
      Size view = const Size(800, 900),
      bool askBoat = false,
    }) async {
      water = FakeWaterRouting(maps, problem: problem, endsShort: endsShort);
      routing = _Routing(maps);
      await pumpMap(
        tester,
        _FakeConnector(nodes: const [], self: const ll.LatLng(41.81, -71.42)),
        routing: routing,
        water: water,
        mapType: 'charts',
        viewState: viewState,
        view: view,
      );
      if (!askBoat) await settings(tester).setWaterBoatAskDismissed(true);
    }

    RouteSheetBody? body(WidgetTester tester) {
      final sheets = find.byType(RouteSheet);
      return sheets.evaluate().isEmpty
          ? null
          : tester.widget<RouteSheet>(sheets).body;
    }

    testWidgets('on the charts, Route here finds one in its own colour', (
      tester,
    ) async {
      await PrefsManager.instance.setBool(RouteSheet.waterNoticeToldKey, true);
      await showCharts(tester);
      await routeHere(tester);

      expect(body(tester), isA<WaterRouteBody>());
      expect(find.text('5.0 nm · 50 min'), findsOneWidget);
      expect(water.requests, [const WaterRouteOptions()]);
      expect(routing.requests, isEmpty);
      expect(
        overlay<MapLine>(tester, 'route').color,
        waterRouteColor(darkMap: false).withValues(alpha: 0.85),
      );
    });

    Finder inDialog(Finder f) =>
        find.descendant(of: find.byType(AlertDialog), matching: f);

    Future<void> tapInDialog(WidgetTester tester, Finder f) async {
      await tester.ensureVisible(inDialog(f));
      await tester.pumpAndSettle();
      await tester.tap(inDialog(f));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'before each new trip the boat, until "Don\'t show this again"',
      (tester) async {
        await showCharts(tester, askBoat: true);
        await routeHere(tester);
        expect(inDialog(find.text('Your boat')), findsOneWidget);
        expect(water.requests, isEmpty, reason: 'asked first');
        expect(
          inDialog(find.text('Not for navigation')),
          findsOneWidget,
          reason: "the first time, the data's notice is in it",
        );

        await tapInDialog(tester, find.widgetWithText(ChoiceChip, 'None'));
        await tapInDialog(tester, find.text('OK'));
        expect(water.requests, [const WaterRouteOptions(offLandNm: null)]);
        expect(
          settings(tester).settings.waterRouteOptions,
          const WaterRouteOptions(offLandNm: null),
        );
        expect(body(tester), isA<WaterRouteBody>());
        expect(find.byType(AlertDialog), findsNothing, reason: 'no 2nd notice');

        // The next trip asks again, without the notice.
        await routeHere(tester);
        expect(inDialog(find.text('Your boat')), findsOneWidget);
        expect(inDialog(find.text('Not for navigation')), findsNothing);
        await tapInDialog(tester, find.text("Don't show this again"));
        await tapInDialog(tester, find.text('OK'));
        expect(water.requests, hasLength(2));
        expect(settings(tester).settings.waterBoatAskDismissed, isTrue);

        await routeHere(tester);
        expect(find.byType(AlertDialog), findsNothing);
        expect(water.requests, hasLength(3));
      },
    );

    testWidgets('a number still being typed counts; Cancel finds nothing', (
      tester,
    ) async {
      await PrefsManager.instance.setBool(RouteSheet.waterNoticeToldKey, true);
      await showCharts(tester, askBoat: true);
      await routeHere(tester);
      await tapInDialog(tester, find.text('Cancel'));
      expect(water.requests, isEmpty);
      expect(body(tester), isNull);

      await routeHere(tester);
      final mast = inDialog(
        find.descendant(
          of: find
              .ancestor(
                of: find.text('Mast height'),
                matching: find.byType(Row),
              )
              .first,
          matching: find.byType(TextField),
        ),
      );
      await tester.ensureVisible(mast);
      await tester.enterText(mast, '12');
      await tester.tap(inDialog(find.text('OK')));
      await tester.pumpAndSettle();
      expect(water.requests.single.mastHeightM, 12, reason: 'metres here');
    });

    testWidgets('on a wide screen, a panel at the side with its legs', (
      tester,
    ) async {
      await PrefsManager.instance.setBool(RouteSheet.waterNoticeToldKey, true);
      await showCharts(tester, view: const Size(1200, 800));
      await routeHere(tester);

      expect(body(tester), isA<WaterRouteBody>());
      final map = tester.getRect(find.byType(AppMap));
      final panel = tester.getRect(find.byType(RouteSheet));
      expect(panel.left, 0);
      expect(panel.width, RouteSheet.sideWidth);
      expect(map.left, greaterThan(panel.right));
      expect(find.text('67°M · 5.0 nm'), findsOneWidget);
    });

    testWidgets('the first trip shows the data\'s notice, once', (
      tester,
    ) async {
      await showCharts(tester);
      await routeHere(tester);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Not for navigation'), findsWidgets);
      await tester.tap(find.text('OK'));
      await settle(tester);

      await routeHere(tester);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('each map keeps its own: switching swaps them, X ends one', (
      tester,
    ) async {
      await PrefsManager.instance.setBool(RouteSheet.waterNoticeToldKey, true);
      await showCharts(tester);
      await routeHere(tester);
      expect(body(tester), isA<WaterRouteBody>());

      // The street map has no trip on the water, and a route of its own.
      await setMap(tester, 'osm');
      expect(body(tester), isNull);
      expect(overlays(tester).where((o) => o.id == 'route'), isEmpty);
      await routeHere(tester);
      expect(body(tester), isA<LandRouteBody>());
      expect(routing.requests, hasLength(1));

      // Back on the charts: the trip as it was, not found again.
      await setMap(tester, 'charts');
      expect(body(tester), isA<WaterRouteBody>());
      expect(water.requests, hasLength(1));

      // X ends the trip; the route on land stays.
      await tester.tap(find.byTooltip('Clear route'));
      await settle(tester);
      expect(body(tester), isNull);
      await setMap(tester, 'osm');
      expect(body(tester), isA<LandRouteBody>());
      expect(routing.requests, hasLength(1));
    });

    testWidgets('one that ends short offers the route on land', (tester) async {
      await PrefsManager.instance.setBool(RouteSheet.waterNoticeToldKey, true);
      await showCharts(
        tester,
        endsShort: const EndsShort(
          reason: EndsShortReason.noConnection,
          remainingM: 3704,
          lowObjects: [],
          deepestWayM: null,
        ),
      );
      await routeHere(tester);
      expect(
        find.textContaining('no charted water joins them'),
        findsOneWidget,
      );
      expect(overlay<MapLine>(tester, 'route-rest').points, hasLength(2));

      await tester.tap(find.text('Route on land'));
      await settle(tester);
      expect(settings(tester).settings.mapType, 'osm');
      expect(body(tester), isA<LandRouteBody>());
      expect(routing.requests, hasLength(1));
    });

    testWidgets('no water routing at the place says so and offers the land', (
      tester,
    ) async {
      await showCharts(tester, problem: WaterRoutingProblem.noTiles);
      await routeHere(tester);
      expect(find.text('No water routing here'), findsOneWidget);
      expect(find.text('Route on land'), findsOneWidget);
      // No chart area at either end to get it for.
      expect(find.text('Show download'), findsNothing);
    });

    testWidgets('areas of different builds offer the download', (tester) async {
      await showCharts(tester, problem: WaterRoutingProblem.mixedBuilds);
      await routeHere(tester);
      expect(
        find.text(
          'Update water routing in Offline maps: its areas are of different '
          'builds.',
        ),
        findsOneWidget,
      );
      expect(find.text('Show download'), findsOneWidget);
      expect(find.text('Route on land'), findsNothing);
    });

    testWidgets('the Map tab keeps the trip apart from the route on land', (
      tester,
    ) async {
      await PrefsManager.instance.setBool(RouteSheet.waterNoticeToldKey, true);
      final viewState = UiViewStateService();
      await showCharts(tester, viewState: viewState);
      await routeHere(tester);
      expect(viewState.mapWaterRoute?.result, isNotNull);
      expect(viewState.mapRoute, isNull);
    });
  });

  testWidgets('nodes and the radio are map markers, labelled from zoom 13', (
    tester,
  ) async {
    final repeater = _node('Hilltop', advTypeRepeater, 1, 41.8, -71.4);
    final chat = _node('Alice', advTypeChat, 2, 41.82, -71.41);
    await pumpMap(
      tester,
      _FakeConnector(
        nodes: [repeater, chat],
        self: const ll.LatLng(41.81, -71.42),
      ),
    );

    final hilltop = overlay<MapMarker>(tester, 'node:${repeater.publicKeyHex}');
    expect(hilltop.label, 'Hilltop');
    expect(hilltop.labelMinZoom, 13);
    expect(hilltop.position, const LatLng(41.8, -71.4));
    expect(hilltop.onTap, isNotNull);
    expect(
      overlay<MapMarker>(tester, 'node:${chat.publicKeyHex}').label,
      'Alice',
    );
    final self = overlay<MapMarker>(tester, 'self');
    expect(self.label, 'You');
    expect(self.interactive, isFalse);
    expect(find.byType(QuickSwitchBar), findsOneWidget);
  });

  testWidgets(
    'guesses use the radio\'s range: 912 km apart is a guess, 1,750 km is not',
    (tester) async {
      Contact target(int seed, int routeHop) => Contact(
        publicKey: Uint8List.fromList(List.filled(32, seed)),
        name: 'T$seed',
        type: advTypeChat,
        pathLength: 1,
        path: Uint8List.fromList([routeHop]),
        pathHashSize: 1,
        lastSeen: DateTime.now(),
        inboundPath: Uint8List.fromList(const [0x01]),
        inboundHopCount: 1,
        inboundPathHashSize: 1,
      );
      final near = target(0x10, 0x02);
      final across = target(0x11, 0x03);
      final tooFar = target(0x12, 0x04);
      await pumpMap(
        tester,
        _RadioConnector(
          nodes: [
            _node('A', advTypeRepeater, 0x01, 37.3, -122.0),
            _node('B', advTypeRepeater, 0x02, 37.5, -122.2),
            _node('Portland', advTypeRepeater, 0x03, 45.5, -122.7),
            _node('Rapid City', advTypeRepeater, 0x04, 44.1, -103.2),
            near,
            across,
            tooFar,
          ],
        ),
      );
      await tester
          .element(find.byType(AppMap))
          .read<AppSettingsService>()
          .setMapShowGuessedLocations(true);
      await tester.pump();

      final guess = overlay<MapMarker>(tester, 'guess:${near.publicKeyHex}');
      expect(guess.position.latitude, closeTo(37.4, 0.01));
      expect(guess.position.longitude, closeTo(-122.1, 0.01));
      expect(
        overlays(tester).map((o) => o.id),
        contains('guess:${across.publicKeyHex}'),
      );
      expect(
        overlays(tester).map((o) => o.id),
        isNot(contains('guess:${tooFar.publicKeyHex}')),
      );
    },
  );

  group('guessed pins', () {
    setUp(() => guessedLocationsOn = true);
    tearDown(() => guessedLocationsOn = false);

    final anchor = _node('Anchor', advTypeRepeater, 0x01, 37.3, -122.0);
    Contact heardVia(int seed, int type) => Contact(
      publicKey: Uint8List.fromList(List.filled(32, seed)),
      name: 'T$seed',
      type: type,
      pathLength: -1,
      path: Uint8List(0),
      pathHashSize: 1,
      lastSeen: DateTime.now(),
      inboundPath: Uint8List.fromList(const [0x01]),
      inboundHopCount: 1,
      inboundPathHashSize: 1,
    );
    final chat = heardVia(0x10, advTypeChat);
    final repeater = heardVia(0x11, advTypeRepeater);
    final room = heardVia(0x12, advTypeRoom);

    String guessId(Contact c) => 'guess:${c.publicKeyHex}';
    Iterable<String?> ids(WidgetTester tester) =>
        overlays(tester).map((o) => o.id);
    AppSettingsService settingsOf(WidgetTester tester) =>
        tester.element(find.byType(AppMap)).read<AppSettingsService>();
    // What the legend counts, as the layers sheet hands it over.
    Future<int> legendGuesses(WidgetTester tester) async {
      Future<void> settle() async {
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await tester.tap(mapButton('Map layers'));
      await settle();
      final guessed = tester
          .widget<MapLayersSheet>(find.byType(MapLayersSheet))
          .legendCounts!()
          .guessed;
      await tester.tap(find.byTooltip('Close'));
      await settle();
      return guessed;
    }

    testWidgets('follow the node layers, and the legend counts what is drawn', (
      tester,
    ) async {
      await pumpMap(
        tester,
        _RadioConnector(nodes: [anchor, chat, repeater, room]),
      );
      final settings = settingsOf(tester);
      expect(
        ids(tester),
        containsAll([guessId(chat), guessId(repeater), guessId(room)]),
      );
      expect(await legendGuesses(tester), 3);

      await settings.setMapShowChatNodes(false);
      await tester.pump();
      expect(ids(tester), isNot(contains(guessId(chat))));
      expect(ids(tester), contains(guessId(repeater)));
      expect(await legendGuesses(tester), 2);

      await settings.setMapShowRepeaters(false);
      await tester.pump();
      expect(ids(tester), isNot(contains(guessId(repeater))));
      expect(await legendGuesses(tester), 1);

      await settings.setMapShowOtherNodes(false);
      await tester.pump();
      expect(ids(tester), isNot(contains(guessId(room))));
      expect(await legendGuesses(tester), 0);
    });

    testWidgets('are off in the overlaps view, and off the legend', (
      tester,
    ) async {
      // Sharing a first byte, so the filter alone would keep them in this view.
      Contact sharing(int fill) => Contact(
        publicKey: Uint8List.fromList([0x20, ...List.filled(31, fill)]),
        name: 'S$fill',
        type: advTypeRepeater,
        pathLength: -1,
        path: Uint8List(0),
        pathHashSize: 1,
        lastSeen: DateTime.now(),
        inboundPath: Uint8List.fromList(const [0x01]),
        inboundHopCount: 1,
        inboundPathHashSize: 1,
      );
      final first = sharing(0x21);
      final second = sharing(0x22);
      await pumpMap(tester, _RadioConnector(nodes: [anchor, first, second]));
      expect(ids(tester), containsAll([guessId(first), guessId(second)]));

      await settingsOf(tester).setMapShowOverlaps(true);
      await tester.pump();

      expect(ids(tester), isNot(contains(guessId(first))));
      expect(ids(tester), isNot(contains(guessId(second))));
      expect(await legendGuesses(tester), 0);
    });

    testWidgets('in a trace: no chat nodes, repeaters whatever the layer', (
      tester,
    ) async {
      await pumpMap(tester, _RadioConnector(nodes: [anchor, chat, repeater]));
      await settingsOf(tester).setMapShowRepeaters(false);
      await _startPathTrace(tester);
      await tester.pump();

      expect(ids(tester), isNot(contains(guessId(chat))));
      expect(ids(tester), contains(guessId(repeater)));
    });

    testWidgets('show the contact as it is now, not as it was first guessed', (
      tester,
    ) async {
      final connector = _RadioConnector(nodes: [anchor, chat]);
      await pumpMap(tester, connector);
      final before = overlay<MapMarker>(tester, guessId(chat));

      connector.replaceNode(1, chat.copyWith(name: 'Renamed'));
      await tester.pump(const Duration(milliseconds: 200));

      final after = overlay<MapMarker>(tester, guessId(chat));
      expect(after.label, 'Renamed');
      expect(after.position, before.position);

      after.onTap!();
      await tester.pump();
      expect(find.text('Renamed'), findsWidgets);
    });

    testWidgets('long-press in a trace keeps the estimated location', (
      tester,
    ) async {
      await pumpMap(tester, _RadioConnector(nodes: [anchor, repeater]));
      await _startPathTrace(tester);
      await tester.pump();

      overlay<MapMarker>(tester, guessId(repeater)).onLongPress!();
      // A repeater's sheet opens once its saved password is read.
      await tester.pump();
      await tester.pump();

      expect(find.textContaining('Guessed location'), findsOneWidget);
    });

    testWidgets('a guess in a trace stays an estimate, off the contact', (
      tester,
    ) async {
      final connector = _RadioConnector(nodes: [anchor, repeater]);
      await pumpMap(tester, connector);
      await _startPathTrace(tester);
      await tester.pump();
      final marker = overlay<MapMarker>(tester, guessId(repeater));

      overlay<MapMarker>(tester, 'node:${anchor.publicKeyHex}').onTap!();
      marker.onTap!();
      await tester.pump();

      // The way's line runs to where the pin was tapped.
      final line = overlay<MapLine>(tester, 'path-trace');
      expect(line.points.last.latitude, marker.position.latitude);
      expect(line.points.last.longitude, marker.position.longitude);
      expect(connector.contacts.last.hasLocation, isFalse,
          reason: 'the estimate is not put on the contact');

      // One way: not back over the same repeaters.
      await tester.ensureVisible(find.text('Come back the same way'));
      await tester.pump();
      await tester.tap(find.text('Come back the same way'));
      await tester.pump();
      await _tapTrace(tester);
      await tester.pump();
      expect(connector.traces.single.sublist(10), [
        ...anchor.publicKey.sublist(0, 1),
        ...repeater.publicKey.sublist(0, 1),
      ], reason: 'one way, as switched');
      expect(find.text('Tracing…'), findsWidgets,
          reason: 'how it goes is shown in the sheet');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
      'a route the app wrote is no anchor, as soon as it is written',
      (tester) async {
        final routed = Contact(
          publicKey: Uint8List.fromList(List.filled(32, 0x13)),
          name: 'Routed',
          type: advTypeChat,
          pathLength: 1,
          path: Uint8List.fromList(const [0x01]),
          pathHashSize: 1,
          lastSeen: DateTime.now(),
        );
        final connector = _RadioConnector(nodes: [anchor, routed]);
        await pumpMap(tester, connector);
        expect(ids(tester), contains(guessId(routed)));

        connector.written.add(routed.publicKeyHex);
        connector.replaceNode(1, routed);
        await tester.pump(const Duration(milliseconds: 200));

        expect(ids(tester), isNot(contains(guessId(routed))));
      },
    );

    testWidgets('a trace comes back the same way unless switched off', (
      tester,
    ) async {
      final connector = _RadioConnector(nodes: [anchor, repeater]);
      await pumpMap(tester, connector);
      await _startPathTrace(tester);
      await tester.pump();
      overlay<MapMarker>(tester, 'node:${anchor.publicKeyHex}').onTap!();
      overlay<MapMarker>(tester, guessId(repeater)).onTap!();
      await tester.pump();
      await _tapTrace(tester);
      await tester.pump();

      final a = anchor.publicKey.sublist(0, 1);
      final r = repeater.publicKey.sublist(0, 1);
      expect(connector.traces.single.sublist(10), [...a, ...r, ...a],
          reason: 'out, and back over the same repeaters');
      await tester.pumpWidget(const SizedBox());
    });

    // 2026-11-29 on a phone: two repeaters both coded BEEF, the trace's
    // sheet named the other one. The one tapped has its full key.
    testWidgets('of two repeaters with one code, the one tapped is named '
        'and drawn', (tester) async {
      Contact coded(String name, int seed, double lat) => Contact(
        publicKey: Uint8List.fromList([0xBE, ...List.filled(31, seed)]),
        name: name,
        type: advTypeRepeater,
        pathLength: 0,
        path: Uint8List(0),
        pathHashSize: 1,
        latitude: lat,
        longitude: -71.4,
        lastSeen: DateTime.now(),
      );
      final meadows = coded('Meadows', 1, 41.81);
      final toro = coded('Toro', 2, 41.79);
      await pumpMap(
        tester,
        _RadioConnector(nodes: [meadows, toro])
          ..self = const ll.LatLng(41.8, -71.41),
      );
      await _startPathTrace(tester);
      await tester.pump();
      overlay<MapMarker>(tester, 'node:${toro.publicKeyHex}').onTap!();
      await tester.pump();
      await _tapTrace(tester);
      await tester.pump();

      // While it is out, by its code.
      expect(
        overlay<MapLine>(tester, 'path-trace').points.last,
        const LatLng(41.79, -71.4),
      );
      Finder inSheet(String text) => find.descendant(
        of: find.byType(PathTraceSheet),
        matching: find.textContaining(text, findRichText: true),
      );
      expect(inSheet('Toro'), findsWidgets);
      expect(inSheet('Meadows'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a new trace starts with no old estimates', (tester) async {
      await pumpMap(tester, _RadioConnector(nodes: [anchor, repeater]));
      await _startPathTrace(tester);
      await tester.pump();
      overlay<MapMarker>(tester, 'node:${anchor.publicKeyHex}').onTap!();
      overlay<MapMarker>(tester, guessId(repeater)).onTap!();
      await tester.pump();
      expect(ids(tester), contains('path-trace'));

      await tester.tap(find.byTooltip('Close'));
      await tester.pump();
      expect(ids(tester), isNot(contains('path-trace')));

      await _startPathTrace(tester);
      await tester.pump();
      overlay<MapMarker>(tester, 'node:${anchor.publicKeyHex}').onTap!();
      await tester.pump();
      expect(ids(tester), isNot(contains('path-trace')),
          reason: 'one stop and no place of my own: no line, and no old one');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('removing a guessed stop drops its estimate from the line', (
      tester,
    ) async {
      await pumpMap(tester, _RadioConnector(nodes: [anchor, repeater]));
      await _startPathTrace(tester);
      await tester.pump();

      overlay<MapMarker>(tester, guessId(repeater)).onTap!();
      overlay<MapMarker>(tester, 'node:${anchor.publicKeyHex}').onTap!();
      await tester.pump();
      expect(overlay<MapLine>(tester, 'path-trace').points, hasLength(2));

      await tester.tap(find.byTooltip('Remove').first);
      await tester.pump();
      expect(ids(tester), isNot(contains('path-trace')));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('frame the map only when nothing else can', (tester) async {
      await pumpMap(tester, _RadioConnector(nodes: [anchor, chat]));
      // A map with content opens on it, not on where it was last left.
      tester
          .element(find.byType(AppMap))
          .read<UiViewStateService>()
          .setMapCamera(const MapCamera(center: LatLng(10, 10), zoom: 5));
      // Anchors count whatever the filter; a key prefix leaves only the guess.
      final settings = settingsOf(tester);
      await settings.setMapKeyPrefixEnabled(true);
      await settings.setMapKeyPrefix('10');
      await tester.pump();
      expect(ids(tester), contains(guessId(chat)));
      expect(ids(tester), isNot(contains('node:${anchor.publicKeyHex}')));

      final camera = tester.widget<AppMap>(find.byType(AppMap)).initialCamera!;
      expect(camera.center.latitude, closeTo(37.3, 0.01));
      expect(camera.center.longitude, closeTo(-122.0, 0.01));
    });

    testWidgets('leave the framing to real positions when there are any', (
      tester,
    ) async {
      await pumpMap(tester, _RadioConnector(nodes: [anchor, chat]));

      final camera = tester.widget<AppMap>(find.byType(AppMap)).initialCamera!;
      expect(camera.center.latitude, 37.3);
      expect(camera.center.longitude, -122.0);
    });
  });

  testWidgets('over a chat: back button, labelled pin, no quick-switch bar', (
    tester,
  ) async {
    await pumpMap(
      tester,
      _FakeConnector(nodes: const []),
      screen: const MapScreen(
        overScreen: true,
        focus: MapFocusPoint(ll.LatLng(41.83, -71.4), label: 'Trailhead'),
      ),
    );
    final pin = overlay<MapMarker>(tester, 'highlight');
    expect(pin.label, 'Trailhead');
    expect(pin.anchor, Alignment.bottomCenter);
    expect(find.byType(QuickSwitchBar), findsNothing);
    expect(find.byType(BackButton), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(MapScreen), findsNothing);
  });

  // Back from a map could land on another map: a second one opened over the
  // Map tab from its TRAX sheet (Martin, 2026-11-24). What you tap on a map
  // now shows on it; from a chat, a map opens over the chat.
  group('shown on a map', () {
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    // A chat with a card's map button; [tab] makes it the Chats tab.
    Widget chat({bool tab = false}) => Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () {
            if (tab) {
              context.read<UiViewStateService>().chatsTab = ModalRoute.of(
                context,
              );
            }
            LinkHandler.openMapAt(
              context,
              const ll.LatLng(41.83, -71.4),
              label: 'Camp',
            );
          },
          child: const Text('Card map'),
        ),
      ),
    );

    // With nothing downloaded there, the map tries the zoom again for 3 s.
    Future<void> outOfDetail(WidgetTester tester) =>
        tester.pump(const Duration(seconds: 3));

    ll.LatLng center(WidgetTester tester) {
      final c = tester
          .widget<AppMap>(find.byType(AppMap))
          .controller!
          .camera!
          .center;
      return ll.LatLng(c.latitude, c.longitude);
    }

    testWidgets('from a chat: a map over it; Back returns there', (
      tester,
    ) async {
      await pumpMap(tester, _FakeConnector(nodes: const []), screen: chat());
      await tester.tap(find.text('Card map'));
      await settle(tester);
      expect(
        tester.widget<MapScreen>(find.byType(MapScreen)).overScreen,
        isTrue,
      );
      expect(overlay<MapMarker>(tester, 'highlight').label, 'Camp');
      expect(center(tester).latitude, closeTo(41.83, 1e-6));
      expect(find.byType(QuickSwitchBar), findsNothing);

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(MapScreen), findsNothing);
      expect(find.text('Card map'), findsOneWidget);
    });

    // The chat was opened from the Map tab: Back returns to the chat, then
    // to the Map tab as it was.
    testWidgets('from a chat over the Map tab: over the chat, and the Map '
        'tab stays as it was', (tester) async {
      await pumpMap(tester, _FakeConnector(nodes: const []));
      final before = center(tester);
      unawaited(
        Navigator.of(tester.element(find.byType(AppMap)))
            .push(MaterialPageRoute<void>(builder: (_) => chat())),
      );
      await settle(tester);
      await tester.tap(find.text('Card map'));
      await settle(tester);
      expect(find.byType(MapScreen, skipOffstage: false), findsNWidgets(2));
      expect(find.byType(BackButton), findsOneWidget);
      expect(overlay<MapMarker>(tester, 'highlight').label, 'Camp');
      expect(center(tester).latitude, closeTo(41.83, 1e-6));
      await outOfDetail(tester);

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.text('Card map'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(QuickSwitchBar), findsOneWidget);
      expect(center(tester).latitude, closeTo(before.latitude, 1e-6));
      expect(
        overlays(tester).whereType<MapMarker>().map((m) => m.id),
        isNot(contains('highlight')),
      );
    });

    testWidgets('on a map over a chat: shown there, not on a third map', (
      tester,
    ) async {
      await pumpMap(tester, _FakeConnector(nodes: const []), screen: chat());
      await tester.tap(find.text('Card map'));
      await settle(tester);
      MapScreen.show(
        tester.element(find.byType(AppMap)),
        const MapFocusPoint(ll.LatLng(41.85, -71.45), label: 'Spring'),
      );
      await settle(tester);
      expect(find.byType(MapScreen, skipOffstage: false), findsOneWidget);
      expect(overlay<MapMarker>(tester, 'highlight').label, 'Spring');
      expect(center(tester).latitude, closeTo(41.85, 1e-6));
      await outOfDetail(tester);

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.text('Card map'), findsOneWidget);
    });

    testWidgets('from the Chats tab: the Map tab in its place', (tester) async {
      await pumpMap(
        tester,
        _FakeConnector(nodes: const []),
        screen: chat(tab: true),
      );
      await tester.tap(find.text('Card map'));
      await settle(tester);
      expect(
        tester.widget<MapScreen>(find.byType(MapScreen)).overScreen,
        isFalse,
      );
      expect(find.text('Card map', skipOffstage: false), findsNothing);
      expect(find.byType(QuickSwitchBar), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);
      expect(overlay<MapMarker>(tester, 'highlight').label, 'Camp');
    });

    testWidgets('on the Map tab: shown there', (tester) async {
      await pumpMap(tester, _FakeConnector(nodes: const []));
      MapScreen.show(
        tester.element(find.byType(AppMap)),
        const MapFocusPoint(ll.LatLng(41.83, -71.4), label: 'Camp'),
      );
      await settle(tester);
      expect(find.byType(MapScreen, skipOffstage: false), findsOneWidget);
      expect(overlay<MapMarker>(tester, 'highlight').label, 'Camp');
      expect(center(tester).latitude, closeTo(41.83, 1e-6));
      await outOfDetail(tester);
    });
  });

  testWidgets('the menu opens Offline maps', (tester) async {
    await pumpMap(tester, _FakeConnector(nodes: const []));
    await tester.tap(find.byIcon(Icons.more_vert));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text('Offline maps'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(OfflineMapsScreen), findsOneWidget);
  });

  testWidgets('Path trace is in the menu, not the bar; the icon help last', (
    tester,
  ) async {
    await pumpMap(tester, _FakeConnector(nodes: const []));
    expect(find.byIcon(Icons.radar), findsNothing);
    await tester.tap(find.byIcon(Icons.more_vert));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final texts = [
      for (final item in find
          .byWidgetPredicate((w) => w is PopupMenuItem)
          .evaluate())
        tester
            .widget<Text>(
              find.descendant(
                of: find.byWidget(item.widget),
                matching: find.byType(Text),
              ),
            )
            .data,
    ];
    expect(texts.first, 'TREX', reason: 'at the top, under TRAX');
    expect(texts.take(3), contains('Path Trace'), reason: 'with the tools');
    expect(texts.last, 'What the icons mean');
    await tester.tap(find.text('What the icons mean'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(IconHelp), findsOneWidget);
  });

  testWidgets('the layers button: map types, details and node types', (
    tester,
  ) async {
    await pumpMap(tester, _FakeConnector(nodes: const []));
    final settings = tester
        .element(find.byType(MapScreen))
        .read<AppSettingsService>();
    await tester.tap(mapButton('Map layers'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Map type'), findsOneWidget);
    expect(find.text('Standard'), findsOneWidget);
    expect(
      find.text('Not downloaded'),
      findsNWidgets(6),
      reason: 'USGS, charts, contours, hill shading, parks and places: '
          'nothing downloaded',
    );
    expect(find.text('Nodes'), findsOneWidget);

    await tester.tap(find.text('Dark map'));
    await tester.pump();
    expect(settings.settings.mapTheme, 'dark');

    await tester.tap(find.text('Downloaded areas'));
    await tester.pump();
    expect(settings.settings.mapDownloadedAreas, isFalse);
    await tester.tap(find.text('Repeaters'));
    await tester.pump();
    expect(settings.settings.mapShowRepeaters, isFalse);
  });

  testWidgets('the TREX layer is a map detail, beside Downloaded areas', (
    tester,
  ) async {
    await pumpMap(tester, _FakeConnector(nodes: const []));
    final settings = tester
        .element(find.byType(MapScreen))
        .read<AppSettingsService>();
    await tester.tap(mapButton('Map layers'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final areas = tester.getTopRight(
      find.widgetWithText(MapLayerTile, 'Downloaded areas'),
    );
    final trex = tester.getTopLeft(find.widgetWithText(MapLayerTile, 'TREX'));
    expect(trex.dy, areas.dy, reason: 'the same row');
    expect(trex.dx - areas.dx, inInclusiveRange(0, 8), reason: 'the next tile');
    expect(find.text('TREX'), findsOneWidget, reason: 'no heading of its own');
    expect(find.text('All TREX'), findsNothing);

    final shown = settings.settings.mapTrex;
    await tester.tap(find.text('TREX'));
    await tester.pump();
    expect(settings.settings.mapTrex, !shown);
  });

  testWidgets('a layer with nothing downloaded opens Offline maps', (
    tester,
  ) async {
    await pumpMap(tester, _FakeConnector(nodes: const []));
    final settings = tester
        .element(find.byType(MapScreen))
        .read<AppSettingsService>();
    await tester.tap(mapButton('Map layers'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text('Parks'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(OfflineMapsScreen), findsOneWidget);
    expect(
      tester.widget<TabBar>(find.byType(TabBar)).controller!.index,
      OfflineMapsTab.maps.index,
      reason: 'where it can be downloaded',
    );
    expect(settings.settings.mapParks, isTrue, reason: 'kept for later');
  });

  testWidgets('the layers sheet: its buttons by the X, five tiles to a row', (
    tester,
  ) async {
    // A narrow phone: tiles shrink so five still fit.
    await pumpMap(
      tester,
      _FakeConnector(nodes: const []),
      view: const Size(360, 800),
    );
    await tester.tap(mapButton('Map layers'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // Legend, More filters and Offline maps, left of the X, and no rows
    // under the tiles for them.
    final xs = [
      for (final tooltip in ['Legend', 'More filters', 'Offline maps', 'Close'])
        tester.getCenter(find.byTooltip(tooltip)).dx,
    ];
    expect(xs, orderedEquals([...xs]..sort()));
    expect(find.text('More filters'), findsNothing);
    expect(find.text('Offline maps'), findsNothing);

    // The five node types share one row on a phone.
    expect(
      tester.getTopLeft(find.text('Guessed')).dy,
      tester.getTopLeft(find.text('Repeaters')).dy,
    );

    // With nothing to update, Offline maps opens on maps to download.
    await tester.tap(find.byTooltip('Offline maps'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(
      tester.widget<TabBar>(find.byType(TabBar)).controller!.index,
      OfflineMapsTab.maps.index,
    );
  });

  testWidgets('a filter button on the map while it draws nodes', (
    tester,
  ) async {
    await pumpMap(tester, _FakeConnector(nodes: const []));
    final settings = tester
        .element(find.byType(MapScreen))
        .read<AppSettingsService>();
    await tester.tap(find.byTooltip('Filter Nodes'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.widgetWithText(AlertDialog, 'Filter Nodes'), findsOneWidget);
    await tester.tapAt(const Offset(4, 4));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    // With every node layer off there's nothing to filter.
    await settings.setMapShowRepeaters(false);
    await settings.setMapShowChatNodes(false);
    await settings.setMapShowOtherNodes(false);
    await settings.setMapShowMarkers(false);
    await settings.setMapShowGuessedLocations(false);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byTooltip('Filter Nodes'), findsNothing);

    await settings.setMapShowChatNodes(true);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byTooltip('Filter Nodes'), findsOneWidget);
  });

  // Review, 2026-12-22: the Last Seen slider at its far left meant All Time.
  // Its 15 minutes then kept every node heard within the hour (2026-12-27).
  testWidgets('the Last Seen slider at its far left keeps the nodes heard '
      'last', (tester) async {
    final heard = _node('Heard', advTypeRepeater, 4, 41.82, -71.41);
    final earlier = Contact(
      publicKey: Uint8List.fromList(List.filled(32, 5)),
      name: 'Earlier',
      type: advTypeRepeater,
      pathLength: 0,
      path: Uint8List(0),
      pathHashSize: 1,
      latitude: 41.81,
      longitude: -71.42,
      lastSeen: DateTime.now().subtract(const Duration(hours: 3)),
    );
    final lately = earlier.copyWith(
      publicKey: Uint8List.fromList(List.filled(32, 6)),
      name: 'Lately',
      lastSeen: DateTime.now().subtract(const Duration(minutes: 40)),
    );
    await pumpMap(tester, _FakeConnector(nodes: [heard, earlier, lately]));
    final settings = tester
        .element(find.byType(MapScreen))
        .read<AppSettingsService>();
    await tester.tap(find.byTooltip('Filter Nodes'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.ensureVisible(find.byType(Slider));
    await tester.drag(find.byType(Slider), const Offset(-1000, 0));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(settings.settings.mapTimeFilterHours, greaterThan(0));
    expect(find.text('All Time'), findsNothing);
    expect(find.text('15 minutes'), findsOneWidget);
    Iterable<String> nodes() =>
        overlays(tester)
            .whereType<MapMarker>()
            .map((o) => o.id)
            .where((id) => id.startsWith('node:'));
    expect(nodes(), ['node:${heard.publicKeyHex}']);
  });

  // Issue #621: a place's pin leaves the map at its expires=, and with
  // "Hide pins older than Last Seen Time" ticked, one without leaves with
  // the Last Seen window. An SOS never leaves by time. The map judges pins
  // by MapScreen.clock, so nothing here waits in real time.
  group('pins by time', () {
    final now = DateTime(2026, 12, 8, 14);
    var clock = now;
    setUp(() {
      clock = now;
      MapScreen.clock = () => clock;
    });
    tearDown(() => MapScreen.clock = DateTime.now);

    final ana = _node('Ana', advTypeChat, 1, 41.82, -71.41);
    String zoned(Duration fromNow) => ZonedTime.format(now.add(fromNow));
    const where = '41.800000, -71.400000';
    String place(String name, [String? field]) =>
        ['Location: $name', where, ?field].join('\n');
    Message dm(String text, Duration ago, {bool outgoing = false}) => Message(
      senderKey: ana.publicKey,
      text: text,
      timestamp: now.subtract(ago),
      isOutgoing: outgoing,
    );
    ChannelMessage post(String text, Duration ago, String id) => ChannelMessage(
      senderKey: null,
      senderName: 'Bo',
      text: text,
      timestamp: now.subtract(ago),
      isOutgoing: false,
      status: ChannelMessageStatus.sent,
      channelIndex: 1,
      messageId: id,
    );

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    /// The pins drawn, each by the first line of its message; a channel's
    /// SOS by its message id.
    Set<String> pins(WidgetTester tester) => {
      for (final o in overlays(tester).whereType<MapMarker>())
        if (o.id.startsWith('pin:')) o.id.split('|').last.split('\n').first,
    };

    AppSettingsService settingsOf(WidgetTester tester) =>
        tester.element(find.byType(MapScreen)).read<AppSettingsService>();

    testWidgets('the box is right under the Last Seen Time slider, off', (
      tester,
    ) async {
      await pumpMap(tester, _FakeConnector(nodes: const []));
      await tester.tap(find.byTooltip('Filter Nodes'));
      await settle(tester);
      final box = find.widgetWithText(
        CheckboxListTile,
        'Hide pins older than Last Seen Time',
      );
      final sheet = tester.widget<Column>(
        find.ancestor(of: box, matching: find.byType(Column)).first,
      );
      final slider = sheet.children.indexWhere((w) => w is Slider);
      expect(slider, isNonNegative);
      expect(sheet.children[slider + 1], same(tester.widget(box)));
      final tile = tester.widget<CheckboxListTile>(box);
      expect(tile.value, isFalse);
      expect(tile.contentPadding, EdgeInsets.zero, reason: 'as the others');

      await tester.ensureVisible(box);
      await tester.tap(box);
      await settle(tester);
      expect(settingsOf(tester).settings.mapTimeFilterPins, isTrue);
      expect(tester.widget<CheckboxListTile>(box).value, isTrue);
    });

    testWidgets('ticked, a pin older than the window leaves, by its at= '
        'first, else when it was sent; an expires= alone decides; an SOS '
        'stays', (tester) async {
      const recent = Duration(minutes: 10);
      const old = Duration(hours: 3);
      await pumpMap(
        tester,
        _PinConnector(
          nodes: [ana],
          pins: {
            ana.publicKeyHex: [
              dm(place('Fresh'), recent),
              dm(place('Old'), old),
              dm(place('Mine'), old, outgoing: true),
              dm(
                place('Soon', 'at=${zoned(const Duration(minutes: -20))}'),
                old,
              ),
              dm(place('Was', 'at=${zoned(-old)}'), recent),
              dm(
                place('Lasts', 'expires=${zoned(const Duration(hours: 1))}'),
                old,
              ),
              dm(
                place('Ended', 'expires=${zoned(const Duration(minutes: -5))}'),
                recent,
              ),
              // An SOS stays whatever an expires= on it says.
              dm('SOS: Help\n$where\nexpires=${zoned(-old)}', old),
            ],
          },
          channelPins: [
            post(place('Hut'), old, 'c1'),
            post(place('Camp'), recent, 'c2'),
            // Sent at 13:50: its 13:55 had passed when the map opened.
            post(place('Gate', 'expires=13:55'), recent, 'c3'),
            post('SOS: Stuck\n$where\nexpires=13:00', old, 'sos1'),
          ],
        ),
      );
      await settle(tester);
      final settings = settingsOf(tester);
      const every = {
        'Location: Fresh',
        'Location: Old',
        'Location: Mine',
        'Location: Soon',
        'Location: Was',
        'Location: Lasts',
        'SOS: Help',
        'Location: Hut',
        'Location: Camp',
        'sos1',
      };
      expect(pins(tester), every, reason: 'only the expired ones are gone');

      await settings.setMapTimeFilterHours(1);
      await tester.pump();
      expect(pins(tester), every, reason: 'the slider alone leaves pins be');

      await settings.setMapTimeFilterPins(true);
      await tester.pump();
      const recentOnes = {
        'Location: Fresh',
        'Location: Soon',
        'Location: Lasts',
        'SOS: Help',
        'Location: Camp',
        'sos1',
      };
      expect(pins(tester), recentOnes);

      await tester.tap(mapButton('Map layers'));
      await settle(tester);
      expect(
        tester
            .widget<MapLayersSheet>(find.byType(MapLayersSheet))
            .legendCounts!()
            .pins,
        recentOnes.length,
        reason: 'the legend counts the pins drawn',
      );
      await tester.tap(find.byTooltip('Close'));
      await settle(tester);

      // The slider's smallest step, a quarter of an hour: Soon, placed 20
      // minutes ago, leaves too.
      await settings.setMapTimeFilterHours(0.25);
      await tester.pump();
      const quarterHour = {
        'Location: Fresh',
        'Location: Lasts',
        'SOS: Help',
        'Location: Camp',
        'sos1',
      };
      expect(pins(tester), quarterHour);

      await settings.setMapTimeFilterHours(0);
      await tester.pump();
      expect(pins(tester), every, reason: 'All time keeps them all');
    });

    testWidgets('a pin leaves the open map once its expires= has passed', (
      tester,
    ) async {
      const ago = Duration(minutes: 5);
      await pumpMap(
        tester,
        _PinConnector(
          nodes: [ana],
          pins: {
            ana.publicKeyHex: [
              dm(place('Road', 'expires=14:10'), ago),
              dm(
                place(
                  'Bridge',
                  'expires=${zoned(const Duration(minutes: 30))}',
                ),
                ago,
              ),
              dm(place('Camp'), ago),
            ],
          },
        ),
      );
      await settle(tester);
      expect(pins(tester), {
        'Location: Road',
        'Location: Bridge',
        'Location: Camp',
      });

      // Past its time the pin stays until the map's own timer, a second
      // past it, redraws the map.
      clock = now.add(const Duration(minutes: 10, seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(pins(tester), contains('Location: Road'));
      await tester.pump(const Duration(minutes: 10));
      expect(pins(tester), {'Location: Bridge', 'Location: Camp'});

      clock = now.add(const Duration(minutes: 30, seconds: 1));
      await tester.pump(const Duration(minutes: 20));
      expect(pins(tester), {'Location: Camp'});
    });

    testWidgets('an expires= gone, unreadable or years off redraws the map '
        'at most once a day', (tester) async {
      const ago = Duration(minutes: 5);
      await pumpMap(
        tester,
        _PinConnector(
          nodes: [ana],
          pins: {
            ana.publicKeyHex: [
              dm(
                place('Ended', 'expires=${zoned(const Duration(minutes: -1))}'),
                ago,
              ),
              dm(place('Someday', 'expires=soon'), ago),
              dm(place('Far', 'expires=2099-01-01'), ago),
            ],
          },
        ),
      );
      await settle(tester);
      expect(pins(tester), {'Location: Someday', 'Location: Far'});

      AppMap map() => tester.widget<AppMap>(find.byType(AppMap));
      final drawn = map();
      await tester.pump(const Duration(hours: 23));
      expect(map(), same(drawn), reason: 'no redraw within the day');
      await tester.pump(const Duration(hours: 1));
      expect(map(), isNot(same(drawn)), reason: 'a day on, it looks again');
      expect(pins(tester), {'Location: Someday', 'Location: Far'});
    });
  });

  testWidgets('the layers Charts tile, not downloaded, opens the Charts tab', (
    tester,
  ) async {
    await pumpMap(tester, _FakeConnector(nodes: const []));
    await tester.tap(mapButton('Map layers'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text('Charts'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(
      find.text('Map type', skipOffstage: false),
      findsNothing,
      reason: 'the sheet closed, not left under Offline maps',
    );
    expect(
      tester.widget<TabBar>(find.byType(TabBar)).controller!.index,
      OfflineMapsTab.charts.index,
    );
  });

  MapCamera camera(WidgetTester tester) =>
      tester.widget<AppMap>(find.byType(AppMap)).controller!.camera!;

  testWidgets("GPS on: My location goes to the GPS's blue dot", (tester) async {
    await pumpMap(
      tester,
      _FakeConnector(
        nodes: const [],
        self: const ll.LatLng(41.81, -71.42),
        gps: '1',
      ),
    );
    await tester.tap(mapButton('My location'));
    await tester.pump();
    expect(camera(tester).center.latitude, closeTo(41.81, 1e-6));
    expect(
      camera(tester).zoom,
      10,
      reason: "nothing downloaded: as close as the base map's detail goes",
    );
    expect(
      overlay<MapMarker>(tester, 'self').label,
      isNull,
      reason: 'the blue dot, not the "You" pin',
    );
  });

  testWidgets('GPS off: My location offers to turn it on', (tester) async {
    final connector = _FakeConnector(
      nodes: const [],
      self: const ll.LatLng(41.81, -71.42),
      gps: '0',
    );
    await pumpMap(tester, connector);
    expect(overlay<MapMarker>(tester, 'self').label, 'You');
    await tester.tap(mapButton('My location'));
    await tester.pump();
    expect(find.text('Turn on GPS?'), findsOneWidget);
    await tester.tap(find.text('Turn on'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(connector.gpsSets, [true]);
    expect(overlay<MapMarker>(tester, 'self').label, isNull);
  });

  testWidgets('GPS on, no position yet: says so', (tester) async {
    await pumpMap(
      tester,
      _FakeConnector(nodes: const [], self: const ll.LatLng(0, 0), gps: '1'),
    );
    await tester.tap(mapButton('My location'));
    await tester.pump();
    expect(find.textContaining('No location yet'), findsOneWidget);
  });

  testWidgets('no GPS module: no My location; "You" is the typed position', (
    tester,
  ) async {
    await pumpMap(
      tester,
      _FakeConnector(nodes: const [], self: const ll.LatLng(41.81, -71.42)),
    );
    expect(mapButton('My location'), findsNothing);
    expect(overlay<MapMarker>(tester, 'self').label, 'You');
  });

  testWidgets('a radio without a position: no "You"', (tester) async {
    // A radio with no position reports 0, 0: never centre on it.
    await pumpMap(
      tester,
      _FakeConnector(nodes: const [], self: const ll.LatLng(0, 0)),
    );
    expect(overlays(tester).where((o) => o.id == 'self'), isEmpty);
  });

  // A radio that lost its fix keeps reporting the last one (safety review
  // CH-07): blue only while the reading changes.
  group('a GPS reading that stopped changing', () {
    _FakeConnector frozen({DateTime? since}) =>
        _FakeConnector(
            nodes: const [],
            self: const ll.LatLng(41.81, -71.42),
            gps: '1',
          )
          ..fresh = false
          ..changedAt = since;

    testWidgets('is a grey "Last known" pin with its time', (tester) async {
      final radio = frozen(since: DateTime(2026, 11, 16, 14, 2));
      await pumpMap(tester, radio);
      final self = overlay<MapMarker>(tester, 'self');
      expect(self.label, matches(RegExp(r'^Last known · 2:02\sPM$')));
      expect(self.labelMinZoom, isNull, reason: 'at every zoom');

      radio
        ..fresh = true
        ..notifyListeners();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      expect(overlay<MapMarker>(tester, 'self').label, isNull);
    });

    testWidgets("in the phone's 24-hour time", (tester) async {
      tester.platformDispatcher.alwaysUse24HourFormatTestValue = true;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await pumpMap(tester, frozen(since: DateTime(2026, 11, 16, 14, 2)));
      expect(overlay<MapMarker>(tester, 'self').label, 'Last known · 14:02');
    });

    testWidgets('with no change seen since connecting, has no time', (
      tester,
    ) async {
      await pumpMap(tester, frozen());
      expect(overlay<MapMarker>(tester, 'self').label, 'Last known');
    });

    testWidgets('My location still goes there', (tester) async {
      await pumpMap(tester, frozen());
      tester
          .widget<AppMap>(find.byType(AppMap))
          .controller!
          .move(const LatLng(40, -100), zoom: 6);
      await tester.pump();
      await tester.tap(mapButton('My location'));
      await tester.pump();
      expect(camera(tester).center.latitude, closeTo(41.81, 1e-6));
    });

    testWidgets('a typed position is still the "You" pin', (tester) async {
      await pumpMap(tester, frozen()..gps = '0');
      expect(overlay<MapMarker>(tester, 'self').label, 'You');
    });
  });

  group('where the map opens', () {
    final contact = _node('Contact', advTypeChat, 3, 37.3, -122.0);
    const gps = ll.LatLng(41.81, -71.42);
    // Leaves the map for another screen, as the quick switch does.
    Future<void> leave(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    }

    testWidgets('back on the map in the same run: where it was left', (
      tester,
    ) async {
      final viewState = UiViewStateService();
      final connector = _FakeConnector(nodes: [contact]);
      await pumpMap(tester, connector, viewState: viewState);
      expect(camera(tester).center.latitude, closeTo(37.3, 0.01));
      tester
          .widget<AppMap>(find.byType(AppMap))
          .controller!
          .move(const LatLng(40, -100), zoom: 6);
      await tester.pump();
      await leave(tester);

      await pumpMap(tester, connector, viewState: viewState);
      expect(camera(tester).center.latitude, closeTo(40, 1e-6));
      expect(camera(tester).center.longitude, closeTo(-100, 1e-6));
      expect(camera(tester).zoom, closeTo(6, 1e-6));
    });

    testWidgets("the first map of a run opens on the radio's GPS position", (
      tester,
    ) async {
      await pumpMap(
        tester,
        _FakeConnector(nodes: [contact], self: gps, gps: '1'),
      );
      expect(camera(tester).center.latitude, closeTo(41.81, 1e-6));
      expect(camera(tester).center.longitude, closeTo(-71.42, 1e-6));
      expect(
        camera(tester).zoom,
        AppMap.baseMapZoom,
        reason: 'nothing downloaded there: as close as My location goes',
      );
    });

    testWidgets('it opens there before the reading has changed, too', (
      tester,
    ) async {
      await pumpMap(
        tester,
        _FakeConnector(nodes: [contact], self: gps, gps: '1')..fresh = false,
      );
      expect(camera(tester).center.latitude, closeTo(41.81, 1e-6));
      expect(camera(tester).center.longitude, closeTo(-71.42, 1e-6));
    });

    testWidgets('a fix that comes later moves the map there, once a run', (
      tester,
    ) async {
      final viewState = UiViewStateService();
      final connector = _FakeConnector(nodes: [contact], gps: '1');
      await pumpMap(tester, connector, viewState: viewState);
      expect(camera(tester).center.latitude, closeTo(37.3, 0.01));

      connector.moveSelf(gps);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      expect(camera(tester).center.latitude, closeTo(41.81, 1e-6));

      // From then on the map is yours: it doesn't follow, here or later.
      connector.moveSelf(const ll.LatLng(42.5, -72.5));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      expect(camera(tester).center.latitude, closeTo(41.81, 1e-6));
      await leave(tester);
      await pumpMap(tester, connector, viewState: viewState);
      expect(camera(tester).center.latitude, closeTo(41.81, 1e-6));
    });

    testWidgets('a map touched before the fix stays where you put it', (
      tester,
    ) async {
      final connector = _FakeConnector(nodes: [contact], gps: '1');
      await pumpMap(tester, connector);
      await tester.drag(find.byType(AppMap), const Offset(80, 0));
      await tester.pump(const Duration(milliseconds: 200));
      final moved = camera(tester).center;

      connector.moveSelf(gps);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      expect(camera(tester).center.latitude, closeTo(moved.latitude, 1e-6));
      expect(camera(tester).center.longitude, closeTo(moved.longitude, 1e-6));
    });

    testWidgets('GPS off: the position typed into the radio moves nothing', (
      tester,
    ) async {
      await pumpMap(
        tester,
        _FakeConnector(nodes: [contact], self: gps, gps: '0'),
      );
      expect(camera(tester).center.latitude, closeTo(37.3, 0.01));
    });

    testWidgets("a map over a chat keeps the Map tab's view", (tester) async {
      final viewState = UiViewStateService();
      final connector = _FakeConnector(nodes: [contact]);
      await pumpMap(tester, connector, viewState: viewState);
      await leave(tester);
      final main = viewState.mapCamera!;

      await pumpMap(
        tester,
        connector,
        viewState: viewState,
        screen: const MapScreen(
          overScreen: true,
          focus: MapFocusPoint(ll.LatLng(45, -110)),
        ),
      );
      await leave(tester);
      expect(viewState.mapCamera!.center.latitude, main.center.latitude);
    });

    // A look over a chat, even one dragged around, isn't the Map tab made
    // yours: the Map tab still goes to your position once a run.
    testWidgets('a map over a chat leaves the GPS start to the Map tab', (
      tester,
    ) async {
      final viewState = UiViewStateService();
      final connector = _FakeConnector(nodes: [contact], gps: '1');
      await pumpMap(
        tester,
        connector,
        viewState: viewState,
        screen: const MapScreen(
          overScreen: true,
          focus: MapFocusPoint(ll.LatLng(45, -110)),
        ),
      );
      await tester.drag(find.byType(AppMap), const Offset(80, 0));
      await tester.pump(const Duration(milliseconds: 200));
      await leave(tester);
      expect(viewState.mapWentToGps, isFalse);

      await pumpMap(tester, connector, viewState: viewState);
      connector.moveSelf(gps);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      expect(camera(tester).center.latitude, closeTo(41.81, 1e-6));
    });
  });

  testWidgets('no zoom buttons on phones: they pinch', (tester) async {
    await pumpMap(
      tester,
      _FakeConnector(
        nodes: const [],
        self: const ll.LatLng(41.81, -71.42),
        gps: '1',
      ),
    );
    expect(find.byTooltip('Zoom in'), findsNothing);
    expect(mapButton('My location'), findsOneWidget);
  });

  testWidgets(
    'zoom buttons on desktop',
    variant: TargetPlatformVariant.only(TargetPlatform.linux),
    (tester) async {
      await pumpMap(tester, _FakeConnector(nodes: const []));
      final before = camera(tester).zoom;
      await tester.tap(find.byTooltip('Zoom in'));
      await tester.pump();
      expect(camera(tester).zoom, before + 1);
      await tester.tap(find.byTooltip('Zoom out'));
      await tester.tap(find.byTooltip('Zoom out'));
      await tester.pump();
      expect(camera(tester).zoom, before - 1);
    },
  );

  testWidgets('the legend opens from the layers sheet, not the map', (
    tester,
  ) async {
    await pumpMap(
      tester,
      _FakeConnector(
        nodes: [_node('Hilltop', advTypeRepeater, 1, 41.8, -71.4)],
      ),
    );
    expect(find.textContaining('Nodes:'), findsNothing);
    expect(find.byTooltip('Legend'), findsNothing, reason: 'not on the map');

    await tester.tap(mapButton('Map layers'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.byTooltip('Legend'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Mesh'), findsOneWidget);
    expect(find.textContaining('Nodes:'), findsOneWidget);
    expect(find.text('Repeater'), findsOneWidget, reason: 'the key shows too');
    expect(find.text('Chart symbols'), findsNothing, reason: 'not charts');
  });

  testWidgets('a path trace starts without a radio position', (tester) async {
    await pumpMap(
      tester,
      _FakeConnector(
        nodes: [_node('Hilltop', advTypeRepeater, 1, 41.8, -71.4)],
      ),
    );
    await _startPathTrace(tester);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Path Trace'), findsOneWidget);
    expect(
      find.text('Tap or type the repeaters in order.'),
      findsOneWidget,
      reason: 'without Pathfinder the way is picked by hand',
    );
  });

  // Owner, 2026-11-30: Show on map from a repeater's long-press menu or
  // its login.
  testWidgets('a node asked for opens with its sheet', (tester) async {
    final hill = _node('Hilltop', advTypeRepeater, 1, 41.8, -71.4);
    await pumpMap(
      tester,
      _RadioConnector(nodes: [hill]),
      screen: MapScreen(
        overScreen: true,
        focus: MapFocusNode(hill.publicKeyHex, const ll.LatLng(41.8, -71.4)),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ThingSheet), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ThingSheet),
        matching: find.text('Hilltop'),
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  // Owner, 2026-11-29: "In Pathfinder, with Show on map".
  testWidgets('an answer got in Pathfinder is shown on the map as it is: '
      'nothing is sent again', (tester) async {
    final connector = _RadioConnector(
      nodes: [_node('Hilltop', advTypeRepeater, 1, 41.8, -71.4)],
    );
    final way = PathTraceWay(Uint8List.fromList(const [0x01]), 1);
    await pumpMap(
      tester,
      connector,
      screen: MapScreen(
        overScreen: true,
        focus: MapFocusTrace(
          PathTraceAnswer(
            way: way,
            hops: const ['01'],
            width: 1,
            levels: const [6, -3],
            tryNumber: 2,
            took: const Duration(milliseconds: 1500),
            late: false,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(connector.traces, isEmpty);
    expect(find.text('Reached'), findsOneWidget);
    expect(find.text('1.5 s · try 2'), findsOneWidget);
    expect(find.text('+6 dB'), findsOneWidget);
    expect(find.text('Change the way'), findsNothing,
        reason: 'it has no stops to change here');

    await tester.tap(find.text('Trace again'));
    await tester.pump();
    expect(connector.traces.single.sublist(10), [0x01]);
    await tester.pumpWidget(const SizedBox());
  });

  // Owner, 2026-11-30: Pathfinder's "Trace a path I type" opened the old
  // box, "clunky"; the way is picked in the trace sheet instead.
  testWidgets('a trace to pick by hand opens the sheet with the box, and '
      'a code typed is traced', (tester) async {
    final connector = _RadioConnector(
      nodes: [_node('Hilltop', advTypeRepeater, 1, 41.8, -71.4)],
    );
    await pumpMap(
      tester,
      connector,
      screen: const MapScreen(overScreen: true, focus: MapFocusPickTrace()),
    );
    await tester.pump();
    expect(find.text('Tap or type the repeaters in order.'), findsOneWidget);
    expect(find.text('Add by code or name'), findsOneWidget);
    final code = PathHelper.hopHex(
      PathHelper.pubKeyPrefix(
        connector.allContacts.single.publicKey,
        stride: connector.pathHashByteWidth,
      ),
    );
    await tester.enterText(find.byType(TextField), code);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(find.byTooltip('Remove'), findsOneWidget, reason: 'one stop');
    expect(find.textContaining('Hilltop', findRichText: true), findsOneWidget);
    await _tapTrace(tester);
    await tester.pump();
    expect(PathHelper.hopHex(connector.traces.single.sublist(10)), code);
    await tester.pumpWidget(const SizedBox());
  });

  // 2026-11-29 on a phone: two repeaters coded BEEF. Chosen in Pathfinder,
  // the one traced to is known by its whole key.
  testWidgets('an answer from Pathfinder names and draws the repeater '
      'chosen there, not another with its code', (tester) async {
    Contact coded(String name, int seed, double lat) => Contact(
      publicKey: Uint8List.fromList([0xBE, ...List.filled(31, seed)]),
      name: name,
      type: advTypeRepeater,
      pathLength: 0,
      path: Uint8List(0),
      pathHashSize: 1,
      latitude: lat,
      longitude: -71.4,
      lastSeen: DateTime.now(),
    );
    final meadows = coded('Meadows', 1, 41.81);
    final toro = coded('Toro', 2, 41.79);
    final way = PathTraceWay(Uint8List.fromList(const [0xBE]), 1);
    await pumpMap(
      tester,
      _RadioConnector(nodes: [meadows, toro])
        ..self = const ll.LatLng(41.8, -71.41),
      screen: MapScreen(
        overScreen: true,
        focus: MapFocusTrace(
          PathTraceAnswer(
            way: way,
            hops: const ['BE'],
            width: 1,
            levels: const [6, -3],
            tryNumber: 1,
            took: const Duration(milliseconds: 900),
            late: false,
          ),
          chosenKey: toro.publicKeyHex,
        ),
      ),
    );
    await tester.pump();

    Finder inSheet(String text) => find.descendant(
      of: find.byType(PathTraceSheet),
      matching: find.textContaining(text, findRichText: true),
    );
    expect(inSheet('Toro'), findsWidgets);
    expect(inSheet('Meadows'), findsNothing);
    expect(
      overlay<MapLine>(tester, 'path-trace').points,
      contains(const LatLng(41.79, -71.4)),
    );
    await tester.pumpWidget(const SizedBox());
  });

  // Owner, 2026-11-29: "add the signal strength on the map on the lines
  // between the repeaters. If visible and the zoom is correct".
  testWidgets('an answered trace shows how well each link was heard on '
      'the map, where it fits', (tester) async {
    final way = PathTraceWay(Uint8List.fromList(const [0x01]), 1);
    await pumpMap(
      tester,
      _RadioConnector(
        nodes: [_node('Hilltop', advTypeRepeater, 1, 41.8, -71.4)],
      )..self = const ll.LatLng(41.8, -71.7),
      screen: MapScreen(
        overScreen: true,
        focus: MapFocusTrace(
          PathTraceAnswer(
            way: way,
            hops: const ['01'],
            width: 1,
            levels: const [6, -3],
            tryNumber: 1,
            took: const Duration(milliseconds: 900),
            late: false,
          ),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final chips = overlays(tester)
        .whereType<MapMarker>()
        .where((m) => m.id.startsWith('trace-level:'))
        .toList();
    expect([for (final c in chips) c.id], ['trace-level:0', 'trace-level:1']);
    expect([
      for (final c in chips) (c.child! as TraceLevelChip).level,
    ], [6, -3]);
    await tester.pumpWidget(const SizedBox());
  });

  // 2026-11-29 on a phone: Pathfinder's way went through BEEF and the sheet
  // named the other repeater coded BEEF. Pathfinder heard Toro advertise
  // with it.
  testWidgets('a code nobody chose is named and drawn as the repeater '
      'Pathfinder heard with it', (tester) async {
    Contact coded(String name, int seed, double lat) => Contact(
      publicKey: Uint8List.fromList([0xBE, 0xEF, ...List.filled(30, seed)]),
      name: name,
      type: advTypeRepeater,
      pathLength: 0,
      path: Uint8List(0),
      pathHashSize: 1,
      latitude: lat,
      longitude: -71.4,
      lastSeen: DateTime.now(),
    );
    final meadows = coded('Meadows', 1, 41.81);
    final toro = coded('Toro', 2, 41.79);
    final connector = _RadioConnector(nodes: [meadows, toro])
      ..self = const ll.LatLng(41.8, -71.41);
    final pathGraph = PathGraphService();
    await tester.runAsync(
      () => pathGraph.start(connector, database: NativeDatabase.memory()),
    );
    addTearDown(() => tester.runAsync(pathGraph.stop));
    final graph = pathGraph.graph!;
    final width = graph.hashWidthBytes;
    final code = toro.publicKeyHex.substring(0, width * 2).toUpperCase();
    graph.ingestNode(code, name: 'Toro', pubkey: toro.publicKeyHex);
    await pumpMap(
      tester,
      connector,
      pathGraph: pathGraph,
      screen: MapScreen(
        overScreen: true,
        focus: MapFocusTrace(
          PathTraceAnswer(
            way: PathTraceWay(toro.publicKey.sublist(0, width), width),
            hops: [code],
            width: width,
            levels: const [6, -3],
            tryNumber: 1,
            took: const Duration(milliseconds: 900),
            late: false,
          ),
        ),
      ),
    );
    await tester.pump();

    Finder inSheet(String text) => find.descendant(
      of: find.byType(PathTraceSheet),
      matching: find.textContaining(text, findRichText: true),
    );
    expect(inSheet('Toro'), findsWidgets);
    expect(inSheet('Meadows'), findsNothing);
    expect(
      overlay<MapLine>(tester, 'path-trace').points,
      contains(const LatLng(41.79, -71.4)),
    );
    await tester.pumpWidget(const SizedBox());
  });

  // Owner, 2026-12-16: "Pathfinder has three choices on how to get to a
  // repeater, let people choose them in the there and back."
  testWidgets("Trace there and back: another of Pathfinder's ways picked "
      'after the answer, by Other ways, is the one sent', (tester) async {
    final goat = _node('Goat', advTypeRepeater, 0x5C, 41.8, -71.4);
    final doors = [
      for (final (i, seed) in [0xA2, 0xBE, 0xD0].indexed)
        _node('Door $i', advTypeRepeater, seed, 41.8, -71.41 - i / 100),
    ];
    final connector = _RadioConnector(nodes: [goat, ...doors])
      ..self = const ll.LatLng(41.8, -71.45);
    final pathGraph = PathGraphService();
    var now = DateTime.now();
    await tester.runAsync(
      () => pathGraph.start(
        connector,
        database: NativeDatabase.memory(),
        now: () => now,
      ),
    );
    addTearDown(() => tester.runAsync(pathGraph.stop));
    final graph = pathGraph.graph!..setRadioIdentity('ab' * 32, 2);
    final width = graph.hashWidthBytes;
    Uint8List code(Contact c) => c.publicKey.sublist(0, width);
    for (final node in [goat, ...doors]) {
      graph.ingestNode(
        PathHelper.hopHex(code(node)),
        name: node.name,
        pubkey: node.publicKeyHex,
      );
    }
    // Each door hears me and hears Goat, both ways: three ways out to
    // Goat, three back.
    for (final door in doors) {
      graph.reportSendResult(code(door), true);
      for (final heard in [
        [...code(door), ...code(goat)],
        [...code(goat), ...code(door)],
      ]) {
        graph.observePath(
          Uint8List.fromList(heard),
          width,
          const pg.ObservationOrigin.anonymous(),
          lastHopHeard: false,
        );
      }
      graph.observePath(
        Uint8List.fromList([...code(goat), ...code(door)]),
        width,
        const pg.ObservationOrigin.anonymous(),
      );
    }
    // New codes are trusted once they have been about a while; the doors'
    // proofs that they hear me are fresh (dm-rules.md: a start needs a
    // proof heard lately).
    now = now.add(const Duration(minutes: 11));
    for (final door in doors) {
      graph.reportSendResult(code(door), true);
    }
    final goatHash = PathHelper.hopHex(code(goat));
    final outs = {
      for (final r in [
        graph.findPathToRepeater(goatHash) as pg.RouteResult,
        ...graph.findAlternativesToRepeater(goatHash),
      ])
        PathHelper.hopHex(r.pathBytes): r.pathBytes,
    }.values.toList();
    expect(outs, hasLength(3));
    final back = (graph.findReturnPathFromRepeater(
      goatHash,
    ) as pg.RouteResult).pathBytes;

    await pumpMap(
      tester,
      connector,
      pathGraph: pathGraph,
      screen: MapScreen(
        overScreen: true,
        focus: MapFocusNode(goat.publicKeyHex, const ll.LatLng(41.8, -71.4)),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Trace there and back'));
    await tester.pump();
    List<int> sentWay(int i) => connector.traces[i].sublist(10);
    List<int> roundTrip(Uint8List out) =>
        PathHelper.outAndBackPath(out, back, stride: width);
    expect(sentWay(0), roundTrip(outs[0]), reason: "Pathfinder's best");

    // The radio says it sent each try; nothing comes back.
    var taken = 0;
    void took() {
      for (; taken < connector.traces.length; taken++) {
        final tag = ByteData.sublistView(connector.traces[taken])
            .getUint32(1, Endian.little);
        connector.handleFrameForTest([
          respCodeSent,
          0,
          ...(ByteData(8)
                ..setUint32(0, tag, Endian.little)
                ..setUint32(4, 5000, Endian.little))
              .buffer
              .asUint8List(),
        ]);
      }
    }

    for (var i = 0; i < 60 && find.text('No answer').evaluate().isEmpty; i++) {
      took();
      await tester.pump(const Duration(seconds: 2));
    }
    expect(find.text('No answer'), findsOneWidget);
    expect(sentWay(2), roundTrip(outs[1]), reason: 'the third by the next');

    await tester.ensureVisible(find.text('Other ways'));
    await tester.pump();
    await tester.tap(find.text('Other ways'));
    await tester.pump();
    final third = find.byKey(const Key('pathTrace.out.3'));
    await tester.ensureVisible(third);
    await tester.pump();
    await tester.tap(third);
    await tester.pump();
    await tester.ensureVisible(find.text('Trace'));
    await tester.pump();
    await tester.tap(find.text('Trace'));
    await tester.pump();
    expect(connector.traces, hasLength(4));
    expect(sentWay(3), roundTrip(outs[2]), reason: 'the way picked');
    await tester.pumpWidget(const SizedBox());
  });

  // Review of the first version, 2026-11-29: a room server was put on the
  // map for a trace and a tap on it did nothing. One with forwarding on
  // passes a trace (simple_room_server MyMesh.cpp:299-300).
  testWidgets('in a trace a room server is tapped into the way like a '
      'repeater', (tester) async {
    final room = _node('Harbour', advTypeRoom, 2, 41.81, -71.41);
    await pumpMap(
      tester,
      _FakeConnector(
        nodes: [_node('Hilltop', advTypeRepeater, 1, 41.8, -71.4), room],
      ),
    );
    await _startPathTrace(tester);
    await tester.pump();
    overlay<MapMarker>(tester, 'node:${room.publicKeyHex}').onTap!();
    await tester.pump();
    expect(find.textContaining('Harbour', findRichText: true), findsWidgets);
    expect(find.widgetWithText(FilledButton, 'Trace'), findsOneWidget);

    // Closed by its own button, and the map is as before.
    await tester.tap(find.byTooltip('Close'));
    await tester.pump();
    expect(find.text('Tap the repeater you want to reach.'), findsNothing);
  });

  testWidgets('search is a map button, not in the title bar', (tester) async {
    await pumpMap(tester, _FakeConnector(nodes: const []));
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.search),
      ),
      findsNothing,
    );
    await tester.tap(mapButton('Search'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(TextField), findsOneWidget);
  });

  group('full screen', () {
    late List<String> system;

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    // The map with the system calls recorded: how the phone's bars are set.
    Future<void> showMap(WidgetTester tester, {Widget? screen}) async {
      system = [];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method.startsWith('SystemChrome.setEnabledSystemUI')) {
            system.add('${call.method.split('.').last} ${call.arguments}');
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpMap(
        tester,
        _FakeConnector(nodes: const []),
        screen: screen ?? const MapScreen(),
      );
    }

    bool full(WidgetTester tester) =>
        find.byType(AppBar).evaluate().isEmpty &&
        find.byType(QuickSwitchBar).evaluate().isEmpty;

    testWidgets('hides the title bar, the tabs and the phone\'s bars', (
      tester,
    ) async {
      await showMap(tester);
      await tester.tap(mapButton('Full screen'));
      await settle(tester);
      expect(full(tester), isTrue);
      expect(system, ['setEnabledSystemUIMode SystemUiMode.immersiveSticky']);
      expect(
        find.text('To leave full screen, press Back or tap the same button.'),
        findsOneWidget,
      );
      expect(mapButton('Search'), findsOneWidget, reason: 'still there');

      // The same button, in the same place, brings everything back.
      await tester.tap(mapButton('Leave full screen'));
      await settle(tester);
      expect(full(tester), isFalse);
      expect(find.byType(QuickSwitchBar), findsOneWidget);
      expect(system.last, startsWith('setEnabledSystemUIOverlays'));
      expect(system.last, contains('SystemUiOverlay.top'));
      expect(system.last, contains('SystemUiOverlay.bottom'));
    });

    testWidgets('Back leaves it before it leaves the map', (tester) async {
      await showMap(tester);
      await tester.tap(mapButton('Full screen'));
      await settle(tester);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(MapScreen), findsOneWidget);
      expect(full(tester), isFalse);

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(MapScreen), findsNothing);
    });

    testWidgets('Esc leaves it; F11 turns it on and off on Linux', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      try {
        await showMap(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.f11);
        await settle(tester);
        expect(full(tester), isTrue);
        expect(
          find.text(
            'To leave full screen, press Esc or click the same button.',
          ),
          findsOneWidget,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await settle(tester);
        expect(full(tester), isFalse);

        await tester.sendKeyEvent(LogicalKeyboardKey.f11);
        await settle(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.f11);
        await settle(tester);
        expect(full(tester), isFalse);
        expect(system, isEmpty, reason: 'a computer has no phone bars');
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('leaving the map gives the phone its bars back', (
      tester,
    ) async {
      await showMap(tester);
      await tester.tap(mapButton('Full screen'));
      await settle(tester);
      await tester.pumpWidget(const SizedBox());
      expect(system.last, startsWith('setEnabledSystemUIOverlays'));
    });

    testWidgets('its buttons fade when left alone, but not the way out', (
      tester,
    ) async {
      double opacity(Finder button) => tester
          .widget<AnimatedOpacity>(
            find.ancestor(
              of: button,
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity;

      await showMap(tester);
      await tester.tap(mapButton('Full screen'));
      await settle(tester);
      expect(opacity(mapButton('Search')), 1);

      await tester.pump(const Duration(seconds: 5));
      expect(opacity(mapButton('Search')), MapControls.fadedOpacity);
      expect(opacity(mapButton('Map layers')), MapControls.fadedOpacity);
      expect(opacity(find.byTooltip('Filter Nodes')), MapControls.fadedOpacity);
      expect(
        find.ancestor(
          of: mapButton('Leave full screen'),
          matching: find.byType(AnimatedOpacity),
        ),
        findsNothing,
        reason: 'the way out never fades',
      );

      // A touch on the map brings them back, and they fade again later.
      await tester.tapAt(tester.getCenter(find.byType(AppMap)));
      await tester.pump();
      expect(opacity(mapButton('Search')), 1);
      await tester.pump(const Duration(seconds: 5));
      expect(opacity(mapButton('Search')), MapControls.fadedOpacity);

      // A faded button still works.
      await tester.tap(mapButton('Search'));
      await settle(tester);
      expect(find.byType(TextField), findsOneWidget);
      await tester.binding.handlePopRoute();
      await settle(tester);

      // Out of full screen they never fade.
      await tester.tap(mapButton('Leave full screen'));
      await settle(tester);
      await tester.pump(const Duration(seconds: 5));
      expect(opacity(mapButton('Search')), 1);
    });

    // A map opened from a chat (Navigate, a card's Map) had none (owner,
    // 2026-11-16).
    testWidgets('a map opened from a chat has it; Back leaves it first', (
      tester,
    ) async {
      await showMap(
        tester,
        screen: const MapScreen(
          overScreen: true,
          focus: MapFocusPoint(ll.LatLng(41.8, -71.4)),
        ),
      );
      await tester.tap(mapButton('Full screen'));
      await settle(tester);
      expect(find.byType(AppBar), findsNothing);
      expect(system, ['setEnabledSystemUIMode SystemUiMode.immersiveSticky']);

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(MapScreen), findsOneWidget);
      expect(find.byType(AppBar), findsOneWidget);
      expect(system.last, startsWith('setEnabledSystemUIOverlays'));
    });

    testWidgets('a map picking a position has none', (tester) async {
      await showMap(tester, screen: const MapScreen(pickPosition: true));
      expect(mapButton('Full screen'), findsNothing);
    });
  });

  testWidgets('the node filter hints a key prefix in the app language', (
    tester,
  ) async {
    await pumpMap(
      tester,
      _FakeConnector(nodes: const []),
      locale: const Locale('de'),
    );
    await tester.tap(find.byTooltip('Knotenfilter'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('z. B. ab12'), findsOneWidget);
    expect(find.text('e.g. ab12'), findsNothing);
  });
}

/// Path trace, from the ⋮ menu since 2026-11-23 (Martin).
/// The Trace button of the path trace sheet.
Future<void> _tapTrace(WidgetTester tester) async {
  final button = find.widgetWithText(FilledButton, 'Trace');
  await tester.ensureVisible(button);
  await tester.pump();
  await tester.tap(button);
}

Future<void> _startPathTrace(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.more_vert));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.byIcon(Icons.radar));
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
