## Unreleased

- **`WorldPlaces`: which state and country a point is in.** The world's
  states and provinces (Natural Earth, the base map's own source) are
  bundled beside the base map as `assets/world/states.bin`, 1.4 MB.
  `loadBundledPlaces()` reads them, `at(LatLng)` names the place a point is
  in, `along(points)` the places a line passes through, in order, and
  `worldPlacesText` says them as one line ("California • Nevada", "California
  USA • Baja California MX"). Borders are right to about 700 m. The
  file's layout is described with `WorldPlaces`; its making belongs with
  the base map's, in traxmapmaker.
- **`onDrag`:** `OfflineMapView` says when a drag of the map starts (one
  finger or the mouse), not a pinch, a double-tap or the wheel, so an app
  can stop following a position once the user moves the map.
- **The app's own files download beside the packs.** `PackDownloader.start`
  takes a `DownloadItem`: a `PackIndexEntry` as before, or a `DownloadFile`
  the app installs itself (routing data, places). The downloader fetches it
  with the same queue, Wi‑Fi rule, pause, resume and restore, checks its
  SHA-256, and reports it `downloaded` with its path; the app installs it
  and calls `finish`. **Breaking:** `PackDownload.entry` is now null for
  such a file; `item` is what every download has.
  `PackManager.matchesSha256` is public.
- **The bundled base map fills the gaps between downloaded regions.** A
  style source with world packs is served by `GapFillProvider`: a tile is
  left out wherever the style's required packs have one, judged at each
  tile's own zoom, so the base map and region packs never draw over each
  other. Deeper than its data, the base map's top-zoom tiles are reframed
  for each tile (`reframeMvt`), keeping only the features that reach it.
  A source marked `"ovm:mask": false` is drawn unmasked (the charts
  styles). The world layers no longer stop at zoom 6.
- **Removed (breaking):** `OfflineMapView.baseLayers`, `onTileCoverage`
  and the `TileCoverage` export. MeshTrax dropped its online tiles, their
  only user.
- **`openBundledWorld` reads `assets/world/world.id`** to name its copy,
  so a start that finds the copy no longer reads the whole bundled map.
  `worldIdOf` gives the id for a rebuilt map; `bundled_world_test` says
  when the file is stale.
- **`tool/world_preview.dart`** renders map pictures headless on the
  tester device: packs, styles and shots from `--dart-define`.

- **Park and trail icons on the OSM map.** Campsites, picnic sites,
  shelters, toilets, drinking water, parking, viewpoints and attractions
  from z15, and gates, telephones, information boards and guideposts from
  z16, as white glyphs on discs coloured by category (`poi-*` on the sprite
  sheets), with the name below. Trail route markers stay unmarked. Glyphs
  are centred optically and drawn one size (`tool/make_sprites.py`, now
  needing Pillow). `ParkLegendItem` lists them for a legend.
- **Each source is credited once.** `attributionOf` splits a pack's credit
  on "; " into its sources (keeping Copernicus's "; all rights reserved"),
  so the GLO-30 credit that Hawaii's base, contours and terrain all carry,
  as do Alaska's Arctic, Interior and Western packs, shows once, not three
  times.
- **Units switch at once.** Switching between feet and metres left labels
  in the old units until the app restarted: the renderer caches tiles by
  theme id, which was the style's name, and both units' variants share it.
  The id now includes the resolved layers (`FlutterMapRenderer.themeIdOf`).
- **Hill shading shows on gentle land.** The light styles' shading is
  darker (OSM light 0.06/0.10/0.13/0.16, was 0.03/0.06/0.10/0.14;
  USGS light 0.09/0.15/0.21, was 0.06/0.12/0.19), tuned on traxmapmaker's
  terrain v2 pilots: Rhode Island's hills now read at z11–13, and
  mountains stay light enough for the map on top.
- **Chart legend** (`ChartLegendItem`, `LegendSymbol`, `LegendStyle`): what
  the chart styles draw, by section (buoys and beacons, lights, hazards,
  tides, depths, areas, landmarks, abbreviations). Each item names sample
  features, and `LegendSymbol` draws them as the style's own layers do,
  from its paint and sprite sheet, so a legend can't drift from the map.
  The app supplies the words. The sprite sheet loader is shared with the
  renderer (`loadSpriteSheet`).
- **The world map shows on Windows.** `openBundledWorld` deleted the copy it
  had just written, because Windows lists the folder's files with `\` and
  their paths never matched the one written with `/`, so it found no file to
  open. Older copies are now matched by name.
- **Chart fixes from the live California charts:** military practice and
  firing areas get the dashed limit, not T-ticks, which are kept for areas
  whose entry is restricted (the firing areas offshore ticked whole seas).
  Anchorages charted as a point (a recommended anchorage) get their anchor
  symbol; only area label points had one.
- **World base map** (`PackKind.world`, traxmapmaker FINDINGS 1.7): Natural
  Earth at z0–5 bundled in `assets/world/world.pmtiles` (4.2 MB, credit
  "Made with Natural Earth"). `openBundledWorld(dir)` copies it next to the
  packs, named after its contents so an update never replaces an open file,
  and returns it as a pack. Every style draws it up to zoom 6 from
  `pmtiles://{pack:world}`, in its own colours (`tool/make_world_layers.py`).
- **Terrain packs** (`PackKind.terrain`, traxmapmaker FINDINGS 1.3): hill
  shading and elevation bands come from their own pack, drawn under the
  USGS and OSM maps from `pmtiles://{pack:terrain}` (attribution "USGS
  3DEP"). The USGS base pack no longer carries relief; a region without a
  terrain pack draws none. The USGS style's top elevation band (8,000 ft
  and up) is pale rock instead of white, so the highlights show.
- **Area limits leave out the shore** (charts_revision 3). Restricted,
  caution, anchorage and other regulated areas, route areas
  (precautionary areas, fairways) and hazard areas draw their limits from
  traxmapmaker's `area_limit` lines, which leave out the stretches along
  the shore and the chart-cell edges that split areas. Packs without them
  keep drawing the areas' outlines: `limit_lines` on an area says its
  limit is a line, so old and new packs can be installed side by side.
- **Chart symbols.** Buoys, beacons, daymarks, topmarks, light flares,
  rocks, wrecks and obstructions, anchorages, caution areas, traffic-lane
  and tidal-stream arrows and landmarks are icons, following US Chart
  No. 1. Restricted areas have the T-tick limit and submarine cables the
  wave. OSM peaks get a peak icon.
  - **Sprite sheets:** `assets/sprites/light@2x` and `dark@2x`, drawn by
    `tool/make_sprites.py`. Styles name one as `{sprite}/light`;
    `StyleContext.sprite` is now the base the sheets are under, and
    `bundledSprites` points the Flutter renderer at the bundled ones.
  - **Every mark gets an icon:** a colour scheme or shape the sheet lacks
    falls back to the mark's first colour and a plain shape.
- **Deleting a pack works on Windows while a map has it open.** Windows
  won't delete an open file, so `PackManager.delete` threw and Delete
  region stopped part-way. Now such a pack is marked deleted
  (`<file>.deleted`) and drops out of `listInstalled` at once. The map
  reloads without it and closes the file, and the delete is retried
  (`retryDelay`, doubling, five tries, plus every `listInstalled`). The mark
  survives a restart. Installing that build again clears it.
- **Full-data chart styles** (`charts_revision` 2): charts-light and
  charts-dark draw traxmapmaker's layers grouped by role. They cover
  routes and traffic separation, regulated areas, bridges and overhead
  clearances, cables and pipelines, structures, harbour facilities,
  seabed, breakers, daymarks, landmarks and magnetic variation.
  - **Chart conventions:** magenta dashed limits; INT-1 abbreviations
    (Tk, R TR, Br, Anch); restriction wording from the exact list.
  - **Clearances never overstate:** feet are floored after recovering
    NOAA's charted figure. Imperial and metric twins.
  - **Buoy and beacon names** show the chart's number ("2") below z15 and
    the full name from z15.
  - **Generated:** the layers come from `tool/make_chart_layers.py`, which
    also gives `make_dark_variants.py` their dark palette.
- **`ChartAreaIndex`** (core) parses the pack server's `chart_areas.geojson`
  (FINDINGS §1.4): NOAA chart areas, each one charts pack (`packRegion`),
  grouped by coast in the server's order (`coasts`, and `coast_areas` for a
  coastline order when present). `inCoast`, `byPackRegion`, `areasAt` (most
  specific first) and `areasOverlapping` (a region's outline, say). Bad
  features are skipped and named.
- **`MapFit.minZoom`** (and `OfflineMapController.fitBounds(minZoom:)`):
  a fit never zooms out past it; a bigger area shows its middle. MeshTrax
  frames a downloaded region no further out than its packs draw.
- **`TileCoverage`:** `OfflineMapView.onTileCoverage` reports which tiles
  the style's required packs draw, whenever the style or the packs change.
  `TileCoverage.covers(z, x, y)` takes flutter_map tile numbers, so an app
  can draw online tiles only in the gaps (MeshTrax does, with a tile
  provider that never fetches covered tiles). `onCoverageChanged` now uses
  the same lookup and matches the renderer at the packs' lowest zoom.
- **Failed downloads can be dismissed:** `PackDownloader.cancel` on a
  failed download forgets it. `BackgroundPackDownloader` deletes the
  plugin's record and emits `canceled`, so the failure isn't restored at
  the next launch.
- **Neighbouring regions draw as one map** (breaking for `StyleContext`):
  - `StyleContext.packs` is now `Map<PackKind, List<Pack>>`, in preference
    order from `StyleContext.packsByKind(packs, units:)`: the units
    variant first, then the newest build.
  - A resolved source names its first pack in `url` and every pack in
    `ovm:urls`. The renderer serves it with `CompositePmTilesProvider`,
    each tile from the first pack that has it. `sourceUrls(source)` reads
    either form; `packsUsedBy` credits all of them.
  - The decoded-tile cache key covers each file's size and modification
    time, so an updated or replaced pack never shows stale tiles.
  - Checked on the Pi with the Puerto Rico and US Virgin Islands packs from
    maps.meshtrax.io/dev.
- **Coverage and base layers** (for apps that show online tiles where no
  pack is installed):
  - `OfflineMapView.onCoverageChanged(bool)` reports whether the style's
    required packs have a tile at the view centre. It's checked from the
    packs' directories once the camera settles.
  - `baseLayers` draws raw flutter_map layers between the map's tiles and
    the overlays.
  - `StyleInfo.requiredKinds` comes from the new `ovm:requires` style
    metadata: osm, base (USGS) and charts. All six bundled styles carry it,
    and so does `tool/make_styles.py`.
- **Licence notices:** `MapStyleState.notices` lists the distinct `notice`
  lines of the packs a style draws from (Copernicus' liability statement
  is the first). `noticesOf(packs)` is in core.
- **`MapPolygon.holes`** for outlines with cut-outs.
- **Pack index v2:** matches traxmapmaker's server contract (FINDINGS §1.1).
  - `PackIndexEntry` reads `region` (the region path), `variant`, `units`,
    `interval` and `interval_unit`, and writes them back, so downloads
    restored after a restart keep them.
  - `PackIndex` has `generated`, `schemaVersion`, `usable` (known kinds at
    the bundled styles' schema) and `needsNewerApp`.
  - A malformed entry is skipped and listed in `skipped`, not fatal. A
    missing `packs` key is an empty catalogue.
  - The test fixture is the real `dev/index.json` from maps.meshtrax.io.
  - `forRegion(path)` lists the usable packs cut for a picker region.
- **`RegionIndex`** (core): the download picker's region tree from
  `picker.geojson` (traxmapmaker FINDINGS §1.2).
  - `Region` holds id, name, path, parent path, level, downloadable, fit
    bounds and outline polygons with holes.
  - The index offers `roots`, `childrenOf` (by name), `ancestorsOf`, and
    `regionAt(LatLng)` (the smallest downloadable region containing the
    point).
  - It keeps the `attribution` credit the app must show, and the `version`
    (`needsNewerApp`).
  - Malformed features are skipped and listed in `skipped`. Outlines are
    already split at the antimeridian.
- **Pack builds and updates:**
  - A pack installed with a checksum is stored as `<id>@<sha12>.pmtiles`.
    `Pack.sha256Prefix` and `Pack.isBuild(sha256)` tell whether the index
    has a newer build.
  - An update installs beside the old build and then deletes it. The map
    sees a new path, and Windows, which can't replace an open file, keeps
    working. `listInstalled` lists one pack per id and removes leftover
    builds.
  - Ids may not contain `@`.
  - `Pack.region` and `Pack.buildDate` come from the metadata.
- **SHA-256 checks run on a background isolate,** so verifying a
  multi-GB pack doesn't stall the UI.
- **`BackgroundPackDownloader`:**
  - `setRequiresWiFi(bool)` replaces the `requiresWiFi` constructor flag,
    and applies to running downloads too.
  - `configureNotifications(running:, paused:, failed:)` sets translated
    notification titles at any time, e.g. once the app knows its locale.
- **Pack downloads:**
  - **`PackDownloader`** (core): `PackDownload` snapshots with state,
    progress and error.
  - **`BackgroundPackDownloader`** (Flutter): built on background_downloader
    9.6. It downloads in the background, pauses and resumes with range
    requests, restores interrupted downloads at launch, and checks the
    SHA-256 before installing.
  - **`PackManager.install(move: true)`** renames a downloaded pack into
    place instead of copying it.
  - **Example:** a "Get maps" page; `OVM_INDEX` and `OVM_DOWNLOAD`; Android
    internet and notification permissions; the macOS network client
    entitlement; an integration test for a real download.
- **Charts draw land contours:** `charts-light` and `charts-dark` read the
  contours pack (lines plus ft/m labels) like the OSM and USGS styles, so
  contours on/off and light/dark apply to all three maps.
- **Example:** the contours toggle shows for NOAA Charts too, and
  `OVM_STYLES=<dir>` loads styles from a folder (desktop testing).

## 0.1.0

First version, split out of the `vectormaps` prototype.

- **Map surface:** `OfflineMapView` renders local PMTiles packs with
  flutter_map + flutter_map_vector_tiles. It draws no chrome: credits and
  disclaimers reach the app through `onStyleLoaded` (`MapStyleState`).
- **Camera:** `OfflineMapController` (a `ChangeNotifier`) moves and fits the
  camera, applying calls made before the map is ready. `MapFit` sets the
  initial frame.
- **Overlays:**
  - `MapMarker` with any widget, an anchor, labels from a zoom, and tap and
    long-press;
  - `MapLine` (solid, dashed or dotted) and `MapPolygon`;
  - map-level `onTap` and `onLongPress`;
  - `extraLayers` for raw flutter_map layers.
- **Packs:** `PackManager` installs, verifies, lists and deletes packs, with
  a `changes` stream. `PackIndex` covers the server index.
- **Styles:**
  - bundled Topo, Dark, Modern, Outdoor, OSM Topo and Chart;
  - `StyleRegistry` over any `StyleSource` (assets or a directory);
  - `forDark` / `forBrightness`;
  - unit-tagged label layers.
- **`package:traxmap/core.dart`:** the pure-Dart part, with no Flutter
  imports.

## Unreleased

**Breaking: the bundled styles are now three maps × light/dark:**
- **Styles:** `osm-light/dark`, `usgs-light/dark` and `charts-light/dark`.
  They replace Topo, Dark, Modern, Outdoor, OSM Topo and Chart.
- **New dark styles:** `usgs-dark` and `charts-dark`.
- **API:**
  - `MapType`, `StyleFamily`;
  - `StyleInfo.mapType` and `.family`;
  - `StyleRegistry.styleFor` / `styleForBrightness`, `mapTypes()` and
    `families()`. These replace `forDark` / `forBrightness`.
