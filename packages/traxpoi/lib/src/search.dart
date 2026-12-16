import 'dart:math' as math;

import 'normalize.dart';

/// A position in degrees.
class GeoPoint {
  final double lat;
  final double lon;

  const GeoPoint(this.lat, this.lon);

  double kmTo(GeoPoint other) {
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(other.lat - lat);
    final dLon = rad(other.lon - lon);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(lat)) *
            math.cos(rad(other.lat)) *
            math.pow(math.sin(dLon / 2), 2);
    return 6371 * 2 * math.asin(math.sqrt(a));
  }

  @override
  String toString() => '$lat, $lon';
}

/// The FTS5 query that finds every name sharing a trigram with [norm]:
/// a typo still leaves most of a word's trigrams intact. With
/// [acrossWords], the trigrams across a space too, so a street whose words
/// sit together as typed ("53 street", "calle oro") ranks above the
/// thousands that only share the letters of its longer words. Null when it
/// has none.
String? trigramQuery(String norm, {bool acrossWords = false}) {
  final trigrams = <String>{
    for (final word in norm.split(' '))
      for (var i = 0; i + 3 <= word.length; i++) word.substring(i, i + 3),
    if (acrossWords)
      for (var i = 0; i + 3 <= norm.length; i++)
        if (norm.substring(i, i + 3).contains(' ')) norm.substring(i, i + 3),
  };
  if (trigrams.isEmpty) return null;
  return trigrams.map((t) => '"$t"').join(' OR ');
}

/// How alike two words are, 0–100: twice the length of their longest
/// common subsequence over their combined length, rounded.
int similarity(String a, String b) {
  if (a.isEmpty || b.isEmpty) return 0;
  var above = List<int>.filled(b.length + 1, 0);
  var row = List<int>.filled(b.length + 1, 0);
  for (var i = 0; i < a.length; i++) {
    for (var j = 0; j < b.length; j++) {
      row[j + 1] = a.codeUnitAt(i) == b.codeUnitAt(j)
          ? above[j] + 1
          : math.max(above[j + 1], row[j]);
    }
    (above, row) = (row, above);
  }
  return (200 * above[b.length] / (a.length + b.length)).round();
}

/// How well the normalized [query] matches the normalized [name], 0–100:
/// every query word must closely match a word of the name (a word still
/// being typed may match the start of one), and the average decides.
/// 0 when any query word has no match.
double wordMatch(String query, String name) {
  final nameWords = name.split(' ');
  var total = 0;
  final queryWords = query.split(' ');
  for (final q in queryWords) {
    var best = 0;
    for (final w in nameWords) {
      best = math.max(best, similarity(q, w));
      if (q.length >= 2 && w.startsWith(q)) best = math.max(best, 90);
    }
    if (best < 60) return 0;
    total += best;
  }
  return total / queryWords.length;
}

/// The kinds a search names, with how well it matches each, for a kind's
/// [names] (its label and other words for it): every typed word must match,
/// as for a place's name, and loosely matched kinds are left out. Nothing
/// until three letters are typed.
Map<String, double> kindsNamed(
  String query,
  Map<String, Iterable<String>> names,
) {
  final norm = normalizeName(query, NameRules.places);
  if (norm.length < 3) return const {};
  final found = <String, double>{};
  for (final MapEntry(key: kind, value: words) in names.entries) {
    for (final word in words) {
      final match = wordMatch(norm, normalizeName(word, NameRules.places));
      if (match >= 85 && match > (found[kind] ?? 0)) found[kind] = match;
    }
  }
  return found;
}

/// The order of results: good matches first, then nearer ones, with a lift
/// for the name typed exactly and for notable places (an article, a
/// heritage listing, a town), and a small cost for each word the matched
/// name has beyond what was typed.
double rankScore({
  required double match,
  required int queryWords,
  required int nameWords,
  double? km,
  int notability = 0,
  bool exact = false,
}) =>
    match -
    (km == null ? 0 : math.min(km, 300) / 30) +
    (exact ? 15 : 0) +
    notability * 1.5 -
    math.max(0, nameWords - queryWords) * 0.5;

