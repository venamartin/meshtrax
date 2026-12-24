# traxpoi

Offline points of interest and addresses for MeshTrax. It opens a region's
downloaded SQLite files read-only and searches them, typos included. It has
no screens.

The files are built by traxmapmaker (FINDINGS §1.8, the `poi` module).
This README and the two schema files are the contract between the build
and the app.

## Files

| Download | File | Schema |
| --- | --- | --- |
| Points of interest | `points-of-interest.sqlite` | [`lib/src/db/points_schema.drift`](lib/src/db/points_schema.drift) |
| Addresses | `addresses.sqlite` | [`lib/src/db/addresses_schema.drift`](lib/src/db/addresses_schema.drift) |

The schema files are plain SQLite. The build:
1. runs the schema file;
2. fills the tables;
3. fills each search index from its table:
   `INSERT INTO name_search (name_search) VALUES ('rebuild')` and
   `INSERT INTO street_search (street_search) VALUES ('rebuild')`;
4. fills `place_area` with each place's point (min = max);
5. sets `PRAGMA user_version = 1`, the schema version.

The app refuses a file with any other version, so a new schema needs a new
app.

### meta

| name | value |
| --- | --- |
| `build` | the build id |
| `build_date` | ISO date |
| `region` | picker path, e.g. `test/san-juans` |
| `attribution` | the credit line for the sources used, e.g. `© OpenStreetMap contributors · USGS GNIS · Wikipedia` |

### place

- **`name`**: the display name, or `''` for an unnamed place (see name).
- **`kind`**: one of the kinds below, OpenStreetMap-style. The app picks the icon and the translated type label from it.
- **`detail`**: an optional English type that is more specific than the kind, e.g. "Aerial tramway". The sheet shows it next to the label.
- **`lat`/`lon`**: the routing point.
- **`ele`**: metres.
- **`heritage`**: e.g. `nrhp:74000514`.
- **Source ids:** `wikidata` (`Q109973327`), `osm` (`n123`, `w972224775` or `r5`) and `gnis`.
- **`sources`**: the merged sources, comma-separated: `osm,wikidata,gnis,nrhp`.
- **`rank`**: 0 for none, 1 when the place has a Wikipedia article, 2 when it also has a heritage listing.

