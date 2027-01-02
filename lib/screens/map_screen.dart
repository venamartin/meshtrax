import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:latlong2/latlong.dart';
import 'package:meshtrax/helpers/guessed_location_helper.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:path_graph/path_graph.dart'
    show PathGraph, RouteResult;
import 'package:meshtrax/widgets/app_bar.dart';
import 'package:meshtrax/widgets/icon_help.dart';
import 'package:meshtrax/widgets/my_location_button.dart';
import 'package:meshtrax/widgets/trax_button.dart';
import 'package:meshtrax/widgets/trax_dialogs.dart';
import 'package:meshtrax/widgets/trax_sheet.dart';
import 'package:provider/provider.dart';
import 'package:traxmap/latlong2.dart';
import 'package:traxmap/traxmap.dart' hide LatLng, LatLngBounds;
import 'package:traxlos/traxlos.dart'
    show Verdict, defaultFrequencyMHz, destination;
import 'package:traxpoi/traxpoi.dart'
    show GeoPoint, PlaceDetail, PoiRegion, SummaryLink;
import 'package:traxroute/traxroute.dart' as trax show RouteResult;
import 'package:traxwater/traxwater.dart'
    show WaterRoutingException, WaterRoutingProblem, WaterTrip;
import 'package:traxshare/traxshare.dart' show TrailPoint, simplify;

import '../connector/meshcore_connector.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n.dart';
import '../connector/meshcore_protocol.dart';
import '../models/app_settings.dart';
import '../models/channel.dart';
import '../models/contact.dart';
import '../models/map_focus.dart';
import '../models/trax.dart';
import '../services/app_settings_service.dart';
import '../services/line_of_sight.dart';
import '../services/line_of_sight_session.dart';
import '../services/path_trace_run.dart';
import '../services/path_trace_session.dart';
import '../services/storage_service.dart';
import '../services/trace_stalls.dart';
import '../helpers/date_time_helper.dart';
import '../helpers/geo_format.dart';
import '../helpers/link_handler.dart';
import '../helpers/map_places.dart';
import '../helpers/poi_kinds.dart';
import '../helpers/path_helper.dart';
import '../helpers/position_text.dart';
import '../services/map_marker_service.dart';
import '../services/map_packs_service.dart';
import '../services/poi_service.dart';
import '../services/radio_ask_service.dart';
import '../services/trax_beacon_service.dart';
import '../services/trip_positions.dart';
import '../services/trip_service.dart';
import '../services/trax_service.dart';
import '../services/routing_service.dart';
import '../services/ui_view_state_service.dart';
import '../services/water_routing_service.dart';
import '../services/world_places_service.dart';
import '../utils/app_logger.dart';
import '../utils/contact_search.dart';
import '../utils/platform_info.dart';
import '../utils/route_transitions.dart';
import '../widgets/app_map.dart';
import '../widgets/key_clash.dart';
import '../widgets/line_of_sight_sheet.dart';
import '../widgets/map_storage_notice.dart';
import '../widgets/path_trace_sheet.dart';
import '../widgets/map_controls.dart';
import '../widgets/map_layers_sheet.dart';
import '../widgets/map_legend_sheet.dart';
import '../widgets/node_marker.dart';
import '../widgets/place_marker.dart';
import '../widgets/place_sheet.dart';
import '../widgets/radio_ask_sheet.dart';
import '../widgets/route_sheet.dart';
import '../widgets/speed_card.dart';
import '../widgets/trace_level_chip.dart';
import '../widgets/trex_layer.dart';
import '../widgets/trex_progress_bar.dart';
import '../widgets/trex_photos.dart';
import '../widgets/trex_sheet.dart';
import '../models/trex.dart';
import '../services/trex_follow_service.dart';
import '../services/trex_store.dart';
import 'trex_screen.dart';
import 'package:traxtrex/traxtrex.dart'
    show TrexEditWaypoint, TrexLine, TrexMatcher, importToleranceM;
import '../widgets/water_boat_dialog.dart';
import '../widgets/water_route_parts.dart';
import '../widgets/quick_switch_bar.dart';
import 'chat_screen.dart';
import 'chats_screen.dart';
import '../widgets/repeater_ping_dialog.dart';
import '../widgets/room_login_dialog.dart';
import '../widgets/routing_dialog.dart';
import '../widgets/thing_sheet.dart';
import '../widgets/structured_message_card.dart';
import '../widgets/structured_message_dialogs.dart';
import '../widgets/channel_kind.dart';
import 'path_graph_screen.dart';
import '../helpers/snack_bar_builder.dart';
import '../helpers/structured_message.dart';
import '../helpers/trax_icons.dart';
import '../helpers/trex_icon.dart';
import 'repeater_hub_screen.dart';
import 'telemetry_screen.dart';
import 'settings_screen.dart';
import 'map_search_screen.dart';
import 'offline_maps_screen.dart';

class MapScreen extends StatefulWidget {
  /// What the map opens on: a point, the route to one, or a trip member's
  /// card. [show] gives an open map the same.
  final MapFocus? focus;

  /// A map over another screen, opened to show [focus]: a back button and
  /// no quick-switch bar, and Back returns to that screen. It leaves the
  /// Map tab's view as it was; a route started on it is kept for the Map
  /// tab.
  final bool overScreen;

  /// Pick mode: a tap or long press pops the screen with the chosen LatLng.
  final bool pickPosition;

  /// Where picking starts, pinned.
  final LatLng? pickAround;

  /// The time shared pins are judged by; tests set it.
  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  const MapScreen({
    super.key,
    this.focus,
    this.overScreen = false,
    this.pickPosition = false,
    this.pickAround,
  });

