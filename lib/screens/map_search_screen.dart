import 'dart:async';

import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:traxcoords/traxcoords.dart';
import 'package:traxpoi/traxpoi.dart';

import '../helpers/geo_format.dart';
import '../helpers/poi_kinds.dart';
import '../helpers/position_text.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n.dart';
import '../models/app_settings.dart';

/// What the search page returns: a place to show, or a position to go to.
class MapSearchPick {
  final String name;
  final GeoPoint point;

  /// The point of interest, for its sheet; null for addresses, search-only
  /// names and typed positions.
  final int? placeId;
  final PoiRegion? region;

  const MapSearchPick(this.name, this.point, {this.placeId, this.region});
}

/// Searches the downloaded Points of interest and Addresses, and reads
/// typed positions in seven formats. Pops with a [MapSearchPick].
class MapSearchScreen extends StatefulWidget {
  final List<PoiRegion> regions;
  final GeoPoint? near;
  final UnitSystem units;

  /// The area a region's file covers ([PoiService.areaOf]).
  final String? Function(PoiRegion region)? areaOf;

  /// Text to search for straight away.
  final String? initialQuery;

  const MapSearchScreen({
    super.key,
    required this.regions,
    required this.near,
    required this.units,
    this.areaOf,
    this.initialQuery,
  });

  @override
  State<MapSearchScreen> createState() => _MapSearchScreenState();
}

class _MapSearchScreenState extends State<MapSearchScreen> {
  final _query = TextEditingController();
  List<CoordReading> _positions = const [];
  List<(SearchResult, PoiRegion)> _results = const [];
  Timer? _debounce;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    final q = widget.initialQuery;
    if (q != null) {
      _query.text = q;
      _onChanged(q);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    setState(() => _positions = parseCoordinates(text));
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 150), () => _search(text));
  }

  Future<void> _search(String text) async {
    final generation = ++_generation;
    final found = <(SearchResult, PoiRegion)>[];
    if (text.trim().isNotEmpty && mounted) {
      final kinds = poiKindsNamed(context.l10n, text);
      for (final region in widget.regions) {
        for (final r in await searchRegions(
          [region],
          text,
          near: widget.near,
          kinds: kinds,
        )) {
          found.add((r, region));
        }
      }
    }
    // One place in two files ranks the same in each. The copy that can name
    // its area wins: an old county's file can't once the picker has dropped
    // the county.
    bool named((SearchResult, PoiRegion) e) =>
        (e.$1.area ?? widget.areaOf?.call(e.$2)) != null;
    final seen = <String>{};
    found
      ..sort((a, b) {
        final byScore = b.$1.score.compareTo(a.$1.score);
        if (byScore != 0) return byScore;
        return (named(b) ? 1 : 0) - (named(a) ? 1 : 0);
      })
      ..retainWhere((e) => seen.add(e.$1.key));
    if (mounted && generation == _generation) {
      setState(() => _results = found.take(30).toList());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final empty =
        _query.text.trim().isNotEmpty && _positions.isEmpty && _results.isEmpty;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _query,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.search_hint,
            border: InputBorder.none,
          ),
          onChanged: _onChanged,
        ),
        actions: [
          if (_query.text.isNotEmpty)
            TextFieldTapRegion(
              child: IconButton(
                icon: const Icon(Icons.clear),
                tooltip: l10n.common_clear,
                onPressed: () {
                  _query.clear();
                  _onChanged('');
                },
              ),
            ),
        ],
      ),
      body: ListView(
        children: [
          if (widget.regions.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.search_noPlaces,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          for (final p in _positions)
            ListTile(
              leading: const Icon(Icons.my_location),
              title: Text(
                formatCoordinates(p.position, CoordFormat.decimalDegrees)!,
              ),
              subtitle: Text(coordFormatName(l10n, p.format)),
              onTap: () => Navigator.pop(
                context,
                MapSearchPick(
                  _query.text.trim(),
                  GeoPoint(p.position.lat, p.position.lon),
                ),
              ),
            ),
          for (final (r, region) in _results)
            ListTile(
              leading: Icon(poiKindIcon(r.kind)),
              title: Text(
                _title(l10n, r),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text.rich(
                TextSpan(
                  children: [
                    if (_where(r, region) case final where?)
                      TextSpan(
                        text: '$where\n',
                        style: TextStyle(color: theme.colorScheme.onSurface),
                      ),
                    TextSpan(
                      text: [
                        if (r.name.isNotEmpty) poiKindLabel(l10n, r.kind),
                        if (r.near case final nextTo?) l10n.search_near(nextTo),
                        if (widget.near case final near?)
                          GeoFormat.offset(
                            LatLng(near.lat, near.lon),
                            LatLng(r.point.lat, r.point.lon),
                            widget.units,
                          ).text,
                      ].join(' · '),
                    ),
                    if (poiKindCaveat(l10n, r.kind) case final caveat?)
                      TextSpan(
                        text: '\n$caveat',
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                  ],
                ),
              ),
              onTap: () => Navigator.pop(
                context,
                MapSearchPick(
                  r.type == ResultType.address
                      ? [r.name, ?r.town, ?r.postcode].join(', ')
                      : _title(l10n, r),
                  r.point,
                  placeId: r.type == ResultType.place ? r.id : null,
                  region: region,
                ),
              ),
            ),
          if (empty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.search_noResults),
            ),
        ],
      ),
    );
  }

  /// Where [r] is: its town and state or county ("Ouray, Colorado",
  /// "Winchester, Hampshire"), with an address's ZIP or postcode after
  /// them. The area is the row's own where its file has one, else the
  /// file's. An area named as its town ("Bristol") is said once.
  String? _where(SearchResult r, PoiRegion region) {
    final area = r.area ?? widget.areaOf?.call(region);
    final place = [?r.town, if (area != r.town) ?area].join(', ');
    final where = [if (place.isNotEmpty) place, ?r.postcode].join(' ');
    return where.isEmpty ? null : where;
  }

  /// A place without a name goes by its kind ("Toilets").
  String _title(AppLocalizations l10n, SearchResult r) =>
      r.name.isEmpty ? poiKindLabel(l10n, r.kind) : r.name;
}