| Group | Kinds |
| --- | --- |
| Nature | `natural=peak` `natural=volcano` `natural=saddle` `mountain_pass=yes` `natural=spring` `natural=hot_spring` `waterway=waterfall` `natural=cave_entrance` `natural=arch` `natural=glacier` `natural=rock` `natural=stone` `natural=cliff` `natural=beach` |
| Trails and camping | `highway=trailhead` `tourism=camp_site` `tourism=picnic_site` `tourism=wilderness_hut` `tourism=alpine_hut` `amenity=shelter` `amenity=drinking_water` `amenity=water_point` `amenity=toilets` |
| Views | `tourism=viewpoint` `tourism=attraction` `man_made=observatory` `tourism=zoo` `tourism=theme_park` (no attractions inside a zoo or theme park) `amenity=place_of_worship` (only with an English Wikipedia article; `detail` is the article title's word, e.g. Church, Cathedral, Abbey, Mosque, Synagogue, Gurdwara, Shrine, Temple, else from its building or religion) |
| History | `historic=ruins` `historic=monument` `historic=memorial` `historic=fort` `historic=castle` `historic=ghost_town` `historic=mine` `man_made=mineshaft` `man_made=adit` `historic=yes` (any other named historic place, with `detail`) |
| Services | `amenity=ranger_station` `tourism=visitor_centre` `amenity=hospital` `amenity=police` `amenity=fire_station` `emergency=phone` `amenity=fuel` `highway=rest_area` `highway=services` (a travel center). Rest areas and travel centers without a name get one from the road beside them ("I-15 rest area, northbound"); `detail` lists their toilets and drinking water. |
| Museums | `tourism=museum`: public and park museums, and others with a Wikipedia article |

### wiki

- **`title`**: the English Wikipedia article's title. The app links to the full article from it.
- **`summary`**: the article's lead (everything before the first `==` heading), in this small Markdown subset and nothing else:
  - **Paragraphs:** one blank line (`\n\n`) between paragraphs, and no other newlines.
  - **Emphasis:** `**bold**` and `*italic*`, which may nest.
  - **Links:** `[text](place:<id>)` or `[text](feature:<id>)`, where the id is a place or feature in the same file. A link appears only where the article links to that place or feature; every other link is its plain text, since the app works offline. Link text has no emphasis.
  - **Escapes:** a literal `\`, `*`, `[` or `]` is written with a backslash before it.

### feature (search only)

| Kind | For |
| --- | --- |
| `place=city` `place=town` `place=village` `place=hamlet` `place=locality` | towns and named areas |
| `natural=water` | lakes and reservoirs |
| `waterway=river` `waterway=stream` | rivers and creeks |
| `natural=valley` `natural=ridge` `natural=mountain_range` `natural=gorge` | landforms |
| `leisure=park` `boundary=protected_area` | parks and protected areas (Box Cañon Falls Park, a wilderness) |
| `highway=path` `highway=track` `highway=road` | trails, dirt roads and other roads, one feature per name per area. `shape` holds the line. |

### name

Every searchable name: one row per name of a place or a feature. `role` is
`main`, `alt`, `old`, `official`, `short` or `redirect` (a Wikipedia
redirect). `norm` is the name normalized as below.

A place with no name (an unnamed spring, toilet or trailhead) has
`place.name` = `''` and no rows here: it's an icon on the map with its own
sheet, and search never finds it by name, only by its kind (see Search).
Features always have a name.

### photo

WebP, at most 320 px on the long side, quality 75. `file` is the Commons
file name. `author` and `licence` are plain text, e.g. "LCGS Russ" and
"CC BY 3.0".

### area (a column some files have)

A search row names where it is after its town: "Winchester, Hampshire".
The files of Britain's regions (England's nine, Wales and Scotland) give
each row its own area in a nullable `area TEXT` column. The build adds it
after running the schema file:

- `ALTER TABLE place ADD COLUMN area TEXT` and the same on `feature`: the
  area that holds the row's `lat`/`lon`.
- `ALTER TABLE street ADD COLUMN area TEXT` in the addresses file: the
  area that holds most of the street's addresses.

An area in England is its county, named as the picker writes it
("Hampshire", "Greater London"). Elsewhere it is the country: "Wales",
"Scotland", "Northern Ireland" or "France", also for rows in the band a
file takes past a border or across the sea (the coast by Calais). Where
none of them holds the row (at sea) it is NULL, never `''`. Other files
leave the column out.

A row without an area takes its file's, as before: the state for a split
state, Scotland, Wales, none for Ireland. The column doesn't change the
schema version: an app that doesn't know it ignores it.

## Name normalization

Both sides normalize names the same way. The build stores normalized names
in `name.norm` and `street.norm`, and the app normalizes only what you type.
[`lib/src/normalize.dart`](lib/src/normalize.dart) is the reference, and
[`test/normalize_vectors.json`](test/normalize_vectors.json) holds the cases
both sides must pass.

1. Drop apostrophes: `'` `’` `‘` `ʼ` and the backtick.
2. Write `&` as ` and `.
3. Fold accented Latin letters to ASCII with the table in `normalize.dart`.
   Don't use Unicode NFKD: it drops ø, ł and æ instead of folding them.
4. Lowercase.
5. Make every character that isn't `a–z` or `0–9` a space.
6. Split into words and expand abbreviations: place names with the place
   table, streets with the address table ("st" is saint in a place name and
   street in an address).
7. Join the words with single spaces.

## Search

1. **Candidates:** the trigram index finds every name that shares a trigram
   with a typed word. A typed name shorter than three letters is matched by
   prefix instead.
2. **Match:** each typed word must closely match a word of the name, or the
   start of one. The average of those word matches is the name's match.
3. **Order:** good matches first, then nearer ones. Notable places get a lift,
   and names much longer than what was typed get a small cost.
4. **Addresses:** the house number must match exactly. The street name, city,
   ZIP or postcode may have typos, and half a postcode ("SW1A") will do. The
   number may come first or after the street, as Mexico writes it ("Calle
   Durango 235 Celaya", "No. 235"). After the street, the words before it
   must name the whole street, though its "Calle" or "Avenida" may be left
   out, so "Highway 1" is no house on another highway. Candidates for an
   address also share the trigrams across its spaces, so "53 Street" isn't
   lost among thousands of numbered streets. Street, road and the four
   directions match in English or Quebec's French ("Sherbrooke Street West"
   is Rue Sherbrooke Ouest).
5. **Kinds:** a search that names a kind of place ("toilets", "gas station",
   by the words the app gives for each kind) also gets the places of that
   kind nearest to you, named or not. They rank by distance, and a name that
   only repeats the kind's word ("Toilets") gets no lift for being typed in
   full.
6. **Two files:** a row in the band two neighbouring regions' files share
   shows once: a place by its source id (else its name and point), a
   feature by its kind, name and point, an address by its number, unit,
   street and point to 4 decimals.