/// How well an address query's words (after the house number) match a
/// street, 0–100: the leading words must match the street name, and words
/// after them may name its town or ZIP. A town or ZIP that matches costs
/// nothing. On a street with no town recorded it costs a little, so the
/// address is still found ("607 Main St Ouray" on a Main Street whose town
/// wasn't mapped); on a street in another town it costs much more, so a
/// look-alike street elsewhere ranks below the street that was asked for.
/// A street word in English or Quebec's French matches the other
/// ([_otherLanguage]).
double addressMatch(List<String> query, String street, List<String> place) {
  final own = street.split(' ').toSet();
  final words = [
    for (final w in query)
      own.contains(_otherLanguage[w]) ? _otherLanguage[w]! : w,
  ];
  for (var n = words.length; n > 0; n--) {
    final streetMatch = wordMatch(words.take(n).join(' '), street);
    if (streetMatch == 0) continue;
    var cost = 0.0;
    for (final w in words.skip(n)) {
      final inPlace = place.any(
        (p) => similarity(w, p) >= 80 || (w.length >= 2 && p.startsWith(w)),
      );
      if (!inPlace) cost += place.isEmpty ? 5 : 25;
    }
    return math.max(1, streetMatch - cost);
  }
  return 0;
}

/// Street words in English and in Quebec's French: "1001 Sherbrooke Street
/// West" is on Rue Sherbrooke Ouest, and the other way round.
const _otherLanguage = {
  'street': 'rue',
  'rue': 'street',
  'road': 'chemin',
  'chemin': 'road',
  'north': 'nord',
  'nord': 'north',
  'south': 'sud',
  'sud': 'south',
  'east': 'est',
  'est': 'east',
  'west': 'ouest',
  'ouest': 'west',
};

/// An address query read one way: its house [number], the [words] around
/// it (the street, then maybe its town or postcode), and for a number typed
/// after the street, the [street] words before it.
typedef AddressQuery = ({
  String number,
  List<String> words,
  List<String>? street,
});

/// The ways an address query's normalized [words] read as a house number
/// and its street: the number first, as most places write it ("235 Calle
/// Durango Celaya"), or after the street, as Mexico does ("Calle Durango
/// 235 Celaya", "Calle Durango No. 235"). Any number may be the house's:
/// "5 de Mayo 12" is number 12 on Avenida 5 de Mayo.
List<AddressQuery> addressQueries(List<String> words) {
  final queries = <AddressQuery>[];
  for (var i = 0; i < words.length; i++) {
    if (!RegExp(r'^\d+[a-z]?$').hasMatch(words[i])) continue;
    if (i == 0) {
      if (words.length > 1) {
        queries.add((number: words[0], words: words.sublist(1), street: null));
      }
      continue;
    }
    var street = words.sublist(0, i);
    if (const {'no', 'num', 'numero'}.contains(street.last)) {
      street = street.sublist(0, street.length - 1);
    }
    if (street.isEmpty) continue;
    queries.add((
      number: words[i],
      words: [...street, ...words.skip(i + 1)],
      street: street,
    ));
  }
  return queries;
}

/// Whether the words typed before a house number ([AddressQuery.street])
/// name all of [street], so that a number in a road's own name ("Highway
/// 1", "Calle 31") isn't read as a house on another road. Its "Calle" or
/// "Avenida" may be left out, as people often do.
bool namesStreet(List<String> typed, String street) {
  final own = street
      .split(' ')
      .where((w) => !const {'calle', 'avenida'}.contains(w))
      .join(' ');
  return own.isNotEmpty && wordMatch(own, typed.join(' ')) > 0;
}

/// Whether a house number written as a range ("137-139") takes in
/// [number]. When both ends are odd or both even, it is one side of the
/// street and takes in only that side's numbers.
bool numberInRange(String range, String number) {
  final m = RegExp(r'^(\d+)\s*-\s*(\d+)$').firstMatch(range.trim());
  final n = int.tryParse(number);
  if (m == null || n == null) return false;
  final from = int.parse(m[1]!), to = int.parse(m[2]!);
  if (n < from || n > to) return false;
  return from.isOdd != to.isOdd || n.isOdd == from.isOdd;
}

/// What offering the street of an address query costs in rank, for when
/// its house number isn't in the addresses: an exact address still comes
/// first, a same-numbered house on a look-alike street elsewhere after it.
const streetInsteadCost = 30.0;

/// How closely a road's name must match the typed street to be offered for
/// an address: typos pass ("fothill drive"), a different street that only
/// shares letters with the street and its town doesn't.
const streetMatchFloor = 90.0;
