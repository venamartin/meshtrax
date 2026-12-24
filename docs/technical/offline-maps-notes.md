# Offline maps in MeshTrax

> **What this is:** Working notes for building offline maps: where the code, map data and map server live, the decisions made and the pitfalls found. Plain explainer: [offline-maps.md](../offline-maps.md).
>
> **Who it's for:** developers working on MeshTrax.
>
> **Status:** working notes, updated as the work goes on.
>
> New to the terms? See the [glossary](../glossary.md).

Working notes for replacing MeshTrax's online raster maps with offline vector
maps. They hold everything the app side needs, gathered on 2026-10-17 when
traxmap moved into this repository.

## Where things live

- **Map package:** [`packages/traxmap/`](../../packages/traxmap/). It renders map
  packs (PMTiles, vector tiles) with bundled styles, manages and downloads
  packs, and has no screens.
  - **Integration plan:** its README section "MeshTrax integration" has the
    API mapping, zoom conversion, migration order, the Offline maps screen
    design and what MeshTrax can delete.
  - **History notes:** [`HISTORY.md`](../../packages/traxmap/HISTORY.md), with the
    removed example's downloads page and the download integration test.
- **Pack builder:** [traxmapmaker](https://github.com/venamartin/traxmapmaker), a separate repository. It runs on
  the Pi 5 and publishes packs to Cloudflare R2. Its
  [`SCHEMA.md`](https://github.com/venamartin/traxmapmaker/blob/main/SCHEMA.md) is the contract the styles are
  written against. Its [`FINDINGS.md`](https://github.com/venamartin/traxmapmaker/blob/main/FINDINGS.md) keeps the
  data-side record: sources, measurements, server layout and build design.
- **Pack server:** `https://maps.meshtrax.io` (Cloudflare R2). traxmapmaker's
  FINDINGS §1 is the contract. A frozen test catalogue lives under `dev/`;
  the root `index.json` returns 404 until the first real publish.
- **Integration roadmap:** [`offline-maps-roadmap.md`](offline-maps-roadmap.md)
  covers the screens, phases, how to test on the Pi, and coordination with
  traxmapmaker.
- **Parks on the map:** [`park-maps.md`](park-maps.md).
- **Status (2026-10-19):** Phase 1 (the download screen) is in progress on
  the local branch `feat/offline-maps`.

## Decisions that shape the app

| Date | Decision |
| --- | --- |
| 2026-10-15 | **Renderer: flutter_map + flutter_map_vector_tiles.** It runs on every platform, including Linux. The phone comparison against maplibre_gl is still open, so treat the renderer as provisional. |
| 2026-10-15 | **Zoom numbers follow MapLibre's 512 px convention** everywhere; flutter_map's zoom is one higher. The renderer converts. |
| 2026-10-16 | **traxmap has no screens or chrome.** MeshTrax owns every screen. Credits (`MapStyleState.credits`, required by the licences) and the chart disclaimer ("Not for navigation") reach the app as data, and the app must show them. `core.dart` is pure Dart (a test enforces it). |
| 2026-10-16 | **API: generic package types plus an escape hatch.** `OfflineMapController`, `MapFit`, `MapMarker`/`MapLine`/`MapPolygon`, map `onTap`/`onLongPress`; `extraLayers` takes raw flutter_map layers during migration. Web is out of scope. |
| 2026-10-16 | **Maps: the user picks OSM, USGS or NOAA Charts, plus light or dark.** Contours on/off and ft/m are app settings for all three. Units pick the contours variant (20 ft vs 10 m lines) as well as the labels. Six bundled styles, `<map>-light/dark`. |
| 2026-10-16 | **Download model:** the user picks a region, then downloads Map (OSM, everywhere, required) + Contours (everywhere, density choice, on by default). In the US there are also optional USGS topo detail and NOAA charts (coastal). A style whose packs are missing is hidden or greyed out. |
| 2026-10-16 | **OSM covers the whole world.** USGS and NOAA packs are US-only extras. First release: USA by state, Canada by province, Mexico, UK. |
| 2026-10-16 | **The region picker is a native MeshTrax "Offline maps" screen** (replacing `map_cache_screen.dart`), as close to the web mockup as possible in MeshTrax's own style. It draws on a small bundled world pack (z0–6), and fetches simplified outlines (`picker.geojson`) from R2. Design in the traxmap README. |
| 2026-10-16 | **Pack downloads use background_downloader**, not Android's DownloadManager: scoped tasks, Android 14+ UIDT, range-request resume, restore at launch, SHA-256 check, then `PackManager.install(move: true)`. |
| 2026-10-16 | **Offline routing (trails, dirt roads or a mix) with the BRouter library embedded in MeshTrax, Android only.** Superseded on 2026-10-25 by Valhalla, which runs on iOS too: see "Routing" below. |
| 2026-10-17 | **Routing is an opt-in download, off by default** (Android only). |
| 2026-10-17 | **Online OSM raster tiles where no pack is installed.** They load on demand only, from a disk cache of tiles already viewed. The bulk "Offline Map Cache" prefetch goes (it breaks OSM's tile policy), the User-Agent becomes `com.vena.meshtrax`, and "© OpenStreetMap contributors" shows whenever raster tiles do. The bundled world pack is deferred. Martin: about 95% of users are online. |
| 2026-10-17 | **Phone GPS** (geolocator, when-in-use, asked on the first tap of centre-on-me) arrives with the main map. (Parked 2026-10-22: the radio only.) The radio's position is the fallback, and the only source on Linux. privacy.md and the store forms change in the same step. |
| 2026-10-17 | **Offline maps screen: three tabs, Maps · Charts · Downloaded,** plus a layers button on the main map (mirrored in App Settings). |
| 2026-10-17 | **Order:** the download screen and the map migration first, then charts, then routing, then park overlays. |
| 2026-10-18 | **Park maps are overlays** in a generic level model: per region and per source (NPS first). See [`park-maps.md`](park-maps.md). |
| 2026-10-18 | **The server data is modular:** one module per data set (traxmapmaker FINDINGS §1). Routing and overlays stay separate. |
| 2026-10-19 | **Maps work without a radio.** The scanner's ⋮ menu gets Offline maps and Map; with no radio, the map shows no nodes and hides radio-only actions. |
| 2026-10-19 | **List-first:** the Offline maps list, region detail and downloads come before any map-rendering work. |
| 2026-10-19 | **The Pi is the test bench** (Linux desktop, hot reload). Phones only at the release gates and for phone-only features. |
| 2026-10-19 | **A 404 on `index.json` means "no catalogue yet"**: an empty state, not an error. |
| 2026-10-20 | **An Online \| Offline switch on the map, replacing the coverage banner.** Martin: online tiles that look like the offline map make people think they have it offline. **Offline** draws downloaded maps only: exactly what works without signal, with a "No offline map here · Download {region} ›" card where nothing is drawn. **Online** draws online OSM tiles everywhere the packs don't (only those tiles are fetched). Both modes draw a dashed line where the downloaded regions end. Setting `map_source`: `auto` (online until the first street or topo map download, then offline; charts or contours alone don't count, because the standard map would have nothing to draw), `online` or `offline`. |
| 2026-10-20 | **A world base map from traxmapmaker, downloaded with the catalogue.** It's a simple world map for Offline mode when zoomed out or outside downloaded regions: land and water, country and state/province lines worldwide, and country, state and major-city names, from Natural Earth. traxmapmaker builds it **last** (after Mexico, the charts master, contours and USGS) and lists it in `index.json`. MeshTrax fetches it with the catalogue and updates it by checksum. It isn't embedded, so it matches the downloadable regions. Until then an empty world is fine. |
| 2026-10-20 | **One catalogue: production.** The server publishes only products from full master builds to `https://maps.meshtrax.io/index.json`; the `dev/` test catalogue is retired. Every build uses the production catalogue. |
| 2026-10-20 | **A Google-Maps-style layers sheet** on the main map: map type tiles (OSM, USGS, NOAA), map details (contours, dark map) and node types (repeaters, chat, rooms…). It replaces the plain-text map selector. **The map is light by default**, whatever the app's theme. |
| 2026-10-20 | **The Charts tab is a coast list with ticks.** Coasts as the file lists them; areas alphabetical until `coast_areas` gives coastline order; Download takes every ticked area. Text only, one column, like the Maps tab. |
| 2026-10-21 | **Charts get NOAA's navigational set (Option B, Martin).** Today's 9 layers stay as they are. New layers, grouped by role, each carry the S-57 class:
  - routes;
  - regulated areas;
  - overhead clearances;
  - cables and pipelines;
  - harbour structures and facilities;
  - seabed;
  - tide and current;
  - extra aids (fog signals, daymarks, racons, virtual AIS);
  - landmarks;
  - magnetic variation.
  About 1.2–1.3 GB for the 42 areas. |
| 2026-10-22 | **Chart styles follow paper-chart conventions within the renderer's limits** (Martin approved from renders):
  - magenta dashed limits;
  - INT-1 abbreviations;
  - clearances never overstated;
  - restrictions worded exactly;
  - buoy names as the chart's number ("2") below z15.
  Symbols that need icons (arrows, anchors, T-ticks, topmarks) wait for sprites rather than being faked. |
| 2026-10-22 | **A world base map is bundled with the app** (Martin, with traxmapmaker). Natural Earth at z0–5 (4.2 MB, OpenMapTiles layer names), in traxmap's assets, copied next to the packs on first run and after an update. Offline maps draw it in every style up to zoom 6, where region packs take over; Online, the online tiles show the world. Where no region is downloaded, the map stops zooming in at 6 (or stays where it was, if already deeper) and the card reads "Download a region for detail". Maps zoom out to 2, about a continent on a phone (Martin; zoom 4 would show only a few states). |
| 2026-10-22 | **Hill shading is its own download, ticked by default, with a switch** (Martin). Each region offers "Hill shading" (the terrain pack) next to Contours, ticked like them: it's under 1 MB in gentle country and tens to a couple of hundred MB in mountain states, shown on the row. The map layers sheet gets a Hill shading switch beside Contours (setting `map_hill_shading`, on by default). Both base maps draw it; the USGS topo map no longer carries relief. |
| 2026-10-22 | **Chart symbols follow US Chart No. 1** (Martin, from renders of the Rhode Island pack). Buoys lean, with a small circle at the position; light flares are magenta whatever the light's colour, because a coloured flare merges into a buoy of its colour and the label gives the colour ("Fl G 4s"). Beacons on stakes and piles are daybeacons: square on the port hand, triangle on the starboard hand, a diamond otherwise. T-ticks mark entry-restricted areas only; military practice and firing areas and the other regulated areas keep dashed limits (Martin, 2026-10-23: the firing areas off California ticked whole seas). Lit wind turbines keep their turbine symbol. Area limits come from traxmapmaker's `area_limit` lines (charts_revision 3), which leave out the shore and the chart-cell edges that split areas; packs without them keep drawing outlines (`limit_lines` marks the areas that have lines). |
| 2026-10-22 | **Depths in feet never read deeper than charted** (Martin). traxmapmaker's `depth_ft` keeps `round` for feet- and fathom-charted depths, which recovers the chart's figure exactly, and rounds down for metre-charted ones. It decides the units per feature, because NOAA cells don't flag units and mix them. It lands in the next charts rebuild; the app's styles keep reading `depth_ft`. |
| 2026-10-22 | **"Not for navigation" is a dialog that says why,** not a label always on the map (Martin). It opens the first time the map draws charts in each app run, with "Don't show this again". The Charts tab's line "Not for navigation · Why?" opens it any time, and can undo that choice. The reasons: charts go out of date (a download changes only when updated), leave things out (symbols, light sectors, notes; labels hidden until zoomed in), positions can be wrong or old, and MeshTrax isn't a certified chart plotter. |
| 2026-10-22 | **Downloaded areas: a teal outline of what the map showing draws** (Martin). Standard outlines the regions with a street map, USGS topo those with a USGS pack, and Charts the downloaded NOAA chart areas; Online it's the street map's. It's filled only Online, where it sets downloads apart from the online tiles: Offline everything drawn is downloaded, so a fill would tint the whole map. None on small maps (chat cards, mini maps). A **Downloaded areas** tile under Map details turns it off (setting `map_downloaded_areas`, on by default). Replaces the dashed pink region edges. |
| 2026-10-22 | **Phone GPS is parked; My location uses the radio's position only** (Martin). The store side of phone location (privacy forms, review videos) waits until offline maps and other features are done, so the next release asks for no new location permission. Shipped in #184. Phone GPS comes back later: see the roadmap's "Phone GPS (parked)". This replaces the 2026-10-17 and 2026-10-20 phone GPS rows. |
| 2026-10-22 | **The map follows the radio's GPS** (Martin, #184 and #186).<br>• **Markers:** with the radio's GPS on, the radio is a blue dot (grey "Last known" once its reading stops changing, 2026-11-16); with it off, or with no GPS module, it's the teal "You" pin at the typed-in position (never 0, 0).<br>• **My location:** shows only on a radio with a GPS module. GPS off: it offers to turn it on, since a first fix can take minutes.<br>• **Reads:** the radio's own telemetry every 10 s while the Node Map or the GPS dialog is open, every 60 s otherwise. The position comes in 0.0001° steps (about 11 m), and walking crosses one in about 8 s.<br>• **GPS interval:** the setting is gone. It only set how stale the radio's reported copy of its fix may get, and the GPS stays on either way. A new interval also waits out the pending one, so it can't follow app use.<br>• **Chrome:** a top-bar GPS icon (only with a GPS module) opens the switch, position and altitude. The Map tab has no title. The Chats \| Map bar is a plain edge-to-edge bar. |
| 2026-10-21 | **Charts follow NOAA's decluttering (SCAMIN) on every layer, at NOAA's standard-screen scale** (variant C, Martin, chosen from side-by-side renders of Puerto Rico test packs). Each feature appears from round(log2(279,541,132 × cos(lat) / SCAMIN)), at the earliest from its band's minzoom. In harbours, soundings come in one step after buoys and lights. |
| 2026-10-20 | **Charts carry the real NOAA content,** not a simplified view (Martin). traxmapmaker rebuilds the charts with traffic separation schemes, anchorages, restricted areas, bridges and overhead clearances, and caution areas. The current 9 layers stay. |
| 2026-10-20 | **My location: the phone's GPS where allowed, else the radio's position.** (Parked 2026-10-22: the radio only.) It asks while-in-use on the first tap. The phone is **its own marker** (Martin), a blue dot apart from the radio's "You". Nothing is read until the user has used My location once (remembered), and then only while a map is open with the app in front. Linux has no GPS and uses the radio. Desktop gets +/− buttons; phones pinch. |
| 2026-10-19 | **Copernicus GLO-30 is approved** for contours outside the US (Canada, Mexico, UK). A contours pack's `attribution` is then "USGS 3DEP", the Copernicus credit, or both, joined with "; ". The licence also requires redistributors to show: "The organisations in charge of the Copernicus programme by law or by delegation do not incur any liability for any use of the Copernicus WorldDEM-30." The app shows that alongside the credits wherever such a pack is in use, as it does the charts' "Not for navigation". **Agreed with traxmapmaker (SCHEMA.md "Pack metadata", FINDINGS §1.1):**<br>• Packs carry an optional plain-text `notice` metadata key, present only when a licence requires one.<br>• Several notices in one pack are joined by newlines.<br>• The key is in pack metadata only, not in `index.json`.<br>• The app shows every distinct notice of the packs in use (T5, `MapStyleState.notices`), and never matches on "Copernicus".<br>• First data: the Puerto Rico and US Virgin Islands contours. Two of their blocks have no 3DEP tile and use GLO-30. |
| 2026-10-26 | **Map hints: a small module for map facts no pack carries** (Martin). One versioned `hints.json` for the whole catalogue, listed in `index.json` (url, sha256), fetched with the catalogue, checked and cached for offline use (`MapPacksService.hints`, traxmap `MapHints`). Styles read its lists through `{list:<name>}` placeholders. First content: the desert parks (tan). Later: label emphasis, storm and seasonal closures, other corrections, all without rebuilding a pack. traxmapmaker FINDINGS §1.9. |
| 2026-10-27 | **Place icons keep a gap, so they never touch** (option C, Martin, chosen from downtown LA renders on the SoCal places). The most notable places go down first; another is drawn only if it is at least 64 px from every icon already drawn below zoom 14, where cities would crowd, and 40 px from zoom 14 in. Downtown LA on a phone: 24 icons at zoom 12 instead of 52, 39 at zoom 14 instead of 60; the backcountry barely changes. It replaces one icon per 40 px grid square, which let neighbours across a square's edge sit side by side. |
| 2026-11-02 | **Online tiles removed; the bundled base map goes down to towns** (Martin). Users got 404s from OSM's tile servers (the gap-tile wrapper dropped our User-Agent), and online maps fail where a mesh radio matters most. Gone: the Online \| Offline switch, `map_source`, the tile cache and its Clear button, `cached_network_image` and `flutter_cache_manager`; the old cache (up to 200,000 tiles) is deleted from the device. The world map grows into a base map, chosen from previews: Natural Earth plus GeoNames towns of 1,000+ people (CC BY 4.0), data to z7, 16.9 MB (z8 looked the same for +10 MB; z9 was over the 25 MB budget). Towns appear by size: 100k+ at z6, 25k at z7, 5k at z8, 1k at z9; names only, so collision hides a town and its name together. traxmap's `GapFillProvider` leaves out each base map tile a region pack has, at every zoom (past z7 the base map's tiles are reframed per tile, keeping only what reaches each), so the two never draw over each other; under charts it isn't masked (chart coverage is opaque, and its towns name the coast). Where nothing is downloaded the map stops zooming in at 10 (about 25 km across a phone) or where it already was, and "Download a region for detail" shows only there. Small maps open at 10 there instead of 13. |
| 2026-11-02 | **A region's download starts with the map alone** (Martin). Contours and hill shading are no longer ticked by default (replaces 2026-10-22's "ticked by default"); the sizes in the region list and on "Download a region for detail" are the map's. Ticking Contours still picks the variant in the user's units (`MapPacksService.preferredContours`). |
| 2026-11-03 | **Line of sight uses the contours packs, offline only** (Martin). The online Open-Meteo lookup goes. Heights come from where the line crosses the contours (3DEP 1″, finer than Open-Meteo's 90 m grid, and no ridge missed between samples), and the same data allows a 360° sweep from a point. Planned: roadmap, Later. |
| 2026-11-04 | **Dirt prefers the dirt road when it saves real distance** (Martin, after Dillon Road to Cap Rock went 92 km round by CA 62 instead of 63 km up Berdoo Canyon). Dirt is auto with `use_tracks` 1, `use_distance` 0.8 and `disable_hierarchy_pruning`, which the engine config allows for points up to 100 km apart (`max_distance_disable_hierarchy_culling`). Pure `shortest` was rejected: it crawls 25 h over sand tracks in Anza-Borrego to save 17 km; above 0.85 long trips got longer and slower; motorcycle `use_trails` still went round. Paved trips and towns are unchanged (Pasadena to Santa Monica stays on I-10). |
| 2026-11-04 | **13 more park kinds get a tint, outline and name** (Martin, after Point Reyes and Point Lobos had no outline). Added to the four: `national_seashore`, `national_lakeshore`, `national_recreation_area`, `national_historical_park`, `national_scenic_area`, `state_beach`, `state_historic_park`, `state_recreation_area`, `state_natural_reserve`, `state_reserve`, `state_vehicular_recreation_area`, `provincial_park` and `parque_nacional`. Left out: state forests, national wildlife refuges, national historic sites and marine reserves. Parks the packs class otherwise (Point Reyes is `protected_area`) come from the hints' `parks.include`, which widens to the new kinds' names. No pack rebuild. traxmapmaker FINDINGS §1.9, §10; [`park-maps.md`](park-maps.md). |
| 2026-11-05 | **Unpaved footways are trails** (Martin, after Santa Cruz Island's Pelican Bay Trail showed a name and no line). OSM tags some backcountry trails `highway=footway`, which the style left out to keep sidewalks off the map. A footway with `surface` unpaved now draws as a trail; sidewalks are paved or untagged (7–12 unpaved footways in nine city tiles). Every named footway takes the trail label, since `transportation_name` carries no surface. |
| 2026-11-05 | **Route shields** (Martin: the big highways were hard to pick out). Interstates from zoom 7, US and state routes from zoom 9, by `route_1_network` (`US:I`, `US:US`, or `network` us-state) with `route_1_ref`; express lanes and other networks get none. The Interstate and US shields follow the real signs (Wikimedia Commons' public-domain I-5, I-405, US 66 and US 101 drawings), in two widths since the renderer can't stretch an icon to its text; state routes are a white oval. Spacing 220 px: at 320, US 101 lost every seat through Hollywood to town names and peaks. Freeway lines keep their colour (Martin chose shields only over a stronger orange). |
| 2026-11-05 | **The legend explains the lines** (Martin). A "Roads, trails and lines" section: freeway, major road, road, dirt road or track, trail, the three shields, railway, stream, contour, park boundary, wilderness or national forest, and state or county line, each drawn from the style's own layers (traxmap `RoadLegendItem`). |
| 2026-11-05 | **Road casings are a wider line under the road** (Martin, after the PR #210 phone profile: frames waited on a busy raster thread while panning). With `line-gap-width` the renderer opens an offscreen layer for every road feature, 2,619 in one zoom 12 tile of downtown LA, and our road line covers the gap anyway. The casing is now the road's width plus a casing on each side; before and after renders differ only in antialiasing. |
| 2026-11-05 | **The renderer stays on flutter_map_vector_tiles 2.10.x** (`>=2.10.1 <2.11.0`) until 2.11 is taken on by itself. The app's `pubspec.lock` is gitignored, so every machine and CI resolve the newest allowed version: the phone was profiled on 2.10.1 while the Pi ran 2.9.1, and 2.11.0 (stricter expression types, new text metrics, label placement off the UI thread, `icon-text-fit`) appeared the same day. **Superseded the same day:** master moved to 2.11.x with #239, checked with `test/renderer_check_test.dart`, and PR #210 took it from master. On #210's styles, with the California street packs added to the check, every layer matched, route shields, road casings and trails included; renders of nine road scenes and the roads legend, light and dark, differed only in label placement (text about half a pixel lower, some shields and names placed elsewhere along their lines). |
| 2026-11-05 | **Routing, places and hints go to the live catalogue** (Martin). Once traxmapmaker publishes them to `https://maps.meshtrax.io/index.json`, test builds need no `MAP_INDEX_URL`, and `test/` is only for experiments on the Pi. The released app (1.9.8) reads only `packs`, `generated` and `schema_version` and has no routing, places or hints code, so the new sections change nothing for its users while `schema_version` stays 1. From the first publish the live rules hold: a build id is never reused, and the previous build stays for at least 30 days. |
| 2026-11-05 | **Major roads stay visible zoomed out** (Martin, after Death Valley's roads vanished with half the park on a phone). From zoom 8, trunk, primary and secondary roads get a casing half as wide as from zoom 11, so desert roads keep an edge on park tints and hill shading while a city's grid stays light. Secondary roads get their own zoom 8 width (CA 190 about 1 px at zoom 10, was 0.7), and wilderness and national forest edges start at zoom 11, not 9: zoomed out they run beside the roads and read as roads. Tertiary roads such as Badwater Road only enter the packs at zoom 11; including them earlier would be a pack rebuild, not taken now. |
| 2026-11-05 | **Routing credits join the map credits** (FINDINGS 1.5, agreed with traxmapmaker). Each routing region's `attribution` (its sources' credits with "; " between them, worded as in the packs) and `notice` (only where GLO-30 heights are used) go into the routing manifest at install, so they show offline too. While routing data is installed, every map's credits chip lists them with the packs' credits, since a route can draw on any map. A credit another one already holds is left out, so the routing data's "© OpenStreetMap contributors" doesn't repeat the street map's "© OpenMapTiles © OpenStreetMap contributors". |
| 2026-11-07 | **Maps install from a drive through the same screens** (Martin: "Why can't it be the same as it is now for the internet"). The outage kit is traxmapmaker's stick: `MeshTrax-maps/` holds the root's files byte-identical at their URL paths, beside its `index.json` (FINDINGS §1.10). **Use a drive** (Offline maps ⋮, and under Retry when the server can't be reached) switches `MapPacksService` to the drive's catalogue, keeping only entries whose file is on it at its URL path with the listed size; routing and places take the same catalogue (`MapPacksService.catalogue`). Installs copy through `DrivePackDownloader` (suffix `.drive`) and hand over exactly as downloads do, merged with the network's by `CombinedPackDownloader`. The source isn't saved: Back to internet, the drive going away (checked every 5 s and before each copy) or a restart returns to the server's catalogue. A device that never had the server's catalogue keeps the drive's as its cache (dated by `generated`, no ETag). Folder access: SAF on Android (`MeshTraxDrive.kt`), the document picker with security-scoped access on iOS (`DriveFolder` in `AppDelegate.swift`), file_selector on desktops; file_selector can't do phones (it rejects USB and SD volumes and reads whole files into memory). Plan: traxmapmaker `experiments/designs/2026-11-07-drive-import-plan-meshtrax.md`. |
| 2026-11-07 | **A drive never takes a device back** (Martin). From a drive, Update shows only for a later build: a pack's `build_date`, the places catalogue's `poi.build` (now recorded per file in `poi/manifest.json`), routing's build. From the server, any other file still counts, so a rollback there reaches devices. Routing comes from a drive only when its build is the device's, or later and covering every routing region the device has (`RoutingService.driveBlock`): a new build replaces them all. Items still downloading from the server are left to finish. |
| 2026-11-16 | **The blue dot is blue only while the GPS reading changes** (safety review CH-07, decision 29, preliminary). A radio that loses its fix keeps reporting its last one, exactly; after a restart with no fix it reports the position it stored, at altitude 0.<br>• **Fresh:** a reading that differs at all (latitude, longitude or altitude) from the one before it in this connection. A fix standing still still moves its altitude by centimetres. Fresh lasts 3 min after the last change (`MeshCoreConnector.selfGpsFreshFor`, three 60 s reads). A bench test with a real radio sets the figure: standing still with a fix, then with the fix lost.<br>• **Otherwise:** a grey dot labelled "Last known · 14:02" (the last change, in the phone's 12- or 24-hour time), or "Last known" when no change has been seen since connecting. After every connect it is grey for one read (10–60 s).<br>• **Elsewhere:** the route sheet says "From your last known position (14:02), may be old"; the My location and SOS dialogs add that line under the position, which is still filled in and sent; the Location and SOS cards' distance gets an outlined arrow and the "Last known" line.<br>• **Screen only:** Pathfinder keeps `selfPositionIsLive`, which never expires (#206). Nothing is stored: the last reading and its time last one connection and reset on a disconnect, a Bluetooth drop, a typed position and a handshake's SELF_INFO (a settings read keeps them). The map still opens on the position (#291).<br>• A position typed into the radio (GPS off) stays the teal "You" pin, unmarked. |
| 2026-11-17 | **Paved paths draw as walkways** (Martin, after Fort Mason in San Francisco showed almost none of its paths). OSM `class=path` footways, steps, pedestrian ways and cycleways that aren't tagged `surface` unpaved, untagged included, draw from zoom 14 as a thin, finely dashed warm grey line (`walkway`, under the trails), so city sidewalks show too. Trails are unchanged: path, bridleway and unpaved footway keep the bold dashed line. Pedestrian areas (plazas) are polygons and get no outline; unpaved steps, cycleways and pedestrian ways still draw nothing. The legend gains "Walkway or bike path". Whether sidewalks crowd a city is a later data decision, judged from renders of downtown San Francisco at zooms 16 and 17. |
| 2026-11-26 | **Your speed while the map follows you** (Martin: "in other map apps it will show your speed in the corner"; a card, chosen from three layouts; preliminary).<br>• **Where:** a card at the map's bottom left while My location keeps you in the middle (the button filled): one bold number with its unit in capitals under it, a thin line, then the heading with an arrow and the altitude, centred. It is flat with a thin outline, no shadow: on the map everything with a shadow is a button (Martin chose this over the first look and a raised one). In TRAX mode it sits above the group button. The credits and the offline card move to its right. A drag ends following and the card; GPS off, or a sheet that holds following, hides it. It doesn't fade in full screen. It is light or dark as the map is, not as the app is, since it sits on the map (Martin), as the credits are.<br>• **Units:** the app's (mph or km/h, ft or m) and true degrees; on the charts knots and degrees magnetic (WMM2025, as water routes give them).<br>• **Reads:** the radio every 3 s while it shows (`addSpeedViewer`); the radio refreshes its fix every second. Positions come in 11 m steps, so the speed is measured over at least 50 m, and over 10 s where there is one (`SelfMotion.motionNow`).<br>• **Stops:** the card shrinks to just the altitude once the radio has kept within 25 m three times as long as its speed takes to cross that, and at least 10 s (a car: 10 s; walking: about 54 s). After a stop it measures from where it set off, with just the altitude until it has gone 50 m (Martin: "No need to show an empty speed"). With no altitude either, nothing shows. A shared My location and TRAX keep their 2 minutes.<br>• **Old reading:** the card goes away while the GPS reading may be old (Martin: hidden rather than grey; the grey dot says it). It comes back with the next fresh reading. Altitude 0 is no fix and isn't shown. |
| 2026-12-21 | **German route shields** (Martin, with Germany's street maps). Autobahns get Germany's blue sign (Zeichen 405: a blue stretched hexagon on white) from zoom 7, like Interstates; Bundesstraßen the yellow one with a black border (Zeichen 401) from zoom 9, like US routes. Both show the number alone, as the signs do: "3" for A 3, "43a" for B 43a. They go by the way's `ref` ("A 3", "B 43a"), not its route: in the Germany master a quarter of the Autobahn pieces carry no `BAB` route (only their E-road, or none) and a third of the Bundesstraßen no `DE:national` one. A first route of another country's network (`FR:A-road`, `AT:B-road`) keeps a ref spelled the same way from taking a German sign; British refs ("A1", no space) never match. Two refs in one ("B 9;B 3") get none: the next piece of the road carries one. The legend lists both, after the state route. |
| 2026-12-23 | **Places of worship: an icon by faith, from zoom 13** (the owner, chosen from London and North West England renders of traxmapmaker's sample places 2026122303, which adds places of worship that have an English Wikipedia article). The icon follows `detail`: a church (also cathedral, abbey, chapel), a mosque, a synagogue, folded hands for a temple, gurdwara or shrine; purple like museums and history. With an article they would show from zoom 12 like every other article, and a city has dozens: they were 27 of the City of London's 47 icons at zoom 12. So a place of worship shows from zoom 13, after the other articles and before named places without one; a cathedral, abbey, minster or basilica stays at zoom 12. Then the City at zoom 12 draws one, and city centres from zoom 13 draw 10–40% places of worship. The app names them at zoom 16; the street map names none of the same ones. |

## Pitfalls already found

### Pack downloads (background_downloader, 2026-10-16)

Tested on the Pi (Linux desktop) against traxmapmaker's dev server at 8 MB/s. iPhone and Mac were measured on 2026-11-20 (below); Android still needs a phone.

- **Resuming needs `Accept-Ranges: bytes` and a strong `ETag` on the first, full response.** Without them the plugin decides the download can't resume: `pause()` turns into a retry, and the download starts over from byte 0, while still reporting progress from the pause point. traxmapmaker's dev server (`viewer/serve.py`) now sends both. R2 does. A rebuilt pack has a new ETag, so the download restarts, and the SHA-256 check guards the install either way.
- **Scoped downloaders don't track custom groups.** `FileDownloader.scoped('traxmap').start()` tracks only `traxmap.default`. Tasks in our `packs` group were never written to the database, so nothing could be restored after a kill. Fix: `trackTasksInGroup('packs')` before `start()`.
- **The 5-second `rescheduleKilledTasks` timer in `start()`** re-queued the task, but its updates never reached our listener. `restore()` now calls `start(doRescheduleKilledTasks: false)` and then `rescheduleKilledTasks()` itself.
- **Measured (90.6 MB charts pack):** pause at 32%, resume with one 206 range request, then verify and install in 21 s. The integration test was `traxmap/example/integration_test/pack_download_test.dart`; it left with the example app, and its source is kept in MeshTrax's `packages/traxmap/HISTORY.md`.
- **Hard kill on desktop:** the download restarts from 0% on the next launch, then finishes and installs (checksum identical). The plugin leaves its partial file (85–130 MB per kill) in `/tmp`; it's cleared on reboot.
- **iPhone and Mac, measured 2026-11-20:** an 875 MB file (a `DownloadFile`) through master's downloader, over Wi-Fi at about 45 MB/s on the phone and 95 MB/s on the Mac.
  - **iPhone XS locked at 5%:** the download kept going and was at 100% on unlock. The handover and install ran when the app woke.
  - **iPhone swiped away at 75%:** the download stops. At the next open, `restore()` queued it again by itself, but the file started over from 0% after a stall of about 40 s. Files already installed stayed.
  - **Mac quit at 30%** (a normal quit or SIGTERM): nothing downloads while the app is closed. The next launch starts it again from 0%.
  - **SHA-256 of the 875 MB file:** 6–29 s.
  - **Android** (swipe-away, force stop): still to measure.
- **Resume data is written only on pause**, so a download that was killed or quit can't resume; it starts over. An untested idea: pause running downloads when the app quits, and resume them at the next launch.
- **SHA-256 of a 207 MB pack** took about 10 s on the Pi in Dart. Phones may need it off the UI isolate for multi-GB packs.
- **No Android SDK on the Pi,** so the Android build (Kotlin 2.4, POST_NOTIFICATIONS, UIDT) is untested.
- **Room is checked before a download starts** (2026-12-08, so a slow connection isn't spent on a download that can't be kept). `MapPacksService.download` needs the new items' bytes, what the downloads under way still fetch, and `MapStorage.spareBytes` (200 MB). Free space comes from `MapStorage.freeForMaps` (the `meshtrax/storage` channel's `freeBytes`). When it's short, nothing starts and `downloadsRefused` carries `NoRoomToDownload`. The photo model goes through the same call. Windows and Linux don't answer `freeBytes`, so there it's skipped.
  - On Android the plugin writes each file to a temporary file in the app's folders on the phone, and moves it into place when it's done. That's a rename with the maps on the phone, and a copy with them on an SD card, so `freeForMaps` counts the phone's free space there too, whichever is less.
  - The plugin's own `Config.checkAvailableSpace` stays off: on Android it always measures the phone's storage (`Environment.getDataDirectory()`), and its error is in English.

### Flutter and the renderer (2026-10-15/16)

- flutter_map_vector_tiles (2.9.1, Oct 2026):
  - It **detects gzipped tiles and inflates them on worker isolates**, so a provider should hand back raw compressed blobs.
  - Set `cacheBytesToDisk => false` for local packs, or it copies them into its disk cache.
  - It draws labels with Flutter's own text, so **no glyph `.pbf` files are needed**; `text-font` only matters in the browser.
  - Hillshade raster layers are skipped, which doesn't matter because terrain is vector.
  - Legacy filters (`["==","$type","Point"]`), `step`, `match`, `interpolate` and `circle-stroke` all work.
- **Check a renderer update with `test/renderer_check_test.dart` (2026-11-05).** Run it on the current version, change the version, then run it again. The second run fails on every style layer that matches different features or gets different property values on the same real tiles. It needs packs in `packages/traxmap/test/packs`: base, osm, contours, terrain and charts. The 2.11 check used DC, the San Juans, Anza-Borrego, Nevada and three chart areas. It checks what the expressions give, not how things are drawn: label placement, text metrics and line joins still need a look on screen. Run both versions on the same packs (`TRAXMAP_PACKS`): a result from other packs fails with "other tiles".
- **Zoom offset:** flutter_map zoom = MapLibre zoom + 1 for the same view. The renderer converts; nothing outside it should see flutter_map zooms.
- **Pack lists compare by content.** `OfflineMapView` compares `packs` by id and file path (fixed 2026-10-16), so apps may rebuild the list in `build()`. Before the fix, a new list object reloaded the style every frame.
- **flutter_map hit-testing swallows map gestures.** A `PolylineLayer`/`PolygonLayer` with a hit notifier counts every line as a hit, so a `GestureDetector` around it eats taps and long-presses meant for the map. The renderer puts overlays without handlers in passive layers with no hit testing, and forwards a gesture an overlay doesn't handle to the map's `onTap`/`onLongPress`. Without this, MeshTrax's line-of-sight long-press would break.
- **flutter_map `Marker.alignment` is the opposite of an anchor.** `Alignment.topCenter` puts the marker box *above* the point. The package's `MapMarker.anchor` uses the MapLibre meaning (the point of the marker that sits on the position) and converts with `Alignment(-x, -y)`.
- **Tiles look soft just below each whole zoom (fixed 2026-10-16).** flutter_map_vector_tiles draws each tile once into a bitmap at `floor(zoom)` and stretches it up to 2× until the next level; labels stay sharp because they're drawn every frame. The renderer now gives the tile layer a higher `devicePixelRatio` through `MediaQuery` (default 2× the screen density, capped at 4; `OfflineMapView.tileResolution` overrides it). Measured on the Pi at z13.9, edge sharpness rose from 105 to 184 (z13.0 is 238). Cost: tile bitmap memory and raster time grow with the square of the factor. Check frame times and memory on phones in Phase 2.
- **Report the starting camera.** flutter_map's `onPositionChanged` doesn't fire until the user moves. The renderer reports the camera once the map is ready (after the frame), so zoom-derived UI is right from the start.
- **Two `LatLng`s and the latlong2 range.** MeshTrax pins `latlong2 ^0.9.1`; the package accepts `>=0.9.1 <0.11.0`, as do flutter_map 8.3 and flutter_map_vector_tiles 2.9. The package's own `LatLng` clashes by name: import `package:traxmap/traxmap.dart` with `hide LatLng, LatLngBounds` where latlong2 is used, and convert with `package:traxmap/latlong2.dart` (`toOvm()`, `toLatLong2()`).
- **What the renderer can't do** (2026-10-18). This shapes the styles and the park overlays; the full list is in traxmapmaker FINDINGS §4, "App renderer limits for style authors".
  - **No `within`:** the parser rejects it.
  - **Fonts:** `text-font` only picks weight and italic. There's no font family, and no glyph PBFs are used.
  - **Sprites:** one `SpriteAtlas` per layer, so icon sheets must be merged. traxmap bundles one sheet per palette (`assets/sprites/light@2x`, `dark@2x`, drawn by `tool/make_sprites.py`); a style names its sheet as `{sprite}/light` and the renderer loads it from the asset bundle. Sprites, `line-pattern` and every `*-opacity` work. Each icon family shares one box and one position point, so `icon-anchor: top-left` with a negative `icon-offset` puts it on the feature at any size and rotation.
  - **Tapping features:** there's no query API for vector features.
- **Style arithmetic and style cost, measured on real chart tiles** (2026-10-20, for traxmapmaker's full-data charts proposal; traxmapmaker's local Puerto Rico test packs, the real 2.9.1 pipeline in `flutter test`):
  - **Arithmetic works:**
    - `["to-string",["round",["*",["get","depth_m"],3.28084]]]` matched the pack's `depth_ft` on 3,446 of 3,446 soundings;
    - `concat` builds "142 ft";
    - `to-string` drops a whole number's ".0";
    - one decimal is `["/",["round",["*",x,10]],10]`.
  - **Guard optional numbers:** a missing attribute makes `*` null, and `to-string` makes that "", so a label reads "VC  ft". Use `["case",["has","clearance_m"],…,""]`.
  - **List attributes:** `in` against a string is a substring test ("restricted" matches "entry_restricted"). For an exact match, wrap both in commas: `["in",",entry_restricted,",["concat",",",["get","restrictions"],","]]`.
  - **Cost** ≈ (style layers on a source layer) × (its features in the tile), at about 0.5–1 µs per filter evaluation, paid once per tile when it's rasterized.
    - 96 per-class layers added 0.5–1.2 ms per dense Puerto Rico harbour tile, where today's depth layers cost 2–20 ms.
    - In big harbours (structure about 2k features per tile), draw the dense layers with a few `match`-driven layers, not one layer per class.
- **Phone location (geolocator 14, 2026-10-20; parked 2026-10-22, kept for when it comes back):**
  - **The OS permission is no opt-in.** Android 11 and below grant location for every Bluetooth scan, and on Windows `checkPermission` *is* `RequestAccessAsync`, which can show the consent prompt. So `PhoneLocationService` reads nothing until My location has been tapped once.
  - **Location off:** with Location off, following (`getPositionStream`) makes Android pop Google's "turn on location" dialog by itself. Check `isLocationServiceEnabled` first.
  - **Stream errors don't close the stream.** Cancel the subscription on error, or a later tap can't start following again.
  - **Never asked reads as `denied`** on Android and iOS, not "unknown", so asking again on `denied` is what shows the prompt.
  - **iOS builds** need `BYPASS_PERMISSION_LOCATION_ALWAYS=1` in the environment (Swift Package Manager; the Podfile sets it for CocoaPods), or the binary references Always location (ITMS-90683).
- **Headless previews with real fonts, no native build** (2026-10-21): `flutter --show-test-device run -d flutter-tester -t <app.dart>` runs an app in the test engine without `flutter test`'s box-glyph test fonts and without the Linux desktop build. That build couldn't finish in 25 minutes on the busy Pi. Capture with `RepaintBoundary.toImage` and `exit(0)` when done. Inside `flutter test`, map labels always draw as boxes: the label painter names no font family, and `--use-test-fonts` is hard-wired.
- `RandomAccessFile` allows one pending operation at a time, so local tile reads need serializing.
- **Test hang:** `rootBundle` caches asset futures. A future created inside one `testWidgets` fake-async zone never completes when awaited from another. Load assets in plain `test()` with `TestWidgetsFlutterBinding.ensureInitialized()`.
- A bundled pack copied into app storage goes stale after a pipeline rebuild. Compare size plus the first 16 KiB, and reinstall when they differ.
- `flutter create --platforms ...` on an existing app re-adds the default counter `widget_test.dart`.
- macOS builds are sandboxed by default, so "install pack from a typed path" will fail outside the sandbox. Phase 4 downloads, or a file picker, avoid this.

### During the migration

- During the transition, `emptyState` can show the old raster map when no pack is installed. A raster `TileLayer` in `extraLayers` would cover the vector map, so don't use that.
- **background_downloader needs host-app setup** once MeshTrax depends on
  traxmap: Android `INTERNET` and `POST_NOTIFICATIONS`, and the macOS
  `com.apple.security.network.client` entitlement. The plugin's native code
  is built into the app as soon as traxmap is in `pubspec.yaml`, so add the
  setup in the same PR.

- **Widget tests and real file I/O deadlock.** I/O started inside `testWidgets` (e.g. the Offline maps screen's refresh after its first frame) completes in real time, but its callbacks run only when the fake clock is pumped. Awaiting that future inside `tester.runAsync` never returns. Alternate `runAsync(() => Future.delayed(5 ms))` and `pump()` until it completes, as `finishRefresh` in `offline_maps_charts_test.dart` does. Start services with real I/O inside `runAsync` before `pumpWidget`.

### Noticed in MeshTrax while planning the migration (not map issues)

- `_isSelectingPoi` is never set to true, so the POI-selection tap mode in `map_screen.dart` is dead code.
- `_collectSharedMarkers` starts an unawaited message-store reload on every build of the main map (which rebuilds on every connector notify).
- The "radar" path-trace button force-unwraps `selfLatitude!`.

## Routing (Valhalla, on PR #210)

BRouter was the first plan, Android only. Martin dropped it on 2026-10-25
for Valhalla, which runs on iOS too. The roadmap's Phase 7 has the status,
and traxmapmaker's FINDINGS 1.5 the data contract.

**Engine:** Valhalla 3.9.1 on every platform, the same version as the tiles,
behind `packages/traxroute` (requests and results, the store, the catalogue).
- **Linux:** Valhalla's own `valhalla_service`, named with
  `--dart-define=VALHALLA_SERVICE=<path>`. Without it, routing isn't offered.
- **Android:** valhalla-mobile 0.6.4 in `MeshTraxRouting.kt`, on the
  `meshtrax/routing` channel.
- **iOS:** valhalla-mobile 0.6.4 in the plugin `packages/traxroute_ios`, on
  the same channel (iOS 16.4 at least).

**Data:** the catalogue's top-level `routing` key, never in `packs`, entry
`valhalla-3.9`: one build for every region, since tiles from two builds
break routing, and a `.tar.gz` bundle per picker region with its size,
sha256 and credits.
- **On the device:** one plain tar, `routing/<build>/tiles.tar`, holding each
  tile once, and `manifest.json` with each region's tiles and credits. A new
  build replaces every installed region in one step; removing a region keeps
  the tiles another one uses.
- **Installing writes the whole tar again**, the new region and every kept
  one, so it waits for the disk at each megabyte (`copyTiles`). Until
  2026-12-08 it didn't: an `IOSink` takes all that is added at once, the
  unpacking outran the small writes, and a big region (Southern California)
  failed with "Out of Memory".
- **A bundle gone from the server** (the build moved on): the app reads the
  catalogue again and installs the current build. A catalogue that lists no
  regions never removes what's installed.
- **Without heights:** a region built with `"elevation": false` gives heights
  of −500, so the route has no climb or profile, and the panel says so.

**Path types** (Martin, 2026-10-25): one per route, no drive-then-walk. Where
the destination can't be reached that way, the route stops at the nearest
point it reaches and says how far short.
- **Paved:** `auto` with `exclude_unpaved`.
- **Dirt:** `auto` with `use_tracks` 1, `use_distance` 0.8 (Balanced; 0 is
  Fastest, 1 Direct) and hierarchy pruning off.
- **Hiking:** `pedestrian` with `use_tracks` 1, `max_hiking_difficulty` (the
  hardest trail), `use_hills` from the climbs option, and the pace as the
  walking speed.

**Next:** route time, memory and app size on a phone, once routing is in the
live catalogue.

## Open questions for the app

Each item now has a task in the [roadmap](offline-maps-roadmap.md).

- **Renderer on phones** (gate G1): measure frame time, memory and cold start
  on real Android and iOS phones, and compare with maplibre_gl. Check the
  tile resolution factor (2× screen density, capped at 4) there too.
- **Combined multi-pack source per kind** (task T3): each tile should come
  from whichever installed pack has it (e.g. Lake Tahoe across California
  and Nevada). Today `StyleContext` maps one pack per kind. This is needed
  as soon as users install neighbouring regions.
- **`StyleInfo` lists the pack kinds a style needs** (task T5), so the
  layers sheet can grey out maps whose packs aren't installed.
- **Offline maps screen:**
  - `RegionIndex` in `core.dart` (task T2);
  - `picker.geojson`: done, served by traxmapmaker on `dev/`;
  - the bundled world pack is deferred, because the picker draws on online
    tiles (decided 2026-10-17).
- **Charts get their own picker,** by coastal state (Phase 6): built as the Charts tab (S3d).
- **Night style** (red on black, for night vision) and **SDF icons** (buoys,
  peaks, trailheads). T9 brought colour sprite sheets (2026-10-22); icons that styles recolour (SDF) are still open.
