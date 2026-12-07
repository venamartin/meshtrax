/// TraxMap core: offline map packs and styles, in pure Dart (no Flutter).
///
/// Use this in isolates, background services, tools and tests. Flutter apps
/// import `package:traxmap/traxmap.dart`, which re-exports everything here.
library;

export 'src/packs/attribution.dart';
export 'src/packs/chart_area_index.dart';
export 'src/packs/combined_pack_downloader.dart';
export 'src/packs/download_item.dart';
export 'src/packs/drive_pack_downloader.dart';
export 'src/packs/geo.dart';
export 'src/packs/map_drive.dart';
export 'src/packs/map_hints.dart';
export 'src/packs/pack.dart';
export 'src/packs/pack_download.dart';
export 'src/packs/pack_index.dart';
export 'src/packs/pack_manager.dart' show PackManager, PackException;
export 'src/packs/pmtiles_header.dart';
export 'src/packs/region_index.dart';
export 'src/packs/world_places.dart';
export 'src/styles/style_info.dart';
export 'src/styles/style_registry.dart';
