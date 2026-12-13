/// Trex for MeshTrax: the routes people follow. GPX in and out, simplified
/// lines and distances along them. Pure Dart, no screens.
///
/// Trax are the tracks behind people; Trex are the routes they follow. See
/// docs/technical/trex-plan.md.
library;

export 'package:traxshare/traxshare.dart' show TrailPoint;

export 'src/build.dart';
export 'src/edit.dart';
export 'src/exif.dart';
export 'src/follow.dart';
export 'src/gpx_reader.dart';
export 'src/gpx_writer.dart';
export 'src/import.dart';
export 'src/line.dart';
export 'src/packets.dart' hide trexContentEnds;
export 'src/zip.dart';