  /// Shows [focus] where you are, never on a map over another map: in place
  /// on the map you're on, from the Chats tab on the Map tab in its place,
  /// or else on a map over this screen, which Back leaves. A sheet or
  /// dialog over the screen closes first.
  static void show(BuildContext context, MapFocus focus) {
    final viewState = context.read<UiViewStateService>();
    final navigator = Navigator.of(context);
    Route<Object?>? screen;
    navigator.popUntil((route) {
      if (route is PopupRoute) return false;
      screen = route;
      return true;
    });
    final onMap = viewState.openMaps[screen];
    if (onMap != null) {
      onMap(focus);
    } else if (screen != null && screen == viewState.chatsTab) {
      navigator.pushReplacement(buildQuickSwitchRoute(MapScreen(focus: focus)));
    } else {
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => MapScreen(focus: focus, overScreen: true),
        ),
      );
    }
  }

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  // MapLibre zoom from which node labels show.
  static const double _labelMinZoom = 13.0;

  /// MapLibre zoom for a point the map is asked to show.
  static const double _focusZoom = 14.0;

  final _mapController = OfflineMapController();
  final MapMarkerService _markerService = MapMarkerService();
  final Set<String> _hiddenMarkerIds = {};
  Set<String> _removedMarkerIds = {};

  /// The node markers' size step ([_tierAt]) at the camera's zoom; null
  /// until the map reports it.
  int? _markerTier;

  /// Zoomed in enough for the followed Trex's photos; null until the
  /// camera first moves.
  bool? _trexPhotos;

  /// The map's whole zoom level, so the followed Trex's arrows thin as it
  /// zooms out.
  int? _trexZoom;

  /// The Trex whose sheet is open, and that sheet.
  String? _openedTrex;
  Object? _trexSheet;

  /// Who was messaged lately, either way ([_messagedWithin]).
  Set<String> _messaged = const {};

  /// The path trace being put together, while its sheet is open.
  PathTraceSession? _trace;

  /// The trace sent from the sheet, while it shows how that went.
  PathTraceRun? _traceRun;

  /// The repeater a trace shown from Pathfinder went to, by its whole key.
  String? _traceChosenKey;

  /// The map's zoom, for which of an answered trace's levels fit.
  double _traceZoom = 0;
  final _traceKey = GlobalKey<PathTraceSheetState>();
  bool get _isBuildingPathTrace => _trace != null;
  bool _hasInitializedMap = false;
  bool _removedMarkersLoaded = false;
  List<GuessedLocation> _cachedGuessedLocations = [];
  String _guessedLocationsCacheKey = '';
  Timer? _saveCamera;
  StreamSubscription<Object?>? _channelLatest;

  /// The trip member whose trail shows, by key prefix: the last one tapped,
  /// until another is.
  String? _trailOf;

  /// Whom the map keeps in the middle as new positions come in, until it
  /// is dragged: you after My location, or a trip member by key prefix
  /// after a tap on them (or the one the map was asked to show).
  bool _followMe = false;
  String? _followOf;

  /// Where the map last went for [_followMe] or [_followOf].
  LatLng? _followedAt;

  /// The trip member whose card is open, and how much of the map it covers.
  String? _cardOf;
  double _cardCovered = 0;

  /// Where the map opens: what it was asked to show, or where picking
  /// starts.
  late final LatLng? _openedOn = switch (widget.focus) {
    MapFocusPoint(:final position) ||
    MapFocusRoute(:final position) => position,
    MapFocusMember(:final place) || MapFocusNode(:final place) => place,
    MapFocusPickTrace(:final place) => place,
    MapFocusTrace() || MapFocusTrex() => null,
    null => widget.pickAround,
  };

  /// The point the map was asked to show, pinned until another is; or
  /// where picking starts.
  late MapFocusPoint? _pin = switch ((widget.focus, widget.pickAround)) {
    (final focus?, _) => _pinOf(focus),
    (null, final around?) => MapFocusPoint(around),
    (null, null) => null,
  };

  /// The node Show on map went to, by its whole key: drawn whatever the
  /// layers and filters say, until the map is asked to show something else
  /// (owner, 2026-12-04: the repeater wasn't there with Repeaters off).
  late String? _foundKey = switch (widget.focus) {
    MapFocusNode(:final key) => key,
    _ => null,
  };

  /// This map's route, in [UiViewStateService.openMaps] while it is open.
  ModalRoute<Object?>? _pageRoute;

  /// The route this map last kept in [UiViewStateService.mapRoute], or took
  /// from it. Another there since was kept by a map over a chat.
  MapRoute<trax.RouteResult>? _keptRoute;

  /// The Map tab opened on a route started over a chat: shown whole.
  bool _routeUnseen = false;

  /// The main map without the title bar and the tabs, and on a phone without
  /// its status and navigation bars. Never saved: the app starts without it.
  bool _fullScreen = false;

  /// In full screen the map's buttons fade after a few seconds untouched.
  bool _controlsFaded = false;
  Timer? _fadeTimer;

  // Offline routing: where to and from (null: your position), and the route
  // found.
  ({String name, LatLng point})? _routeTo;
  LatLng? _routeFrom;
  trax.RouteResult? _route;

  /// Where the route was found from, and when: a route from your position
  /// stays from there as you move.
  LatLng? _routeFoundFrom;
  DateTime? _routeFoundAt;
  bool _routing = false;
  String? _routeError;
  int _routeGeneration = 0;
  final _sheetKey = GlobalKey<RouteSheetState>();

  /// The trip on the water: charts show it in the route's place, and the
  /// other maps the route on land. Each keeps its own, and switching maps
  /// swaps them (owner, 2026-11-24).
  final _water = _WaterRoute();
  final _waterSheetKey = GlobalKey<RouteSheetState>();

  /// Whether the map last built showed charts, and the land map shown
  /// last: a route on land from the charts goes there.
  bool? _builtOnWater;
  MapType _landMapType = MapType.osm;

  // Line of sight or radio reach: one question at a time, in a sheet that
  // takes the route sheet's place while it is open. The worker isolate
  // stays for the next question.
  LineOfSightSession? _los;
  LosWorker? _losWorker;
  final _losKey = GlobalKey<LineOfSightSheetState>();

  /// How much of the map's bottom the line of sight sheet covers: the
  /// map's credits stay above it.
  final _losCovered = ValueNotifier<double>(0);

  /// The ends (or reach) the map last moved to show.
  Object? _losShown;

  /// The reach's shade, drawn once per sweep.
  (Object?, List<MapOverlay>) _losShade = (null, const []);

  /// What the map last drew of line of sight: the map is rebuilt only
  /// when it changes, not for every step of a sweep's progress.
  Object? _losDrawn;

  /// The map's area on screen, to see how much of it a sheet covers.
  final _mapKey = GlobalKey();

  /// The point a place or position sheet is about, pinned while it's open
  /// unless something on the map is already there ([_sheetPin] false).
  LatLng? _sheetPoint;
  bool _sheetPin = true;

  // Points of interest in view, and whether the region in view has them
  // (the map then drops its own icons for the same kinds).
  List<MapPlace> _places = const [];
  Set<MapPlace> _namedPlaces = const {};
  bool _placesHere = false;
  Timer? _placesTimer;
  int _placesGeneration = 0;
  late final MeshCoreConnector _connector;
  late final UiViewStateService _viewState;

  /// Back on the main map in the same run: it opens where it was left.
  late final bool _keepView;

  /// Your GPS position, when the map went there as it opened.
  LatLng? _openedOnGps;

  /// The Map tab: it keeps its view and its route for the next visit, and
  /// goes to your GPS position once a run.
  bool get _isMapTab => !_overScreen;

  /// Over another screen, which Back returns to: a back button, and no
  /// quick-switch bar.
  bool get _overScreen => widget.overScreen || widget.pickPosition;

  /// Full screen on any map but one picking a position: a map opened from a
  /// chat had none (owner, 2026-11-16, after Navigate).
  bool get _canFullScreen => !widget.pickPosition;

  /// Charts show the trip on the water, the other maps the route on land.
  bool get _onWater =>
      MapType.parse(context.read<AppSettingsService>().settings.mapType) ==
      MapType.charts;

  /// Where the route shown goes, on land or on the water.
  ({String name, LatLng point})? get _shownTo =>
      _onWater ? _water.to : _routeTo;
  bool get _shownFound => _onWater ? _water.trip != null : _route != null;
  bool get _shownFinding => _onWater ? _water.finding : _routing;
  GlobalKey<RouteSheetState> get _shownSheetKey =>
      _onWater ? _waterSheetKey : _sheetKey;
  Future<void> _findShown(LatLng? selfPosition) =>
      _onWater ? _findWaterRoute(selfPosition) : _findRoute(selfPosition);
  void _fitShown() => _onWater ? _fitWaterRoute() : _fitRoute();
  void _clearShown() => _onWater ? _clearWaterRoute() : _clearRoute();

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    _trexStore = context.read<TrexStore?>();
    _loadRemovedMarkers();
    _viewState = context.read<UiViewStateService>();
    // The Map tab goes to what it was asked to show, not to your GPS
    // position or where it was left.
    if (widget.focus != null && _isMapTab) _viewState.mapWentToGps = true;
    _keepView =
        widget.focus == null &&
        _isMapTab &&
        _viewState.mapShownThisRun &&
        _viewState.mapCamera != null;
    // A map over a chat starts with just what it was opened for.
    final kept = _keptRoute = _isMapTab ? _viewState.mapRoute : null;
    if (kept != null) {
      _routeUnseen = !_viewState.mapRouteSeen;
      _viewState.mapRouteSeen = true;
      _routeTo = (name: kept.name, point: kept.to.toLatLong2());
      _routeFrom = kept.from?.toLatLong2();
      _route = kept.result;
      _routeFoundFrom = kept.foundFrom?.toLatLong2();
      _routeFoundAt = kept.foundAt;
    }
    final keptWater = _water.kept = _isMapTab ? _viewState.mapWaterRoute : null;
    if (keptWater != null) {
      _water.unseen = !_viewState.mapWaterRouteSeen;
      _viewState.mapWaterRouteSeen = true;
      _water.take(keptWater);
    }
    final connector = _connector = context.read<MeshCoreConnector>();
    // A new channel message may carry a pin.
    _channelLatest = connector.watchChannelLatest().listen((_) {
      if (mounted) unawaited(_refreshChannelMarkers(connector));
    });
    // A radio with GPS moves with its owner: "You" follows it every 10 s.
    connector.addSelfPositionViewer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) connector.getChannels();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.pickPosition) return;
    // What you tap on this map shows on it (MapScreen.show).
    if (_pageRoute == null) {
      final route = _pageRoute = ModalRoute.of(context);
      if (route != null) _viewState.openMaps[route] = _show;
    }
    // Back on the Map tab: a route started on a map over a chat since.
    if (_isMapTab &&
        (ModalRoute.isCurrentOf(context) ?? false) &&
        !identical(_viewState.mapRoute, _keptRoute)) {
      _takeKeptRoute();
    }
    if (_isMapTab &&
        (ModalRoute.isCurrentOf(context) ?? false) &&
        !identical(_viewState.mapWaterRoute, _water.kept)) {
      _takeKeptWaterRoute();
    }
  }

  /// Takes the route a map over a chat kept, and shows it whole.
  void _takeKeptRoute() {
    final kept = _keptRoute = _viewState.mapRoute;
    _viewState.mapRouteSeen = true;
    // A route of this map's still being found is dropped.
    _routeGeneration++;
    _routeTo = kept == null
        ? null
        : (name: kept.name, point: kept.to.toLatLong2());
    _routeFrom = kept?.from?.toLatLong2();
    _route = kept?.result;
    _routeFoundFrom = kept?.foundFrom?.toLatLong2();
    _routeFoundAt = kept?.foundAt;
    _routing = false;
    _routeError = null;
    if (kept == null) return;
    _followMe = false;
    _followOf = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_los != null) _closeLos();
      if (_trace != null) _closeTrace();
      // Charts show the trip on the water: the route waits for a land map.
      if (_onWater) return;
      if (_route != null) return _fitRoute();
      final connector = _connector;
      unawaited(
        _findRoute(
          connector.hasValidLocation(
                connector.selfLatitude,
                connector.selfLongitude,
              )
              ? LatLng(connector.selfLatitude!, connector.selfLongitude!)
              : null,
        ),
      );
    });
  }

  /// Takes the trip on the water a map over a chat kept, as
  /// [_takeKeptRoute] takes a route; it waits for the charts.
  void _takeKeptWaterRoute() {
    final kept = _water.kept = _viewState.mapWaterRoute;
    _viewState.mapWaterRouteSeen = true;
    _water.take(kept);
    if (kept == null) return;
    _followMe = false;
    _followOf = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_los != null) _closeLos();
      if (_trace != null) _closeTrace();
      if (!_onWater) return;
      if (_water.trip != null) return _fitWaterRoute();
      unawaited(_findWaterRoute(_selfPosition(_connector)));
    });
  }

  /// The pin [focus] puts on the map: its point, or the route's end.
  static MapFocusPoint? _pinOf(MapFocus focus) => switch (focus) {
    final MapFocusPoint point => point,
    MapFocusRoute(:final position, :final label) => MapFocusPoint(
      position,
      label: label,
    ),
    MapFocusMember() ||
    MapFocusTrace() ||
    MapFocusPickTrace() ||
    MapFocusNode() ||
    MapFocusTrex() => null,
  };

  /// Shows [focus] as this map shows such things itself: the point pinned,
  /// the route to it as Route here finds it, or the member's card as their
  /// pin opens it. Line of sight closes, and the map follows no one else.
  void _show(MapFocus focus) {
    if (_isMapTab) _viewState.mapWentToGps = true;
    if (_los != null) _closeLos();
    if (_trace != null) _closeTrace();
    if (focus case MapFocusTrace(:final answer, :final chosenKey)) {
      // The pin and what the map follows stay as they are.
      _startPath();
      _traceChosenKey = chosenKey?.toLowerCase();
      final way = answer.way;
      _traceWays = [way, way, way];
      setState(() => _traceRun = PathTraceRun.answered(answer));
      _fitTrace();
      return;
    }
    if (focus case MapFocusPickTrace(:final place)) {
      _startPath();
      _trace!.chooseOwnWay();
      if (place != null) unawaited(_moveTo(place, _focusZoom));
      return;
    }
    setState(() {
      _pin = _pinOf(focus);
      _foundKey = focus is MapFocusNode ? focus.key : null;
      _followMe = false;
      _followOf = null;
    });
    switch (focus) {
      case MapFocusPoint(:final position):
        unawaited(_moveTo(position, _focusZoom));
      case MapFocusRoute(:final position, :final label):
        // From your position, not a start picked for the route before.
        if (_onWater) {
          _water.from = null;
        } else {
          _routeFrom = null;
        }
        _mapController.move(position.toOvm(), zoom: _focusZoom);
        final connector = _connector;
        _routeHere(
          label ??
              positionLines(
                position.latitude,
                position.longitude,
                coordFormatOf(context.read<AppSettingsService>().settings),
              ).first,
          position,
          connector.hasValidLocation(
                connector.selfLatitude,
                connector.selfLongitude,
              )
              ? LatLng(connector.selfLatitude!, connector.selfLongitude!)
              : null,
        );
      case MapFocusMember(:final prefix, :final place):
        final member = _members(
          context.read<TripPositions?>(),
          context.read<TripService?>(),
          context.read<TraxService?>()?.isOn ?? false,
          _connector,
        ).where((m) => m.prefix == prefix).firstOrNull;
        if (member != null &&
            _person(context, member.contact, member.report).place != null) {
          unawaited(_showMemberCard(member, zoom: _focusZoom));
          return;
        }
        // Not one of the map's group: their trail, followed.
        setState(() {
          _trailOf = prefix;
          _followOf = prefix;
          _followedAt = place;
        });
        unawaited(_moveTo(place, _focusZoom));
      case MapFocusNode(:final key, :final place):
        final moved = _moveTo(place, _focusZoom);
        final node = _connector.allContacts
            .where((c) => c.publicKeyHex == key)
            .firstOrNull;
        // In the middle of the map left above its sheet, not where the sheet
        // comes up (owner, 2026-12-04).
        if (node != null) _showNodeInfo(context, node, centerAfter: moved);
      case MapFocusTrex(:final id, :final waypoint):
        if (_trexStore?.byId(id) case final t?) {
          _openTrex(
            t,
            waypoint: waypoint == null
                ? null
                : (lat: waypoint.latitude, lon: waypoint.longitude),
          );
        }
      case MapFocusTrace() || MapFocusPickTrace():
        break; // shown above
    }
  }

  @override
  void dispose() {
    _viewState.openMaps.remove(_pageRoute);
    if (_saveCamera?.isActive ?? false) {
      _saveCamera!.cancel();
      _viewState.setMapCamera(_viewState.mapCamera!);
    }
    _placesTimer?.cancel();
    _expiryTimer?.cancel();
    _connector.removeSelfPositionViewer();
    unawaited(_channelLatest?.cancel());
    _mapController.dispose();
    HardwareKeyboard.instance.removeHandler(_onKey);
    _fadeTimer?.cancel();
    if (_fullScreen && _phone) unawaited(_showSystemBars());
    _los?.dispose();
    _losWorker?.dispose();
    _trace?.dispose();
    _traceRun?.dispose();
    _losCovered.dispose();
    super.dispose();
  }

  static bool get _phone =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// The phone's status and navigation bars as they are by default.
  static Future<void> _showSystemBars() => SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: SystemUiOverlay.values,
  );

  /// Full screen on or off. On the way in, a hint says how to get out: the
  /// same button, or Back on Android and Esc on a computer.
  void _setFullScreen(bool on) {
    if (on == _fullScreen) return;
    _fadeTimer?.cancel();
    setState(() {
      _fullScreen = on;
      _controlsFaded = false;
    });
    _wakeControls();
    if (_phone) {
      unawaited(
        on
            ? SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky)
            : _showSystemBars(),
      );
    }
    if (!on) return;
    final l10n = context.l10n;
    showDismissibleSnackBar(
      context,
      duration: const Duration(seconds: 3),
      content: Text(switch (defaultTargetPlatform) {
        TargetPlatform.android => l10n.map_fullScreenHintBack,
        TargetPlatform.iOS => l10n.map_fullScreenHintTap,
        _ => l10n.map_fullScreenHintKey,
      }),
    );
  }

  void _touched() {
    if (_isMapTab) _viewState.mapWentToGps = true;
    _wakeControls();
  }

  /// In full screen, any touch on the map or its buttons (or a mouse moving
  /// over them) brings the buttons back, and they fade again a few seconds
  /// later. The full-screen button itself never fades: it's the way out.
  void _wakeControls() {
    if (!_fullScreen) return;
    _fadeTimer?.cancel();
    _fadeTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && _fullScreen) setState(() => _controlsFaded = true);
    });
    if (_controlsFaded) setState(() => _controlsFaded = false);
  }

  /// Esc leaves full screen; F11 turns it on and off on Windows and Linux,
  /// as it does in their browsers. Only while the map itself is in front.
  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent || !_canFullScreen) return false;
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return false;
    if (event.logicalKey == LogicalKeyboardKey.escape && _fullScreen) {
      _setFullScreen(false);
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.f11 &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux)) {
      _setFullScreen(!_fullScreen);
      return true;
    }
    return false;
  }

  /// My location: the radio's GPS position, kept in the middle as it moves
  /// until the map is dragged. With the GPS off, offers to turn it on, since
  /// a first fix can take minutes.
  Future<void> _myLocation(
    MeshCoreConnector connector,
    LatLng? selfPosition,
  ) async {
    final l10n = context.l10n;
    if (!connector.gpsOn) {
      final turnOn = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.gps_turnOnTitle),
          content: Text(l10n.gps_turnOnBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.gps_notNow),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.gps_turnOn),
            ),
          ],
        ),
      );
      if (turnOn == true) await connector.setGps(true);
      return;
    }
    if (selfPosition == null) {
      showDismissibleSnackBar(context, content: Text(l10n.gps_noPosition));
      return;
    }
    MapControls.centerOn(_mapController, selfPosition.toOvm());
    setState(() {
      _followMe = true;
      _followOf = null;
      _followedAt = selfPosition;
    });
  }

  /// Where the trip member [prefix] is, as their card says: from their
  /// TRAX report, or a contact's answer or advert before one comes.
  LatLng? _memberPlace(
    TripPositions? trip,
    MeshCoreConnector connector,
    String prefix,
  ) {
    final report = trip?.all.where((p) => p.prefix == prefix).firstOrNull;
    final contact = report != null
        ? connector.contactByKeyPrefix4(report.prefixBytes)
        : connector.allContacts
              .where((c) => c.publicKeyHex.startsWith(prefix))
              .firstOrNull;
    if (report == null && contact == null) return null;
    return _person(context, contact, report).place;
  }

  /// Puts [at] in the middle of the map, or of what the open card of the
  /// member followed leaves, at the zoom the map has.
  void _followTo(LatLng at) {
    final zoom = _mapController.camera?.zoom;
    if (zoom == null) return;
    _mapController.fitPoints(
      [at.toOvm()],
      padding: EdgeInsets.only(bottom: _cardOf == null ? 0 : _cardCovered),
      maxZoom: zoom,
    );
  }

  /// A drag of the map ends following; a zoom doesn't.
  void _stopFollowing() {
    if (!_followMe && _followOf == null) return;
    setState(() {
      _followMe = false;
      _followOf = null;
    });
  }

  void _onCameraChanged(MapCamera camera) {
    final tier = _tierAt(camera.zoom);
    if (tier != _markerTier) setState(() => _markerTier = tier);
    final photos = camera.zoom >= trexPhotoMinZoom;
    final trexZoom = camera.zoom.round();
    if (photos != _trexPhotos || trexZoom != _trexZoom) {
      setState(() {
        _trexPhotos = photos;
        _trexZoom = trexZoom;
      });
    }
    // An answered trace's levels show where they fit, so they follow the
    // zoom (in quarter steps).
    final zoom = (camera.zoom * 4).round() / 4;
    if (zoom != _traceZoom) {
      _traceZoom = zoom;
      if (_traceRun?.answer != null) setState(() {});
    }
    _saveCamera?.cancel();
    // Only the Map tab's view is kept, at once for the next map of the run
    // (a quick switch back starts it before this one is gone), and on the
    // device after a pause. A map over another screen leaves it as it was.
    if (_isMapTab) {
      _viewState.setMapCamera(camera, save: false);
      _saveCamera = Timer(
        const Duration(seconds: 1),
        () => _viewState.setMapCamera(camera),
      );
    }
    _placesTimer?.cancel();
    _placesTimer = Timer(
      const Duration(milliseconds: 300),
      () => _loadPlaces(camera),
    );
  }

  Future<void> _loadPlaces(MapCamera camera) async {
    final poi = context.read<PoiService?>();
    final bounds = _mapController.visibleBounds;
    final generation = ++_placesGeneration;
    if (poi == null || bounds == null || camera.zoom < 12) {
      if (_places.isNotEmpty) setState(() => _places = const []);
      return;
    }
    final region = context
        .read<MapPacksService>()
        .regions
        ?.regionAt(camera.center)
        ?.path;
    final here = region != null && poi.isInstalled(region, PoiDownload.points);
    final found = await placesIn(poi.regions, bounds);
    if (!mounted || generation != _placesGeneration) return;
    setState(() {
      _places = placesToShow(found, camera);
      _namedPlaces = placesToName(_places, camera);
      _placesHere = here;
    });
  }

  Future<void> _loadRemovedMarkers() async {
    final ids = await _markerService.loadRemovedIds();
    if (!mounted) return;
    setState(() {
      _removedMarkerIds = ids;
      _removedMarkersLoaded = true;
    });
  }

  double _standardDeviation(List<double> values) {
    if (values.length <= 1) {
      return 0.0;
    }

    final mean = values.reduce((a, b) => a + b) / values.length;

    double sumSquaredDiff = 0.0;
    for (final value in values) {
      final diff = value - mean;
      sumSquaredDiff += diff * diff;
    }

    // Sample standard deviation (n-1) — most appropriate here
    final variance = sumSquaredDiff / (values.length - 1);

    return sqrt(variance);
  }

  // Calculate zoom level based on the spread of points (std deviation in degrees)
  double _zoomFromStdDev(double latStdDev, double lonStdDev) {
    final maxSpread = max(latStdDev, lonStdDev);
    if (maxSpread <= 0) return 13.0;
    // Approximate: each zoom level halves the visible area
    // ~0.01 degrees spread -> zoom 13, ~0.1 -> zoom 10, ~1.0 -> zoom 7
    final zoom = 10.0 - log(maxSpread * 10 + 1) / ln10 * 3;
    return zoom.clamp(4.0, 15.0);
  }

  @override
  Widget build(BuildContext context) {
    final radioAsks = context.watch<RadioAskService?>();
    final tripPositions = context.watch<TripPositions?>();
    final beacon = context.watch<TraxBeaconService?>();
    final traxOn = context.watch<TraxService?>()?.isOn ?? false;
    final tripService = context.watch<TripService?>();
    return Consumer2<MeshCoreConnector, AppSettingsService>(
      builder: (context, connector, settingsService, child) {
        final settings = settingsService.settings;
        final allContacts = connector.allContacts;

        final contacts = settings.mapShowDiscoveryContacts
            ? allContacts
            : allContacts.where((c) => c.isActive).toList();

        final pin = _pin;
        _refreshDirectMarkersIfChanged(connector);
        final pinsNow = MapScreen.clock();
        // An SOS shows whatever the marker filter says, until removed; a
        // place for as long as [_pinShown] says.
        final sharedMarkers = _channelMarkers
            .where(
              (marker) =>
                  (settings.mapShowMarkers || marker.isSos) &&
                  _pinShown(marker, settings, pinsNow) &&
                  !_hiddenMarkerIds.contains(marker.id) &&
                  !_removedMarkerIds.contains(marker.id),
            )
            .toList();

        // Filter by time
        final now = DateTime.now();
        final filteredByTime = settings.mapTimeFilterHours == 0
            ? contacts
            : contacts
                  .where((c) => _withinLastSeen(settings, c.lastSeen, now))
                  .toList();

        // Filter by key prefix
        final keyPrefix = settings.mapKeyPrefix.trim();
        final filteredByKeyPrefix =
            (settings.mapKeyPrefixEnabled && keyPrefix.isNotEmpty)
            ? filteredByTime.where((c) {
                return c.publicKeyHex.toLowerCase().startsWith(
                  keyPrefix.toLowerCase(),
                );
              }).toList()
            : filteredByTime;

        // Filter by location
        final contactsWithLocation = filteredByKeyPrefix.where((c) {
          return c.hasLocation;
        }).toList();

        // All contacts with a known location — used as anchors regardless of
        // time/key-prefix filters so that repeaters are always available.
        final allContactsWithLocation = allContacts
            .where((c) => c.hasLocation)
            .toList();

        // Compute guessed locations with caching
        final maxRangeKm = GuessedLocationHelper.estimateRangeKm(
          freqKHz: connector.currentFreqHz,
          bwHz: connector.currentBwHz,
          sf: connector.currentSf,
          txPowerDbm: connector.currentTxPower,
        );
        final guessStaleBefore = now.subtract(GuessedLocationHelper.staleAfter);
        final cacheKey =
            '${GuessedLocationHelper.cacheKey(targets: filteredByKeyPrefix, located: allContactsWithLocation, maxRangeKm: maxRangeKm, staleBefore: guessStaleBefore, routeWrittenByApp: connector.wroteContactPath)}|${settings.mapShowGuessedLocations}';
        if (cacheKey != _guessedLocationsCacheKey) {
          _guessedLocationsCacheKey = cacheKey;
          _cachedGuessedLocations = settings.mapShowGuessedLocations
              ? GuessedLocationHelper.compute(
                  targets: filteredByKeyPrefix,
                  located: allContactsWithLocation,
                  maxRangeKm: maxRangeKm,
                  staleBefore: guessStaleBefore,
                  routeWrittenByApp: connector.wroteContactPath,
                )
              : [];
        }
        final guessedLocations = _drawnGuesses(
          GuessedLocationHelper.withCurrentContacts(
            _cachedGuessedLocations,
            filteredByKeyPrefix,
          ),
          settings,
          connector.pathHashByteWidth,
        );

        // A TRAX group member has one pin, theirs: no node, answer or guess.
        final members = _members(tripPositions, tripService, traxOn, connector);
        final memberKeys = {for (final m in members) ?m.contact?.publicKeyHex};
        final nodesWithLocation = [
          for (final c in contactsWithLocation)
            if (!memberKeys.contains(c.publicKeyHex)) c,
        ];
        final found = _foundKey == null || memberKeys.contains(_foundKey)
            ? null
            : allContactsWithLocation
                  .where((c) => c.publicKeyHex == _foundKey)
                  .firstOrNull;
        // Shown one size up: who was messaged lately and the repeaters
        // heard directly.
        final known = {
          ..._messaged,
          for (final r in connector.directRepeaters)
            if (r.publicKey case final key? when !r.isStale()) pubKeyToHex(key),
        };

        // Calculate center and zoom of all nodes (flutter_map zooms; the map
        // takes MapLibre zooms, one lower).
        LatLng center = const LatLng(0, 0);
        double initialZoom = 10.0;
        final hasRealPositions =
            contactsWithLocation.isNotEmpty || sharedMarkers.isNotEmpty;
        final hasMapContent =
            hasRealPositions ||
            guessedLocations.isNotEmpty ||
            _openedOn != null;
        if (hasRealPositions || guessedLocations.isNotEmpty) {
          final allPoints = [
            ...contactsWithLocation.map(
              (c) => LatLng(c.latitude!, c.longitude!),
            ),
            ...sharedMarkers.map((m) => m.position),
            // A guess can be tens of km out: it frames the map only when
            // nothing else can.
            if (!hasRealPositions) ...guessedLocations.map((g) => g.position),
          ];
          if (allPoints.length >= 3) {
            final latValues = allPoints.map((p) => p.latitude).toList();
            final lonValues = allPoints.map((p) => p.longitude).toList();

            final meanLat =
                latValues.reduce((a, b) => a + b) / latValues.length;
            final meanLon =
                lonValues.reduce((a, b) => a + b) / lonValues.length;
            final latStdDev = _standardDeviation(latValues);
            final lonStdDev = _standardDeviation(lonValues);

            final filteredPoints = allPoints
                .where(
                  (p) =>
                      (p.latitude - meanLat).abs() <= latStdDev * 2 &&
                      (p.longitude - meanLon).abs() <= lonStdDev * 2,
                )
                .toList();

            if (filteredPoints.isNotEmpty) {
              final filteredLatValues = filteredPoints
                  .map((p) => p.latitude)
                  .toList();
              final filteredLonValues = filteredPoints
                  .map((p) => p.longitude)
                  .toList();
              final avgLat = filteredLatValues.reduce((a, b) => a + b);
              final avgLon = filteredLonValues.reduce((a, b) => a + b);
              center = LatLng(
                avgLat / filteredPoints.length,
                avgLon / filteredPoints.length,
              );
              // Use std deviation of filtered points for zoom
              final filteredLatStdDev = _standardDeviation(filteredLatValues);
              final filteredLonStdDev = _standardDeviation(filteredLonValues);
              initialZoom = _zoomFromStdDev(
                filteredLatStdDev,
                filteredLonStdDev,
              );
            } else {
              center = LatLng(meanLat, meanLon);
              initialZoom = _zoomFromStdDev(latStdDev, lonStdDev);
            }
          } else {
            double avgLat = 0.0;
            double avgLon = 0.0;
            for (final point in allPoints) {
              avgLat += point.latitude;
              avgLon += point.longitude;
            }
            center = LatLng(
              avgLat / allPoints.length,
              avgLon / allPoints.length,
            );
            initialZoom = 12.0;
          }
        }
        var zoom = MapCamera.fromFlutterMapZoom(initialZoom);
        if (_openedOn case final opened?) {
          center = opened;
          zoom = _focusZoom;
        }

        // A radio with no position reports 0, 0.
        final selfPosition =
            connector.hasValidLocation(
              connector.selfLatitude,
              connector.selfLongitude,
            )
            ? LatLng(connector.selfLatitude!, connector.selfLongitude!)
            : null;

        // Switching between the charts and the other maps swaps the route
        // shown: one not found yet is found now.
        final mapType = MapType.parse(settings.mapType) ?? MapType.osm;
        final onWater = mapType == MapType.charts;
        if (!onWater) _landMapType = mapType;
        if (_builtOnWater != null && _builtOnWater != onWater) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _shownTo != null && !_shownFound && !_shownFinding) {
              unawaited(_findShown(selfPosition));
            }
          });
        }
        _builtOnWater = onWater;

        // Once a run the Map tab goes to your position, as soon as the
        // radio's GPS has one, unless you've touched the map first. A map
        // still loading opens there.
        if (_isMapTab &&
            !_viewState.mapWentToGps &&
            connector.gpsOn &&
            selfPosition != null) {
          _viewState.mapWentToGps = true;
          if (_mapController.isReady) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                MapControls.centerOn(_mapController, selfPosition.toOvm());
              }
            });
          } else {
            _openedOnGps = selfPosition;
          }
        }
        // The map keeps whom it follows in the middle. A sheet about
        // something else holds it; once that closes, the map goes back.
        final held = _los != null || (_sheetPoint != null && _cardOf == null);
        final followAt = _followMe
            ? selfPosition
            : switch (_followOf) {
                final prefix? => _memberPlace(tripPositions, connector, prefix),
                null => null,
              };
        if (followAt != null) {
          if (held) {
            _followedAt = null;
          } else if (followAt != _followedAt) {
            _followedAt = followAt;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _followTo(followAt);
            });
          }
        }
        final lastCamera = _viewState.mapCamera;
        final startCamera = switch (_openedOnGps) {
          // As close as My location goes: where nothing is downloaded, as
          // close as the base map's detail.
          final gps? => MapCamera(
            center: gps.toOvm(),
            zoom:
                context.read<MapPacksService?>()?.downloadedAt(
                      MapType.parse(settings.mapType) ?? MapType.osm,
                      gps.toOvm(),
                    ) ??
                    false
                ? MapControls.locateZoom
                : AppMap.baseMapZoom,
          ),
          null when _keepView => lastCamera!,
          null when hasMapContent || lastCamera == null => MapCamera(
            center: center.toOvm(),
            zoom: zoom,
          ),
          null => lastCamera!,
        };

        // Re center map after removed markers have loaded
        if (!_hasInitializedMap && _removedMarkersLoaded) {
          _hasInitializedMap = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            if (widget.focus case final focus?) {
              // What it was asked to show. A route kept from the last visit
              // stays, found again if it wasn't.
              if (_shownTo != null && !_shownFound && focus is! MapFocusRoute) {
                unawaited(_findShown(selfPosition));
              }
              _show(focus);
            } else if (_shownTo != null) {
              // A route kept from the last visit: the map stays as it was
              // left, and the route is found again if it wasn't. One
              // started over a chat is shown whole.
              if (!_shownFound) {
                unawaited(_findShown(selfPosition));
              } else if (!_keepView ||
                  (onWater ? _water.unseen : _routeUnseen)) {
                _fitShown();
              }
            } else if (_isMapTab && (_keepView || _viewState.mapWentToGps)) {
              // Where it was left, or on your position.
            } else if (hasMapContent) {
              _mapController.move(center.toOvm(), zoom: zoom);
            } else if (lastCamera == null) {
              _showLatestDownloadedMap();
            }
          });
        }

        // A map over another screen (showing something, or a picker) goes
        // back where it came from.
        final allowBack = !connector.isConnected || _overScreen;
        final mapDark = settings.mapTheme == 'dark';
        final trex = context.watch<TrexStore?>();
        final showPlaces =
            settings.mapPlaces && !widget.pickPosition && !_isBuildingPathTrace;

        // A wide screen has the route at the side of the map, not over it.
        final screen = MediaQuery.sizeOf(context);
        final routeAtSide = screen.width >= 600 && screen.width > screen.height;
        final sideSheet =
            routeAtSide && (_los != null || _trace != null || _shownTo != null);
        final groupButton =
            traxOn &&
            _los == null &&
            !_isBuildingPathTrace &&
            !widget.pickPosition;
        // Your speed, heading and altitude while the map keeps you in the
        // middle, gone while the GPS reading may be old (Martin).
        final showSpeed =
            _followMe &&
            connector.gpsOn &&
            !connector.selfPositionMayBeOld &&
            !held;

        return PopScope(
          // Back leaves full screen and line of sight first. On the Map tab
          // it then lowers a raised route sheet, then closes the route; a
          // map over another screen goes straight back there, and its route
          // stays for the Map tab.
          canPop:
              allowBack &&
              !_fullScreen &&
              _los == null &&
              _trace == null &&
              (_shownTo == null || _overScreen),
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            if (_fullScreen) return _setFullScreen(false);
            // Line of sight first: its sheet is the one showing.
            if (_los != null) {
              if (!(_losKey.currentState?.lower() ?? false)) _closeLos();
              return;
            }
            // Then a path trace, as line of sight.
            if (_trace != null) {
              if (!(_traceKey.currentState?.lower() ?? false)) _closeTrace();
              return;
            }
            if (_shownTo == null) return;
            if (!(_shownSheetKey.currentState?.lower() ?? false)) {
              _clearShown();
            }
          },
          child: Scaffold(
            appBar: _fullScreen
                ? null
                : AppBar(
                    // The map needs no name, and the room goes to the map; picking
                    // a position still says what to do.
                    title: AppBarTitle(
                      widget.pickPosition
                          ? context.l10n.map_pickPositionHint
                          : '',
                      subtitle: false,
                    ),
                    centerTitle: true,
                    automaticallyImplyLeading: _overScreen,
                    actions: [
                      if (!widget.pickPosition) ...[
                        const TraxButton(),
                        const MyLocationButton(),
                      ],
                      PopupMenuButton(
                        style: topBarIconStyle,
                        iconSize: topBarIconSize,
                        itemBuilder: (context) => [
                          if (context.read<TraxService?>() case final mode?
                              when !widget.pickPosition &&
                                  connector.isConnected)
                            PopupMenuItem(
                              child: Row(
                                children: [
                                  TraxIcon(
                                    size: 24,
                                    color: mode.isOn
                                        ? const Color(Trax.orange)
                                        : null,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(context.l10n.trax_title),
                                  ),
                                ],
                              ),
                              onTap: () => showTraxSheet(context),
                            ),
                          PopupMenuItem(
                            child: Row(
                              children: [
                                const Icon(trexIcon),
                                const SizedBox(width: 8),
                                Text(context.l10n.trex_title),
                              ],
                            ),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const TrexScreen(),
                              ),
                            ),
                          ),
                          // The map's tools first: the reach from you,
                          // where a tap on the map or a name gives the line
                          // to it, and a path trace, in the menu since
                          // 2026-11-23 (Martin).
                          if (_losOffered || !_isBuildingPathTrace) ...<
                            PopupMenuEntry<Object?>
                          >[
                            if (_losOffered)
                              PopupMenuItem(
                                child: Row(
                                  children: [
                                    const Icon(Icons.visibility_outlined),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(context.l10n.los_lineOfSight),
                                    ),
                                  ],
                                ),
                                onTap: () => _openLos(
                                  LosMode.reach,
                                  from: _me(connector, selfPosition),
                                ),
                              ),
                            if (!_isBuildingPathTrace)
                              PopupMenuItem(
                                child: Row(
                                  children: [
                                    const Icon(Icons.radar),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        context.l10n.contacts_pathTrace,
                                      ),
                                    ),
                                  ],
                                ),
                                onTap: () => _startPath(),
                              ),
                            const PopupMenuDivider(),
                          ],
                          if (!PlatformInfo.isWeb)
                            PopupMenuItem(
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.download_for_offline_outlined,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(context.l10n.offlineMaps_title),
                                ],
                              ),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const OfflineMapsScreen(),
                                ),
                              ),
                            ),
                          PopupMenuItem(
                            child: Row(
                              children: [
                                const Icon(Icons.logout, color: Colors.red),
                                const SizedBox(width: 8),
                                Text(context.l10n.common_disconnect),
                              ],
                            ),
                            onTap: () => _disconnect(context, connector),
                          ),
                          PopupMenuItem(
                            child: Row(
                              children: [
                                const Icon(Icons.settings),
                                const SizedBox(width: 8),
                                Text(context.l10n.settings_title),
                              ],
                            ),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SettingsScreen(),
                              ),
                            ),
                          ),
                          PopupMenuItem(
                            child: Row(
                              children: [
                                const Icon(Icons.help_outline),
                                const SizedBox(width: 8),
                                Flexible(child: Text(context.l10n.iconHelp_title)),
                              ],
                            ),
                            onTap: () => showIconHelp(context),
                          ),
                        ],
                        icon: const Icon(Icons.more_vert),
                      ),
                    ],
                  ),
            // Always a row, so that the map keeps its state when a route
            // moves between the side and the bottom.
            body: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (sideSheet) ...[
                  SizedBox(
                    width: RouteSheet.sideWidth,
                    child: _los != null
                        ? _buildLosSheet(side: true)
                        : _trace != null
                        ? _buildTraceSheet(side: true)
                        : onWater
                        ? _buildWaterSheet(
                            settingsService,
                            selfPosition,
                            side: true,
                          )
                        : _buildRouteSheet(
                            settingsService,
                            selfPosition,
                            side: true,
                          ),
                  ),
                  const VerticalDivider(width: 1),
                ],
                Expanded(
                  child: Stack(
                    key: _mapKey,
                    children: [
                      AppMap(
                        controller: _mapController,
                        initialCamera: startCamera,
                        controlsWidth: MapControls.width,
                        leftControlsWidth: showSpeed
                            ? MapControls.speedWidth
                            : groupButton
                            ? MapControls.width
                            : 0,
                        coveredBottom: _losCovered,
                        onTap: widget.pickPosition
                            ? (position) =>
                                  Navigator.pop(context, position.toLatLong2())
                            : _los != null
                            ? (position) => _los!.tap(
                                LosPlace.point(position.toLatLong2()),
                              )
                            : null,
                        onLongPress: (position) {
                          if (widget.pickPosition) {
                            Navigator.pop(context, position.toLatLong2());
                            return;
                          }
                          _showShareMarkerAtPositionSheet(
                            context: context,
                            connector: connector,
                            position: position.toLatLong2(),
                            selfPosition: selfPosition,
                          );
                        },
                        onCameraChanged: _onCameraChanged,
                        onDrag: _stopFollowing,
                        appPlaces: showPlaces && _placesHere,
                        overlays: [
                          if (showPlaces)
                            for (final p in _places)
                              placeMarker(
                                p,
                                named: _namedPlaces.contains(p),
                                dark: mapDark,
                                onTap: () => _los != null
                                    ? _los!.tap(
                                        LosPlace.point(
                                          LatLng(p.place.lat, p.place.lon),
                                          name: p.place.name.isEmpty
                                              ? null
                                              : p.place.name,
                                        ),
                                      )
                                    : _openPlace(
                                        p,
                                        connector,
                                        selfPosition,
                                        settings.unitSystem,
                                      ),
                              ),
                          ..._trailLines(tripPositions, beacon),
                          if (trex != null)
                            ...trexOverlays(
                              all: trex.all,
                              active: trex.active,
                              opened: _openedTrex == null
                                  ? null
                                  : trex.byId(_openedTrex!),
                              zoom: _trexZoom?.toDouble() ?? startCamera.zoom,
                              showAll: settings.mapTrex,
                              dark: mapDark,
                              onTap: _openTrex,
                              reversed: trex.activeReversed,
                              backTo: _trexBackTo(),
                              onWaypoint: _openTrexWaypoint,
                              photo:
                                  _trexPhotos ??
                                      startCamera.zoom >= trexPhotoMinZoom
                                  ? (p) => TrexPhotoImage(p, width: 40)
                                  : null,
                              onPhoto: _openTrexPhoto,
                            ),
                          ...onWater
                              ? _waterOverlays(darkMap: mapDark)
                              : _routeOverlays(),
                          ..._losOverlays(),
                          ..._traceOverlays(selfPosition),
                          if (pin != null)
                            MapMarker(
                              id: 'highlight',
                              position: pin.position.toOvm(),
                              size: const Size(40, 40),
                              // An SOS looks as its pin from the message
                              // does, which lies on it.
                              anchor: pin.sos
                                  ? Alignment.center
                                  : Alignment.bottomCenter,
                              interactive: pin.sos,
                              onTap: pin.sos
                                  ? () => _showPinSheet(
                                      pin.position,
                                      title:
                                          pin.label ??
                                          context.l10n.structured_sos,
                                      sos: true,
                                    )
                                  : null,
                              label: pin.label,
                              child: pin.sos
                                  ? _nodeDot(
                                      Colors.red,
                                      Icons.warning_rounded,
                                      padding: 6,
                                    )
                                  : Icon(
                                      Icons.location_on_outlined,
                                      color: Colors.red[600],
                                      size: 34,
                                    ),
                            ),
                          ..._overlapMarkers(
                            nodesWithLocation,
                            settings,
                            connector.pathHashByteWidth,
                          ),
                          ..._nodeMarkers([
                            ..._guessedNodes([
                              for (final guess in guessedLocations)
                                if (!memberKeys.contains(
                                  guess.contact.publicKeyHex,
                                ))
                                  guess,
                            ], known),
                            ..._radioAnswerNodes(
                              radioAsks,
                              memberKeys,
                              connector,
                            ),
                            ..._contactNodes(
                              nodesWithLocation,
                              settings,
                              connector.pathHashByteWidth,
                              known,
                              found: found,
                            ),
                            // The group's people above the mesh's nodes.
                            ..._tripNodes(members),
                          ], _markerTier ?? _tierAt(startCamera.zoom)),
                          ...sharedMarkers.map(_buildSharedMarker),
                          // The GPS's position is a blue dot while its reading
                          // changes, then grey and "Last known"; a position
                          // typed into the radio is the "You" pin.
                          if (selfPosition != null && connector.gpsOn)
                            MapMarker(
                              id: 'self',
                              position: selfPosition.toOvm(),
                              size: const Size(24, 24),
                              interactive: false,
                              label: !connector.selfPositionMayBeOld
                                  ? null
                                  : switch (connector.selfGpsChangedAt) {
                                      final at? => context.l10n.map_lastKnownAt(
                                        DateTimeHelper.time(context, at),
                                      ),
                                      null => context.l10n.map_lastKnown,
                                    },
                              // Its time must show in full.
                              labelMaxWidth: 200,
                              child: _GpsDot(
                                old: connector.selfPositionMayBeOld,
                              ),
                            )
                          else if (selfPosition != null)
                            MapMarker(
                              id: 'self',
                              position: selfPosition.toOvm(),
                              size: const Size(40, 40),
                              interactive: false,
                              label: context.l10n.pathTrace_you,
                              labelMinZoom: _labelMinZoom,
                              child: _nodeDot(
                                Colors.teal,
                                Icons.person_pin_circle,
                              ),
                            ),
                          if (_sheetPoint case final point? when _sheetPin)
                            MapMarker(
                              id: 'sheet-pin',
                              position: point.toOvm(),
                              size: const Size(40, 40),
                              anchor: Alignment.bottomCenter,
                              interactive: false,
                              child: Icon(
                                Icons.location_on,
                                color: Colors.red[600],
                                size: 38,
                              ),
                            ),
                        ],
                      ),
                      // The SD card holding the maps is out, or back; and
                      // how far along the followed Trex the radio is.
                      Positioned(
                        top: 16,
                        left: 16,
                        right: 80,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 8,
                          children: [
                            const MapStorageNotice(floating: true),
                            if (trex?.active case final active?
                                when !widget.pickPosition)
                              TrexProgressBar(
                                onTap: () => _openTrex(active, fit: false),
                              ),
                          ],
                        ),
                      ),
                      if (!_isBuildingPathTrace && _nodesShown(settings))
                        Positioned(
                          top: 16,
                          right: 16,
                          child: _filterButton(settingsService),
                        ),
                      // A touch on the Map tab makes it yours: it no longer
                      // goes to your GPS position by itself. In full screen
                      // it also brings back the faded buttons.
                      if (!widget.pickPosition)
                        Positioned.fill(
                          child: Listener(
                            behavior: HitTestBehavior.translucent,
                            onPointerDown: (_) => _touched(),
                            onPointerSignal: (_) => _touched(),
                            onPointerMove: (_) => _wakeControls(),
                            onPointerHover: (_) => _wakeControls(),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            bottomSheet: routeAtSide
                ? null
                : _los != null
                ? _buildLosSheet(side: false)
                : _trace != null
                ? _buildTraceSheet(side: false)
                : _shownTo == null
                ? null
                : onWater
                ? _buildWaterSheet(settingsService, selfPosition, side: false)
                : _buildRouteSheet(settingsService, selfPosition, side: false),
            bottomNavigationBar: _overScreen || _fullScreen
                ? null
                : QuickSwitchBar(
                    selectedIndex: 1,
                    onDestinationSelected: (index) =>
                        _handleQuickSwitch(index, context),
                  ),
            floatingActionButtonLocation: MapControls.aboveSheet,
            floatingActionButton: MapControls(
              controller: _mapController,
              onMyLocation: connector.hasGps
                  ? () => unawaited(_myLocation(connector, selfPosition))
                  : null,
              gpsOff: !connector.gpsOn,
              following: _followMe,
              onTraxGroup: groupButton
                  ? () => unawaited(_showGroupSheet())
                  : null,
              speedCard: showSpeed
                  ? SpeedCard(
                      connector: connector,
                      units: settings.unitSystem,
                      nautical: onWater,
                      dark: mapDark,
                    )
                  : null,
              mapLeft: sideSheet ? RouteSheet.sideWidth + 1 : 0,
              onSearch: !_isBuildingPathTrace && !widget.pickPosition
                  ? () => _openSearch(
                      connector,
                      selfPosition,
                      settings.unitSystem,
                    )
                  : null,
              onFullScreen: _canFullScreen
                  ? () => _setFullScreen(!_fullScreen)
                  : null,
              fullScreen: _fullScreen,
              faded: _controlsFaded,
              onTouch: _fullScreen ? _wakeControls : null,
              onLayers: () => showMapLayersSheet(
                context,
                places: !widget.pickPosition,
                extra: _nodeLayers,
                legend: !_isBuildingPathTrace,
                legendCounts: () => _legendCounts(
                  contacts,
                  settings,
                  connector.pathHashByteWidth,
                  sharedMarkers.length,
                  guessedLocations.length,
                ),
                onMoreFilters: () =>
                    _showFilterDialog(context, settingsService),
              ),
            ),
          ),
        );
      },
    );
  }

  /// The guesses the map draws: the same node layers as real positions, and
  /// none in the overlaps view.
  List<GuessedLocation> _drawnGuesses(
    List<GuessedLocation> guesses,
    AppSettings settings,
    int stride,
  ) {
    if (settings.mapShowOverlaps) return const [];
    final shown = _filterContactsBySettings(
      [for (final guess in guesses) guess.contact],
      settings,
      stride,
      noLocations: true,
    ).map((c) => c.publicKeyHex).toSet();
    return guesses
        .where((guess) => shown.contains(guess.contact.publicKeyHex))
        .toList();
  }

  List<_Node> _guessedNodes(List<GuessedLocation> guessed, Set<String> known) =>
      [
        for (final guess in guessed)
          (
            id: 'guess:${guess.contact.publicKeyHex}',
            at: guess.position,
            label: guess.contact.name,
            color: _getNodeColor(guess.contact.type)
                .withValues(alpha: guess.highConfidence ? 0.55 : 0.30),
            icon: Icons.not_listed_location,
            shape: _nodeShape(guess.contact.type),
            rank: _rankOf(guess.contact, known),
            facts: () => [
              guess.contact.typeLabel,
              context.l10n.map_guessedLocation,
            ],
            onTap: () => _isBuildingPathTrace
                ? _addToPath(context, guess.contact, position: guess.position)
                : _showNodeInfo(
                    context,
                    guess.contact,
                    guessedPosition: guess.position,
                  ),
            onLongPress: () {
              if (_isBuildingPathTrace) {
                _showNodeInfo(
                  context,
                  guess.contact,
                  guessedPosition: guess.position,
                );
              }
            },
          ),
      ];

  List<Contact> _filterContactsBySettings(
    List<Contact> contacts,
    dynamic settings,
    int stride, {
    bool noLocations = false,
  }) {
    List<Contact> filtered = [];

    // Precompute prefix counts for overlaps if needed to make filtering O(N)
    final prefixCounts = <String, int>{};
    if (settings.mapShowOverlaps) {
      for (final c in contacts) {
        if (c.type == advTypeRepeater || c.type == advTypeRoom) {
          final prefix = c.hashPrefixWithStride(stride);
          prefixCounts[prefix] = (prefixCounts[prefix] ?? 0) + 1;
        }
      }
    }

    bool addContact = false;
    for (final contact in contacts) {
      addContact = false;
      if (!contact.hasLocation && !noLocations) {
        continue;
      }

      // Apply node type filters
      if (contact.type == advTypeRepeater &&
          (settings.mapShowRepeaters ||
              _isBuildingPathTrace ||
              settings.mapShowOverlaps)) {
        addContact = true;
      }
      if (contact.type == advTypeChat &&
          (settings.mapShowChatNodes || _isBuildingPathTrace)) {
        addContact = true;
      }
      if (contact.type != advTypeChat &&
          contact.type != advTypeRepeater &&
          (settings.mapShowOtherNodes ||
              _isBuildingPathTrace ||
              settings.mapShowOverlaps)) {
        addContact = true;
      }

      if (contact.type == advTypeChat && _isBuildingPathTrace) {
        addContact = false;
      }

      if (settings.mapShowOverlaps) {
        bool hasOverlap = false;
        if (contact.type == advTypeRepeater || contact.type == advTypeRoom) {
          final prefix = contact.hashPrefixWithStride(stride);
          hasOverlap = (prefixCounts[prefix] ?? 0) > 1;
        }

        if (!hasOverlap && !_isBuildingPathTrace) {
          addContact = false;
        }
      }

      if (addContact) {
        filtered.add(contact);
      }
    }
    return filtered;
  }

  /// Where people's radios said they were, when asked: apart from their
  /// advert pins, with the time it said so. A TRAX group member's answer is
  /// on their own pin.
  List<_Node> _radioAnswerNodes(
    RadioAskService? asks,
    Set<String> memberKeys,
    MeshCoreConnector connector,
  ) {
    if (asks == null) return const [];
    return [
      for (final ask in asks.located)
        if (ask.latest case final answer?)
          if (answer.position case final p?)
            if (!memberKeys.contains(ask.contact.publicKeyHex))
              (
                id: 'ask:${ask.contact.publicKeyHex}',
                at: LatLng(p.lat, p.lon),
                label: context.l10n.radioAsk_mapLabel(
                  ask.contact.name,
                  DateTimeHelper.timeWithDay(context, answer.receivedAt),
                ),
                color: _getNodeColor(advTypeChat),
                icon: Icons.settings_input_antenna,
                shape: NodeShape.round,
                rank: ask.contact.isFavorite ? _Rank.top : _Rank.known,
                facts: () => [
                  ask.contact.typeLabel,
                  _formatLastSeen(answer.receivedAt),
                ],
                onTap: () => _los != null
                    ? _los!.tap(
                        LosPlace.point(
                          LatLng(p.lat, p.lon),
                          name: ask.contact.name,
                        ),
                      )
                    : _showNodeInfo(
                        context,
                        connector.allContacts.firstWhere(
                          (c) => c.publicKeyHex == ask.contact.publicKeyHex,
                          orElse: () => ask.contact,
                        ),
                      ),
                onLongPress: null,
              ),
    ];
  }

  /// The TRAX group as the map shows it, by the first 4 bytes of their keys:
  /// whoever sent a TRAX location the map shows and, in TRAX mode, the trip
  /// members who are contacts.
  List<_Member> _members(
    TripPositions? trip,
    TripService? group,
    bool traxOn,
    MeshCoreConnector connector,
  ) {
    final out = <String, _Member>{};
    for (final p in trip?.shown ?? const <TripPosition>[]) {
      final contact = connector.contactByKeyPrefix4(p.prefixBytes);
      out[p.prefix] = (
        prefix: p.prefix,
        name: contact?.name ?? p.name ?? p.prefix.toUpperCase(),
        contact: contact,
        report: p,
      );
    }
    if (traxOn) {
      for (final m in group?.members ?? const <TripMember>[]) {
        final contact = m.contact;
        if (contact == null || contact.publicKey.length < 4) continue;
        final prefix = pubKeyToHex(contact.publicKey.sublist(0, 4));
        out.putIfAbsent(
          prefix,
          () => (
            prefix: prefix,
            name: contact.name,
            contact: contact,
            report: null,
          ),
        );
      }
    }
    return out.values.toList();
  }

  /// One pin per TRAX group member, with their name, where they were last
  /// known to be: from their TRAX location, their radio's answer or their
  /// advert, whichever is newest. Grey when that reading may be old. A tap
  /// opens their card, a long-press their node's.
  List<_Node> _tripNodes(List<_Member> members) => [
    for (final m in members)
      if (_person(context, m.contact, m.report) case final p
          when p.place != null)
        (
          id: 'trip:${m.prefix}',
          at: p.place!,
          label: m.name,
          color: p.old ? Colors.grey : const Color(Trax.orange),
          icon: traxIconData(m.report?.icon),
          shape: NodeShape.round,
          rank: _Rank.top,
          facts: () => [context.l10n.trax_group, _formatLastSeen(p.heard)],
          onTap: () => _los != null
              ? _los!.tap(LosPlace.point(p.place!, name: m.name))
              : _showMemberCard(m),
          onLongPress: switch (m.contact) {
            final contact? => () => _showNodeInfo(context, contact),
            null => null,
          },
        ),
  ];

  /// Your own TRAX track behind your dot, 10 miles of it, and the tapped
  /// trip member's trail over it.
  /// The blue dot's place while its reading is live.
  TrailPoint? _liveDot() {
    final c = _connector;
    return c.gpsOn &&
            !c.selfPositionMayBeOld &&
            c.hasValidLocation(c.selfLatitude, c.selfLongitude)
        ? (lat: c.selfLatitude!, lon: c.selfLongitude!)
        : null;
  }

  List<MapLine> _trailLines(TripPositions? trip, TraxBeaconService? beacon) {
    final of = _trailOf;
    List<MapLine> lines(String id, List<List<TrailPoint>> parts, Color color) =>
        [
          for (final (i, part) in parts.indexed)
            if (part.length >= 2)
              MapLine(
                id: 'trail:$id:$i',
                points: [for (final p in part) LatLng(p.lat, p.lon).toOvm()],
                color: color,
                width: 3,
              ),
        ];
    return [
      if (beacon != null && beacon.track.recording)
        ...lines(
          'self',
          beacon.track.lines(dot: _liveDot()),
          Colors.blue[600]!,
        ),
      if (of != null)
        ...lines('of', [
          for (final p in trip?.all ?? const <TripPosition>[])
            if (p.prefix == of) ...p.line,
        ], const Color(Trax.orange)),
    ];
  }

  /// The nodes the layers and filters show, and the one Show on map went to,
  /// [found], whatever they say. In the overlaps view the overlaps are
  /// [_overlapMarkers], so here only [found] if it isn't one.
  List<_Node> _contactNodes(
    List<Contact> contacts,
    AppSettings settings,
    int stride,
    Set<String> known, {
    Contact? found,
  }) {
    final shown = _filterContactsBySettings(contacts, settings, stride);
    return [
      for (final contact in [
        if (!settings.mapShowOverlaps || _isBuildingPathTrace) ...shown,
        if (found != null &&
            !shown.any((c) => c.publicKeyHex == found.publicKeyHex))
          found,
      ])
        (
          id: 'node:${contact.publicKeyHex}',
          at: LatLng(contact.latitude!, contact.longitude!),
          label: contact.name,
          color: _getNodeColor(contact.type),
          icon: _getNodeIcon(contact.type),
          shape: _nodeShape(contact.type),
          rank: _rankOf(contact, known),
          facts: () => [contact.typeLabel, _formatLastSeen(contact.lastSeen)],
          onTap: () => _isBuildingPathTrace
              ? _addToPath(context, contact)
              : _los != null
              ? _los!.tap(_contactPlace(contact))
              : _showNodeInfo(context, contact),
          onLongPress: () {
            if (_isBuildingPathTrace) _showNodeInfo(context, contact);
          },
        ),
    ];
  }

  /// The nodes whose hash starts the same as another's, in red with the
  /// hash in their names, full size at every zoom.
  List<MapMarker> _overlapMarkers(
    List<Contact> contacts,
    AppSettings settings,
    int stride,
  ) {
    if (!settings.mapShowOverlaps || _isBuildingPathTrace) return const [];
    return [
      for (final contact in _filterContactsBySettings(
        contacts,
        settings,
        stride,
      ))
        MapMarker(
          id: 'node:${contact.publicKeyHex}',
          position: LatLng(contact.latitude!, contact.longitude!).toOvm(),
          size: const Size(35, 35),
          label: '${contact.hashPrefixWithStride(stride)}:${contact.name}',
          labelMinZoom: _labelMinZoom,
          onTap: () => _los != null
              ? _los!.tap(_contactPlace(contact))
              : _showNodeInfo(context, contact),
          onLongPress: () {},
          child: _nodeDot(Colors.red, _getNodeIcon(contact.type)),
        ),
    ];
  }

  /// Node markers' sizes, by [_tierAt]: a dot, a small badge, a full one.
  static const _markerSizes = [NodeMarker.dotSize, 22.0, 35.0];

  /// How long a message makes its sender or receiver [_Rank.known].
  static const _messagedWithin = Duration(days: 7);

  /// The node markers' size step at a zoom (see [_markerSizes]).
  static int _tierAt(double zoom) => zoom < 9
      ? 0
      : zoom < 12
      ? 1
      : 2;

  /// A finger's width at least, whatever the size drawn.
  static double _hitSize(int tier) => max(_markerSizes[tier] + 4, 28);

  _Rank _rankOf(Contact contact, Set<String> known) => contact.isFavorite
      ? _Rank.top
      : known.contains(contact.publicKeyHex)
      ? _Rank.known
      : _Rank.other;

  static NodeShape _nodeShape(int type) => switch (type) {
    advTypeRepeater => NodeShape.square,
    advTypeRoom => NodeShape.diamond,
    advTypeSensor => NodeShape.triangle,
    _ => NodeShape.round,
  };

  /// The nodes as markers, sized by the zoom and by how much each matters:
  /// the TRAX group and favourites in full with their names, the
  /// [_Rank.known] one size up. The bigger and the more important are drawn
  /// over the rest.
  List<MapMarker> _nodeMarkers(List<_Node> nodes, int tier) {
    final drawn = [
      for (final (i, n) in nodes.indexed)
        (
          node: n,
          tier: switch (n.rank) {
            _Rank.top => 2,
            _Rank.known => min(tier + 1, 2),
            _Rank.other => tier,
          },
          i: i,
        ),
    ];
    drawn.sort(
      (a, b) => a.tier != b.tier
          ? a.tier - b.tier
          : a.node.rank != b.node.rank
          ? a.node.rank.index - b.node.rank.index
          : a.i - b.i,
    );
    final hits = [
      for (final d in drawn) (node: d.node, size: _hitSize(d.tier)),
    ];
    return [
      for (final d in drawn)
        MapMarker(
          id: d.node.id,
          position: d.node.at.toOvm(),
          size: Size.square(_hitSize(d.tier)),
          label: d.node.label,
          labelMinZoom: d.node.rank == _Rank.top ? null : _labelMinZoom,
          onTap: d.node.onTap,
          onTapAt: (global) => _tapNodes(hits, global, d.node),
          onLongPress: d.node.onLongPress,
          child: NodeMarker(
            color: d.node.color,
            icon: d.node.icon,
            shape: d.node.shape,
            size: _markerSizes[d.tier],
          ),
        ),
    ];
  }

  /// A tap on a node does what that node's tap does; where the finger
  /// covers more than one, a list asks which.
  void _tapNodes(
    List<({_Node node, double size})> drawn,
    Offset global,
    _Node tapped,
  ) {
    final box = _mapKey.currentContext?.findRenderObject() as RenderBox?;
    final at = box?.globalToLocal(global);
    final under = [
      if (at != null)
        for (final d in drawn.reversed)
          if (_mapController.toScreen(d.node.at.toOvm()) case final p?)
            if ((p.dx - at.dx).abs() <= d.size / 2 &&
                (p.dy - at.dy).abs() <= d.size / 2)
              d.node,
    ];
    if (under.length < 2) {
      tapped.onTap();
    } else {
      unawaited(_showWhichOne(under));
    }
  }

  /// The nodes under a tap, the one drawn on top first. A row does what a
  /// tap on its node does, once the list is closed.
  Future<void> _showWhichOne(List<_Node> nodes) async {
    _Node? picked;
    await _showPointSheet(
      nodes.first.at,
      pin: false,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  context.l10n.map_whichOne,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              for (final n in nodes)
                ListTile(
                  leading: SizedBox.square(
                    dimension: 40,
                    child: NodeMarker(
                      color: n.color,
                      icon: n.icon,
                      shape: n.shape,
                      size: 28,
                    ),
                  ),
                  title: Text(
                    n.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(n.facts().join(' · ')),
                  onTap: () {
                    picked = n;
                    Navigator.pop(sheetContext);
                  },
                ),
            ],
          ),
        ),
      ),
    );
    if (mounted) picked?.onTap();
  }

  /// The round white-ringed badge every map marker uses.
  Widget _nodeDot(Color color, IconData icon, {double padding = 4}) =>
      Container(
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      );

  /// With nothing to show and no saved camera: the latest downloaded map.
  void _showLatestDownloadedMap() {
    final fit = context.read<MapPacksService?>()?.latestMapFit;
    if (fit != null) {
      _mapController.fitBounds(fit.bounds!, minZoom: fit.minZoom);
    }
  }

  Color _getNodeColor(int type) {
    switch (type) {
      case advTypeChat:
        return Colors.blue;
      case advTypeRepeater:
        return Colors.green;
      case advTypeRoom:
        return Colors.purple;
      case advTypeSensor:
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getNodeIcon(int type) {
    switch (type) {
      case advTypeChat:
        return Icons.person;
      case advTypeRepeater:
        return Icons.router;
      case advTypeRoom:
        return Icons.meeting_room;
      case advTypeSensor:
        return Icons.sensors;
      default:
        return Icons.device_unknown;
    }
  }

  /// Whether the map draws any of the layers the node filters apply to.
  static bool _nodesShown(AppSettings settings) =>
      settings.mapShowRepeaters ||
      settings.mapShowChatNodes ||
      settings.mapShowOtherNodes ||
      settings.mapShowMarkers ||
      settings.mapShowGuessedLocations;

  /// Whether [t], when a node was last heard or a pin's place was, is in
  /// the Last Seen window at [now]. Everything is at All time.
  static bool _withinLastSeen(AppSettings settings, DateTime t, DateTime now) =>
      settings.mapTimeFilterHours == 0 ||
      now.difference(t).inMinutes <= settings.mapTimeFilterHours * 60;

  /// Whether a shared pin is on the map at [now]. An SOS always is. A
  /// place with an `expires=` is until then, whatever the Last Seen filter
  /// says. One without is, when pins follow that filter, while its `at=`,
  /// or else the time it was sent, is in the window.
  static bool _pinShown(_SharedMarker pin, AppSettings settings, DateTime now) {
    if (pin.isSos) return true;
    if (pin.expires case final end?) return end.isAfter(now);
    final t = pin.at ?? pin.sentAt;
    return !settings.mapTimeFilterPins ||
        t == null ||
        _withinLastSeen(settings, t, now);
  }

  /// The node filters, a tap away while nodes are on the map; the layers
  /// sheet has the same button. It fades in full screen with the others.
  Widget _filterButton(AppSettingsService settingsService) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedOpacity(
      opacity: _controlsFaded ? MapControls.fadedOpacity : 1,
      duration: const Duration(milliseconds: 300),
      child: FloatingActionButton.small(
        heroTag: null,
        tooltip: context.l10n.map_filterNodes,
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurfaceVariant,
        onPressed: () => _showFilterDialog(context, settingsService),
        child: const Icon(Icons.filter_list),
      ),
    );
  }

  /// What the legend's Mesh part counts: the nodes the map draws, those it
  /// can't place, pins and guesses.
  MeshLegendCounts _legendCounts(
    List<Contact> contacts,
    AppSettings settings,
    int stride,
    int markerCount,
    int guessedCount,
  ) {
    int count({required bool noLocations}) => _filterContactsBySettings(
      contacts,
      settings,
      stride,
      noLocations: noLocations,
    ).length;
    final located = count(noLocations: false);
    return (
      located: located,
      unlocated: count(noLocations: true) - located,
      pins: markerCount,
      guessed: guessedCount,
    );
  }

  /// Pins come from messages in the database. Channel messages trigger a
  /// reload through [MeshCoreConnector.watchChannelLatest]; direct ones are
  /// noticed here, by a contact's newest message time changing, so the
  /// database isn't read on every rebuild.
  void _refreshDirectMarkersIfChanged(MeshCoreConnector connector) {
    final key = Object.hashAll(connector.contacts.map((c) => c.lastMessageAt));
    if (key == _directMessagesKey) return;
    _directMessagesKey = key;
    unawaited(_refreshChannelMarkers(connector));
  }

  int? _directMessagesKey;

  /// Returns how many candidate messages were scanned.
  Future<int> _collectContactMarkers(
    MeshCoreConnector connector,
    List<_SharedMarker> markers,
  ) async {
    final selfName = connector.selfName ?? context.l10n.chat_me;
    var scanned = 0;

    final contacts = connector.contacts;
    final candidates = await connector.loadPossiblePinMessages(contacts);
    if (!mounted) return scanned;
    for (final contact in contacts) {
      final messages = candidates[contact.publicKeyHex] ?? const [];
      scanned += messages.length;
      for (final message in messages) {
        final fromName = message.isOutgoing ? selfName : contact.name;
        final payload = _parseMarkerText(
          message.text,
          outgoing: message.isOutgoing,
          fromName: fromName,
          sentAt: message.timestamp,
        );
        if (payload == null) continue;
        final id = _buildMarkerId(
          sourceId: contact.publicKeyHex,
          timestamp: message.timestamp,
          text: message.text,
        );
        markers.add(
          _SharedMarker(
            id: id,
            position: payload.position,
            label: payload.label,
            flags: payload.flags,
            fromName: fromName,
            sourceLabel: contact.name,
            isChannel: false,
            isPublicChannel: false,
            sentAt: message.timestamp,
            at: payload.at,
            expires: payload.expires,
          ),
        );
      }
    }
    return scanned;
  }

  List<_SharedMarker> _channelMarkers = const [];

  /// Redraws the map once the soonest `expires=` still ahead has passed,
  /// so that pin leaves.
  Timer? _expiryTimer;

  /// Sets [_expiryTimer] for the pins as they are now: after each marker
  /// refresh, and after each redraw it brings. Only a time still ahead
  /// counts, and each wait is over a second, whatever the messages say.
  void _wakeAtNextExpiry() {
    _expiryTimer?.cancel();
    _expiryTimer = null;
    final now = MapScreen.clock();
    DateTime? next;
    for (final marker in _channelMarkers) {
      final end = marker.expires;
      if (end != null &&
          end.isAfter(now) &&
          (next == null || end.isBefore(next))) {
        next = end;
      }
    }
    if (next == null) return;
    _expiryTimer = Timer(DateTimeHelper.waitFor(next, now: now), () {
      if (!mounted) return;
      setState(() {});
      _wakeAtNextExpiry();
    });
  }

  bool _refreshingChannelMarkers = false;
  bool _refreshAgain = false;

  Future<void> _refreshMessaged(MeshCoreConnector connector) async {
    final keys = await connector.contactsWithMessagesSince(
      DateTime.now().subtract(_messagedWithin),
    );
    if (mounted && !setEquals(keys, _messaged)) {
      setState(() => _messaged = keys);
    }
  }

  Future<void> _refreshChannelMarkers(MeshCoreConnector connector) async {
    if (_refreshingChannelMarkers) {
      _refreshAgain = true;
      return;
    }
    _refreshingChannelMarkers = true;
    unawaited(_refreshMessaged(connector));
    try {
      final sw = Stopwatch()..start();
      final l10n = context.l10n;
      final markers = <_SharedMarker>[];
      var scanned = await _collectContactMarkers(connector, markers);
      if (!mounted) return;
      final channels = connector.channels.where((c) => !c.isEmpty).toList();
      final candidates = await connector.loadPossiblePinChannelMessages(
        channels,
      );
      if (!mounted) return;
      for (final channel in channels) {
        final isPublic = _isPublicChannel(channel);
        final messages = candidates[channel.idKey] ?? const [];
        scanned += messages.length;
        for (final message in messages) {
          final payload = _parseMarkerText(
            message.text,
            outgoing: message.isOutgoing,
            fromName: message.senderName,
            sentAt: message.timestamp,
          );
          if (payload == null) continue;
          // An SOS keeps its id as its repeats move it, so a removed one
          // stays removed.
          final id = payload.flags == 'sos'
              ? 'channel:${channel.index}|sos|${message.messageId}'
              : _buildMarkerId(
                  sourceId: 'channel:${channel.index}',
                  timestamp: message.timestamp,
                  text: message.text,
                );
          markers.add(
            _SharedMarker(
              id: id,
              position: payload.position,
              label: payload.label,
              flags: payload.flags,
              fromName: message.senderName,
              sourceLabel: channel.name.isEmpty
                  ? l10n.channels_channelIndex(channel.index)
                  : channel.name,
              isChannel: true,
              isPublicChannel: isPublic,
              sentAt: message.timestamp,
              at: payload.at,
              expires: payload.expires,
              updatedAt: message.sosUpdatedAt,
              cancelledAt: message.sosCancelledAt,
            ),
          );
        }
      }
      appLogger.perf('map marker scan over $scanned candidate messages', sw);
      if (!mounted) return;
      // An SOS repeat moves a marker under the same id.
      final newIds = markers.map((m) => m.signature).toSet();
      final oldIds = _channelMarkers.map((m) => m.signature).toSet();
      if (newIds.length != oldIds.length || !newIds.containsAll(oldIds)) {
        setState(() => _channelMarkers = markers);
      }
      _wakeAtNextExpiry();
    } finally {
      _refreshingChannelMarkers = false;
    }
    if (_refreshAgain && mounted) {
      _refreshAgain = false;
      await _refreshChannelMarkers(connector);
    }
  }

  /// Location and SOS messages become shared markers. Events and notices
  /// carry no pin of their own. A sender's own position is named as the
  /// chat card names it: "My location" or "{fromName}'s location". A
  /// place keeps its `at=` and, for a copy sent at [sentAt], its
  /// `expires=`.
  _MarkerPayload? _parseMarkerText(
    String text, {
    required bool outgoing,
    required String fromName,
    required DateTime sentAt,
  }) {
    final parsed = StructuredMessage.parse(text);
    final (LatLng position, String label, String flags) = switch (parsed) {
      LocationMessage m when m.isSendersOwn => (
        m.position,
        StructuredMessageCard.locationTitle(
          context.l10n,
          m,
          isOutgoing: outgoing,
          senderName: fromName,
        ),
        'poi',
      ),
      LocationMessage m => (m.position, m.label ?? '', 'poi'),
      SosMessage m => (
        m.position,
        m.text.isEmpty ? context.l10n.structured_sos : m.text,
        'sos',
      ),
      _ => (const LatLng(0, 0), '', ''),
    };
    if (flags.isEmpty) return null;
    final place = parsed is LocationMessage ? parsed : null;
    return _MarkerPayload(
      position: position,
      label: label.isEmpty ? context.l10n.map_sharedPin : label,
      flags: flags,
      at: place?.at,
      expires: place?.expiresFor(sentAt),
    );
  }

  String _buildMarkerId({
    required String sourceId,
    required DateTime timestamp,
    required String text,
  }) {
    return '$sourceId|${timestamp.millisecondsSinceEpoch}|$text';
  }

  MapMarker _buildSharedMarker(_SharedMarker marker) => MapMarker(
    id: 'pin:${marker.id}',
    position: marker.position.toOvm(),
    size: const Size(40, 40),
    onTap: () => _los != null
        ? _los!.tap(LosPlace.point(marker.position, name: marker.label))
        : _showPinSheet(
            marker.position,
            title: marker.label,
            sos: marker.isSos,
            marker: marker,
          ),
    child: _nodeDot(
      marker.isSos
          ? (marker.cancelledAt != null ? Colors.grey : Colors.red)
          : _markerColor(marker),
      marker.isSos ? Icons.warning_rounded : Icons.flag,
      padding: 6,
    ),
  );

  /// A pin from a message, or an SOS: who sent it and when, where, then
  /// Route here with MeshTrax's own offline routing first and another app
  /// next, which may have no maps out there. [marker]: a pin from a
  /// message, which can be hidden or removed from the map.
  void _showPinSheet(
    LatLng position, {
    required String title,
    required bool sos,
    _SharedMarker? marker,
  }) {
    final l10n = context.l10n;
    final canRoute = _canRouteAt(position);
    final format = coordFormatOf(context.read<AppSettingsService>().settings);
    final lines = positionLines(position.latitude, position.longitude, format);
    final selfPosition = _selfPosition(_connector);
    String time(DateTime t) => DateTimeHelper.time(context, t);
    _showPointSheet(
      position,
      builder: (sheetContext) {
        void go(VoidCallback then) {
          Navigator.pop(sheetContext);
          then();
        }

        final theme = Theme.of(sheetContext);
        return ThingSheet(
          // As the pin on the map.
          color: !sos
              ? _markerColor(marker!)
              : marker?.cancelledAt != null
              ? Colors.grey
              : Colors.red,
          icon: sos ? Icons.warning_rounded : Icons.flag,
          name: title,
          facts: [
            // A DM's pin is from the chat it came in.
            if (marker != null) ...{marker.fromName, marker.sourceLabel},
            if (marker?.cancelledAt case final at?)
              l10n.sos_cancelledAt(time(at))
            else if (marker?.updatedAt case final at?)
              l10n.sos_updated(time(at))
            else if (marker?.sentAt case final at?)
              l10n.sos_sentAt(time(at)),
          ],
          trailing: CopyPositionButton(text: lines.first),
          body: [
            SelectableText(lines.join('\n'), style: theme.textTheme.bodyMedium),
            if (sos && !canRoute)
              Text(
                l10n.navigate_noRoutingHere,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
          actions: [
            if (canRoute)
              SheetAction(
                Icons.directions,
                l10n.route_here,
                () => go(() => _routeHere(title, position, selfPosition)),
              ),
            SheetAction(
              Icons.near_me_outlined,
              l10n.route_otherApp,
              () => go(
                () => unawaited(
                  LinkHandler.openInMapsApp(context, position, label: title),
                ),
              ),
            ),
            if (marker != null && !sos)
              SheetAction(
                Icons.visibility_off_outlined,
                l10n.common_hide,
                () => go(() => setState(() => _hiddenMarkerIds.add(marker.id))),
              ),
            if (marker != null)
              SheetAction(
                Icons.delete_outline,
                l10n.common_remove,
                () => go(() async {
                  setState(() {
                    _hiddenMarkerIds.add(marker.id);
                    _removedMarkerIds.add(marker.id);
                  });
                  await _markerService.saveRemovedIds(_removedMarkerIds);
                }),
              ),
          ],
        );
      },
    );
  }

  static Color _markerColor(_SharedMarker marker) => marker.isChannel
      ? (marker.isPublicChannel ? Colors.orange : Colors.purple)
      : Colors.blue;

  void _showRepeaterLogin(BuildContext context, Contact repeater) =>
      RepeaterHubScreen.open(context, repeater);

  void _showRoomLogin(BuildContext context, Contact room) {
    showDialog(
      context: context,
      builder: (context) => RoomLoginDialog(
        room: room,
        // onLogin(password, isAdmin) isAdmin not used for room caht screen
        onLogin: (password, _) {
          // Navigate to chat screen after successful login
          context.read<MeshCoreConnector>().markContactRead(room.publicKeyHex);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ChatScreen(contact: room)),
          );
        },
      ),
    );
  }

  /// A tapped node's sheet over the map, the node clear of it: a person's
  /// as on their member card, then Chat; a repeater's with Line of sight
  /// first. With [centerAfter] (a move to the node from elsewhere), the node
  /// goes in the middle of the map left above the sheet once it is done.
  void _showNodeInfo(
    BuildContext context,
    Contact contact, {
    LatLng? guessedPosition,
    Future<void>? centerAfter,
  }) => unawaited(
    _showNodeSheet(
      context,
      contact,
      guessedPosition: guessedPosition,
      centerAfter: centerAfter,
    ),
  );

  /// A repeater's saved password, read first, gives its sheet Telemetry.
  Future<void> _showNodeSheet(
    BuildContext context,
    Contact contact, {
    LatLng? guessedPosition,
    Future<void>? centerAfter,
  }) async {
    final password = contact.type == advTypeRepeater
        ? await StorageService().getRepeaterPassword(contact.publicKeyHex)
        : null;
    if (!context.mounted) return;
    final place = contact.type == advTypeChat
        ? _person(
            context,
            contact,
            context.read<TripPositions?>()?.of(contact),
          ).place
        : contact.hasLocation
        ? LatLng(contact.latitude!, contact.longitude!)
        : null;
    await _showPointSheet(
      place ?? guessedPosition,
      pin: false,
      centerAfter: centerAfter,
      builder: (sheetContext) => _Ticking(
        builder: (context) => _nodeSheet(
          context,
          sheetContext,
          contact,
          guessedPosition,
          password,
        ),
      ),
    );
  }

  Widget _nodeSheet(
    BuildContext context,
    BuildContext sheetContext,
    Contact contact,
    LatLng? guessed,
    String? password,
  ) {
    final l10n = context.l10n;
    final connector = context.read<MeshCoreConnector>();
    final pathGraph = context.read<PathGraphService>();
    final graph = pathGraph.isRunning ? pathGraph.graph : null;
    final amber = RoutingIcon.pathfinderColor(context);
    void go(VoidCallback then) {
      Navigator.pop(sheetContext);
      then();
    }

    final person = contact.type == advTypeChat;
    final p = person
        ? _person(context, contact, context.read<TripPositions?>()?.of(contact))
        : null;
    final place =
        p?.place ??
        (contact.hasLocation
            ? LatLng(contact.latitude!, contact.longitude!)
            : null);
    final path = Readout(
      label: l10n.chat_path,
      icon: Icons.route,
      value: contact.pathLabel,
    );
    // Not from a guessed position: it can be tens of km out. A person's
    // sheet is about them, not the radio path (owner, 2026-11-21).
    final los = _losOffered && !person && place != null;
    final pathfinder = [
      if (graph != null &&
          contact.type == advTypeRepeater &&
          graph.findPathToRepeater(_graphHash(graph, contact)) is RouteResult)
        SheetAction(
          RoutingIcon.icon,
          l10n.map_pathfinderTrace,
          () => go(() => _traceTo(contact, guessed: guessed)),
          iconColor: amber,
        ),
      // Beside the trace (owner, 2026-11-29).
      if (contact.type == advTypeRepeater)
        SheetAction(
          Icons.radar,
          l10n.contacts_ping,
          connector.isConnected
              ? () => go(
                  () => showDialog<void>(
                    context: this.context,
                    builder: (_) => RepeaterPingDialog(
                      connector: connector,
                      repeater: contact,
                    ),
                  ),
                )
              : null,
        ),
      if (graph != null)
        SheetAction(
          RoutingIcon.icon,
          l10n.routing_pathfinder,
          () => go(
            () => Navigator.push(
              this.context,
              MaterialPageRoute(
                builder: (_) =>
                    PathGraphScreen(initialTargetKey: contact.publicKeyHex),
              ),
            ),
          ),
          iconColor: amber,
        ),
    ];
    return ThingSheet(
      color: _getNodeColor(contact.type),
      icon: _getNodeIcon(contact.type),
      name: contact.name,
      facts: [
        if (p != null)
          ..._personFacts(context, p)
        else ...[
          contact.typeLabel,
          _formatLastSeen(contact.lastSeen),
          ?_fromYou(place),
        ],
        if (place == null && guessed != null) l10n.map_guessedLocation,
      ],
      warning: (p?.old ?? false)
          ? l10n.trax_mayBeOld
          : keyClashWarning(context, contact),
      trailing: _copyPosition(place),
      readouts: [if (p != null) ..._personReadouts(context, p), path],
      actions: [
        if (person) ...[
          ..._personActions(
            sheetContext,
            contact,
            ask: connector.isConnected && !_isBuildingPathTrace,
          ),
          ...pathfinder,
        ] else ...[
          if (contact.type == advTypeRoom)
            SheetAction(
              Icons.meeting_room_outlined,
              l10n.map_joinRoom,
              // The sheet closes first, so a refusal shows over the map.
              () async {
                Navigator.pop(sheetContext);
                if (!contact.isActive &&
                    !await connector.importDiscoveredContact(contact)) {
                  if (mounted) {
                    showDismissibleSnackBar(
                      this.context,
                      content: Text(l10n.contacts_contactImportFailed),
                    );
                  }
                  return;
                }
                if (mounted) _showRoomLogin(this.context, contact);
              },
            ),
          if (los) ...[
            SheetAction(
              Icons.visibility_outlined,
              l10n.los_lineOfSight,
              () => go(
                () => _openLos(
                  LosMode.line,
                  from: _me(connector, _selfPosition(connector)),
                  to: _contactPlace(contact),
                ),
              ),
            ),
            SheetAction(
              Icons.wifi_tethering,
              l10n.los_reach,
              () => go(
                () => _openLos(LosMode.reach, from: _contactPlace(contact)),
              ),
            ),
          ],
          ...pathfinder,
          if (contact.type == advTypeRepeater && password != null)
            SheetAction(
              Icons.bar_chart_sharp,
              l10n.repeater_telemetry,
              () => go(
                () => Navigator.push(
                  this.context,
                  MaterialPageRoute(
                    builder: (_) => TelemetryScreen(
                      contact: contact,
                      loginPassword: password,
                    ),
                  ),
                ),
              ),
            ),
          if (contact.type == advTypeRepeater)
            SheetAction(
              Icons.admin_panel_settings_outlined,
              l10n.map_manageRepeater,
              () => go(() => _showRepeaterLogin(this.context, contact)),
            ),
        ],
      ],
      footer: KeyLine(
        publicKeyHex: contact.publicKeyHex,
        shortKey: contact.shortPubKeyHex,
      ),
    );
  }

  void _handleQuickSwitch(int index, BuildContext context) {
    if (index == 1) return;
    if (index == 0) {
      Navigator.pushReplacement(
        context,
        buildQuickSwitchRoute(const ChatsScreen(hideBackButton: true)),
      );
    }
  }

  Future<void> _disconnect(
    BuildContext context,
    MeshCoreConnector connector,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.common_disconnect),
        content: Text(context.l10n.map_disconnectConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.l10n.common_disconnect),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await connector.disconnect();
    }
  }

  /// What the map knows of a person, from the newest of their TRAX
  /// [report], their radio's answer and their advert: when they were last
  /// heard, whether that reading may be old, where they are, which way and
  /// how fast they go or since when they haven't moved, how high they are
  /// and their radio's battery. One of [contact] and [report] at least.
  _Seen _person(BuildContext context, Contact? contact, TripPosition? report) {
    final answer = contact == null
        ? null
        : context.read<RadioAskService?>()?.positionOf(contact);
    final places = [
      if (report != null)
        (
          at: report.heardAt,
          place: LatLng(report.lat, report.lon),
          altitude: report.altitude?.toDouble(),
          old: report.mayBeOld,
        ),
      if (answer?.position case final p?)
        (
          at: answer!.receivedAt,
          place: LatLng(p.lat, p.lon),
          altitude: p.altitude == 0 ? null : p.altitude,
          old: false,
        ),
      if (contact != null && contact.hasLocation)
        (
          at: contact.lastSeen,
          place: LatLng(contact.latitude!, contact.longitude!),
          altitude: null,
          old: false,
        ),
    ]..sort((a, b) => b.at.compareTo(a.at));
    final latest = places.firstOrNull;
    final heard = [
      ?contact?.lastSeen,
      ?report?.heardAt,
      ?answer?.receivedAt,
    ].reduce((a, b) => a.isAfter(b) ? a : b);
    final moving = report != null && latest?.at == report.heardAt;
    return (
      heard: heard,
      old: latest != null && latest.old && latest.at == heard,
      place: latest?.place,
      heading: moving ? report.heading : null,
      speed: moving ? report.speed : null,
      stillSince: moving ? report.stillSince : null,
      altitude: latest?.altitude,
      battery: report?.battery,
    );
  }

  /// "0.4 mi NW": how far [place] is from this radio, and which way.
  String? _fromYou(LatLng? place) {
    final me = _selfPosition(_connector);
    if (me == null || place == null) return null;
    final units = context.read<AppSettingsService>().settings.unitSystem;
    return GeoFormat.offset(me, place, units).text;
  }

  /// Battery icons with 1 to 7 bars, for 20 % and up.
  static const _batteryIcons = [
    Icons.battery_1_bar,
    Icons.battery_2_bar,
    Icons.battery_3_bar,
    Icons.battery_4_bar,
    Icons.battery_5_bar,
    Icons.battery_6_bar,
    Icons.battery_full,
  ];

  static String _headingText(double degrees) =>
      '${GeoFormat.compass8(degrees)} ${degrees.round()}°';

  /// A trip member's card over a clear map: their trail above it, centred
  /// on them, and what is known of them, kept up to date. The map follows
  /// them, with the card open or closed, until it is dragged; their trail
  /// stays. Their own marker is the pin. With a [zoom], the map goes to them
  /// first: asked from elsewhere, they may be out of view.
  Future<void> _showMemberCard(_Member member, {double? zoom}) async {
    final place = _person(context, member.contact, member.report).place;
    if (place == null) return;
    setState(() {
      _trailOf = member.prefix;
      _followMe = false;
      _followOf = member.prefix;
      _followedAt = place;
      _cardOf = member.prefix;
    });
    await _showPointSheet(
      place,
      pin: false,
      centerAfter: zoom == null ? Future<void>.value() : _moveTo(place, zoom),
      builder: (sheetContext) => _Ticking(
        builder: (context) => _memberCard(context, sheetContext, member),
      ),
    );
    // Back in the middle of the whole map.
    if (mounted && _cardOf == member.prefix) {
      setState(() {
        _cardOf = null;
        _cardCovered = 0;
        _followedAt = null;
      });
    }
  }

  /// Who, when heard and how far, then one line of small figures (which
  /// way, how fast or how long stopped, how high, their battery; each
  /// names itself on a long-press), then Chat and Ask for a contact, or Ask
  /// for track for a member who isn't one.
  Widget _memberCard(
    BuildContext context,
    BuildContext sheetContext,
    _Member member,
  ) {
    final l10n = context.l10n;
    final contact = member.contact;
    final positions = context.watch<TripPositions?>();
    final report =
        positions?.all.where((q) => q.prefix == member.prefix).firstOrNull ??
        member.report;
    final connected = context.read<MeshCoreConnector>().isConnected;
    final asksTrack =
        contact == null && connected && (positions?.canAskTrack ?? false);
    final trackAsked = positions?.askedAt(member.prefix);
    final p = _person(context, contact, report);
    return ThingSheet(
      color: p.old ? Colors.grey : const Color(Trax.orange),
      icon: traxIconData(report?.icon),
      name: contact?.name ?? report?.name ?? member.name,
      facts: _personFacts(context, p),
      warning: p.old ? l10n.trax_mayBeOld : null,
      trailing: _copyPosition(p.place),
      readouts: _personReadouts(context, p),
      actions: [
        if (asksTrack)
          SheetAction(
            Icons.route,
            trackAsked == null
                ? l10n.trax_askTrack
                : l10n.trax_trackAsked(
                    DateTimeHelper.time(context, trackAsked),
                  ),
            () => unawaited(positions!.askTrack(member.prefix)),
          ),
        if (contact != null)
          ..._personActions(sheetContext, contact, ask: connected),
      ],
    );
  }

  /// "5:25 PM · 3m ago · 0.4 mi NW": when a person was last heard, and how
  /// far away they are and which way.
  List<String> _personFacts(BuildContext context, _Seen p) => [
    DateTimeHelper.timeWithDay(context, p.heard),
    _formatLastSeen(p.heard),
    ?_fromYou(p.place),
    if (p.place case final place?) ?_alongTrex(context, place),
  ];

  /// How far along the followed Trex [place] is from the radio: "2.3 km
  /// behind you on the Trex". Null when no Trex is followed, or either is
  /// more than 100 m off it.
  String? _alongTrex(BuildContext context, LatLng place) {
    final active = _trexStore?.active;
    final mine = context.read<TrexFollowService?>()?.progress;
    if (active == null || mine == null || mine.offM > 100) return null;
    final theirs = TrexMatcher(
      active.line,
      reversed: _trexStore!.activeReversed,
    ).match((lat: place.latitude, lon: place.longitude));
    if (theirs.offM > 100) return null;
    final l10n = context.l10n;
    final apart = theirs.alongM - mine.alongM;
    if (apart.abs() < 50) return l10n.trex_withYou;
    final distance = GeoFormat.distanceText(
      apart.abs(),
      context.read<AppSettingsService>().settings.unitSystem,
    );
    return apart > 0
        ? l10n.trex_aheadOfYou(distance)
        : l10n.trex_behindYou(distance);
  }

  /// Which way and how fast a person goes or how long they have stopped,
  /// how high they are and their radio's battery.
  List<Readout> _personReadouts(BuildContext context, _Seen p) {
    final l10n = context.l10n;
    final error = Theme.of(context).colorScheme.error;
    final units = context.read<AppSettingsService>().settings.unitSystem;
    return [
      if (p.heading case final h?)
        Readout(
          label: l10n.map_heading,
          icon: Icons.north,
          value: _headingText(h),
          degrees: h,
        ),
      if (p.speed case final v?)
        Readout(
          label: l10n.map_speed,
          icon: Icons.speed,
          value: GeoFormat.speedText(v, units),
        ),
      if (p.stillSince case final still?)
        Readout(
          label: l10n.map_notMoving,
          icon: Icons.pause_circle_outline,
          value: l10n.map_stoppedFor(
            DateTime.now().difference(still).inMinutes,
          ),
        ),
      if (p.altitude case final a?)
        Readout(
          label: l10n.map_elevation,
          icon: Icons.terrain,
          value: GeoFormat.heightText(a, units),
        ),
      if (p.battery case final b?)
        Readout(
          label: l10n.map_radioBattery,
          icon: b < 20
              ? Icons.battery_alert
              : _batteryIcons[(b * 7 / 100).round().clamp(1, 7) - 1],
          value: '$b%',
          color: b < 20 ? error : null,
        ),
    ];
  }

  /// Chat with [contact], and Ask their radio when [ask].
  List<SheetAction> _personActions(
    BuildContext sheetContext,
    Contact contact, {
    required bool ask,
  }) {
    final l10n = context.l10n;
    return [
      SheetAction(Icons.chat_bubble_outline, l10n.map_chat, () async {
        Navigator.pop(sheetContext);
        final connector = context.read<MeshCoreConnector>();
        if (!contact.isActive &&
            !await connector.importDiscoveredContact(contact)) {
          if (mounted) {
            showDismissibleSnackBar(
              context,
              content: Text(l10n.contacts_contactImportFailed),
            );
          }
          return;
        }
        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ChatScreen(contact: contact)),
        );
      }),
      if (ask)
        SheetAction(
          Icons.settings_input_antenna,
          l10n.radioAsk_title(contact.name),
          () {
            Navigator.pop(sheetContext);
            RadioAskSheet.show(
              context,
              contact,
              onShowOnMap: (point) =>
                  _moveTo(point, max(_mapController.camera?.zoom ?? 14, 14)),
            );
          },
        ),
    ];
  }

  Widget? _copyPosition(LatLng? place) => place == null
      ? null
      : CopyPositionButton(
          text: positionLines(
            place.latitude,
            place.longitude,
            coordFormatOf(context.read<AppSettingsService>().settings),
          ).first,
        );

  /// The TRAX group by name, with how far away and which way each is and
  /// when heard; grey when that may be old, and those with no location yet
  /// last. A tap opens their card on the map.
  Future<void> _showGroupSheet() async {
    final picked = await showModalBottomSheet<_Member>(
      context: context,
      barrierColor: Colors.transparent,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          child: _Ticking(
            builder: (context) => _groupList(context, sheetContext),
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    final contact = picked.contact;
    // Nowhere to show yet: their radio is asked, and their phone for their
    // track in TRAX mode.
    if (contact != null &&
        _person(context, contact, picked.report).place == null) {
      await RadioAskSheet.show(
        context,
        contact,
        onShowOnMap: (point) =>
            _moveTo(point, max(_mapController.camera?.zoom ?? 14, 14)),
      );
      return;
    }
    await _showMemberCard(picked);
  }

  Widget _groupList(BuildContext context, BuildContext sheetContext) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final group = context.watch<TripService?>();
    context.watch<RadioAskService?>();
    final positions = context.watch<TripPositions?>();
    final members = _members(
      positions,
      group,
      context.watch<TraxService?>()?.isOn ?? false,
      context.watch<MeshCoreConnector>(),
    );
    final newer = positions?.newer ?? const <String, DateTime>{};
    // Senders of a newer TRAX with no name here.
    final someone = [
      for (final MapEntry(:key, :value) in newer.entries)
        if (!members.any((m) => m.prefix == key)) value,
    ];
    final located = <(_Member, LatLng, DateTime, bool)>[];
    final unlocated = <(String, _Member?)>[];
    for (final m in members) {
      final p = _person(context, m.contact, m.report);
      if (p.place case final place?) {
        located.add((m, place, p.heard, p.old));
      } else {
        unlocated.add((m.name, m));
      }
    }
    // The trip channel's posters no single contact has.
    final listed = {
      for (final m in members) ...[
        m.name.toLowerCase(),
        ?m.report?.name?.toLowerCase(),
      ],
    };
    for (final t in group?.members ?? const <TripMember>[]) {
      if (t.contact == null && !listed.contains(t.name.toLowerCase())) {
        unlocated.add((t.name, null));
      }
    }
    located.sort((a, b) => _byName(a.$1.name, b.$1.name));
    unlocated.sort((a, b) => _byName(a.$1, b.$1));
    final connected = context.read<MeshCoreConnector>().isConnected;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            l10n.trax_group,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        if (located.isEmpty && unlocated.isEmpty && someone.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Text(l10n.trax_heard(0, '')),
          ),
        for (final (member, place, heard, old) in located)
          ListTile(
            leading: CircleAvatar(
              backgroundColor: old ? Colors.grey : const Color(Trax.orange),
              child: Icon(
                traxIconData(member.report?.icon),
                color: Colors.white,
                size: 22,
              ),
            ),
            title: Text(
              newer.containsKey(member.prefix)
                  ? l10n.trax_updateToSee(member.name)
                  : member.name,
              maxLines: newer.containsKey(member.prefix) ? 2 : 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              [?_fromYou(place), _formatLastSeen(heard)].join(' · '),
            ),
            onTap: () => Navigator.pop(sheetContext, member),
          ),
        for (final (name, member) in unlocated)
          ListTile(
            leading: CircleAvatar(
              backgroundColor: scheme.surfaceContainerHighest,
              child: Icon(
                Icons.hiking,
                color: scheme.onSurfaceVariant,
                size: 22,
              ),
            ),
            title: Text(
              newer[member?.prefix] == null
                  ? l10n.trax_memberNoLocation(name)
                  : l10n.trax_updateToSee(name),
              maxLines: newer[member?.prefix] == null ? 1 : 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: switch (newer[member?.prefix]) {
              final at? => Text(_formatLastSeen(at)),
              null => null,
            },
            trailing: member?.contact != null && connected
                ? Icon(
                    Icons.settings_input_antenna,
                    semanticLabel: l10n.radioAsk_title(name),
                  )
                : null,
            onTap: member?.contact != null && connected
                ? () => Navigator.pop(sheetContext, member)
                : null,
          ),
        for (final at in someone)
          ListTile(
            leading: CircleAvatar(
              backgroundColor: scheme.surfaceContainerHighest,
              child: Icon(
                Icons.hiking,
                color: scheme.onSurfaceVariant,
                size: 22,
              ),
            ),
            title: Text(l10n.trax_updateToSeeSomeone, maxLines: 2),
            subtitle: Text(_formatLastSeen(at)),
          ),
      ],
    );
  }

  static int _byName(String a, String b) =>
      a.toLowerCase().compareTo(b.toLowerCase());

  String _formatLastSeen(DateTime lastSeen) {
    final now = DateTime.now();
    final difference = now.difference(lastSeen);

    if (difference.inSeconds < 60) {
      return context.l10n.time_justNow;
    } else if (difference.inMinutes < 60) {
      return context.l10n.time_minutesAgo(difference.inMinutes);
    } else if (difference.inHours < 24) {
      return context.l10n.time_hoursAgo(difference.inHours);
    } else {
      return context.l10n.time_daysAgo(difference.inDays);
    }
  }

  void _showShareMarkerAtPositionSheet({
    required BuildContext context,
    required MeshCoreConnector connector,
    required LatLng position,
    LatLng? selfPosition,
    String? title,
    Future<void>? centerAfter,
  }) {
    final canRoute = _canRouteAt(position);
    final format = coordFormatOf(context.read<AppSettingsService>().settings);
    final lines = positionLines(position.latitude, position.longitude, format);
    final name = title ?? lines.first;
    // What's set already, so it's clear whether a route goes from or to.
    final l10n = context.l10n;
    final to = _shownTo;
    final from = _onWater ? _water.from : _routeFrom;
    final startNow = from != null
        ? l10n.route_startNow(
            positionLines(from.latitude, from.longitude, format).first,
          )
        : to != null
        ? l10n.route_startNowYou
        : null;
    _showPointSheet(
      position,
      centerAfter: centerAfter,
      // As tall as its rows, which scroll on a screen too small for them.
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
                child: SheetHeader(
                  // As the pin on the map.
                  color: Colors.red[600]!,
                  icon: Icons.location_on,
                  name: name,
                  facts: [...title == null ? lines.skip(1) : lines],
                  trailing: CopyPositionButton(text: lines.first),
                ),
              ),
              if (canRoute) ...[
                ListTile(
                  leading: const Icon(Icons.directions),
                  title: Text(context.l10n.route_here),
                  subtitle: to == null
                      ? null
                      : Text(l10n.route_destinationNow(to.name)),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _routeHere(name, position, selfPosition);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.trip_origin),
                  title: Text(context.l10n.route_fromHere),
                  subtitle: startNow == null ? null : Text(startNow),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _routeFromHere(position, selfPosition);
                  },
                ),
              ],
              if (_losOffered) ...[
                ListTile(
                  leading: const Icon(Icons.visibility_outlined),
                  title: Text(l10n.los_lineFromMe),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openLos(
                      LosMode.line,
                      from: _me(connector, selfPosition),
                      to: LosPlace.point(position, name: title),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.wifi_tethering),
                  title: Text(l10n.los_reachFromHere),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openLos(
                      LosMode.reach,
                      from: LosPlace.point(position, name: title),
                    );
                  },
                ),
              ],
              ListTile(
                leading: const Icon(Icons.place),
                title: Text(context.l10n.map_shareMarkerHere),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _shareMarker(
                    context: context,
                    connector: connector,
                    position: position,
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.my_location),
                title: Text(context.l10n.map_setAsMyLocation),
                onTap: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final successMsg = context.l10n.settings_locationUpdated;
                  Navigator.pop(sheetContext);
                  if (!connector.isConnected) return;
                  await connector.setNodeLocation(
                    lat: position.latitude,
                    lon: position.longitude,
                  );
                  unawaited(connector.refreshRadioSettings());
                  if (!mounted) return;
                  showDismissibleSnackBar(
                    messenger.context,
                    content: Text(successMsg),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Line of sight is on offer: on a map of your own (not one pushed to
  /// pick a position) with offline maps.
  bool get _losOffered =>
      !widget.pickPosition &&
      !_isBuildingPathTrace &&
      context.read<MapPacksService?>() != null;

  /// A radio with no position reports 0, 0.
  LatLng? _selfPosition(MeshCoreConnector connector) =>
      connector.hasValidLocation(
        connector.selfLatitude,
        connector.selfLongitude,
      )
      ? LatLng(connector.selfLatitude!, connector.selfLongitude!)
      : null;

  /// You, at the radio's position: with the GPS's age and, from its
  /// altitude, the ground under you (the radio in a hand or a car, 1.5 m
  /// up). A position the GPS hasn't confirmed this connection may be the
  /// one stored before a restart; without GPS it was set by hand.
  LosPlace? _me(MeshCoreConnector connector, LatLng? position) {
    if (position == null) return null;
    final gps = connector.selfGps.value;
    final live = connector.gpsOn && connector.selfPositionIsLive && gps != null;
    final here =
        live &&
        const Distance().as(
              LengthUnit.Meter,
              position,
              LatLng(gps.latitude, gps.longitude),
            ) <
            100;
    return LosPlace.me(
      position,
      source: !connector.gpsOn
          ? MyPosition.byHand
          : live
          ? MyPosition.gps
          : MyPosition.notYetGps,
      seenAt: live ? gps.at : null,
      groundM: here && gps.altitude != 0 ? gps.altitude - 1.5 : null,
    );
  }

  LosPlace _contactPlace(Contact contact) => LosPlace.contact(
    LatLng(contact.latitude!, contact.longitude!),
    name: contact.name,
    key: contact.publicKeyHex,
    repeater: contact.type == advTypeRepeater,
    seenAt: contact.lastSeen,
  );

  /// Everyone with a known position, you too, and those the map shows at
  /// a guessed position: the radio reach's list.
  List<LosPlace> _losPeople() {
    final connector = _connector;
    return [
      ?_me(connector, _selfPosition(connector)),
      for (final c in connector.allContacts)
        if (c.hasLocation) _contactPlace(c),
      for (final g in GuessedLocationHelper.withCurrentContacts(
        _cachedGuessedLocations,
        connector.allContacts,
      ))
        LosPlace.contact(
          g.position,
          name: g.contact.name,
          key: g.contact.publicKeyHex,
          repeater: g.contact.type == advTypeRepeater,
          seenAt: g.contact.lastSeen,
          guessedVia: g.heardVia,
        ),
    ];
  }

  /// Opens the line of sight sheet in place of the route sheet; nothing
  /// is worked out until there is somewhere to look.
  void _openLos(LosMode mode, {LosPlace? from, LosPlace? to}) {
    final maps = context.read<MapPacksService?>();
    if (maps == null) return;
    if (_trace != null) _closeTrace();
    final khz = _connector.currentFreqHz;
    _los?.dispose();
    final session = LineOfSightSession(
      worker: _losWorker ??= LosWorker(),
      maps: maps,
      settings: context.read<AppSettingsService>(),
      mode: mode,
      // The radio's frequency (currentFreqHz holds kHz).
      frequencyMHz: khz != null && khz > 0 ? khz / 1000 : defaultFrequencyMHz,
      people: _losPeople,
      peopleChanged: _connector,
      from: from,
      to: to,
    )..addListener(_onLos);
    _losCovered.value = 0;
    setState(() {
      _los = session;
      _losShown = null;
    });
    _onLos();
  }

  void _closeLos() {
    _los?.dispose();
    _losCovered.value = 0;
    setState(() => _los = null);
  }

  void _onLos() {
    if (!mounted) return;
    final s = _los;
    if (s == null) return;
    final drawn = (s.endsVersion, s.mode, s.line, s.reach, s.busy);
    if (drawn != _losDrawn) {
      _losDrawn = drawn;
      setState(() {});
    }
    // Again once the answer is in: the sheet then has its height.
    final key = (
      s.endsVersion,
      s.mode,
      s.reachRadiusM,
      s.mode == LosMode.line ? s.currentLine != null : s.reach != null,
    );
    if (key == _losShown) return;
    _losShown = key;
    // Once the sheet is laid out, to fit clear of it.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted && _los == s) _showLos(s);
      })
      ..ensureVisualUpdate();
  }

  /// Moves the map to show the line's ends or the whole reach, clear of
  /// the map's buttons and the sheet, unless it shows them already.
  void _showLos(LineOfSightSession s) {
    final from = s.from;
    if (from == null) return;
    final points = s.mode == LosMode.reach
        ? [
            for (final b in [0.0, 90.0, 180.0, 270.0])
              latLngOf(destination(geoOf(from.position), b, s.reachRadiusM)),
          ]
        : [from.position, ?s.to?.position];
    if (points.length < 2) return;
    final sheet = _losKey.currentState?.restHeight() ?? 0;
    final box = _mapKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final onScreen = [
      for (final p in points) _mapController.toScreen(p.toOvm()),
    ];
    final inView = onScreen.every(
      (at) =>
          at != null &&
          at.dx >= 16 &&
          at.dx <= box.size.width - MapControls.width &&
          at.dy >= 16 &&
          at.dy <= box.size.height - sheet - 16,
    );
    // A line in view stays where it is, unless it is too small to see.
    if (s.mode == LosMode.line &&
        inView &&
        (onScreen[0]! - onScreen[1]!).distance > box.size.width / 4) {
      return;
    }
    _mapController.fitPoints(
      points.toOvm(),
      padding: EdgeInsets.fromLTRB(
        48,
        48,
        48 + MapControls.width,
        max(48, min(sheet + 48, box.size.height - 120)),
      ),
      maxZoom: 15,
    );
  }

  Widget _buildLosSheet({required bool side}) => LineOfSightSheet(
    key: side ? null : _losKey,
    session: _los!,
    side: side,
    onClose: _closeLos,
    onDownload: (ids) => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => OfflineMapsScreen(initialPacks: ids)),
    ),
    onHeight: side ? null : (height) => _losCovered.value = height,
    bottomInset: side || !_overScreen
        ? 0
        : MediaQuery.paddingOf(context).bottom,
  );

  /// The line in its answer's colour (grey while it is worked out), the
  /// spot that decides it, and a reach's shade where the ground isn't in
  /// the way.
  List<MapOverlay> _losOverlays() {
    final s = _los;
    final from = s?.from;
    if (s == null || from == null) return const [];
    final out = <MapOverlay>[];
    if (s.mode == LosMode.reach) {
      final r = s.reach;
      if (r != null) {
        if (_losShade.$1 != r) {
          _losShade = (
            r,
            [
              for (final (i, area) in r.areas({
                Verdict.clear,
                Verdict.marginal,
              }).indexed)
                MapPolygon(
                  id: 'los-reach-$i',
                  points: [for (final g in area.outline) latLngOf(g).toOvm()],
                  holes: [
                    for (final hole in area.holes)
                      [for (final g in hole) latLngOf(g).toOvm()],
                  ],
                  fillColor: losReachColor(context).withValues(alpha: 0.45),
                  strokeColor: losReachColor(context),
                  strokeWidth: 1.5,
                ),
            ],
          );
        }
        out.addAll(_losShade.$2);
      }
      out.add(
        MapLine(
          id: 'los-reach-edge',
          points: [
            for (var b = 0; b <= 360; b += 5)
              latLngOf(
                destination(geoOf(from.position), b.toDouble(), s.reachRadiusM),
              ).toOvm(),
          ],
          color: losReachColor(context),
          width: 2,
          pattern: MapLinePattern.dashed,
        ),
      );
    } else if (s.to case final to?) {
      final r = s.currentLine;
      final color = losVerdictColor(context, r?.verdict ?? Verdict.unknown);
      out.add(
        MapLine(
          id: 'los-line',
          points: [from.position.toOvm(), to.position.toOvm()],
          color: color,
          width: 4,
        ),
      );
      final deciding = r?.deciding;
      if (deciding != null &&
          (r!.verdict == Verdict.blocked || r.verdict == Verdict.marginal)) {
        out.add(
          MapMarker(
            id: 'los-deciding',
            position: latLngOf(deciding.position).toOvm(),
            color: color,
            radius: 7,
            interactive: false,
          ),
        );
      }
      if (to.kind == LosPlaceKind.point) {
        out.add(
          MapMarker(
            id: 'los-to',
            position: to.position.toOvm(),
            size: const Size(40, 40),
            anchor: Alignment.bottomCenter,
            interactive: false,
            child: Icon(Icons.location_on, color: Colors.red[600], size: 38),
          ),
        );
      }
    }
    if (from.kind == LosPlaceKind.point) {
      out.add(
        MapMarker(
          id: 'los-from',
          position: from.position.toOvm(),
          color: routeStartColor,
          radius: 7,
          interactive: false,
        ),
      );
    }
    return out;
  }

  /// Whether Route here is on offer at [point] on the map shown: routing
  /// on land, or on the charts water routing.
  bool _canRouteAt(LatLng point) {
    if (_onWater) {
      return context.read<WaterRoutingService?>()?.offeredAt(point.toOvm()) ??
          false;
    }
    final routing = context.read<RoutingService?>();
    return routing != null &&
        routing.available &&
        routing.offeredAt((lat: point.latitude, lon: point.longitude));
  }

  void _routeHere(String name, LatLng to, LatLng? selfPosition) {
    if (_onWater) {
      unawaited(_waterHere(name, to, selfPosition));
    } else {
      _landHere(name, to, selfPosition);
    }
  }

  void _landHere(String name, LatLng to, LatLng? selfPosition) {
    final routing = context.read<RoutingService?>();
    if (routing == null || !routing.hasRoutingData) {
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.route_noData),
      );
      return;
    }
    // One sheet at a time: the route's takes over.
    if (_los != null) _closeLos();
    if (_trace != null) _closeTrace();
    setState(() => _routeTo = (name: name, point: to));
    unawaited(_findRoute(selfPosition));
  }

  void _routeFromHere(LatLng from, LatLng? selfPosition) {
    setState(() {
      if (_onWater) {
        _water.from = from;
      } else {
        _routeFrom = from;
      }
    });
    if (_shownTo != null) {
      unawaited(_findShown(selfPosition));
    } else {
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.route_startSet),
      );
    }
  }

  Future<void> _findRoute(LatLng? selfPosition) async {
    final to = _routeTo;
    final routing = context.read<RoutingService?>();
    if (to == null || routing == null) return;
    final from = _routeFrom ?? selfPosition;
    final generation = ++_routeGeneration;
    if (from == null) {
      setState(() {
        _route = null;
        _routing = false;
        _routeError = context.l10n.route_noStart;
      });
      _keepRoute();
      return;
    }
    setState(() {
      _routing = true;
      _routeError = null;
    });
    _keepRoute();
    final noRoute = context.l10n.route_none;
    final settings = context.read<AppSettingsService>().settings;
    try {
      final r = await routing.route(
        (lat: from.latitude, lon: from.longitude),
        (lat: to.point.latitude, lon: to.point.longitude),
        settings.routePathType,
        options: settings.routeOptions,
      );
      if (!mounted || generation != _routeGeneration) return;
      setState(() {
        _route = r;
        _routing = false;
        _routeFoundFrom = from;
        _routeFoundAt = DateTime.now();
      });
      _keepRoute();
      // Once the sheet is laid out for this route, to fit clear of it.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && generation == _routeGeneration) _fitRoute();
      });
    } on Object catch (e) {
      appLogger.warn('Route failed: $e', tag: 'Routing');
      if (!mounted || generation != _routeGeneration) return;
      setState(() {
        _route = null;
        _routing = false;
        _routeError = noRoute;
      });
    }
  }

  /// A sheet about [point] over a clear map: no dimming, a pin on the point,
  /// and the point clear of the sheet. A search pick goes in the middle of
  /// the map left above the sheet once [centerAfter] (its move) is done; a
  /// point on the map moves only if the sheet would cover it.
  Future<void> _showPointSheet(
    LatLng? point, {
    required WidgetBuilder builder,
    Future<void>? centerAfter,
    bool pin = true,
  }) async {
    setState(() {
      _sheetPoint = point;
      _sheetPin = pin;
    });
    await showModalBottomSheet<void>(
      context: context,
      barrierColor: Colors.transparent,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) => _ReportHeight(
        // The drag handle sits above what the builder gives.
        onHeight: (height) => point == null
            ? null
            : _keepClear(
                point,
                height + kMinInteractiveDimension,
                centerAfter: centerAfter,
              ),
        child: builder(sheetContext),
      ),
    );
    if (mounted && _sheetPoint == point) setState(() => _sheetPoint = null);
  }

  TrexStore? _trexStore;

  /// The route sheet's Save as Trex: the found route kept as a Trex, its
  /// destination a waypoint, the routing data's credits as its source.
  Future<void> _saveRouteAsTrex(
    trax.RouteResult r,
    ({String name, LatLng point}) to,
    TrexStore store,
  ) async {
    final l10n = context.l10n;
    final credits = context.read<RoutingService?>()?.credits ?? const [];
    final saved = await store.addLine(
      l10n.trex_routeName(to.name),
      TrexLine([simplify(r.points, importToleranceM)]),
      [
        TrexEditWaypoint(
          (lat: to.point.latitude, lon: to.point.longitude),
          name: to.name,
        ),
      ],
      source: TrexSource.found,
      sourceText: credits.join('\n'),
    );
    if (!mounted) return;
    showDismissibleSnackBar(
      context,
      content: Text(
        saved == null ? l10n.trex_alreadyKept : l10n.trex_savedAs(saved.name),
      ),
    );
  }

  /// From the radio to the nearest point of the followed Trex, while the
  /// radio is live and more than 100 m off it: the way back.
  ({TrailPoint from, TrailPoint to})? _trexBackTo() {
    final follow = context.read<TrexFollowService?>();
    final p = follow?.progress, here = follow?.here;
    if (follow == null || !follow.live || p == null || here == null) {
      return null;
    }
    return p.offM > 100 ? (from: here, to: p.point) : null;
  }

  /// A waypoint in view above a sheet that covers [covered] of the map.
  void _showTrexWaypoint(TrailPoint p, double covered) =>
      _mapController.fitPoints(
        [LatLng(p.lat, p.lon).toOvm()],
        padding: EdgeInsets.only(bottom: covered),
        maxZoom: max(_mapController.camera?.zoom ?? 14, 14),
      );

  /// A Trex's sheet, the whole Trex in view above it unless [fit] is false
  /// (from the progress bar: the map stays on the radio), or its
  /// [waypoint]. While the sheet is open, the map draws the Trex with its
  /// waypoints.
  void _openTrex(Trex t, {bool fit = true, TrailPoint? waypoint}) {
    final b = t.bounds;
    final height = MediaQuery.sizeOf(context).height;
    if (waypoint != null) {
      _showTrexWaypoint(waypoint, height * 0.5);
    } else if (fit) {
      _mapController.fitPoints(
        [
          LatLng(b.minLat, b.minLon).toOvm(),
          LatLng(b.maxLat, b.maxLon).toOvm(),
        ],
        padding: trexFitAboveSheet(context, _mapKey, height * 0.5),
      );
    }
    final sheet = Object();
    setState(() {
      _trexSheet = sheet;
      _openedTrex = t.id;
    });
    unawaited(
      _showPointSheet(
        null,
        pin: false,
        // Half the screen at most, the rest scrolling, so the map shows.
        builder: (_) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: height * 0.5 - kMinInteractiveDimension,
          ),
          child: TrexSheet(trexId: t.id, onWaypoint: _showTrexWaypoint),
        ),
      ).whenComplete(() {
        // Unless another Trex's sheet has opened since.
        if (mounted && identical(_trexSheet, sheet)) {
          setState(() => _openedTrex = null);
        }
      }),
    );
  }

  /// A Trex photo's sheet, the photo in view above it.
  void _openTrexPhoto(Trex t, TrexPhoto p) {
    unawaited(
      _showPointSheet(
        LatLng(p.position.lat, p.position.lon),
        pin: false,
        builder: (sheetContext) => TrexPhotoSheet(
          trexId: t.id,
          photoId: p.id,
          onOpenTrex: () {
            Navigator.pop(sheetContext);
            _openTrex(t);
          },
        ),
      ),
    );
  }

  /// A Trex's waypoint's sheet, the waypoint in view above it.
  void _openTrexWaypoint(Trex t, TrexWaypoint w) {
    unawaited(
      _showPointSheet(
        LatLng(w.position.lat, w.position.lon),
        pin: false,
        builder: (sheetContext) => TrexWaypointSheet(
          trexId: t.id,
          waypoint: w,
          onOpenTrex: () {
            Navigator.pop(sheetContext);
            _openTrex(t);
          },
        ),
      ),
    );
  }

  /// Moves the map so a sheet [sheetHeight] tall leaves [point] in view.
  Future<void> _keepClear(
    LatLng point,
    double sheetHeight, {
    Future<void>? centerAfter,
  }) async {
    await centerAfter;
    final box = _mapKey.currentContext?.findRenderObject() as RenderBox?;
    if (!mounted || _sheetPoint != point || box == null || !box.hasSize) {
      return;
    }
    // How much of the map's bottom the sheet covers.
    final top = MediaQuery.sizeOf(context).height - sheetHeight;
    final covered = box.localToGlobal(Offset.zero).dy + box.size.height - top;
    if (_cardOf != null) _cardCovered = max(0, covered);
    if (covered <= 0) return;
    if (centerAfter == null) {
      final at = _mapController.toScreen(point.toOvm());
      // The pin stands on the point, so a little room above the sheet will do.
      if (at == null || at.dy < box.size.height - covered - 16) return;
    }
    _mapController.fitPoints(
      [point.toOvm()],
      padding: EdgeInsets.only(bottom: covered),
      maxZoom: _mapController.camera?.zoom,
    );
  }

  /// Goes to [point] at [zoom]. Offline, the map caps the zoom where
  /// nothing is downloaded, and it lifts the cap only once it sees it is
  /// over a downloaded region, so a jump from far away tries again for a
  /// moment.
  Future<void> _moveTo(LatLng point, double zoom) async {
    _mapController.move(point.toOvm(), zoom: zoom);
    for (var i = 0; i < 20 && mounted; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      if ((_mapController.camera?.zoom ?? zoom) >= zoom - 0.01) return;
      _mapController.move(point.toOvm(), zoom: zoom);
    }
  }

  /// Shows the whole route, clear of the map's buttons and the route sheet.
  void _fitRoute() {
    final r = _route, to = _routeTo;
    if (r == null || to == null) return;
    _mapController.fitPoints([
      for (final p in r.points) LatLng(p.lat, p.lon).toOvm(),
      to.point.toOvm(),
    ], padding: _routePadding(_sheetKey.currentState));
  }

  /// Room around a route fitted on the map: clear of the map's buttons and
  /// of [sheet].
  EdgeInsets _routePadding(RouteSheetState? sheet) => EdgeInsets.fromLTRB(
    48,
    48,
    48 + MapControls.width,
    // A sheet over most of the map still leaves the route some of it.
    sheet == null
        ? 48
        : max(48, min(sheet.restHeight() + 48, sheet.room - 120)),
  );

  void _clearRoute() {
    setState(() {
      _routeGeneration++;
      _routeTo = null;
      _routeFrom = null;
      _route = null;
      _routeFoundFrom = null;
      _routeFoundAt = null;
      _routing = false;
      _routeError = null;
    });
    _keepRoute();
  }

  /// Keeps the route for the Map tab: the quick switch puts another screen
  /// in its place, and Back from a map over a chat leaves the route there.
  /// One still being found is found again then. A map under another one
  /// that has kept a route since leaves that route.
  void _keepRoute() {
    if (widget.pickPosition) return;
    if (!(_pageRoute?.isCurrent ?? true) &&
        !identical(_viewState.mapRoute, _keptRoute)) {
      return;
    }
    final to = _routeTo;
    _viewState.mapRoute = _keptRoute = to == null
        ? null
        : (
            name: to.name,
            to: to.point.toOvm(),
            from: _routeFrom?.toOvm(),
            result: _routing ? null : _route,
            foundFrom: _routeFoundFrom?.toOvm(),
            foundAt: _routeFoundAt,
          );
    _viewState.mapRouteSeen = _isMapTab;
  }

  Widget _buildRouteSheet(
    AppSettingsService settingsService,
    LatLng? selfPosition, {
    required bool side,
  }) {
    final settings = settingsService.settings;
    final from = _routeFrom;
    final foundFrom = _routeFoundFrom;
    final movedAway =
        from == null &&
        _route != null &&
        foundFrom != null &&
        selfPosition != null &&
        const Distance().as(LengthUnit.Meter, foundFrom, selfPosition) > 100;
    return RouteSheet(
      key: side ? null : _sheetKey,
      destination: _routeTo!.name,
      start: from == null
          ? null
          : positionLines(
              from.latitude,
              from.longitude,
              coordFormatOf(settings),
            ).first,
      positionMayBeOld: _connector.selfPositionMayBeOld,
      positionKnownAt: _connector.selfGpsChangedAt,
      youWereAt: movedAway ? _routeFoundAt : null,
      dataDate: context.read<RoutingService?>()?.dataDate,
      onUseMyPosition: () {
        setState(() => _routeFrom = null);
        unawaited(_findRoute(selfPosition));
      },
      pathType: settings.routePathType,
      onPathType: (type) async {
        await settingsService.setRoutePathType(type);
        unawaited(_findRoute(selfPosition));
      },
      options: settings.routeOptions,
      onOptions: (options) async {
        await settingsService.setRouteOptions(options);
        unawaited(_findRoute(selfPosition));
      },
      result: _route,
      loading: _routing,
      error: _routeError,
      units: settings.unitSystem,
      onClose: _clearRoute,
      onOtherApp: () {
        final to = _routeTo;
        if (to == null) return;
        unawaited(LinkHandler.openInMapsApp(context, to.point, label: to.name));
      },
      actions: [
        if ((_route, _routeTo, context.read<TrexStore?>()) case (
          final r?,
          final to?,
          final store?,
        ) when !_routing)
          (
            icon: trexIcon,
            label: context.l10n.trex_saveRoute,
            onPressed: () => unawaited(_saveRouteAsTrex(r, to, store)),
          ),
        if ((_route, _routeTo) case (final r?, final to?)
            when !r.reachesDestination && _waterOfferedAt(to.point))
          (
            icon: Icons.directions_boat_outlined,
            label: context.l10n.route_onWater,
            onPressed: () => unawaited(_routeOnOtherMap(to, selfPosition)),
          ),
      ],
      side: side,
      // With no quick-switch bar under the map, the sheet reaches the
      // screen's edge.
      bottomInset: side || !_overScreen
          ? 0
          : MediaQuery.paddingOf(context).bottom,
    );
  }

  List<MapOverlay> _routeOverlays() {
    final to = _routeTo;
    if (to == null) return const [];
    final r = _route;
    final color = routeColor(context);
    final start = _routeFoundFrom;
    return [
      if (r != null) ...[
        if (r.startsOffPath && start != null)
          MapLine(
            id: 'route-start-gap',
            points: [
              start.toOvm(),
              LatLng(r.points.first.lat, r.points.first.lon).toOvm(),
            ],
            color: color,
            width: 2,
            pattern: MapLinePattern.dotted,
          ),
        if (!r.reachesDestination)
          MapLine(
            id: 'route-rest',
            points: [
              LatLng(r.points.last.lat, r.points.last.lon).toOvm(),
              to.point.toOvm(),
            ],
            color: color,
            width: 2,
            pattern: MapLinePattern.dotted,
          ),
        MapLine(
          id: 'route',
          points: [for (final p in r.points) LatLng(p.lat, p.lon).toOvm()],
          color: color.withValues(alpha: 0.85),
          width: 5,
        ),
        MapMarker(
          id: 'route-start',
          position: LatLng(r.points.first.lat, r.points.first.lon).toOvm(),
          color: routeStartColor,
          radius: 7,
          interactive: false,
        ),
      ],
      MapMarker(
        id: 'route-end',
        position: to.point.toOvm(),
        color: const Color(0xFFC62828),
        radius: 7,
        interactive: false,
      ),
    ];
  }

  /// Whether a chart area at [point] has water routing, on the device or
  /// to download, for a route on land that can't reach it.
  bool _waterOfferedAt(LatLng point) =>
      context.read<WaterRoutingService?>()?.areaAt(point.toOvm()) != null;

  /// The other map's route to where the one shown can't reach: the land
  /// map's from the charts, the charts' from a land map. Each map's route
  /// keeps its own start.
  Future<void> _routeOnOtherMap(
    ({String name, LatLng point}) to,
    LatLng? selfPosition,
  ) async {
    final toWater = !_onWater;
    await context.read<AppSettingsService>().setMapType(
      toWater ? MapType.charts.name : _landMapType.name,
    );
    if (!mounted) return;
    if (toWater) {
      await _waterHere(to.name, to.point, selfPosition);
    } else {
      _landHere(to.name, to.point, selfPosition);
    }
  }

  Future<void> _waterHere(String name, LatLng to, LatLng? selfPosition) async {
    final water = context.read<WaterRoutingService?>();
    if (water == null || !water.hasRoutingData) {
      final area = water?.areaAt(to.toOvm());
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.water_noData),
        action: area == null
            ? null
            : SnackBarAction(
                label: context.l10n.navigate_showDownload,
                onPressed: () => _showWaterDownload(area.packRegion),
              ),
      );
      return;
    }
    if (!await askWaterBoatIfNeeded(context, notices: water.notices) ||
        !mounted) {
      return;
    }
    // One sheet at a time: the trip's takes over.
    if (_los != null) _closeLos();
    if (_trace != null) _closeTrace();
    setState(() => _water.to = (name: name, point: to));
    unawaited(_findWaterRoute(selfPosition));
  }

  /// Offline maps on the charts, with [area]'s water routing ticked.
  void _showWaterDownload(String? area) => unawaited(
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => area == null
            ? const OfflineMapsScreen(initialTab: OfflineMapsTab.charts)
            : OfflineMapsScreen(initialWaterRouting: area),
      ),
    ),
  );

  Future<void> _findWaterRoute(LatLng? selfPosition) async {
    final w = _water;
    final to = w.to;
    final water = context.read<WaterRoutingService?>();
    if (to == null || water == null) return;
    final from = w.from ?? selfPosition;
    final generation = ++w.generation;
    final l10n = context.l10n;
    if (from == null) {
      setState(() {
        w.trip = null;
        w.finding = false;
        w.error = l10n.route_noStart;
        w.problem = null;
      });
      _keepWaterRoute();
      return;
    }
    setState(() {
      w.finding = true;
      w.error = null;
      w.problem = null;
    });
    _keepWaterRoute();
    final boat = context.read<AppSettingsService>().settings.waterRouteOptions;
    try {
      final trip = await water.route(
        (lat: from.latitude, lon: from.longitude),
        (lat: to.point.latitude, lon: to.point.longitude),
        options: boat,
      );
      if (!mounted || generation != w.generation) return;
      setState(() {
        w.trip = trip;
        w.finding = false;
        w.foundFrom = from;
        w.foundAt = DateTime.now();
      });
      _keepWaterRoute();
      // Once the sheet is laid out for this trip, to fit clear of it.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && generation == w.generation && _onWater) {
          _fitWaterRoute();
        }
      });
    } on Object catch (e) {
      appLogger.warn('Water route failed: $e', tag: 'Routing');
      if (!mounted || generation != w.generation) return;
      final problem = e is WaterRoutingException ? e.problem : null;
      setState(() {
        w.trip = null;
        w.finding = false;
        w.problem = problem;
        w.error = switch (problem) {
          WaterRoutingProblem.noTiles => l10n.water_noTiles,
          WaterRoutingProblem.mixedBuilds => l10n.water_mixedBuilds,
          WaterRoutingProblem.noWater => l10n.water_noWater,
          null => l10n.route_none,
        };
      });
    }
  }

  void _fitWaterRoute() {
    final trip = _water.trip, to = _water.to;
    if (trip == null || to == null) return;
    _mapController.fitPoints([
      for (final p in trip.waypoints) LatLng(p.lat, p.lon).toOvm(),
      to.point.toOvm(),
    ], padding: _routePadding(_waterSheetKey.currentState));
  }

  void _clearWaterRoute() {
    setState(_water.clear);
    _keepWaterRoute();
  }

  /// Keeps the trip on the water for the Map tab, as [_keepRoute] keeps the
  /// route on land.
  void _keepWaterRoute() {
    if (widget.pickPosition) return;
    final w = _water;
    if (!(_pageRoute?.isCurrent ?? true) &&
        !identical(_viewState.mapWaterRoute, w.kept)) {
      return;
    }
    final to = w.to;
    _viewState.mapWaterRoute = w.kept = to == null
        ? null
        : (
            name: to.name,
            to: to.point.toOvm(),
            from: w.from?.toOvm(),
            result: w.finding ? null : w.trip,
            foundFrom: w.foundFrom?.toOvm(),
            foundAt: w.foundAt,
          );
    _viewState.mapWaterRouteSeen = _isMapTab;
  }

  Widget _buildWaterSheet(
    AppSettingsService settingsService,
    LatLng? selfPosition, {
    required bool side,
  }) {
    final settings = settingsService.settings;
    final l10n = context.l10n;
    final water = context.read<WaterRoutingService?>();
    final routing = context.read<RoutingService?>();
    final w = _water;
    final to = w.to!;
    final from = w.from;
    final foundFrom = w.foundFrom;
    final movedAway =
        from == null &&
        w.trip != null &&
        foundFrom != null &&
        selfPosition != null &&
        const Distance().as(LengthUnit.Meter, foundFrom, selfPosition) > 100;
    // Short of the place, or no water there: the land map's route where it
    // has one. Routing missing at an end: its download.
    final short =
        w.trip?.endsShort != null ||
        w.problem == WaterRoutingProblem.noTiles ||
        w.problem == WaterRoutingProblem.noWater;
    final missing = [
      for (final p in [to.point, ?(from ?? selfPosition)])
        if (water?.areaAt(p.toOvm()) case final area?
            when !water!.isInstalled(area.packRegion))
          area.packRegion,
    ].firstOrNull;
    return RouteSheet.water(
      key: side ? null : _waterSheetKey,
      destination: to.name,
      start: from == null
          ? null
          : positionLines(
              from.latitude,
              from.longitude,
              coordFormatOf(settings),
            ).first,
      positionMayBeOld: _connector.selfPositionMayBeOld,
      positionKnownAt: _connector.selfGpsChangedAt,
      youWereAt: movedAway ? w.foundAt : null,
      onUseMyPosition: () {
        setState(() => w.from = null);
        unawaited(_findWaterRoute(selfPosition));
      },
      water: WaterRouteBody(
        boat: settings.waterRouteOptions,
        onBoat: (boat) async {
          await settingsService.setWaterRouteOptions(boat);
          unawaited(_findWaterRoute(selfPosition));
        },
        trip: w.trip,
        notices: water?.notices ?? const [],
      ),
      loading: w.finding,
      error: w.error,
      units: settings.unitSystem,
      onClose: _clearWaterRoute,
      actions: [
        if (short &&
            routing != null &&
            routing.available &&
            routing.offeredAt((
              lat: to.point.latitude,
              lon: to.point.longitude,
            )))
          (
            icon: Icons.directions_outlined,
            label: l10n.route_onLand,
            onPressed: () => unawaited(_routeOnOtherMap(to, selfPosition)),
          ),
        if (w.problem == WaterRoutingProblem.mixedBuilds ||
            (w.problem == WaterRoutingProblem.noTiles && missing != null))
          (
            icon: Icons.download_outlined,
            label: l10n.navigate_showDownload,
            onPressed: () => _showWaterDownload(missing),
          ),
      ],
      side: side,
      // With no quick-switch bar under the map, the sheet reaches the
      // screen's edge.
      bottomInset: side || !_overScreen
          ? 0
          : MediaQuery.paddingOf(context).bottom,
    );
  }

  /// The trip on the water, on the chart in its own colour: dotted from
  /// the point picked to where it starts, and on from where it ends to the
  /// place asked for.
  List<MapOverlay> _waterOverlays({required bool darkMap}) {
    final to = _water.to;
    if (to == null) return const [];
    final trip = _water.trip;
    final color = waterRouteColor(darkMap: darkMap);
    final points = [
      for (final p in trip?.waypoints ?? const <({double lat, double lon})>[])
        LatLng(p.lat, p.lon).toOvm(),
    ];
    return [
      if (trip != null && points.length > 1) ...[
        if (trip.from.movedM > 1)
          MapLine(
            id: 'route-start-gap',
            points: [
              LatLng(trip.from.asked.lat, trip.from.asked.lon).toOvm(),
              points.first,
            ],
            color: color,
            width: 2,
            pattern: MapLinePattern.dotted,
          ),
        if (trip.endsShort != null || trip.to.movedM > 1)
          MapLine(
            id: 'route-rest',
            points: [points.last, to.point.toOvm()],
            color: color,
            width: 2,
            pattern: MapLinePattern.dotted,
          ),
        MapLine(
          id: 'route',
          points: points,
          color: color.withValues(alpha: 0.85),
          width: 5,
        ),
        MapMarker(
          id: 'route-start',
          position: points.first,
          color: routeStartColor,
          radius: 7,
          interactive: false,
        ),
      ],
      MapMarker(
        id: 'route-end',
        position: to.point.toOvm(),
        color: const Color(0xFFC62828),
        radius: 7,
        interactive: false,
      ),
    ];
  }

  Future<void> _openSearch(
    MeshCoreConnector connector,
    LatLng? selfPosition,
    UnitSystem units,
  ) async {
    final camera = _mapController.camera;
    final near = selfPosition != null
        ? GeoPoint(selfPosition.latitude, selfPosition.longitude)
        : camera == null
        ? null
        : GeoPoint(camera.center.latitude, camera.center.longitude);
    final pick = await Navigator.push<MapSearchPick>(
      context,
      MaterialPageRoute(
        builder: (_) => MapSearchScreen(
          regions: context.read<PoiService?>()?.regions ?? const [],
          near: near,
          units: units,
          areaOf: context.read<PoiService?>()?.areaOf,
          states: context.read<WorldPlacesService?>(),
        ),
      ),
    );
    if (pick == null || !mounted) return;
    final region = pick.region;
    final detail = pick.placeId == null || region == null
        ? null
        : await region.detail(pick.placeId!);
    if (!mounted) return;
    await _goTo(
      pick.name,
      LatLng(pick.point.lat, pick.point.lon),
      region,
      detail,
      connector,
      selfPosition,
      units,
    );
  }

  /// Moves to a search pick or a link in a place's text and opens its
  /// sheet: a place's own, or the position's.
  Future<void> _goTo(
    String name,
    LatLng point,
    PoiRegion? region,
    PlaceDetail? detail,
    MeshCoreConnector connector,
    LatLng? selfPosition,
    UnitSystem units,
  ) async {
    final moved = _moveTo(point, 15);
    if (detail == null || region == null) {
      _showShareMarkerAtPositionSheet(
        context: context,
        connector: connector,
        position: point,
        selfPosition: selfPosition,
        title: name,
        centerAfter: moved,
      );
      return;
    }
    await _showPlaceSheet(
      detail,
      region,
      connector,
      selfPosition,
      units,
      centerAfter: moved,
    );
  }

  Future<void> _openPlace(
    MapPlace p,
    MeshCoreConnector connector,
    LatLng? selfPosition,
    UnitSystem units,
  ) async {
    final detail = await p.region.detail(p.place.id);
    if (detail == null || !mounted) return;
    await _showPlaceSheet(detail, p.region, connector, selfPosition, units);
  }

  Future<void> _openLink(
    PoiRegion region,
    SummaryLink link,
    MeshCoreConnector connector,
    LatLng? selfPosition,
    UnitSystem units,
  ) async {
    if (link.feature) {
      final f = await region.feature(link.id);
      if (f == null || !mounted) return;
      await _goTo(
        f.name,
        LatLng(f.lat, f.lon),
        region,
        null,
        connector,
        selfPosition,
        units,
      );
      return;
    }
    final detail = await region.detail(link.id);
    if (detail == null || !mounted) return;
    await _goTo(
      detail.place.name,
      LatLng(detail.place.lat, detail.place.lon),
      region,
      detail,
      connector,
      selfPosition,
      units,
    );
  }

  Future<void> _showPlaceSheet(
    PlaceDetail detail,
    PoiRegion region,
    MeshCoreConnector connector,
    LatLng? selfPosition,
    UnitSystem units, {
    Future<void>? centerAfter,
  }) async {
    final point = LatLng(detail.place.lat, detail.place.lon);
    // An unnamed place goes by its kind ("Toilets").
    final name = detail.place.name.isEmpty
        ? poiKindLabel(context.l10n, detail.place.kind)
        : detail.place.name;
    final canRoute = _canRouteAt(point);
    await _showPointSheet(
      point,
      centerAfter: centerAfter,
      builder: (sheetContext) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.5,
        minChildSize: 0.25,
        maxChildSize: 0.9,
        builder: (_, controller) => PlaceSheet(
          detail: detail,
          format: coordFormatOf(context.read<AppSettingsService>().settings),
          units: units,
          controller: controller,
          onRoute: canRoute
              ? () {
                  Navigator.pop(sheetContext);
                  _routeHere(name, point, selfPosition);
                }
              : null,
          onShare: () {
            Navigator.pop(sheetContext);
            _shareMarker(
              context: context,
              connector: connector,
              position: point,
              title: name,
            );
          },
          onLink: (link) {
            Navigator.pop(sheetContext);
            _openLink(region, link, connector, selfPosition, units);
          },
        ),
      ),
    );
  }

  /// The same Location dialog as the composer's tray (position, title,
  /// note), then who gets it.
  Future<void> _shareMarker({
    required BuildContext context,
    required MeshCoreConnector connector,
    required LatLng position,
    String? title,
  }) async {
    if (!connector.isConnected) {
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.map_connectToShareMarkers),
      );
      return;
    }
    final message = await StructuredMessageDialogs.location(
      context,
      position: position,
      title: title,
      action: context.l10n.common_continue,
    );
    if (message == null || !mounted) return;
    await _showRecipientSheet(
      // ignore: use_build_context_synchronously
      context: context,
      connector: connector,
      markerText: message.toWire(),
    );
  }

  /// Who a shared marker can go to: the chats the Chats screen lists,
  /// newest first, then the favourites it leaves out (owner, 2026-10-27).
  /// A tap sends it at once; the Public channel asks first.
  Future<void> _showRecipientSheet({
    required BuildContext context,
    required MeshCoreConnector connector,
    required String markerText,
  }) async {
    if (!connector.isLoadingChannels && connector.channels.isEmpty) {
      connector.getChannels();
    }
    final drafts = context.read<UiViewStateService>().drafts;
    var query = '';

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          return Consumer<MeshCoreConnector>(
            builder: (consumerContext, liveConnector, child) {
              final (chats, favorites) = _shareTargets(
                liveConnector,
                drafts,
                context.l10n,
              );
              bool shown(_ShareTarget target) {
                if (query.isEmpty) return true;
                final contact = target.contact;
                return contact != null
                    ? matchesContactQuery(contact, query)
                    : target.name(context.l10n).toLowerCase().contains(query);
              }

              Widget header(String text) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text(
                  text,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              );
              Widget tile(_ShareTarget target) => ListTile(
                leading: Icon(target.icon, color: target.color),
                title: Text(
                  target.name(context.l10n),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: target.channel?.isPublicChannel ?? false
                    ? Text(context.l10n.channels_publicChannel)
                    : null,
                onTap: () {
                  Navigator.pop(sheetContext);
                  unawaited(
                    _sendMarker(context, liveConnector, target, markerText),
                  );
                },
              );
              final shownChats = chats.where(shown).toList();
              final shownFavorites = favorites.where(shown).toList();
              // Above the keyboard while the search is typed in.
              return Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
                ),
                child: SafeArea(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                          child: TextField(
                            decoration: InputDecoration(
                              hintText:
                                  context.l10n.contacts_searchContactsNoNumber,
                              prefixIcon: const Icon(Icons.search),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                            onChanged: (value) {
                              setSheetState(() {
                                query = value.toLowerCase();
                              });
                            },
                          ),
                        ),
                        if (liveConnector.isLoadingChannels)
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: LinearProgressIndicator(),
                          ),
                        if (shownChats.isNotEmpty) ...[
                          header(context.l10n.chats_title),
                          ...shownChats.map(tile),
                        ],
                        if (shownFavorites.isNotEmpty) ...[
                          header(context.l10n.listFilter_favorites),
                          ...shownFavorites.map(tile),
                        ],
                        if (shownChats.isEmpty && shownFavorites.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(context.l10n.chat_searchNoMatches),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// The Chats screen's list, newest first (its rule: a contact or room
  /// with a message or a draft, and every channel), then the favourites it
  /// leaves out, by name. Repeaters and sensors take no text.
  static (List<_ShareTarget>, List<_ShareTarget>) _shareTargets(
    MeshCoreConnector connector,
    Map<String, String> drafts,
    AppLocalizations l10n,
  ) {
    bool takesText(Contact c) => c.type == advTypeChat || c.type == advTypeRoom;
    final now = DateTime.now().microsecondsSinceEpoch;
    final chats = <(int, _ShareTarget)>[];
    final listed = <String>{};
    for (final contact in connector.contacts) {
      if (!takesText(contact)) continue;
      final hasMessage = connector.latestContactMessage(contact) != null;
      final hasDraft = drafts[contact.publicKeyHex]?.isNotEmpty ?? false;
      if (!hasMessage && !hasDraft) continue;
      listed.add(contact.publicKeyHex);
      // A chat with only a draft sits on top, as on the Chats screen.
      final sortKey = hasMessage
          ? connector.latestContactArrivalUs(contact)
          : now;
      chats.add((sortKey, _ShareTarget.contact(contact)));
    }
    for (final channel in connector.channels) {
      if (channel.isEmpty) continue;
      final sortKey = connector.latestChannelMessage(channel) == null
          ? 0
          : connector.latestChannelSortUs(channel);
      chats.add((sortKey, _ShareTarget.channel(channel)));
    }
    chats.sort((a, b) => b.$1.compareTo(a.$1));
    final favorites = [
      for (final contact in connector.contacts)
        if (contact.isFavorite &&
            takesText(contact) &&
            !listed.contains(contact.publicKeyHex))
          _ShareTarget.contact(contact),
    ]..sort(
        (a, b) =>
            a.name(l10n).toLowerCase().compareTo(b.name(l10n).toLowerCase()),
      );
    return ([for (final (_, target) in chats) target], favorites);
  }

  /// Sends a shared marker to [target], unless it is too long for it.
  Future<void> _sendMarker(
    BuildContext context,
    MeshCoreConnector connector,
    _ShareTarget target,
    String text,
  ) async {
    final channel = target.channel;
    final contact = target.contact;
    final int maxBytes;
    final String outbound;
    if (channel != null) {
      maxBytes = connector.channelMessageMaxBytes(channel);
      outbound = connector.prepareChannelOutboundText(channel.index, text);
    } else {
      maxBytes = contact!.type == advTypeRoom
          ? maxRoomMessageBytes()
          : maxContactMessageBytes();
      outbound = connector.prepareContactOutboundText(contact, text);
    }
    if (utf8.encode(outbound).length > maxBytes) {
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.chat_messageTooLong(maxBytes)),
      );
      return;
    }
    if (channel == null) {
      unawaited(connector.sendMessage(contact!, text));
      return;
    }
    if (channel.isPublicChannel &&
        !await _confirmPublicShare(context, target.name(context.l10n))) {
      return;
    }
    unawaited(connector.sendChannelMessage(channel, text));
  }

  bool _isPublicChannel(Channel channel) {
    return channel.isPublicChannel;
  }

  Future<bool> _confirmPublicShare(
    BuildContext context,
    String channelLabel,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.map_publicLocationShare),
        content: Text(
          context.l10n.map_publicLocationShareConfirm(channelLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.l10n.common_share),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// The layers sheet's Nodes section: which kinds of node show.
  Widget _nodeLayers(BuildContext context) {
    final l10n = context.l10n;
    final service = context.watch<AppSettingsService>();
    final settings = service.settings;
    final background = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget badge(Color color, IconData icon) => ColoredBox(
      color: background,
      child: Center(child: _nodeDot(color, icon)),
    );
    return MapLayerSection(
      title: l10n.mapLayers_nodes,
      children: [
        MapLayerTile(
          picture: badge(_getNodeColor(advTypeRepeater), Icons.router),
          label: l10n.map_repeaters,
          selected: settings.mapShowRepeaters,
          onTap: () => service.setMapShowRepeaters(!settings.mapShowRepeaters),
        ),
        MapLayerTile(
          picture: badge(_getNodeColor(advTypeChat), Icons.person),
          label: l10n.map_chatNodes,
          selected: settings.mapShowChatNodes,
          onTap: () => service.setMapShowChatNodes(!settings.mapShowChatNodes),
        ),
        MapLayerTile(
          picture: badge(_getNodeColor(advTypeRoom), Icons.meeting_room),
          label: l10n.map_otherNodes,
          selected: settings.mapShowOtherNodes,
          onTap: () =>
              service.setMapShowOtherNodes(!settings.mapShowOtherNodes),
        ),
        MapLayerTile(
          picture: badge(Colors.orange, Icons.flag),
          label: l10n.mapLayers_pins,
          selected: settings.mapShowMarkers,
          onTap: () => service.setMapShowMarkers(!settings.mapShowMarkers),
        ),
        MapLayerTile(
          picture: badge(
            Colors.grey.withValues(alpha: 0.55),
            Icons.not_listed_location,
          ),
          label: l10n.mapLayers_guessed,
          selected: settings.mapShowGuessedLocations,
          onTap: () => service.setMapShowGuessedLocations(
            !settings.mapShowGuessedLocations,
          ),
        ),
      ],
    );
  }

  void _showFilterDialog(
    BuildContext context,
    AppSettingsService settingsService,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.map_filterNodes),
        contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        content: SingleChildScrollView(
          child: Consumer<AppSettingsService>(
            builder: (consumerContext, service, child) {
              final settings = service.settings;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CheckboxListTile(
                    title: Text(context.l10n.map_showDiscoveryContacts),
                    value: settings.mapShowDiscoveryContacts,
                    onChanged: (value) {
                      service.setMapShowDiscoveryContacts(value ?? true);
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                  CheckboxListTile(
                    title: Text(context.l10n.map_showOverlaps),
                    value: settings.mapShowOverlaps,
                    onChanged: (value) {
                      service.setMapShowOverlaps(value ?? true);
                    },
                    contentPadding: EdgeInsets.zero,
                  ),

                  const SizedBox(height: 16),
                  Text(
                    context.l10n.map_keyPrefix,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    title: Text(context.l10n.map_filterByKeyPrefix),
                    value: settings.mapKeyPrefixEnabled,
                    onChanged: (value) {
                      service.setMapKeyPrefixEnabled(value ?? false);
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                  TextFormField(
                    initialValue: settings.mapKeyPrefix,
                    enabled: settings.mapKeyPrefixEnabled,
                    decoration: InputDecoration(
                      labelText: context.l10n.map_publicKeyPrefix,
                      hintText: context.l10n.map_publicKeyPrefixHint,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (value) {
                      service.setMapKeyPrefix(value);
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.map_lastSeenTime,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getTimeFilterLabel(settings.mapTimeFilterHours),
                    style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                  ),
                  Slider(
                    value: _hoursToSliderValue(settings.mapTimeFilterHours),
                    min: 0,
                    max: 100,
                    divisions: 100,
                    onChanged: (value) {
                      final hours = _sliderValueToHours(value);
                      service.setMapTimeFilterHours(hours);
                    },
                  ),
                  CheckboxListTile(
                    title: Text(context.l10n.map_timeFilterPins),
                    value: settings.mapTimeFilterPins,
                    onChanged: (value) {
                      service.setMapTimeFilterPins(value ?? false);
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.l10n.common_close),
          ),
        ],
      ),
    );
  }

  // Convert hours to slider value (0-100) with exponential scaling
  double _hoursToSliderValue(double hours) {
    if (hours == 0) return 100; // All time

    // Map hours exponentially
    // 0-24h: 0-40
    // 24h-7d: 40-60
    // 7d-30d: 60-80
    // 30d-6mo: 80-99
    // All time: 100

    if (hours <= 24) {
      return (hours / 24) * 40;
    } else if (hours <= 168) {
      // 7 days
      return 40 + ((hours - 24) / (168 - 24)) * 20;
    } else if (hours <= 720) {
      // 30 days
      return 60 + ((hours - 168) / (720 - 168)) * 20;
    } else if (hours <= 4380) {
      // 6 months
      return 80 + ((hours - 720) / (4380 - 720)) * 19;
    } else {
      return 100;
    }
  }

  // Convert slider value (0-100) to hours with exponential scaling
  double _sliderValueToHours(double value) {
    if (value >= 99.5) return 0; // All time

    if (value <= 40) {
      return max(0.25, (value / 40) * 24); // 15 minutes - 24 hours
    } else if (value <= 60) {
      return 24 + ((value - 40) / 20) * (168 - 24); // 1-7 days
    } else if (value <= 80) {
      return 168 + ((value - 60) / 20) * (720 - 168); // 7-30 days
    } else {
      return 720 + ((value - 80) / 19) * (4380 - 720); // 30 days - 6 months
    }
  }

  String _getTimeFilterLabel(double hours) {
    if (hours == 0) return context.l10n.time_allTime;

    if (hours < 1) {
      return '${(hours * 60).round()} ${context.l10n.time_minutes}';
    } else if (hours < 24) {
      final h = hours.round();
      return '$h ${h == 1 ? context.l10n.time_hour : context.l10n.time_hours}';
    } else if (hours < 168) {
      final days = (hours / 24).round();
      return '$days ${days == 1 ? context.l10n.time_day : context.l10n.time_days}';
    } else if (hours < 720) {
      final weeks = (hours / 168).round();
      return '$weeks ${weeks == 1 ? context.l10n.time_week : context.l10n.time_weeks}';
    } else if (hours < 4380) {
      final months = (hours / 730).round();
      return '$months ${months == 1 ? context.l10n.time_month : context.l10n.time_months}';
    } else {
      return context.l10n.time_allTime;
    }
  }

  /// A node tapped while a trace is put together. Any node that forwards
  /// packets passes a trace on: a repeater, and a room server or sensor
  /// with forwarding turned on ([PathTraceSession]). A chat contact does
  /// not, and none is shown while the sheet is open.
  void _addToPath(BuildContext context, Contact contact, {LatLng? position}) {
    if (contact.type == advTypeChat) return;
    // While a trace is out the sheet shows how it goes, not the way.
    if (_traceRun != null) return;
    _trace?.tap(contact, guessed: position);
  }

  /// The trace sheet with [contact] as where the trace goes, and the trace
  /// sent when Pathfinder has a way to it: "Pathfinder trace" on a node's
  /// card.
  void _traceTo(Contact contact, {LatLng? guessed}) {
    if (_trace != null) _closeTrace();
    _startPath();
    _trace!.tap(contact, guessed: guessed);
    // No way known after all: the sheet says so, and nothing is sent.
    if (_trace!.plan != null) _runTrace();
  }

  /// Moves the map to show the way of the trace that is out, when its
  /// repeaters have places.
  void _fitTrace() {
    void fit() {
      if (!mounted || _traceRun == null) return;
      final connector = _connector;
      final me =
          connector.hasValidLocation(
            connector.selfLatitude,
            connector.selfLongitude,
          )
          ? LatLng(connector.selfLatitude!, connector.selfLongitude!)
          : null;
      final points = [
        for (final overlay in _traceOverlays(me))
          if (overlay is MapLine) ...overlay.points,
      ];
      if (points.length < 2) return;
      _mapController.fitPoints(
        points,
        padding: EdgeInsets.fromLTRB(
          48,
          48,
          48 + MapControls.width,
          48 + _losCovered.value,
        ),
        maxZoom: 15,
      );
    }

    // Now, and once more when the sheet has said how tall it is: the way
    // is then shown clear of it.
    late final VoidCallback covered;
    covered = () {
      if (_losCovered.value <= 0) return;
      _losCovered.removeListener(covered);
      fit();
    };
    _losCovered.addListener(covered);
    WidgetsBinding.instance.addPostFrameCallback((_) => fit());
  }

  String _graphHash(PathGraph graph, Contact c) => PathHelper.hopHex(
    PathHelper.pubKeyPrefix(c.publicKey, stride: graph.hashWidthBytes),
  );

  /// Opens the path trace sheet (owner, 2026-11-29: a sheet as line of
  /// sight has, in place of a card of buttons with no words on them).
  void _startPath() {
    if (_los != null) _closeLos();
    _trace?.dispose();
    final pathGraph = context.read<PathGraphService>();
    final session = PathTraceSession(
      radioWidth: _connector.pathHashByteWidth,
      graphOf: () => pathGraph.isRunning ? pathGraph.graph : null,
    )..addListener(_onTrace);
    _losCovered.value = 0;
    setState(() => _trace = session);
  }

  void _closeTrace() {
    _traceRun?.dispose();
    _traceRun = null;
    _traceChosenKey = null;
    _trace?.dispose();
    _losCovered.value = 0;
    setState(() => _trace = null);
  }

  /// The way changed: its line on the map follows.
  void _onTrace() {
    if (mounted) setState(() {});
  }

  /// A repeater by the code Pathfinder knows it by. Two can share a code,
  /// so one chosen, by its whole key, comes first: picked on the map, or
  /// in Pathfinder ([_traceChosenKey]). Then the one Pathfinder heard
  /// advertise with the code ([_advertOf]); only a code it has no key for
  /// takes the first repeater with it.
  Contact? _repeaterWithCode(String code, int width) {
    final want = code.toUpperCase();
    bool coded(Contact c) =>
        c.publicKey.length >= width &&
        PathHelper.hopHex(PathHelper.pubKeyPrefix(c.publicKey, stride: width))
                .toUpperCase() ==
            want;
    for (final stop in _trace?.picked ?? const <PathTraceStop>[]) {
      if (stop.contact case final c? when coded(c)) return c;
    }
    final contacts = _connector.allContacts;
    for (final c in contacts) {
      if (c.publicKeyHex == _traceChosenKey && coded(c)) return c;
    }
    if (_advertOf(code, width)?.key case final key?) {
      for (final c in contacts) {
        if (c.publicKeyHex == key) return c;
      }
      return null;
    }
    for (final c in contacts) {
      if (c.type == advTypeRepeater && coded(c)) return c;
    }
    return null;
  }

  /// What Pathfinder, while it runs, heard [code] advertise as: its key,
  /// name and place.
  ({String? key, String? name, LatLng? place})? _advertOf(
    String code,
    int width,
  ) {
    final graph = _trace?.graphOf();
    if (graph == null || graph.hashWidthBytes != width) return null;
    final node = graph.snapshot().nodes[code.toUpperCase()];
    if (node == null) return null;
    return (
      key: node.pubkey?.toLowerCase(),
      name: node.name,
      place: node.lat != null && node.lon != null
          ? LatLng(node.lat!, node.lon!)
          : null,
    );
  }

  Widget _buildTraceSheet({required bool side}) => PathTraceSheet(
    key: side ? null : _traceKey,
    session: _trace!,
    side: side,
    onClose: _closeTrace,
    onTrace: _runTrace,
    nodes: _traceNodes,
    run: _traceRun,
    onTraceAgain: _traceAgain,
    // A way that came from another screen has no stops to change here.
    onChangeWay: _trace!.picked.isEmpty ? null : _changeTraceWay,
    onChooseOwnWay: _chooseTraceWay,
    spreadingFactor: _connector.currentSf,
    nameOf: (code, width) =>
        _repeaterWithCode(code, width)?.name ?? _advertOf(code, width)?.name,
    onHeight: side ? null : (height) => _losCovered.value = height,
    bottomInset: side || !_overScreen
        ? 0
        : MediaQuery.paddingOf(context).bottom,
  );

  /// Sends the trace the sheet describes, and shows in the sheet how it
  /// goes: up to three tries, each a new packet ([PathTraceRun]).
  void _runTrace() {
    final s = _trace;
    if (s == null || !s.ready) return;
    _sendTrace(s.tries);
  }

  // The tries of the trace last sent, for Trace again.
  List<PathTraceWay> _traceWays = const [];

  void _sendTrace(List<PathTraceWay> ways) {
    if (ways.isEmpty) return;
    final connector = _connector;
    _traceRun?.dispose();
    _traceWays = ways;
    setState(() {
      _traceRun = PathTraceRun(
        frames: connector.receivedFrames,
        send: connector.sendFrame,
        ways: ways,
        // So Pathfinder knows each answer for mine and learns from it.
        onTag: (tag) => connector.pendingTraceTag = tag,
        stalls: TraceStalls(),
      );
    });
  }

  /// The trace last sent again, or by the ways of Pathfinder's picked
  /// since.
  void _traceAgain() =>
      _sendTrace(_trace?.plan != null ? _trace!.tries : _traceWays);

  /// Back from how the trace went to the way it took.
  void _changeTraceWay() {
    _traceRun?.dispose();
    setState(() => _traceRun = null);
  }

  /// Pathfinder's trace given up, its tries with it, for a way picked by
  /// hand, starting with the repeater it went to.
  void _chooseTraceWay() {
    _changeTraceWay();
    _trace?.chooseOwnWay();
  }

  /// The nodes that pass a trace on ([_addToPath]): for one typed by its
  /// code or name.
  List<Contact> _traceNodes() => [
    for (final c in _connector.allContacts)
      if (c.type != advTypeChat) c,
  ];

  /// The way of the trace on the map: out as a line, back as a dashed one.
  /// A repeater with no known place is left out of the line.
  List<MapOverlay> _traceOverlays(LatLng? me) {
    final s = _trace;
    if (s == null || (s.picked.isEmpty && _traceRun == null)) return const [];
    List<LatLng> placed(Iterable<LatLng?> points) => [
      for (final p in points) ?p,
    ];
    LatLng? at(String code, int width) {
      final c = _repeaterWithCode(code, width);
      if (c == null) return _advertOf(code, width)?.place;
      for (final stop in s.picked) {
        if (stop.contact?.publicKeyHex == c.publicKeyHex) return stop.position;
      }
      return c.latitude != null && c.longitude != null
          ? LatLng(c.latitude!, c.longitude!)
          : null;
    }

    final plan = s.plan;
    final run = _traceRun;
    final List<LatLng> out, back;
    var levels = const <MapOverlay>[];
    if (run != null) {
      // The way of the try that is out, or of the one that was answered.
      final way = run.answer?.way ?? run.way;
      final hops = way.hops;
      final turn = way.outHops ?? hops.length;
      final outAt = [me, for (final h in hops.take(turn)) at(h, way.width)];
      final backAt = turn < hops.length || way.outHops != null
          ? [for (final h in hops.skip(turn - 1)) at(h, way.width), me]
          : const <LatLng?>[];
      out = placed(outAt);
      back = placed(backAt);
      if (run.answer case final answer?) {
        levels = traceLevelMarkers(
          levels: answer.levels,
          out: outAt,
          // With no way back drawn, the last repeater answered this radio
          // itself.
          back: backAt.isEmpty ? [outAt.last, me] : backAt,
          zoom: _traceZoom,
          spreadingFactor: _connector.currentSf,
        );
      }
    } else if (plan != null) {
      // Where the trace goes is the node tapped, not whichever contact
      // has its code first.
      final stop = s.picked.single;
      final to = stop.position ?? at(stop.code, s.radioWidth);
      out = placed([
        me,
        for (final h in plan.outHops.take(plan.outHops.length - 1))
          at(h, plan.width),
        to,
      ]);
      back = placed([
        to,
        for (final h in plan.backHops) at(h, plan.width),
        me,
      ]);
    } else {
      // A code typed is placed as the map places a code Pathfinder heard.
      out = placed([
        me,
        for (final stop in s.picked)
          stop.contact == null ? at(stop.code, s.radioWidth) : stop.position,
      ]);
      back = const [];
    }
    return [
      if (out.length > 1)
        MapLine(
          id: 'path-trace',
          points: out.toOvm(),
          color: Colors.blueAccent,
          width: 4,
        ),
      if (back.length > 1)
        MapLine(
          id: 'path-trace-back',
          points: back.toOvm(),
          color: Colors.blueAccent,
          width: 4,
          pattern: MapLinePattern.dashed,
        ),
      ...levels,
    ];
  }
}

/// Tells [onHeight] how tall [child] is once laid out: how much of the
/// screen a bottom sheet covers. It slides in, but its height is final.
class _ReportHeight extends StatefulWidget {
  final ValueChanged<double> onHeight;
  final Widget child;

  const _ReportHeight({required this.onHeight, required this.child});

  @override
  State<_ReportHeight> createState() => _ReportHeightState();
}

class _ReportHeightState extends State<_ReportHeight> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final height = mounted ? context.size?.height : null;
      if (height != null) widget.onHeight(height);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// A TRAX group member on the map, by the first 4 bytes of their key: their
/// TRAX location, their contact or both.
/// How much a node matters on the map, least first.
enum _Rank {
  other,

  /// Messaged lately, or a repeater heard directly: one size up.
  known,

  /// The TRAX group and favourites: in full, with their names.
  top,
}

/// A node as the map draws it, and what a tap on it does.
typedef _Node = ({
  String id,
  LatLng at,
  String label,
  Color color,
  IconData icon,
  NodeShape shape,
  _Rank rank,
  List<String> Function() facts,
  VoidCallback onTap,
  VoidCallback? onLongPress,
});

typedef _Member = ({
  String prefix,
  String name,
  Contact? contact,
  TripPosition? report,
});

/// Builds again every 30 s, so a time shown as "3m ago" keeps counting
/// while nothing else changes.
/// What the map knows of a person: see [_MapScreenState._person].
typedef _Seen = ({
  DateTime heard,
  bool old,
  LatLng? place,
  double? heading,
  double? speed,
  DateTime? stillSince,
  double? altitude,
  int? battery,
});

class _Ticking extends StatefulWidget {
  final WidgetBuilder builder;

  const _Ticking({required this.builder});

  @override
  State<_Ticking> createState() => _TickingState();
}

class _TickingState extends State<_Ticking> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}

/// The radio's GPS position: a blue dot, or grey when it may be [old].
class _GpsDot extends StatelessWidget {
  final bool old;

  const _GpsDot({required this.old});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: old ? Colors.grey[500] : Colors.blue[600],
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 3),
      boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 4)],
    ),
  );
}

class _MarkerPayload {
  final LatLng position;
  final String label;
  final String flags;
  final DateTime? at;
  final DateTime? expires;

  _MarkerPayload({
    required this.position,
    required this.label,
    required this.flags,
    this.at,
    this.expires,
  });
}

/// A chat a shared marker can go to: a contact or room, or a channel. It
/// looks as it does on the Chats screen.
class _ShareTarget {
  final Contact? contact;
  final Channel? channel;

  const _ShareTarget.contact(Contact this.contact) : channel = null;
  const _ShareTarget.channel(Channel this.channel) : contact = null;

  String name(AppLocalizations l10n) {
    final channel = this.channel;
    if (channel != null) {
      return channel.name.isEmpty
          ? l10n.channels_channelIndex(channel.index)
          : channel.name;
    }
    return contact!.name.isEmpty ? l10n.common_unknown : contact!.name;
  }

  IconData get icon {
    final channel = this.channel;
    if (channel == null) {
      return contact!.type == advTypeRoom ? Icons.meeting_room : Icons.person;
    }
    return channel.kind.icon;
  }

  Color get color => channel != null
      ? Colors.blue
      : contact!.type == advTypeRoom
      ? Colors.purple
      : Colors.green;
}

class _SharedMarker {
  final String id;
  final LatLng position;
  final String label;
  final String flags;
  final String fromName;
  final String sourceLabel;
  final bool isChannel;
  final bool isPublicChannel;
  final DateTime? sentAt;

  /// A place: when the sender was there, or will be ([LocationMessage.at]),
  /// and when it stops applying ([LocationMessage.expiresFor]).
  final DateTime? at;
  final DateTime? expires;

  /// An SOS: its latest repeat, and its cancel.
  final DateTime? updatedAt;
  final DateTime? cancelledAt;

  _SharedMarker({
    required this.id,
    required this.position,
    required this.label,
    required this.flags,
    required this.fromName,
    required this.sourceLabel,
    required this.isChannel,
    required this.isPublicChannel,
    this.sentAt,
    this.at,
    this.expires,
    this.updatedAt,
    this.cancelledAt,
  });

  bool get isSos => flags == 'sos';

  /// What the map redraws on: an SOS moves and closes under one id.
  String get signature =>
      '$id|${position.latitude},${position.longitude}|'
      '${updatedAt?.millisecondsSinceEpoch}|${cancelledAt != null}';
}

/// A trip on the water on the main map, kept as the route on land is:
/// where to and from (null: your position), the trip found, and from where
/// and when.
class _WaterRoute {
  ({String name, LatLng point})? to;
  LatLng? from;
  WaterTrip? trip;
  LatLng? foundFrom;
  DateTime? foundAt;
  bool finding = false;
  String? error;

  /// Why there's no trip, where the data says.
  WaterRoutingProblem? problem;
  int generation = 0;

  /// The trip this map last kept in [UiViewStateService.mapWaterRoute], or
  /// took from it.
  MapRoute<WaterTrip>? kept;

  /// The Map tab opened on a trip started over a chat: shown whole.
  bool unseen = false;

  /// Takes [kept] as this trip: one still being found is dropped.
  void take(MapRoute<WaterTrip>? kept) {
    generation++;
    to = kept == null ? null : (name: kept.name, point: kept.to.toLatLong2());
    from = kept?.from?.toLatLong2();
    trip = kept?.result;
    foundFrom = kept?.foundFrom?.toLatLong2();
    foundAt = kept?.foundAt;
    finding = false;
    error = null;
    problem = null;
  }

  void clear() => take(null);
}
