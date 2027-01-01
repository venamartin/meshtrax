# traxmap

Offline vector maps for [MeshTrax](../..): renders map packs (PMTiles,
Mapbox Vector Tiles) with bundled styles, manages installed packs, and
exposes hooks for the app. Works with no network at all.

Packs are built by **[traxmapmaker](https://github.com/venamartin/traxmapmaker)** (a separate repository), whose
[`SCHEMA.md`](https://github.com/venamartin/traxmapmaker/blob/main/SCHEMA.md) defines the layers and pack metadata
the styles here are written against.

## What it does and doesn't do

| Does | Doesn't |
| --- | --- |
| Draws the map surface (`OfflineMapView`) from installed packs | Screens, menus, pickers, buttons |
| Draws app overlays on the map: markers (any widget), labels from a zoom, lines, polygons | Banners, credits chips, empty states (it hands the app the data) |
| Camera control (`OfflineMapController`), tap and long-press on the map | Network fetching while the map is in use |
| Downloads packs in the background, with pause, resume and SHA-256 checks (`PackDownloader`); installs, verifies, lists and deletes them (`PackManager`) | Choosing what to download (the app's screen) |
| Bundled styles: OSM, USGS and NOAA Charts, each light and dark; units | |

**The app must show** these alongside the map:
- the credits from `MapStyleState.credits`, required by the OpenStreetMap
  licence and the data sources;
- `MapStyleState.notices`, the licence notices packs carry in their `notice`
  metadata (e.g. Copernicus' liability statement);
- `MapStyleState.disclaimer` when present (chart styles: "Not for
  navigation").

## Libraries

- `package:traxmap/traxmap.dart`: everything, for Flutter apps.
- `package:traxmap/core.dart`: the pure-Dart part (packs, pack index, style
  loading and resolution). No Flutter imports, so it runs in isolates,
  background services and tools. A test enforces this.
- `package:traxmap/latlong2.dart`: `toOvm()` / `toLatLong2()` conversions for
  apps on latlong2. Where both `LatLng`s meet in one file, import traxmap with
  `hide LatLng, LatLngBounds`.

## Use

```yaml
dependencies:
  traxmap:
    path: packages/traxmap   # from the MeshTrax root
```

```dart
final packs = await PackManager(dir).listInstalled();
final controller = OfflineMapController();
MapStyleState? style;

final styleId = await styles.styleForBrightness(MapType.osm, Theme.of(context).brightness);

OfflineMapView(
  styleId: styleId!,
  packs: packs,
  units: Units.imperial,
  controller: controller,
  initialFit: MapFit.points(nodePositions, padding: EdgeInsets.all(64), maxZoom: 15),
  overlays: [
    MapMarker(
      id: node.id,
      position: node.position,
      size: const Size(35, 35),
      child: NodeDot(node),
      label: node.name,
      labelMinZoom: 13,
      onTap: () => showNode(node),
    ),
    MapLine(id: 'path', points: hops, width: 4, color: Colors.blueAccent),
  ],
  onTap: (latLng) { /* … */ },
  onLongPress: (latLng) => showShareSheet(latLng),
  onStyleLoaded: (s) => setState(() => style = s), // draw s.credits, s.disclaimer
);

controller.move(center, zoom: 12);
controller.fitPoints(points, maxZoom: 15);
```

- **Zooms are MapLibre zooms**, one lower than flutter_map's. Use
  `MapCamera.fromFlutterMapZoom` when porting numbers.
- **Packs:**
  - **Every installed pack of a kind** (`base`, `osm`, `contours`,
    `charts`) serves that kind's style source together, so neighbouring
    regions draw as one map. Each tile comes from the first pack that has
    it (`CompositePmTilesProvider`). Packs cut from one master hold
    identical tiles where they overlap.
  - **Pack order** (`StyleContext.packsByKind`): the contours variant
    matching `units` first (`20ft` vs `10m`), then the newest build. A
    region that only has the other variant still draws.
  - **Missing kinds:** a style source whose pack kind isn't installed is
    dropped, along with its layers.
  - **Caching:** the decoded-tile cache key covers each file's size and
    time, so an updated pack never shows stale tiles.
- **Map and mode:** the user picks a `MapType` (`osm`, `usgs`, `charts`) and
  light or dark. `styles.styleFor(type, dark: …)` (or `styleForBrightness`)
  returns the style id. Contours on/off is the app's choice of whether to
  pass the contours pack. It applies to all three maps, which draw land
  contours from the same contours pack (on charts, over the land fill).
- **Escape hatch:** `extraLayers` takes raw flutter_map 8.x layers, for
  anything not yet ported to `MapOverlay`s, drawn above everything.
- **Where no pack covers the view:**
  - `onCoverageChanged(bool)` reports whether the style's required packs
    (`StyleInfo.requiredKinds`, from `ovm:requires`) have a tile at the view
    centre. It fires when the camera settles, and only on a change. It's
    false below a pack's lowest zoom, and with no packs.
  - The bundled base map fills the gaps: a style's `world` source draws
    only where the required packs have no tile, judged tile by tile at
    every zoom (`GapFillProvider`), unless the source says
    `"ovm:mask": false` (the charts styles: chart coverage is opaque).
  - `extraLayers` is the only part of the API tied to flutter_map.
- **Sharpness:** tile bitmaps are drawn at twice the screen density, capped
  at 4, so lines stay crisp between whole zoom levels. `tileResolution`
  overrides it on memory-constrained devices.
- **Memory while the app is hidden** (`MapMemoryOnHide`; inactive alone,
  such as the notification shade or a dialog, frees nothing):
  - With a map mounted, the cached finished tile bitmaps go at once. The
    map throws them away when the app comes back anyway, keeps the ones on
    screen until it has redrawn them, and redraws from its decoded tiles,
    which stay.
  - With no map mounted, all map memory goes once the app has been hidden
    for 5 minutes. The next map draws its tiles afresh.
  - Flutter's image cache (avatars, photos) stays. `releaseMapMemory()`
    frees it too, with the map memory.
- **Hooks:**
  - `OfflineMapController` is a `ChangeNotifier`: camera, visible bounds,
    ready state.
  - `PackManager.changes` fires on install and delete.

## Pack downloads

`BackgroundPackDownloader` (Flutter layer) implements the pure-Dart
`PackDownloader` on the [background_downloader](https://pub.dev/packages/background_downloader)
plugin (9.6). It doesn't use Android's DownloadManager.

```dart
final downloads = BackgroundPackDownloader(manager);
downloads.updates.listen(showProgress);     // PackDownload: state, progress, error
await downloads.restore();                  // at launch: earlier and interrupted downloads
await downloads.requestNotificationPermission(); // when the user taps Download
await downloads.start(indexEntry);          // pause(id), resume(id), cancel(id)
```

- **Platforms:**
  - **Android:** WorkManager. On Android 14+ it's a user-initiated data
    transfer job, which needs the notification permission. Packs run past
    WorkManager's 9-minute limit and keep going in the background.
  - **iOS and macOS:** background `URLSession`.
  - **Linux and Windows:** in-process, while the app runs.
- **Resume:** a paused download continues with an HTTP range request. The
  server must send `Accept-Ranges: bytes` and the same strong `ETag` on
  every response; R2 does. A pack rebuilt mid-download changes its ETag, so
  the download starts over.
- **Install:** the file lands next to the packs as `<id>.pmtiles.download`.
  `PackManager.install(move: true)` checks the index's SHA-256 (on a
  background isolate) and renames it into place, so there's no second copy,
  and a bad file is deleted.
- **Builds and updates:** an installed pack is named
  `<id>@<first 12 hex of its sha256>.pmtiles`.
  - **Update check:** `Pack.isBuild(entry.sha256)` tells the app whether
    the index has a newer build.
  - **Installing an update:** it goes beside the old build, which is then
    deleted. The map gets a new file to reload from.
  - **Windows:** an open file can't be deleted, so `listInstalled` removes
    the leftover build on a later call.
- **Wi‑Fi only:** `setRequiresWiFi(true)` holds every download, running
  ones included, until the device is on Wi‑Fi. Phones only.
- **Notifications:** `configureNotifications(running:, paused:, failed:)`
  sets translated titles; call it once the app knows its locale.
- **Restore:** `restore()` re-queues downloads the app was killed during, and
  installs ones that finished while it was closed.
  - **Linux, Windows and macOS:** nothing downloads while the app is
    closed. At the next launch the download starts over from 0%; on macOS
    that happens after a normal quit too. On Linux the plugin leaves its
    partial file in the system temp folder.
  - **iOS:** keeps going while the phone is locked or the app is in the
    background. After a swipe-away it starts over from 0% at the next
    open.
  - **Android:** not measured yet.
- **App setup:**
  - **Android:** `INTERNET` and `POST_NOTIFICATIONS` permissions, Kotlin
    2.1+.
  - **macOS:** `com.apple.security.network.client`.
  - **iOS:** HTTPS only.

## MeshTrax integration

The app-side notebook (decisions, pitfalls found so far, routing, open
questions) is [`docs/technical/offline-maps-notes.md`](../../docs/technical/offline-maps-notes.md).
The integration roadmap (screens, phases, testing on the Pi) is
[`docs/technical/offline-maps-roadmap.md`](../../docs/technical/offline-maps-roadmap.md). Where it
differs from the notes below, the roadmap wins. For example, packs pair with
regions by region path.

| MeshTrax today | traxmap |
| --- | --- |
| `TileLayer(urlTemplate: kMapTileUrlTemplate, …)` | `OfflineMapView(styleId:, packs:)` |
| `MapController.move(latLng, zoom)` | `OfflineMapController.move(latLng, zoom: z - 1)` |
| `initialCameraFit: CameraFit.bounds(padding 64, maxZoom 16)` | `initialFit: MapFit.points(pts, padding: EdgeInsets.all(64), maxZoom: 15)` |
| `fitCamera(CameraFit.bounds(...))` | `controller.fitBounds(...)` / `fitPoints(...)` |
| `ValueKey(...)` rebuilds, post-frame `move` | Controller calls; they apply once the map is ready |
| `onPositionChanged` toggling labels at zoom 14 | `MapMarker(label:, labelMinZoom: 13)` |
| 35×35 node `Marker` | `MapMarker(child:, size: Size(35, 35), onTap:, onLongPress:)` |
| Separate label `Marker`s | Deleted; `MapMarker.label` (styled via `labelStyle`) |
| Flag pins / highlight pin | `MapMarker(anchor: …)` / `MapMarker(interactive: false)` |
| Path and line-of-sight `PolylineLayer`s | `MapLine` (`pattern: MapLinePattern.dashed` for "no data") |
| Cache-area `PolygonLayer` | `MapPolygon` |
| `MapOptions.onTap` / `onLongPress` | `OfflineMapView.onTap` / `onLongPress` |
| `camera.visibleBounds` / `camera.zoom` | `controller.visibleBounds` / `controller.camera` |
| `UnitSystem` | `Units` (also picks the contours variant) |
| `themeMode` (the map ignored it) | `styleForBrightness(type, brightness)` |
| Map source selector | `MapType` picker: OSM, USGS, NOAA Charts |
| No attribution | App draws `MapStyleState.credits` |

**Zoom conversion** (MeshTrax → traxmap):

| MeshTrax | traxmap |
| --- | --- |
| min 2 / max 18 | 1 / 17 |
| main-map label threshold 14 | 13 |
| path-map label threshold 8.5 | 7.5 |
| fit maxZoom 16 | 15 |

**Migration order:**
1. `repeater_login_dialog.dart`: the mini-map.
2. `channel_message_path_screen.dart`.
3. `path_trace_map.dart`.
4. `line_of_sight_map_screen.dart`: long-press passes through lines.
5. `map_screen.dart`.
6. `map_cache_screen.dart`: becomes a pack-management screen.

**Offline maps screen** (replaces `map_cache_screen.dart`; planned
2026-10-16). MeshTrax owns the screen. traxmap supplies the models. The
removed example app's downloads page was the prototype (see
[HISTORY.md](HISTORY.md)). The design comes
from the regions mockup in traxmapmaker
(`experiments/geofabrik_regions/`).
- **Look and feel:** Martin likes the mockup, so stay as close to it as
  possible while keeping MeshTrax's style. Keep the mockup's structure
  and components. Take colours, type and widgets from MeshTrax's theme
  (Material 3, blue seed, DejaVu Sans, light/dark from the app setting),
  never the mockup's hex values.

  | Mockup | MeshTrax |
  | --- | --- |
  | Green accent, soft-accent fills | `colorScheme.primary` / `primaryContainer` |
  | Amber warning callout (large region, "Not for navigation") | Orange-tinted box with an orange left border, as in the mockup (MeshTrax already uses `Colors.orange` for warnings) |
  | Bordered panels, 10 px radius | `Card.outlined` |
  | Tabs under the title | `TabBar` in the `AppBar` (`AdaptiveAppBarTitle`) |
  | Breadcrumb trail (North America › United States › …) | Same: tappable `TextButton`s with › separators, above the map |
  | Map fills by download size (4 bands plus a grey "later"), with a legend strip under the map | Same bands as translucent `MapPolygon` fills over the world pack, tinted from the colour scheme; same legend strip |
  | Region list as a chip grid under the map, with a "later" pill | `Wrap` of chips, same pill |
  | Pack rows: checkbox, name, one-line source, size right-aligned in monospace | Same row as an outlined tile; sizes in monospace |
  | Contour interval dropdown inside the Contours row | Same, as a `DropdownButton` |
  | "Download" total row, then one primary "Download 1.2 GB" button | Same; `FilledButton` |
  | Toast line | `SnackBar` |
  | Map beside the panel above 880 px, stacked below | Same breakpoint; on phones the panel becomes the list sheet |

  Drop the mockup-only parts: the "Mockup" tag, the outline-area and
  OSM-extract rows, and the "sizes are estimates" note (the index has
  real sizes).
- **Tabs:** "Maps & contours" and "NOAA Charts". Charts are picked by
  coastal state, not by land region.
- **Layout:** on phones, the map is on top with a draggable list sheet
  below. On wide screens, the map and list sit side by side.
- **Map:**
  - `OfflineMapView` draws region outlines as `MapPolygon`s. Tap one to
    select it.
  - Installed regions are filled, and selected ones are highlighted.
  - It draws on a **small bundled world pack** (vector, z0–6), so the
    picker works offline before any download. The same pack fills the
    main map when nothing is installed.
- **List:**
  - A drill-down tree (North America › United States › California ›
    NorCal).
  - A "Suggested" row at the top for the region at the GPS fix or map
    centre.
  - Per-kind toggles with sizes: Map, Contours (on by default), and USGS
    (US only).
  - Progress, pause and cancel through `PackDownloader`.
- **Installed:** storage used, "update available" (the index's sha256
  differs from the installed pack), and delete.
- **Data:**
  - The simplified region outlines (`picker.geojson`) are **fetched from
    R2** next to `index.json` and cached, so new regions appear without an
    app release.
  - Packs pair with regions by region id.
  - Still to build: a `RegionIndex` in `core.dart` (tree, outlines,
    `regionAt(LatLng)`, pairing with `PackIndexEntry`s), the world pack,
    and `picker.geojson` in `./tmm regions` / `./tmm publish`.

MeshTrax has since deleted its online tiles, tile cache and
`flutter_cache_manager` (2026-11-02): the bundled base map shows where no
pack is installed.

## Host app setup

traxmap has no example app (it was removed when traxmap moved into MeshTrax);
MeshTrax is the host. Pack downloads (background_downloader) need, in the app:

- **Android:** `android.permission.INTERNET`, and `android.permission.POST_NOTIFICATIONS`
  for the Android 14+ long-download notification.
- **macOS:** the `com.apple.security.network.client` entitlement (Debug and Release).

## Test packs

Not in git. The tests that read them skip when they're missing. Build the
Watsonville–Monterey test packs with traxmapmaker and copy them here:

```sh
./build.py --install-to ../meshtrax/packages/traxmap/test/packs   # in traxmapmaker
```

**Local pack server** for downloads, in traxmapmaker: publish with
`backend = "local"` and `public_base_url = "http://127.0.0.1:8000/out/published"`,
then run `./viewer/serve.py --rate 8` (8 MB/s, so pause and resume can be
seen).

## Styles

**Six bundled styles,** one light and one dark per map:

| Map | Light | Dark |
| --- | --- | --- |
| OSM | `osm-light` | `osm-dark` |
| USGS | `usgs-light` | `usgs-dark` |
| NOAA Charts | `charts-light` | `charts-dark` |

**Where they come from:**
- **Hand-written:** `usgs-light` and `charts-light`.
- **Generated by `tool/make_dark_variants.py`:** their dark versions. That
  script swaps colours only, so layer changes carry over.
- **Generated by `tool/make_styles.py`:** the OSM pair, from one layer design
  with two palettes.

**Style metadata:**

| Key | Values |
| --- | --- |
| `ovm:map` | `osm`, `usgs`, `charts` |
| `ovm:theme` | `light`, `dark` |
| `ovm:family` | `standard` |
| `ovm:disclaimer` | chart styles only |
| `ovm:units` | on label layers: keep only for those units |

**Future styles:** `ovm:family` is the slot for future looks, e.g. an
"outdoor" family with its own light and dark style per map. Its palette is
already kept in `tool/make_styles.py`. `styleFor(…, family:)` falls back to
`standard` when a family isn't bundled.

**Placeholders** resolved at runtime: `pmtiles://{pack:<kind>}`, `{glyphs}`,
`{sprite}`.

## Tests

```sh
flutter test
```

**Covered:**
- packs, the pack index and the PMTiles reader;
- style resolution and units;
- overlay gestures and labels;
- the controller;
- attribution;
- the core library staying Flutter-free.

`real_pack_test.dart` and `local_pmtiles_provider_test.dart` read the test packs in `test/packs/` when present.

**Real downloads** were tested by the example app's integration test
(download, pause at 30%, resume with a range request, verify, install),
removed with the example; its source and what it checks are in [HISTORY.md](HISTORY.md).
Move it into MeshTrax's `integration_test/` when pack downloads are wired up.

## Findings

traxmapmaker's [`FINDINGS.md`](https://github.com/venamartin/traxmapmaker/blob/main/FINDINGS.md) records the
decisions, measurements and pitfalls behind this package (renderer choice,
Flutter pitfalls, MeshTrax integration). Both grew from the `vectormaps`
prototype.
