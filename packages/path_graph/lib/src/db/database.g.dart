// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $GraphNodesTable extends GraphNodes
    with TableInfo<$GraphNodesTable, GraphNode> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GraphNodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hashBytesMeta =
      const VerificationMeta('hashBytes');
  @override
  late final GeneratedColumn<String> hashBytes = GeneratedColumn<String>(
      'hash_bytes', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
      'role', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
      'lat', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _lonMeta = const VerificationMeta('lon');
  @override
  late final GeneratedColumn<double> lon = GeneratedColumn<double>(
      'lon', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _lastHeardMeta =
      const VerificationMeta('lastHeard');
  @override
  late final GeneratedColumn<int> lastHeard = GeneratedColumn<int>(
      'last_heard', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pubkeyMeta = const VerificationMeta('pubkey');
  @override
  late final GeneratedColumn<String> pubkey = GeneratedColumn<String>(
      'pubkey', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _movedAtMeta =
      const VerificationMeta('movedAt');
  @override
  late final GeneratedColumn<int> movedAt = GeneratedColumn<int>(
      'moved_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _movingOverrideMeta =
      const VerificationMeta('movingOverride');
  @override
  late final GeneratedColumn<String> movingOverride = GeneratedColumn<String>(
      'moving_override', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _autoMovingAtMeta =
      const VerificationMeta('autoMovingAt');
  @override
  late final GeneratedColumn<int> autoMovingAt = GeneratedColumn<int>(
      'auto_moving_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _autoRidesWithMeAtMeta =
      const VerificationMeta('autoRidesWithMeAt');
  @override
  late final GeneratedColumn<int> autoRidesWithMeAt = GeneratedColumn<int>(
      'auto_rides_with_me_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _seenListenedMeta =
      const VerificationMeta('seenListened');
  @override
  late final GeneratedColumn<int> seenListened = GeneratedColumn<int>(
      'seen_listened', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        hashBytes,
        name,
        role,
        lat,
        lon,
        lastHeard,
        source,
        pubkey,
        movedAt,
        movingOverride,
        autoMovingAt,
        autoRidesWithMeAt,
        seenListened
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'graph_nodes';
  @override
  VerificationContext validateIntegrity(Insertable<GraphNode> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hash_bytes')) {
      context.handle(_hashBytesMeta,
          hashBytes.isAcceptableOrUnknown(data['hash_bytes']!, _hashBytesMeta));
    } else if (isInserting) {
      context.missing(_hashBytesMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    }
    if (data.containsKey('role')) {
      context.handle(
          _roleMeta, role.isAcceptableOrUnknown(data['role']!, _roleMeta));
    }
    if (data.containsKey('lat')) {
      context.handle(
          _latMeta, lat.isAcceptableOrUnknown(data['lat']!, _latMeta));
    }
    if (data.containsKey('lon')) {
      context.handle(
          _lonMeta, lon.isAcceptableOrUnknown(data['lon']!, _lonMeta));
    }
    if (data.containsKey('last_heard')) {
      context.handle(_lastHeardMeta,
          lastHeard.isAcceptableOrUnknown(data['last_heard']!, _lastHeardMeta));
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('pubkey')) {
      context.handle(_pubkeyMeta,
          pubkey.isAcceptableOrUnknown(data['pubkey']!, _pubkeyMeta));
    }
    if (data.containsKey('moved_at')) {
      context.handle(_movedAtMeta,
          movedAt.isAcceptableOrUnknown(data['moved_at']!, _movedAtMeta));
    }
    if (data.containsKey('moving_override')) {
      context.handle(
          _movingOverrideMeta,
          movingOverride.isAcceptableOrUnknown(
              data['moving_override']!, _movingOverrideMeta));
    }
    if (data.containsKey('auto_moving_at')) {
      context.handle(
          _autoMovingAtMeta,
          autoMovingAt.isAcceptableOrUnknown(
              data['auto_moving_at']!, _autoMovingAtMeta));
    }
    if (data.containsKey('auto_rides_with_me_at')) {
      context.handle(
          _autoRidesWithMeAtMeta,
          autoRidesWithMeAt.isAcceptableOrUnknown(
              data['auto_rides_with_me_at']!, _autoRidesWithMeAtMeta));
    }
    if (data.containsKey('seen_listened')) {
      context.handle(
          _seenListenedMeta,
          seenListened.isAcceptableOrUnknown(
              data['seen_listened']!, _seenListenedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {hashBytes};
  @override
  GraphNode map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GraphNode(
      hashBytes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}hash_bytes'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name']),
      role: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}role']),
      lat: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}lat']),
      lon: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}lon']),
      lastHeard: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}last_heard']),
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      pubkey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}pubkey']),
      movedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}moved_at']),
      movingOverride: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}moving_override']),
      autoMovingAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}auto_moving_at']),
      autoRidesWithMeAt: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}auto_rides_with_me_at']),
      seenListened: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}seen_listened']),
    );
  }

  @override
  $GraphNodesTable createAlias(String alias) {
    return $GraphNodesTable(attachedDatabase, alias);
  }
}

class GraphNode extends DataClass implements Insertable<GraphNode> {
  /// Uppercase hex at the graph's identity width.
  final String hashBytes;
  final String? name;
  final String? role;
  final double? lat;
  final double? lon;

  /// Arrival-time millis (never wire timestamps).
  final int? lastHeard;

  /// observed | advert
  final String source;

  /// Full 64-hex pubkey when known (enables re-collapse at other widths).
  final String? pubkey;

  /// Moving repeaters: arrival millis of the last advert that showed it
  /// somewhere else; the user's override (moves | withMe | staysPut);
  /// the watching-only detectors' last sightings.
  final int? movedAt;
  final String? movingOverride;
  final int? autoMovingAt;
  final int? autoRidesWithMeAt;

  /// The listening clock (graph_meta `listened_ms`) when this repeater was
  /// last seen: on any packet's path, on a path a packet gives, or by its
  /// own transmission. Unseen for [PathGraphConfig.offlineAfterHours] of
  /// listening, it is offline (dm-rules.md, "Offline repeaters").
  final int? seenListened;
  const GraphNode(
      {required this.hashBytes,
      this.name,
      this.role,
      this.lat,
      this.lon,
      this.lastHeard,
      required this.source,
      this.pubkey,
      this.movedAt,
      this.movingOverride,
      this.autoMovingAt,
      this.autoRidesWithMeAt,
      this.seenListened});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hash_bytes'] = Variable<String>(hashBytes);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || role != null) {
      map['role'] = Variable<String>(role);
    }
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lon != null) {
      map['lon'] = Variable<double>(lon);
    }
    if (!nullToAbsent || lastHeard != null) {
      map['last_heard'] = Variable<int>(lastHeard);
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || pubkey != null) {
      map['pubkey'] = Variable<String>(pubkey);
    }
    if (!nullToAbsent || movedAt != null) {
      map['moved_at'] = Variable<int>(movedAt);
    }
    if (!nullToAbsent || movingOverride != null) {
      map['moving_override'] = Variable<String>(movingOverride);
    }
    if (!nullToAbsent || autoMovingAt != null) {
      map['auto_moving_at'] = Variable<int>(autoMovingAt);
    }
    if (!nullToAbsent || autoRidesWithMeAt != null) {
      map['auto_rides_with_me_at'] = Variable<int>(autoRidesWithMeAt);
    }
    if (!nullToAbsent || seenListened != null) {
      map['seen_listened'] = Variable<int>(seenListened);
    }
    return map;
  }

  GraphNodesCompanion toCompanion(bool nullToAbsent) {
    return GraphNodesCompanion(
      hashBytes: Value(hashBytes),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      role: role == null && nullToAbsent ? const Value.absent() : Value(role),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lon: lon == null && nullToAbsent ? const Value.absent() : Value(lon),
      lastHeard: lastHeard == null && nullToAbsent
          ? const Value.absent()
          : Value(lastHeard),
      source: Value(source),
      pubkey:
          pubkey == null && nullToAbsent ? const Value.absent() : Value(pubkey),
      movedAt: movedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(movedAt),
      movingOverride: movingOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(movingOverride),
      autoMovingAt: autoMovingAt == null && nullToAbsent
          ? const Value.absent()
          : Value(autoMovingAt),
      autoRidesWithMeAt: autoRidesWithMeAt == null && nullToAbsent
          ? const Value.absent()
          : Value(autoRidesWithMeAt),
      seenListened: seenListened == null && nullToAbsent
          ? const Value.absent()
          : Value(seenListened),
    );
  }

  factory GraphNode.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GraphNode(
      hashBytes: serializer.fromJson<String>(json['hashBytes']),
      name: serializer.fromJson<String?>(json['name']),
      role: serializer.fromJson<String?>(json['role']),
      lat: serializer.fromJson<double?>(json['lat']),
      lon: serializer.fromJson<double?>(json['lon']),
      lastHeard: serializer.fromJson<int?>(json['lastHeard']),
      source: serializer.fromJson<String>(json['source']),
      pubkey: serializer.fromJson<String?>(json['pubkey']),
      movedAt: serializer.fromJson<int?>(json['movedAt']),
      movingOverride: serializer.fromJson<String?>(json['movingOverride']),
      autoMovingAt: serializer.fromJson<int?>(json['autoMovingAt']),
      autoRidesWithMeAt: serializer.fromJson<int?>(json['autoRidesWithMeAt']),
      seenListened: serializer.fromJson<int?>(json['seenListened']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hashBytes': serializer.toJson<String>(hashBytes),
      'name': serializer.toJson<String?>(name),
      'role': serializer.toJson<String?>(role),
      'lat': serializer.toJson<double?>(lat),
      'lon': serializer.toJson<double?>(lon),
      'lastHeard': serializer.toJson<int?>(lastHeard),
      'source': serializer.toJson<String>(source),
      'pubkey': serializer.toJson<String?>(pubkey),
      'movedAt': serializer.toJson<int?>(movedAt),
      'movingOverride': serializer.toJson<String?>(movingOverride),
      'autoMovingAt': serializer.toJson<int?>(autoMovingAt),
      'autoRidesWithMeAt': serializer.toJson<int?>(autoRidesWithMeAt),
      'seenListened': serializer.toJson<int?>(seenListened),
    };
  }

  GraphNode copyWith(
          {String? hashBytes,
          Value<String?> name = const Value.absent(),
          Value<String?> role = const Value.absent(),
          Value<double?> lat = const Value.absent(),
          Value<double?> lon = const Value.absent(),
          Value<int?> lastHeard = const Value.absent(),
          String? source,
          Value<String?> pubkey = const Value.absent(),
          Value<int?> movedAt = const Value.absent(),
          Value<String?> movingOverride = const Value.absent(),
          Value<int?> autoMovingAt = const Value.absent(),
          Value<int?> autoRidesWithMeAt = const Value.absent(),
          Value<int?> seenListened = const Value.absent()}) =>
      GraphNode(
        hashBytes: hashBytes ?? this.hashBytes,
        name: name.present ? name.value : this.name,
        role: role.present ? role.value : this.role,
        lat: lat.present ? lat.value : this.lat,
        lon: lon.present ? lon.value : this.lon,
        lastHeard: lastHeard.present ? lastHeard.value : this.lastHeard,
        source: source ?? this.source,
        pubkey: pubkey.present ? pubkey.value : this.pubkey,
        movedAt: movedAt.present ? movedAt.value : this.movedAt,
        movingOverride:
            movingOverride.present ? movingOverride.value : this.movingOverride,
        autoMovingAt:
            autoMovingAt.present ? autoMovingAt.value : this.autoMovingAt,
        autoRidesWithMeAt: autoRidesWithMeAt.present
            ? autoRidesWithMeAt.value
            : this.autoRidesWithMeAt,
        seenListened:
            seenListened.present ? seenListened.value : this.seenListened,
      );
  GraphNode copyWithCompanion(GraphNodesCompanion data) {
    return GraphNode(
      hashBytes: data.hashBytes.present ? data.hashBytes.value : this.hashBytes,
      name: data.name.present ? data.name.value : this.name,
      role: data.role.present ? data.role.value : this.role,
      lat: data.lat.present ? data.lat.value : this.lat,
      lon: data.lon.present ? data.lon.value : this.lon,
      lastHeard: data.lastHeard.present ? data.lastHeard.value : this.lastHeard,
      source: data.source.present ? data.source.value : this.source,
      pubkey: data.pubkey.present ? data.pubkey.value : this.pubkey,
      movedAt: data.movedAt.present ? data.movedAt.value : this.movedAt,
      movingOverride: data.movingOverride.present
          ? data.movingOverride.value
          : this.movingOverride,
      autoMovingAt: data.autoMovingAt.present
          ? data.autoMovingAt.value
          : this.autoMovingAt,
      autoRidesWithMeAt: data.autoRidesWithMeAt.present
          ? data.autoRidesWithMeAt.value
          : this.autoRidesWithMeAt,
      seenListened: data.seenListened.present
          ? data.seenListened.value
          : this.seenListened,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GraphNode(')
          ..write('hashBytes: $hashBytes, ')
          ..write('name: $name, ')
          ..write('role: $role, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('lastHeard: $lastHeard, ')
          ..write('source: $source, ')
          ..write('pubkey: $pubkey, ')
          ..write('movedAt: $movedAt, ')
          ..write('movingOverride: $movingOverride, ')
          ..write('autoMovingAt: $autoMovingAt, ')
          ..write('autoRidesWithMeAt: $autoRidesWithMeAt, ')
          ..write('seenListened: $seenListened')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      hashBytes,
      name,
      role,
      lat,
      lon,
      lastHeard,
      source,
      pubkey,
      movedAt,
      movingOverride,
      autoMovingAt,
      autoRidesWithMeAt,
      seenListened);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GraphNode &&
          other.hashBytes == this.hashBytes &&
          other.name == this.name &&
          other.role == this.role &&
          other.lat == this.lat &&
          other.lon == this.lon &&
          other.lastHeard == this.lastHeard &&
          other.source == this.source &&
          other.pubkey == this.pubkey &&
          other.movedAt == this.movedAt &&
          other.movingOverride == this.movingOverride &&
          other.autoMovingAt == this.autoMovingAt &&
          other.autoRidesWithMeAt == this.autoRidesWithMeAt &&
          other.seenListened == this.seenListened);
}

class GraphNodesCompanion extends UpdateCompanion<GraphNode> {
  final Value<String> hashBytes;
  final Value<String?> name;
  final Value<String?> role;
  final Value<double?> lat;
  final Value<double?> lon;
  final Value<int?> lastHeard;
  final Value<String> source;
  final Value<String?> pubkey;
  final Value<int?> movedAt;
  final Value<String?> movingOverride;
  final Value<int?> autoMovingAt;
  final Value<int?> autoRidesWithMeAt;
  final Value<int?> seenListened;
  final Value<int> rowid;
  const GraphNodesCompanion({
    this.hashBytes = const Value.absent(),
    this.name = const Value.absent(),
    this.role = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.lastHeard = const Value.absent(),
    this.source = const Value.absent(),
    this.pubkey = const Value.absent(),
    this.movedAt = const Value.absent(),
    this.movingOverride = const Value.absent(),
    this.autoMovingAt = const Value.absent(),
    this.autoRidesWithMeAt = const Value.absent(),
    this.seenListened = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GraphNodesCompanion.insert({
    required String hashBytes,
    this.name = const Value.absent(),
    this.role = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.lastHeard = const Value.absent(),
    required String source,
    this.pubkey = const Value.absent(),
    this.movedAt = const Value.absent(),
    this.movingOverride = const Value.absent(),
    this.autoMovingAt = const Value.absent(),
    this.autoRidesWithMeAt = const Value.absent(),
    this.seenListened = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : hashBytes = Value(hashBytes),
        source = Value(source);
  static Insertable<GraphNode> custom({
    Expression<String>? hashBytes,
    Expression<String>? name,
    Expression<String>? role,
    Expression<double>? lat,
    Expression<double>? lon,
    Expression<int>? lastHeard,
    Expression<String>? source,
    Expression<String>? pubkey,
    Expression<int>? movedAt,
    Expression<String>? movingOverride,
    Expression<int>? autoMovingAt,
    Expression<int>? autoRidesWithMeAt,
    Expression<int>? seenListened,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hashBytes != null) 'hash_bytes': hashBytes,
      if (name != null) 'name': name,
      if (role != null) 'role': role,
      if (lat != null) 'lat': lat,
      if (lon != null) 'lon': lon,
      if (lastHeard != null) 'last_heard': lastHeard,
      if (source != null) 'source': source,
      if (pubkey != null) 'pubkey': pubkey,
      if (movedAt != null) 'moved_at': movedAt,
      if (movingOverride != null) 'moving_override': movingOverride,
      if (autoMovingAt != null) 'auto_moving_at': autoMovingAt,
      if (autoRidesWithMeAt != null) 'auto_rides_with_me_at': autoRidesWithMeAt,
      if (seenListened != null) 'seen_listened': seenListened,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GraphNodesCompanion copyWith(
      {Value<String>? hashBytes,
      Value<String?>? name,
      Value<String?>? role,
      Value<double?>? lat,
      Value<double?>? lon,
      Value<int?>? lastHeard,
      Value<String>? source,
      Value<String?>? pubkey,
      Value<int?>? movedAt,
      Value<String?>? movingOverride,
      Value<int?>? autoMovingAt,
      Value<int?>? autoRidesWithMeAt,
      Value<int?>? seenListened,
      Value<int>? rowid}) {
    return GraphNodesCompanion(
      hashBytes: hashBytes ?? this.hashBytes,
      name: name ?? this.name,
      role: role ?? this.role,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      lastHeard: lastHeard ?? this.lastHeard,
      source: source ?? this.source,
      pubkey: pubkey ?? this.pubkey,
      movedAt: movedAt ?? this.movedAt,
      movingOverride: movingOverride ?? this.movingOverride,
      autoMovingAt: autoMovingAt ?? this.autoMovingAt,
      autoRidesWithMeAt: autoRidesWithMeAt ?? this.autoRidesWithMeAt,
      seenListened: seenListened ?? this.seenListened,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hashBytes.present) {
      map['hash_bytes'] = Variable<String>(hashBytes.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lon.present) {
      map['lon'] = Variable<double>(lon.value);
    }
    if (lastHeard.present) {
      map['last_heard'] = Variable<int>(lastHeard.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (pubkey.present) {
      map['pubkey'] = Variable<String>(pubkey.value);
    }
    if (movedAt.present) {
      map['moved_at'] = Variable<int>(movedAt.value);
    }
    if (movingOverride.present) {
      map['moving_override'] = Variable<String>(movingOverride.value);
    }
    if (autoMovingAt.present) {
      map['auto_moving_at'] = Variable<int>(autoMovingAt.value);
    }
    if (autoRidesWithMeAt.present) {
      map['auto_rides_with_me_at'] = Variable<int>(autoRidesWithMeAt.value);
    }
    if (seenListened.present) {
      map['seen_listened'] = Variable<int>(seenListened.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GraphNodesCompanion(')
          ..write('hashBytes: $hashBytes, ')
          ..write('name: $name, ')
          ..write('role: $role, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('lastHeard: $lastHeard, ')
          ..write('source: $source, ')
          ..write('pubkey: $pubkey, ')
          ..write('movedAt: $movedAt, ')
          ..write('movingOverride: $movingOverride, ')
          ..write('autoMovingAt: $autoMovingAt, ')
          ..write('autoRidesWithMeAt: $autoRidesWithMeAt, ')
          ..write('seenListened: $seenListened, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GraphEdgesTable extends GraphEdges
    with TableInfo<$GraphEdgesTable, GraphEdge> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GraphEdgesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _fromHashMeta =
      const VerificationMeta('fromHash');
  @override
  late final GeneratedColumn<String> fromHash = GeneratedColumn<String>(
      'from_hash', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _toHashMeta = const VerificationMeta('toHash');
  @override
  late final GeneratedColumn<String> toHash = GeneratedColumn<String>(
      'to_hash', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sMeta = const VerificationMeta('s');
  @override
  late final GeneratedColumn<int> s = GeneratedColumn<int>(
      's', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _nMeta = const VerificationMeta('n');
  @override
  late final GeneratedColumn<int> n = GeneratedColumn<int>(
      'n', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _failWeightMeta =
      const VerificationMeta('failWeight');
  @override
  late final GeneratedColumn<double> failWeight = GeneratedColumn<double>(
      'fail_weight', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastFailedMeta =
      const VerificationMeta('lastFailed');
  @override
  late final GeneratedColumn<int> lastFailed = GeneratedColumn<int>(
      'last_failed', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _trafficWeightMeta =
      const VerificationMeta('trafficWeight');
  @override
  late final GeneratedColumn<double> trafficWeight = GeneratedColumn<double>(
      'traffic_weight', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastObservedMeta =
      const VerificationMeta('lastObserved');
  @override
  late final GeneratedColumn<int> lastObserved = GeneratedColumn<int>(
      'last_observed', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _obsCountMeta =
      const VerificationMeta('obsCount');
  @override
  late final GeneratedColumn<int> obsCount = GeneratedColumn<int>(
      'obs_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _measuredSnrMeta =
      const VerificationMeta('measuredSnr');
  @override
  late final GeneratedColumn<double> measuredSnr = GeneratedColumn<double>(
      'measured_snr', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _firstObservedMeta =
      const VerificationMeta('firstObserved');
  @override
  late final GeneratedColumn<int> firstObserved = GeneratedColumn<int>(
      'first_observed', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        fromHash,
        toHash,
        s,
        n,
        failWeight,
        lastFailed,
        trafficWeight,
        lastObserved,
        obsCount,
        source,
        measuredSnr,
        firstObserved
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'graph_edges';
  @override
  VerificationContext validateIntegrity(Insertable<GraphEdge> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('from_hash')) {
      context.handle(_fromHashMeta,
          fromHash.isAcceptableOrUnknown(data['from_hash']!, _fromHashMeta));
    } else if (isInserting) {
      context.missing(_fromHashMeta);
    }
    if (data.containsKey('to_hash')) {
      context.handle(_toHashMeta,
          toHash.isAcceptableOrUnknown(data['to_hash']!, _toHashMeta));
    } else if (isInserting) {
      context.missing(_toHashMeta);
    }
    if (data.containsKey('s')) {
      context.handle(_sMeta, s.isAcceptableOrUnknown(data['s']!, _sMeta));
    }
    if (data.containsKey('n')) {
      context.handle(_nMeta, n.isAcceptableOrUnknown(data['n']!, _nMeta));
    }
    if (data.containsKey('fail_weight')) {
      context.handle(
          _failWeightMeta,
          failWeight.isAcceptableOrUnknown(
              data['fail_weight']!, _failWeightMeta));
    }
    if (data.containsKey('last_failed')) {
      context.handle(
          _lastFailedMeta,
          lastFailed.isAcceptableOrUnknown(
              data['last_failed']!, _lastFailedMeta));
    }
    if (data.containsKey('traffic_weight')) {
      context.handle(
          _trafficWeightMeta,
          trafficWeight.isAcceptableOrUnknown(
              data['traffic_weight']!, _trafficWeightMeta));
    }
    if (data.containsKey('last_observed')) {
      context.handle(
          _lastObservedMeta,
          lastObserved.isAcceptableOrUnknown(
              data['last_observed']!, _lastObservedMeta));
    }
    if (data.containsKey('obs_count')) {
      context.handle(_obsCountMeta,
          obsCount.isAcceptableOrUnknown(data['obs_count']!, _obsCountMeta));
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('measured_snr')) {
      context.handle(
          _measuredSnrMeta,
          measuredSnr.isAcceptableOrUnknown(
              data['measured_snr']!, _measuredSnrMeta));
    }
    if (data.containsKey('first_observed')) {
      context.handle(
          _firstObservedMeta,
          firstObserved.isAcceptableOrUnknown(
              data['first_observed']!, _firstObservedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {fromHash, toHash};
  @override
  GraphEdge map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GraphEdge(
      fromHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}from_hash'])!,
      toHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}to_hash'])!,
      s: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}s'])!,
      n: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}n'])!,
      failWeight: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}fail_weight'])!,
      lastFailed: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}last_failed']),
      trafficWeight: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}traffic_weight'])!,
      lastObserved: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}last_observed']),
      obsCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}obs_count'])!,
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      measuredSnr: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}measured_snr']),
      firstObserved: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}first_observed']),
    );
  }

  @override
  $GraphEdgesTable createAlias(String alias) {
    return $GraphEdgesTable(attachedDatabase, alias);
  }
}

class GraphEdge extends DataClass implements Insertable<GraphEdge> {
  final String fromHash;
  final String toHash;

  /// Attempt-counted evidence (successes / attempts over all time).
  final int s;
  final int n;

  /// Failed attempts still held against the link, fading at read from
  /// [lastFailed] ([PathGraphConfig.failureHalfLifeHours]).
  final double failWeight;
  final int? lastFailed;

  /// Passive-sighting EWMA (candidate ranking / tie-breaks, never p).
  final double trafficWeight;

  /// Arrival-time millis of last observation.
  final int? lastObserved;
  final int obsCount;
  final String source;

  /// Trace-fed per-hop SNR EWMA.
  final double? measuredSnr;

  /// Arrival-time millis of the first observation; null for links from
  /// before v9.
  final int? firstObserved;
  const GraphEdge(
      {required this.fromHash,
      required this.toHash,
      required this.s,
      required this.n,
      required this.failWeight,
      this.lastFailed,
      required this.trafficWeight,
      this.lastObserved,
      required this.obsCount,
      required this.source,
      this.measuredSnr,
      this.firstObserved});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['from_hash'] = Variable<String>(fromHash);
    map['to_hash'] = Variable<String>(toHash);
    map['s'] = Variable<int>(s);
    map['n'] = Variable<int>(n);
    map['fail_weight'] = Variable<double>(failWeight);
    if (!nullToAbsent || lastFailed != null) {
      map['last_failed'] = Variable<int>(lastFailed);
    }
    map['traffic_weight'] = Variable<double>(trafficWeight);
    if (!nullToAbsent || lastObserved != null) {
      map['last_observed'] = Variable<int>(lastObserved);
    }
    map['obs_count'] = Variable<int>(obsCount);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || measuredSnr != null) {
      map['measured_snr'] = Variable<double>(measuredSnr);
    }
    if (!nullToAbsent || firstObserved != null) {
      map['first_observed'] = Variable<int>(firstObserved);
    }
    return map;
  }

  GraphEdgesCompanion toCompanion(bool nullToAbsent) {
    return GraphEdgesCompanion(
      fromHash: Value(fromHash),
      toHash: Value(toHash),
      s: Value(s),
      n: Value(n),
      failWeight: Value(failWeight),
      lastFailed: lastFailed == null && nullToAbsent
          ? const Value.absent()
          : Value(lastFailed),
      trafficWeight: Value(trafficWeight),
      lastObserved: lastObserved == null && nullToAbsent
          ? const Value.absent()
          : Value(lastObserved),
      obsCount: Value(obsCount),
      source: Value(source),
      measuredSnr: measuredSnr == null && nullToAbsent
          ? const Value.absent()
          : Value(measuredSnr),
      firstObserved: firstObserved == null && nullToAbsent
          ? const Value.absent()
          : Value(firstObserved),
    );
  }

  factory GraphEdge.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GraphEdge(
      fromHash: serializer.fromJson<String>(json['fromHash']),
      toHash: serializer.fromJson<String>(json['toHash']),
      s: serializer.fromJson<int>(json['s']),
      n: serializer.fromJson<int>(json['n']),
      failWeight: serializer.fromJson<double>(json['failWeight']),
      lastFailed: serializer.fromJson<int?>(json['lastFailed']),
      trafficWeight: serializer.fromJson<double>(json['trafficWeight']),
      lastObserved: serializer.fromJson<int?>(json['lastObserved']),
      obsCount: serializer.fromJson<int>(json['obsCount']),
      source: serializer.fromJson<String>(json['source']),
      measuredSnr: serializer.fromJson<double?>(json['measuredSnr']),
      firstObserved: serializer.fromJson<int?>(json['firstObserved']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'fromHash': serializer.toJson<String>(fromHash),
      'toHash': serializer.toJson<String>(toHash),
      's': serializer.toJson<int>(s),
      'n': serializer.toJson<int>(n),
      'failWeight': serializer.toJson<double>(failWeight),
      'lastFailed': serializer.toJson<int?>(lastFailed),
      'trafficWeight': serializer.toJson<double>(trafficWeight),
      'lastObserved': serializer.toJson<int?>(lastObserved),
      'obsCount': serializer.toJson<int>(obsCount),
      'source': serializer.toJson<String>(source),
      'measuredSnr': serializer.toJson<double?>(measuredSnr),
      'firstObserved': serializer.toJson<int?>(firstObserved),
    };
  }

  GraphEdge copyWith(
          {String? fromHash,
          String? toHash,
          int? s,
          int? n,
          double? failWeight,
          Value<int?> lastFailed = const Value.absent(),
          double? trafficWeight,
          Value<int?> lastObserved = const Value.absent(),
          int? obsCount,
          String? source,
          Value<double?> measuredSnr = const Value.absent(),
          Value<int?> firstObserved = const Value.absent()}) =>
      GraphEdge(
        fromHash: fromHash ?? this.fromHash,
        toHash: toHash ?? this.toHash,
        s: s ?? this.s,
        n: n ?? this.n,
        failWeight: failWeight ?? this.failWeight,
        lastFailed: lastFailed.present ? lastFailed.value : this.lastFailed,
        trafficWeight: trafficWeight ?? this.trafficWeight,
        lastObserved:
            lastObserved.present ? lastObserved.value : this.lastObserved,
        obsCount: obsCount ?? this.obsCount,
        source: source ?? this.source,
        measuredSnr: measuredSnr.present ? measuredSnr.value : this.measuredSnr,
        firstObserved:
            firstObserved.present ? firstObserved.value : this.firstObserved,
      );
  GraphEdge copyWithCompanion(GraphEdgesCompanion data) {
    return GraphEdge(
      fromHash: data.fromHash.present ? data.fromHash.value : this.fromHash,
      toHash: data.toHash.present ? data.toHash.value : this.toHash,
      s: data.s.present ? data.s.value : this.s,
      n: data.n.present ? data.n.value : this.n,
      failWeight:
          data.failWeight.present ? data.failWeight.value : this.failWeight,
      lastFailed:
          data.lastFailed.present ? data.lastFailed.value : this.lastFailed,
      trafficWeight: data.trafficWeight.present
          ? data.trafficWeight.value
          : this.trafficWeight,
      lastObserved: data.lastObserved.present
          ? data.lastObserved.value
          : this.lastObserved,
      obsCount: data.obsCount.present ? data.obsCount.value : this.obsCount,
      source: data.source.present ? data.source.value : this.source,
      measuredSnr:
          data.measuredSnr.present ? data.measuredSnr.value : this.measuredSnr,
      firstObserved: data.firstObserved.present
          ? data.firstObserved.value
          : this.firstObserved,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GraphEdge(')
          ..write('fromHash: $fromHash, ')
          ..write('toHash: $toHash, ')
          ..write('s: $s, ')
          ..write('n: $n, ')
          ..write('failWeight: $failWeight, ')
          ..write('lastFailed: $lastFailed, ')
          ..write('trafficWeight: $trafficWeight, ')
          ..write('lastObserved: $lastObserved, ')
          ..write('obsCount: $obsCount, ')
          ..write('source: $source, ')
          ..write('measuredSnr: $measuredSnr, ')
          ..write('firstObserved: $firstObserved')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      fromHash,
      toHash,
      s,
      n,
      failWeight,
      lastFailed,
      trafficWeight,
      lastObserved,
      obsCount,
      source,
      measuredSnr,
      firstObserved);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GraphEdge &&
          other.fromHash == this.fromHash &&
          other.toHash == this.toHash &&
          other.s == this.s &&
          other.n == this.n &&
          other.failWeight == this.failWeight &&
          other.lastFailed == this.lastFailed &&
          other.trafficWeight == this.trafficWeight &&
          other.lastObserved == this.lastObserved &&
          other.obsCount == this.obsCount &&
          other.source == this.source &&
          other.measuredSnr == this.measuredSnr &&
          other.firstObserved == this.firstObserved);
}

class GraphEdgesCompanion extends UpdateCompanion<GraphEdge> {
  final Value<String> fromHash;
  final Value<String> toHash;
  final Value<int> s;
  final Value<int> n;
  final Value<double> failWeight;
  final Value<int?> lastFailed;
  final Value<double> trafficWeight;
  final Value<int?> lastObserved;
  final Value<int> obsCount;
  final Value<String> source;
  final Value<double?> measuredSnr;
  final Value<int?> firstObserved;
  final Value<int> rowid;
  const GraphEdgesCompanion({
    this.fromHash = const Value.absent(),
    this.toHash = const Value.absent(),
    this.s = const Value.absent(),
    this.n = const Value.absent(),
    this.failWeight = const Value.absent(),
    this.lastFailed = const Value.absent(),
    this.trafficWeight = const Value.absent(),
    this.lastObserved = const Value.absent(),
    this.obsCount = const Value.absent(),
    this.source = const Value.absent(),
    this.measuredSnr = const Value.absent(),
    this.firstObserved = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GraphEdgesCompanion.insert({
    required String fromHash,
    required String toHash,
    this.s = const Value.absent(),
    this.n = const Value.absent(),
    this.failWeight = const Value.absent(),
    this.lastFailed = const Value.absent(),
    this.trafficWeight = const Value.absent(),
    this.lastObserved = const Value.absent(),
    this.obsCount = const Value.absent(),
    required String source,
    this.measuredSnr = const Value.absent(),
    this.firstObserved = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : fromHash = Value(fromHash),
        toHash = Value(toHash),
        source = Value(source);
  static Insertable<GraphEdge> custom({
    Expression<String>? fromHash,
    Expression<String>? toHash,
    Expression<int>? s,
    Expression<int>? n,
    Expression<double>? failWeight,
    Expression<int>? lastFailed,
    Expression<double>? trafficWeight,
    Expression<int>? lastObserved,
    Expression<int>? obsCount,
    Expression<String>? source,
    Expression<double>? measuredSnr,
    Expression<int>? firstObserved,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (fromHash != null) 'from_hash': fromHash,
      if (toHash != null) 'to_hash': toHash,
      if (s != null) 's': s,
      if (n != null) 'n': n,
      if (failWeight != null) 'fail_weight': failWeight,
      if (lastFailed != null) 'last_failed': lastFailed,
      if (trafficWeight != null) 'traffic_weight': trafficWeight,
      if (lastObserved != null) 'last_observed': lastObserved,
      if (obsCount != null) 'obs_count': obsCount,
      if (source != null) 'source': source,
      if (measuredSnr != null) 'measured_snr': measuredSnr,
      if (firstObserved != null) 'first_observed': firstObserved,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GraphEdgesCompanion copyWith(
      {Value<String>? fromHash,
      Value<String>? toHash,
      Value<int>? s,
      Value<int>? n,
      Value<double>? failWeight,
      Value<int?>? lastFailed,
      Value<double>? trafficWeight,
      Value<int?>? lastObserved,
      Value<int>? obsCount,
      Value<String>? source,
      Value<double?>? measuredSnr,
      Value<int?>? firstObserved,
      Value<int>? rowid}) {
    return GraphEdgesCompanion(
      fromHash: fromHash ?? this.fromHash,
      toHash: toHash ?? this.toHash,
      s: s ?? this.s,
      n: n ?? this.n,
      failWeight: failWeight ?? this.failWeight,
      lastFailed: lastFailed ?? this.lastFailed,
      trafficWeight: trafficWeight ?? this.trafficWeight,
      lastObserved: lastObserved ?? this.lastObserved,
      obsCount: obsCount ?? this.obsCount,
      source: source ?? this.source,
      measuredSnr: measuredSnr ?? this.measuredSnr,
      firstObserved: firstObserved ?? this.firstObserved,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (fromHash.present) {
      map['from_hash'] = Variable<String>(fromHash.value);
    }
    if (toHash.present) {
      map['to_hash'] = Variable<String>(toHash.value);
    }
    if (s.present) {
      map['s'] = Variable<int>(s.value);
    }
    if (n.present) {
      map['n'] = Variable<int>(n.value);
    }
    if (failWeight.present) {
      map['fail_weight'] = Variable<double>(failWeight.value);
    }
    if (lastFailed.present) {
      map['last_failed'] = Variable<int>(lastFailed.value);
    }
    if (trafficWeight.present) {
      map['traffic_weight'] = Variable<double>(trafficWeight.value);
    }
    if (lastObserved.present) {
      map['last_observed'] = Variable<int>(lastObserved.value);
    }
    if (obsCount.present) {
      map['obs_count'] = Variable<int>(obsCount.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (measuredSnr.present) {
      map['measured_snr'] = Variable<double>(measuredSnr.value);
    }
    if (firstObserved.present) {
      map['first_observed'] = Variable<int>(firstObserved.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GraphEdgesCompanion(')
          ..write('fromHash: $fromHash, ')
          ..write('toHash: $toHash, ')
          ..write('s: $s, ')
          ..write('n: $n, ')
          ..write('failWeight: $failWeight, ')
          ..write('lastFailed: $lastFailed, ')
          ..write('trafficWeight: $trafficWeight, ')
          ..write('lastObserved: $lastObserved, ')
          ..write('obsCount: $obsCount, ')
          ..write('source: $source, ')
          ..write('measuredSnr: $measuredSnr, ')
          ..write('firstObserved: $firstObserved, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ContactIngressTable extends ContactIngress
    with TableInfo<$ContactIngressTable, ContactIngressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContactIngressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerPubkeyMeta =
      const VerificationMeta('ownerPubkey');
  @override
  late final GeneratedColumn<String> ownerPubkey = GeneratedColumn<String>(
      'owner_pubkey', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _repeaterHashMeta =
      const VerificationMeta('repeaterHash');
  @override
  late final GeneratedColumn<String> repeaterHash = GeneratedColumn<String>(
      'repeater_hash', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<double> weight = GeneratedColumn<double>(
      'weight', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _lastSeenMeta =
      const VerificationMeta('lastSeen');
  @override
  late final GeneratedColumn<int> lastSeen = GeneratedColumn<int>(
      'last_seen', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _evidenceMeta =
      const VerificationMeta('evidence');
  @override
  late final GeneratedColumn<String> evidence = GeneratedColumn<String>(
      'evidence', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _provenAtMeta =
      const VerificationMeta('provenAt');
  @override
  late final GeneratedColumn<int> provenAt = GeneratedColumn<int>(
      'proven_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _uplinkSnrMeta =
      const VerificationMeta('uplinkSnr');
  @override
  late final GeneratedColumn<double> uplinkSnr = GeneratedColumn<double>(
      'uplink_snr', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _downlinkSnrMeta =
      const VerificationMeta('downlinkSnr');
  @override
  late final GeneratedColumn<double> downlinkSnr = GeneratedColumn<double>(
      'downlink_snr', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _finalCountMeta =
      const VerificationMeta('finalCount');
  @override
  late final GeneratedColumn<int> finalCount = GeneratedColumn<int>(
      'final_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _penultimateCountMeta =
      const VerificationMeta('penultimateCount');
  @override
  late final GeneratedColumn<int> penultimateCount = GeneratedColumn<int>(
      'penultimate_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _provenCountMeta =
      const VerificationMeta('provenCount');
  @override
  late final GeneratedColumn<int> provenCount = GeneratedColumn<int>(
      'proven_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastHeardAtMeta =
      const VerificationMeta('lastHeardAt');
  @override
  late final GeneratedColumn<int> lastHeardAt = GeneratedColumn<int>(
      'last_heard_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _failedSinceProofMeta =
      const VerificationMeta('failedSinceProof');
  @override
  late final GeneratedColumn<int> failedSinceProof = GeneratedColumn<int>(
      'failed_since_proof', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _carriedMeta =
      const VerificationMeta('carried');
  @override
  late final GeneratedColumn<double> carried = GeneratedColumn<double>(
      'carried', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _notHeardMeta =
      const VerificationMeta('notHeard');
  @override
  late final GeneratedColumn<double> notHeard = GeneratedColumn<double>(
      'not_heard', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _showingsMeta =
      const VerificationMeta('showings');
  @override
  late final GeneratedColumn<int> showings = GeneratedColumn<int>(
      'showings', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _shownAtMeta =
      const VerificationMeta('shownAt');
  @override
  late final GeneratedColumn<int> shownAt = GeneratedColumn<int>(
      'shown_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _inUseMeta = const VerificationMeta('inUse');
  @override
  late final GeneratedColumn<bool> inUse = GeneratedColumn<bool>(
      'in_use', aliasedName, true,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("in_use" IN (0, 1))'));
  static const VerificationMeta _filedMeta = const VerificationMeta('filed');
  @override
  late final GeneratedColumn<int> filed = GeneratedColumn<int>(
      'filed', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _listRankMeta =
      const VerificationMeta('listRank');
  @override
  late final GeneratedColumn<int> listRank = GeneratedColumn<int>(
      'list_rank', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        ownerPubkey,
        repeaterHash,
        weight,
        lastSeen,
        evidence,
        provenAt,
        uplinkSnr,
        downlinkSnr,
        finalCount,
        penultimateCount,
        provenCount,
        lastHeardAt,
        failedSinceProof,
        carried,
        notHeard,
        showings,
        shownAt,
        inUse,
        filed,
        listRank
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contact_ingress';
  @override
  VerificationContext validateIntegrity(Insertable<ContactIngressData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_pubkey')) {
      context.handle(
          _ownerPubkeyMeta,
          ownerPubkey.isAcceptableOrUnknown(
              data['owner_pubkey']!, _ownerPubkeyMeta));
    } else if (isInserting) {
      context.missing(_ownerPubkeyMeta);
    }
    if (data.containsKey('repeater_hash')) {
      context.handle(
          _repeaterHashMeta,
          repeaterHash.isAcceptableOrUnknown(
              data['repeater_hash']!, _repeaterHashMeta));
    } else if (isInserting) {
      context.missing(_repeaterHashMeta);
    }
    if (data.containsKey('weight')) {
      context.handle(_weightMeta,
          weight.isAcceptableOrUnknown(data['weight']!, _weightMeta));
    } else if (isInserting) {
      context.missing(_weightMeta);
    }
    if (data.containsKey('last_seen')) {
      context.handle(_lastSeenMeta,
          lastSeen.isAcceptableOrUnknown(data['last_seen']!, _lastSeenMeta));
    } else if (isInserting) {
      context.missing(_lastSeenMeta);
    }
    if (data.containsKey('evidence')) {
      context.handle(_evidenceMeta,
          evidence.isAcceptableOrUnknown(data['evidence']!, _evidenceMeta));
    } else if (isInserting) {
      context.missing(_evidenceMeta);
    }
    if (data.containsKey('proven_at')) {
      context.handle(_provenAtMeta,
          provenAt.isAcceptableOrUnknown(data['proven_at']!, _provenAtMeta));
    }
    if (data.containsKey('uplink_snr')) {
      context.handle(_uplinkSnrMeta,
          uplinkSnr.isAcceptableOrUnknown(data['uplink_snr']!, _uplinkSnrMeta));
    }
    if (data.containsKey('downlink_snr')) {
      context.handle(
          _downlinkSnrMeta,
          downlinkSnr.isAcceptableOrUnknown(
              data['downlink_snr']!, _downlinkSnrMeta));
    }
    if (data.containsKey('final_count')) {
      context.handle(
          _finalCountMeta,
          finalCount.isAcceptableOrUnknown(
              data['final_count']!, _finalCountMeta));
    }
    if (data.containsKey('penultimate_count')) {
      context.handle(
          _penultimateCountMeta,
          penultimateCount.isAcceptableOrUnknown(
              data['penultimate_count']!, _penultimateCountMeta));
    }
    if (data.containsKey('proven_count')) {
      context.handle(
          _provenCountMeta,
          provenCount.isAcceptableOrUnknown(
              data['proven_count']!, _provenCountMeta));
    }
    if (data.containsKey('last_heard_at')) {
      context.handle(
          _lastHeardAtMeta,
          lastHeardAt.isAcceptableOrUnknown(
              data['last_heard_at']!, _lastHeardAtMeta));
    }
    if (data.containsKey('failed_since_proof')) {
      context.handle(
          _failedSinceProofMeta,
          failedSinceProof.isAcceptableOrUnknown(
              data['failed_since_proof']!, _failedSinceProofMeta));
    }
    if (data.containsKey('carried')) {
      context.handle(_carriedMeta,
          carried.isAcceptableOrUnknown(data['carried']!, _carriedMeta));
    }
    if (data.containsKey('not_heard')) {
      context.handle(_notHeardMeta,
          notHeard.isAcceptableOrUnknown(data['not_heard']!, _notHeardMeta));
    }
    if (data.containsKey('showings')) {
      context.handle(_showingsMeta,
          showings.isAcceptableOrUnknown(data['showings']!, _showingsMeta));
    }
    if (data.containsKey('shown_at')) {
      context.handle(_shownAtMeta,
          shownAt.isAcceptableOrUnknown(data['shown_at']!, _shownAtMeta));
    }
    if (data.containsKey('in_use')) {
      context.handle(
          _inUseMeta, inUse.isAcceptableOrUnknown(data['in_use']!, _inUseMeta));
    }
    if (data.containsKey('filed')) {
      context.handle(
          _filedMeta, filed.isAcceptableOrUnknown(data['filed']!, _filedMeta));
    }
    if (data.containsKey('list_rank')) {
      context.handle(_listRankMeta,
          listRank.isAcceptableOrUnknown(data['list_rank']!, _listRankMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerPubkey, repeaterHash};
  @override
  ContactIngressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContactIngressData(
      ownerPubkey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}owner_pubkey'])!,
      repeaterHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}repeater_hash'])!,
      weight: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}weight'])!,
      lastSeen: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}last_seen'])!,
      evidence: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}evidence'])!,
      provenAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}proven_at']),
      uplinkSnr: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}uplink_snr']),
      downlinkSnr: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}downlink_snr']),
      finalCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}final_count'])!,
      penultimateCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}penultimate_count'])!,
      provenCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}proven_count'])!,
      lastHeardAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}last_heard_at']),
      failedSinceProof: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}failed_since_proof'])!,
      carried: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}carried'])!,
      notHeard: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}not_heard'])!,
      showings: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}showings'])!,
      shownAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}shown_at']),
      inUse: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}in_use']),
      filed: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}filed'])!,
      listRank: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}list_rank']),
    );
  }

  @override
  $ContactIngressTable createAlias(String alias) {
    return $ContactIngressTable(attachedDatabase, alias);
  }
}

class ContactIngressData extends DataClass
    implements Insertable<ContactIngressData> {
  final String ownerPubkey;
  final String repeaterHash;
  final double weight;
  final int lastSeen;
  final String evidence;

  /// Arrival millis of the last proof in the SENDING direction (a
  /// delivered send, a trace, a Discover answer). Null = only ever
  /// heard, never proven to reach. Routes end only at proven rows.
  final int? provenAt;

  /// Measured first-hop link, both directions (Discover): uplink = how
  /// well they heard US, downlink = how well we heard THEM.
  final double? uplinkSnr;
  final double? downlinkSnr;

  /// Self rows only: hub signature. A repeater that shows up second-to-
  /// last far more often than last is a hub I hear *through*, not a
  /// doorstep I can reach — the ratio demotes it.
  final int finalCount;
  final int penultimateCount;

  /// Times this row was proven in the sending direction (delivered send,
  /// trace, Discover answer, my own echo) — "times it heard me" on my
  /// rows, "times it reached them" on a contact's.
  final int provenCount;

  /// Arrival millis of the last time this row was HEARD (its hop carried
  /// the owner's packet to me). A proof refreshes lastSeen but says
  /// nothing about hearing; the heard list ages from this.
  final int? lastHeardAt;

  /// Self rows: failed tries started at this repeater since it last proved
  /// it hears me; any proof resets it. A contact's end in use: their
  /// packets since it last showed that other repeaters heard first and it
  /// heard on none of their copies. Two put it in doubt (dm-rules.md,
  /// "Doubt" and "Where a route may end").
  final int failedSinceProof;

  /// Self rows: the record (dm-rules.md, "Its record"), packets of mine it
  /// carried and packets of mine not heard passed on.
  final double carried;
  final double notHeard;

  /// A contact's rows: how often it showed it is theirs, and when it last
  /// did.
  final int showings;
  final int? shownAt;

  /// The outgoing repeater in use (self rows), or a contact's end in use.
  /// Null on a row from before the record, which is read from what the
  /// row already holds the first time its owner is used.
  final bool? inUse;

  /// The order its last proof (self rows) or showing (a contact's) was
  /// filed in, so two in one millisecond keep their order across app
  /// starts (dm-rules.md, "How another repeater takes the start"). 0 on a
  /// row last proved or shown before the order was kept.
  final int filed;

  /// A contact's rows: the place in their newest list, the repeaters their
  /// phone said it hears best, the best first; null when that list does not
  /// name it (dm-rules.md, "Where a route may end"). The level it gave is
  /// [uplinkSnr].
  final int? listRank;
  const ContactIngressData(
      {required this.ownerPubkey,
      required this.repeaterHash,
      required this.weight,
      required this.lastSeen,
      required this.evidence,
      this.provenAt,
      this.uplinkSnr,
      this.downlinkSnr,
      required this.finalCount,
      required this.penultimateCount,
      required this.provenCount,
      this.lastHeardAt,
      required this.failedSinceProof,
      required this.carried,
      required this.notHeard,
      required this.showings,
      this.shownAt,
      this.inUse,
      required this.filed,
      this.listRank});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_pubkey'] = Variable<String>(ownerPubkey);
    map['repeater_hash'] = Variable<String>(repeaterHash);
    map['weight'] = Variable<double>(weight);
    map['last_seen'] = Variable<int>(lastSeen);
    map['evidence'] = Variable<String>(evidence);
    if (!nullToAbsent || provenAt != null) {
      map['proven_at'] = Variable<int>(provenAt);
    }
    if (!nullToAbsent || uplinkSnr != null) {
      map['uplink_snr'] = Variable<double>(uplinkSnr);
    }
    if (!nullToAbsent || downlinkSnr != null) {
      map['downlink_snr'] = Variable<double>(downlinkSnr);
    }
    map['final_count'] = Variable<int>(finalCount);
    map['penultimate_count'] = Variable<int>(penultimateCount);
    map['proven_count'] = Variable<int>(provenCount);
    if (!nullToAbsent || lastHeardAt != null) {
      map['last_heard_at'] = Variable<int>(lastHeardAt);
    }
    map['failed_since_proof'] = Variable<int>(failedSinceProof);
    map['carried'] = Variable<double>(carried);
    map['not_heard'] = Variable<double>(notHeard);
    map['showings'] = Variable<int>(showings);
    if (!nullToAbsent || shownAt != null) {
      map['shown_at'] = Variable<int>(shownAt);
    }
    if (!nullToAbsent || inUse != null) {
      map['in_use'] = Variable<bool>(inUse);
    }
    map['filed'] = Variable<int>(filed);
    if (!nullToAbsent || listRank != null) {
      map['list_rank'] = Variable<int>(listRank);
    }
    return map;
  }

  ContactIngressCompanion toCompanion(bool nullToAbsent) {
    return ContactIngressCompanion(
      ownerPubkey: Value(ownerPubkey),
      repeaterHash: Value(repeaterHash),
      weight: Value(weight),
      lastSeen: Value(lastSeen),
      evidence: Value(evidence),
      provenAt: provenAt == null && nullToAbsent
          ? const Value.absent()
          : Value(provenAt),
      uplinkSnr: uplinkSnr == null && nullToAbsent
          ? const Value.absent()
          : Value(uplinkSnr),
      downlinkSnr: downlinkSnr == null && nullToAbsent
          ? const Value.absent()
          : Value(downlinkSnr),
      finalCount: Value(finalCount),
      penultimateCount: Value(penultimateCount),
      provenCount: Value(provenCount),
      lastHeardAt: lastHeardAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastHeardAt),
      failedSinceProof: Value(failedSinceProof),
      carried: Value(carried),
      notHeard: Value(notHeard),
      showings: Value(showings),
      shownAt: shownAt == null && nullToAbsent
          ? const Value.absent()
          : Value(shownAt),
      inUse:
          inUse == null && nullToAbsent ? const Value.absent() : Value(inUse),
      filed: Value(filed),
      listRank: listRank == null && nullToAbsent
          ? const Value.absent()
          : Value(listRank),
    );
  }

  factory ContactIngressData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContactIngressData(
      ownerPubkey: serializer.fromJson<String>(json['ownerPubkey']),
      repeaterHash: serializer.fromJson<String>(json['repeaterHash']),
      weight: serializer.fromJson<double>(json['weight']),
      lastSeen: serializer.fromJson<int>(json['lastSeen']),
      evidence: serializer.fromJson<String>(json['evidence']),
      provenAt: serializer.fromJson<int?>(json['provenAt']),
      uplinkSnr: serializer.fromJson<double?>(json['uplinkSnr']),
      downlinkSnr: serializer.fromJson<double?>(json['downlinkSnr']),
      finalCount: serializer.fromJson<int>(json['finalCount']),
      penultimateCount: serializer.fromJson<int>(json['penultimateCount']),
      provenCount: serializer.fromJson<int>(json['provenCount']),
      lastHeardAt: serializer.fromJson<int?>(json['lastHeardAt']),
      failedSinceProof: serializer.fromJson<int>(json['failedSinceProof']),
      carried: serializer.fromJson<double>(json['carried']),
      notHeard: serializer.fromJson<double>(json['notHeard']),
      showings: serializer.fromJson<int>(json['showings']),
      shownAt: serializer.fromJson<int?>(json['shownAt']),
      inUse: serializer.fromJson<bool?>(json['inUse']),
      filed: serializer.fromJson<int>(json['filed']),
      listRank: serializer.fromJson<int?>(json['listRank']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerPubkey': serializer.toJson<String>(ownerPubkey),
      'repeaterHash': serializer.toJson<String>(repeaterHash),
      'weight': serializer.toJson<double>(weight),
      'lastSeen': serializer.toJson<int>(lastSeen),
      'evidence': serializer.toJson<String>(evidence),
      'provenAt': serializer.toJson<int?>(provenAt),
      'uplinkSnr': serializer.toJson<double?>(uplinkSnr),
      'downlinkSnr': serializer.toJson<double?>(downlinkSnr),
      'finalCount': serializer.toJson<int>(finalCount),
      'penultimateCount': serializer.toJson<int>(penultimateCount),
      'provenCount': serializer.toJson<int>(provenCount),
      'lastHeardAt': serializer.toJson<int?>(lastHeardAt),
      'failedSinceProof': serializer.toJson<int>(failedSinceProof),
      'carried': serializer.toJson<double>(carried),
      'notHeard': serializer.toJson<double>(notHeard),
      'showings': serializer.toJson<int>(showings),
      'shownAt': serializer.toJson<int?>(shownAt),
      'inUse': serializer.toJson<bool?>(inUse),
      'filed': serializer.toJson<int>(filed),
      'listRank': serializer.toJson<int?>(listRank),
    };
  }

  ContactIngressData copyWith(
          {String? ownerPubkey,
          String? repeaterHash,
          double? weight,
          int? lastSeen,
          String? evidence,
          Value<int?> provenAt = const Value.absent(),
          Value<double?> uplinkSnr = const Value.absent(),
          Value<double?> downlinkSnr = const Value.absent(),
          int? finalCount,
          int? penultimateCount,
          int? provenCount,
          Value<int?> lastHeardAt = const Value.absent(),
          int? failedSinceProof,
          double? carried,
          double? notHeard,
          int? showings,
          Value<int?> shownAt = const Value.absent(),
          Value<bool?> inUse = const Value.absent(),
          int? filed,
          Value<int?> listRank = const Value.absent()}) =>
      ContactIngressData(
        ownerPubkey: ownerPubkey ?? this.ownerPubkey,
        repeaterHash: repeaterHash ?? this.repeaterHash,
        weight: weight ?? this.weight,
        lastSeen: lastSeen ?? this.lastSeen,
        evidence: evidence ?? this.evidence,
        provenAt: provenAt.present ? provenAt.value : this.provenAt,
        uplinkSnr: uplinkSnr.present ? uplinkSnr.value : this.uplinkSnr,
        downlinkSnr: downlinkSnr.present ? downlinkSnr.value : this.downlinkSnr,
        finalCount: finalCount ?? this.finalCount,
        penultimateCount: penultimateCount ?? this.penultimateCount,
        provenCount: provenCount ?? this.provenCount,
        lastHeardAt: lastHeardAt.present ? lastHeardAt.value : this.lastHeardAt,
        failedSinceProof: failedSinceProof ?? this.failedSinceProof,
        carried: carried ?? this.carried,
        notHeard: notHeard ?? this.notHeard,
        showings: showings ?? this.showings,
        shownAt: shownAt.present ? shownAt.value : this.shownAt,
        inUse: inUse.present ? inUse.value : this.inUse,
        filed: filed ?? this.filed,
        listRank: listRank.present ? listRank.value : this.listRank,
      );
  ContactIngressData copyWithCompanion(ContactIngressCompanion data) {
    return ContactIngressData(
      ownerPubkey:
          data.ownerPubkey.present ? data.ownerPubkey.value : this.ownerPubkey,
      repeaterHash: data.repeaterHash.present
          ? data.repeaterHash.value
          : this.repeaterHash,
      weight: data.weight.present ? data.weight.value : this.weight,
      lastSeen: data.lastSeen.present ? data.lastSeen.value : this.lastSeen,
      evidence: data.evidence.present ? data.evidence.value : this.evidence,
      provenAt: data.provenAt.present ? data.provenAt.value : this.provenAt,
      uplinkSnr: data.uplinkSnr.present ? data.uplinkSnr.value : this.uplinkSnr,
      downlinkSnr:
          data.downlinkSnr.present ? data.downlinkSnr.value : this.downlinkSnr,
      finalCount:
          data.finalCount.present ? data.finalCount.value : this.finalCount,
      penultimateCount: data.penultimateCount.present
          ? data.penultimateCount.value
          : this.penultimateCount,
      provenCount:
          data.provenCount.present ? data.provenCount.value : this.provenCount,
      lastHeardAt:
          data.lastHeardAt.present ? data.lastHeardAt.value : this.lastHeardAt,
      failedSinceProof: data.failedSinceProof.present
          ? data.failedSinceProof.value
          : this.failedSinceProof,
      carried: data.carried.present ? data.carried.value : this.carried,
      notHeard: data.notHeard.present ? data.notHeard.value : this.notHeard,
      showings: data.showings.present ? data.showings.value : this.showings,
      shownAt: data.shownAt.present ? data.shownAt.value : this.shownAt,
      inUse: data.inUse.present ? data.inUse.value : this.inUse,
      filed: data.filed.present ? data.filed.value : this.filed,
      listRank: data.listRank.present ? data.listRank.value : this.listRank,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContactIngressData(')
          ..write('ownerPubkey: $ownerPubkey, ')
          ..write('repeaterHash: $repeaterHash, ')
          ..write('weight: $weight, ')
          ..write('lastSeen: $lastSeen, ')
          ..write('evidence: $evidence, ')
          ..write('provenAt: $provenAt, ')
          ..write('uplinkSnr: $uplinkSnr, ')
          ..write('downlinkSnr: $downlinkSnr, ')
          ..write('finalCount: $finalCount, ')
          ..write('penultimateCount: $penultimateCount, ')
          ..write('provenCount: $provenCount, ')
          ..write('lastHeardAt: $lastHeardAt, ')
          ..write('failedSinceProof: $failedSinceProof, ')
          ..write('carried: $carried, ')
          ..write('notHeard: $notHeard, ')
          ..write('showings: $showings, ')
          ..write('shownAt: $shownAt, ')
          ..write('inUse: $inUse, ')
          ..write('filed: $filed, ')
          ..write('listRank: $listRank')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      ownerPubkey,
      repeaterHash,
      weight,
      lastSeen,
      evidence,
      provenAt,
      uplinkSnr,
      downlinkSnr,
      finalCount,
      penultimateCount,
      provenCount,
      lastHeardAt,
      failedSinceProof,
      carried,
      notHeard,
      showings,
      shownAt,
      inUse,
      filed,
      listRank);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContactIngressData &&
          other.ownerPubkey == this.ownerPubkey &&
          other.repeaterHash == this.repeaterHash &&
          other.weight == this.weight &&
          other.lastSeen == this.lastSeen &&
          other.evidence == this.evidence &&
          other.provenAt == this.provenAt &&
          other.uplinkSnr == this.uplinkSnr &&
          other.downlinkSnr == this.downlinkSnr &&
          other.finalCount == this.finalCount &&
          other.penultimateCount == this.penultimateCount &&
          other.provenCount == this.provenCount &&
          other.lastHeardAt == this.lastHeardAt &&
          other.failedSinceProof == this.failedSinceProof &&
          other.carried == this.carried &&
          other.notHeard == this.notHeard &&
          other.showings == this.showings &&
          other.shownAt == this.shownAt &&
          other.inUse == this.inUse &&
          other.filed == this.filed &&
          other.listRank == this.listRank);
}

class ContactIngressCompanion extends UpdateCompanion<ContactIngressData> {
  final Value<String> ownerPubkey;
  final Value<String> repeaterHash;
  final Value<double> weight;
  final Value<int> lastSeen;
  final Value<String> evidence;
  final Value<int?> provenAt;
  final Value<double?> uplinkSnr;
  final Value<double?> downlinkSnr;
  final Value<int> finalCount;
  final Value<int> penultimateCount;
  final Value<int> provenCount;
  final Value<int?> lastHeardAt;
  final Value<int> failedSinceProof;
  final Value<double> carried;
  final Value<double> notHeard;
  final Value<int> showings;
  final Value<int?> shownAt;
  final Value<bool?> inUse;
  final Value<int> filed;
  final Value<int?> listRank;
  final Value<int> rowid;
  const ContactIngressCompanion({
    this.ownerPubkey = const Value.absent(),
    this.repeaterHash = const Value.absent(),
    this.weight = const Value.absent(),
    this.lastSeen = const Value.absent(),
    this.evidence = const Value.absent(),
    this.provenAt = const Value.absent(),
    this.uplinkSnr = const Value.absent(),
    this.downlinkSnr = const Value.absent(),
    this.finalCount = const Value.absent(),
    this.penultimateCount = const Value.absent(),
    this.provenCount = const Value.absent(),
    this.lastHeardAt = const Value.absent(),
    this.failedSinceProof = const Value.absent(),
    this.carried = const Value.absent(),
    this.notHeard = const Value.absent(),
    this.showings = const Value.absent(),
    this.shownAt = const Value.absent(),
    this.inUse = const Value.absent(),
    this.filed = const Value.absent(),
    this.listRank = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContactIngressCompanion.insert({
    required String ownerPubkey,
    required String repeaterHash,
    required double weight,
    required int lastSeen,
    required String evidence,
    this.provenAt = const Value.absent(),
    this.uplinkSnr = const Value.absent(),
    this.downlinkSnr = const Value.absent(),
    this.finalCount = const Value.absent(),
    this.penultimateCount = const Value.absent(),
    this.provenCount = const Value.absent(),
    this.lastHeardAt = const Value.absent(),
    this.failedSinceProof = const Value.absent(),
    this.carried = const Value.absent(),
    this.notHeard = const Value.absent(),
    this.showings = const Value.absent(),
    this.shownAt = const Value.absent(),
    this.inUse = const Value.absent(),
    this.filed = const Value.absent(),
    this.listRank = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : ownerPubkey = Value(ownerPubkey),
        repeaterHash = Value(repeaterHash),
        weight = Value(weight),
        lastSeen = Value(lastSeen),
        evidence = Value(evidence);
  static Insertable<ContactIngressData> custom({
    Expression<String>? ownerPubkey,
    Expression<String>? repeaterHash,
    Expression<double>? weight,
    Expression<int>? lastSeen,
    Expression<String>? evidence,
    Expression<int>? provenAt,
    Expression<double>? uplinkSnr,
    Expression<double>? downlinkSnr,
    Expression<int>? finalCount,
    Expression<int>? penultimateCount,
    Expression<int>? provenCount,
    Expression<int>? lastHeardAt,
    Expression<int>? failedSinceProof,
    Expression<double>? carried,
    Expression<double>? notHeard,
    Expression<int>? showings,
    Expression<int>? shownAt,
    Expression<bool>? inUse,
    Expression<int>? filed,
    Expression<int>? listRank,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerPubkey != null) 'owner_pubkey': ownerPubkey,
      if (repeaterHash != null) 'repeater_hash': repeaterHash,
      if (weight != null) 'weight': weight,
      if (lastSeen != null) 'last_seen': lastSeen,
      if (evidence != null) 'evidence': evidence,
      if (provenAt != null) 'proven_at': provenAt,
      if (uplinkSnr != null) 'uplink_snr': uplinkSnr,
      if (downlinkSnr != null) 'downlink_snr': downlinkSnr,
      if (finalCount != null) 'final_count': finalCount,
      if (penultimateCount != null) 'penultimate_count': penultimateCount,
      if (provenCount != null) 'proven_count': provenCount,
      if (lastHeardAt != null) 'last_heard_at': lastHeardAt,
      if (failedSinceProof != null) 'failed_since_proof': failedSinceProof,
      if (carried != null) 'carried': carried,
      if (notHeard != null) 'not_heard': notHeard,
      if (showings != null) 'showings': showings,
      if (shownAt != null) 'shown_at': shownAt,
      if (inUse != null) 'in_use': inUse,
      if (filed != null) 'filed': filed,
      if (listRank != null) 'list_rank': listRank,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContactIngressCompanion copyWith(
      {Value<String>? ownerPubkey,
      Value<String>? repeaterHash,
      Value<double>? weight,
      Value<int>? lastSeen,
      Value<String>? evidence,
      Value<int?>? provenAt,
      Value<double?>? uplinkSnr,
      Value<double?>? downlinkSnr,
      Value<int>? finalCount,
      Value<int>? penultimateCount,
      Value<int>? provenCount,
      Value<int?>? lastHeardAt,
      Value<int>? failedSinceProof,
      Value<double>? carried,
      Value<double>? notHeard,
      Value<int>? showings,
      Value<int?>? shownAt,
      Value<bool?>? inUse,
      Value<int>? filed,
      Value<int?>? listRank,
      Value<int>? rowid}) {
    return ContactIngressCompanion(
      ownerPubkey: ownerPubkey ?? this.ownerPubkey,
      repeaterHash: repeaterHash ?? this.repeaterHash,
      weight: weight ?? this.weight,
      lastSeen: lastSeen ?? this.lastSeen,
      evidence: evidence ?? this.evidence,
      provenAt: provenAt ?? this.provenAt,
      uplinkSnr: uplinkSnr ?? this.uplinkSnr,
      downlinkSnr: downlinkSnr ?? this.downlinkSnr,
      finalCount: finalCount ?? this.finalCount,
      penultimateCount: penultimateCount ?? this.penultimateCount,
      provenCount: provenCount ?? this.provenCount,
      lastHeardAt: lastHeardAt ?? this.lastHeardAt,
      failedSinceProof: failedSinceProof ?? this.failedSinceProof,
      carried: carried ?? this.carried,
      notHeard: notHeard ?? this.notHeard,
      showings: showings ?? this.showings,
      shownAt: shownAt ?? this.shownAt,
      inUse: inUse ?? this.inUse,
      filed: filed ?? this.filed,
      listRank: listRank ?? this.listRank,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerPubkey.present) {
      map['owner_pubkey'] = Variable<String>(ownerPubkey.value);
    }
    if (repeaterHash.present) {
      map['repeater_hash'] = Variable<String>(repeaterHash.value);
    }
    if (weight.present) {
      map['weight'] = Variable<double>(weight.value);
    }
    if (lastSeen.present) {
      map['last_seen'] = Variable<int>(lastSeen.value);
    }
    if (evidence.present) {
      map['evidence'] = Variable<String>(evidence.value);
    }
    if (provenAt.present) {
      map['proven_at'] = Variable<int>(provenAt.value);
    }
    if (uplinkSnr.present) {
      map['uplink_snr'] = Variable<double>(uplinkSnr.value);
    }
    if (downlinkSnr.present) {
      map['downlink_snr'] = Variable<double>(downlinkSnr.value);
    }
    if (finalCount.present) {
      map['final_count'] = Variable<int>(finalCount.value);
    }
    if (penultimateCount.present) {
      map['penultimate_count'] = Variable<int>(penultimateCount.value);
    }
    if (provenCount.present) {
      map['proven_count'] = Variable<int>(provenCount.value);
    }
    if (lastHeardAt.present) {
      map['last_heard_at'] = Variable<int>(lastHeardAt.value);
    }
    if (failedSinceProof.present) {
      map['failed_since_proof'] = Variable<int>(failedSinceProof.value);
    }
    if (carried.present) {
      map['carried'] = Variable<double>(carried.value);
    }
    if (notHeard.present) {
      map['not_heard'] = Variable<double>(notHeard.value);
    }
    if (showings.present) {
      map['showings'] = Variable<int>(showings.value);
    }
    if (shownAt.present) {
      map['shown_at'] = Variable<int>(shownAt.value);
    }
    if (inUse.present) {
      map['in_use'] = Variable<bool>(inUse.value);
    }
    if (filed.present) {
      map['filed'] = Variable<int>(filed.value);
    }
    if (listRank.present) {
      map['list_rank'] = Variable<int>(listRank.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContactIngressCompanion(')
          ..write('ownerPubkey: $ownerPubkey, ')
          ..write('repeaterHash: $repeaterHash, ')
          ..write('weight: $weight, ')
          ..write('lastSeen: $lastSeen, ')
          ..write('evidence: $evidence, ')
          ..write('provenAt: $provenAt, ')
          ..write('uplinkSnr: $uplinkSnr, ')
          ..write('downlinkSnr: $downlinkSnr, ')
          ..write('finalCount: $finalCount, ')
          ..write('penultimateCount: $penultimateCount, ')
          ..write('provenCount: $provenCount, ')
          ..write('lastHeardAt: $lastHeardAt, ')
          ..write('failedSinceProof: $failedSinceProof, ')
          ..write('carried: $carried, ')
          ..write('notHeard: $notHeard, ')
          ..write('showings: $showings, ')
          ..write('shownAt: $shownAt, ')
          ..write('inUse: $inUse, ')
          ..write('filed: $filed, ')
          ..write('listRank: $listRank, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KnownContactsTable extends KnownContacts
    with TableInfo<$KnownContactsTable, KnownContact> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KnownContactsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _contactPubkeyMeta =
      const VerificationMeta('contactPubkey');
  @override
  late final GeneratedColumn<String> contactPubkey = GeneratedColumn<String>(
      'contact_pubkey', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lastKnownLatMeta =
      const VerificationMeta('lastKnownLat');
  @override
  late final GeneratedColumn<double> lastKnownLat = GeneratedColumn<double>(
      'last_known_lat', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _lastKnownLonMeta =
      const VerificationMeta('lastKnownLon');
  @override
  late final GeneratedColumn<double> lastKnownLon = GeneratedColumn<double>(
      'last_known_lon', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _lastRefreshedMeta =
      const VerificationMeta('lastRefreshed');
  @override
  late final GeneratedColumn<int> lastRefreshed = GeneratedColumn<int>(
      'last_refreshed', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [contactPubkey, name, lastKnownLat, lastKnownLon, lastRefreshed];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'known_contacts';
  @override
  VerificationContext validateIntegrity(Insertable<KnownContact> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('contact_pubkey')) {
      context.handle(
          _contactPubkeyMeta,
          contactPubkey.isAcceptableOrUnknown(
              data['contact_pubkey']!, _contactPubkeyMeta));
    } else if (isInserting) {
      context.missing(_contactPubkeyMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('last_known_lat')) {
      context.handle(
          _lastKnownLatMeta,
          lastKnownLat.isAcceptableOrUnknown(
              data['last_known_lat']!, _lastKnownLatMeta));
    }
    if (data.containsKey('last_known_lon')) {
      context.handle(
          _lastKnownLonMeta,
          lastKnownLon.isAcceptableOrUnknown(
              data['last_known_lon']!, _lastKnownLonMeta));
    }
    if (data.containsKey('last_refreshed')) {
      context.handle(
          _lastRefreshedMeta,
          lastRefreshed.isAcceptableOrUnknown(
              data['last_refreshed']!, _lastRefreshedMeta));
    } else if (isInserting) {
      context.missing(_lastRefreshedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {contactPubkey};
  @override
  KnownContact map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KnownContact(
      contactPubkey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}contact_pubkey'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      lastKnownLat: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}last_known_lat']),
      lastKnownLon: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}last_known_lon']),
      lastRefreshed: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}last_refreshed'])!,
    );
  }

  @override
  $KnownContactsTable createAlias(String alias) {
    return $KnownContactsTable(attachedDatabase, alias);
  }
}

class KnownContact extends DataClass implements Insertable<KnownContact> {
  final String contactPubkey;
  final String name;
  final double? lastKnownLat;
  final double? lastKnownLon;
  final int lastRefreshed;
  const KnownContact(
      {required this.contactPubkey,
      required this.name,
      this.lastKnownLat,
      this.lastKnownLon,
      required this.lastRefreshed});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['contact_pubkey'] = Variable<String>(contactPubkey);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || lastKnownLat != null) {
      map['last_known_lat'] = Variable<double>(lastKnownLat);
    }
    if (!nullToAbsent || lastKnownLon != null) {
      map['last_known_lon'] = Variable<double>(lastKnownLon);
    }
    map['last_refreshed'] = Variable<int>(lastRefreshed);
    return map;
  }

  KnownContactsCompanion toCompanion(bool nullToAbsent) {
    return KnownContactsCompanion(
      contactPubkey: Value(contactPubkey),
      name: Value(name),
      lastKnownLat: lastKnownLat == null && nullToAbsent
          ? const Value.absent()
          : Value(lastKnownLat),
      lastKnownLon: lastKnownLon == null && nullToAbsent
          ? const Value.absent()
          : Value(lastKnownLon),
      lastRefreshed: Value(lastRefreshed),
    );
  }

  factory KnownContact.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KnownContact(
      contactPubkey: serializer.fromJson<String>(json['contactPubkey']),
      name: serializer.fromJson<String>(json['name']),
      lastKnownLat: serializer.fromJson<double?>(json['lastKnownLat']),
      lastKnownLon: serializer.fromJson<double?>(json['lastKnownLon']),
      lastRefreshed: serializer.fromJson<int>(json['lastRefreshed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'contactPubkey': serializer.toJson<String>(contactPubkey),
      'name': serializer.toJson<String>(name),
      'lastKnownLat': serializer.toJson<double?>(lastKnownLat),
      'lastKnownLon': serializer.toJson<double?>(lastKnownLon),
      'lastRefreshed': serializer.toJson<int>(lastRefreshed),
    };
  }

  KnownContact copyWith(
          {String? contactPubkey,
          String? name,
          Value<double?> lastKnownLat = const Value.absent(),
          Value<double?> lastKnownLon = const Value.absent(),
          int? lastRefreshed}) =>
      KnownContact(
        contactPubkey: contactPubkey ?? this.contactPubkey,
        name: name ?? this.name,
        lastKnownLat:
            lastKnownLat.present ? lastKnownLat.value : this.lastKnownLat,
        lastKnownLon:
            lastKnownLon.present ? lastKnownLon.value : this.lastKnownLon,
        lastRefreshed: lastRefreshed ?? this.lastRefreshed,
      );
  KnownContact copyWithCompanion(KnownContactsCompanion data) {
    return KnownContact(
      contactPubkey: data.contactPubkey.present
          ? data.contactPubkey.value
          : this.contactPubkey,
      name: data.name.present ? data.name.value : this.name,
      lastKnownLat: data.lastKnownLat.present
          ? data.lastKnownLat.value
          : this.lastKnownLat,
      lastKnownLon: data.lastKnownLon.present
          ? data.lastKnownLon.value
          : this.lastKnownLon,
      lastRefreshed: data.lastRefreshed.present
          ? data.lastRefreshed.value
          : this.lastRefreshed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KnownContact(')
          ..write('contactPubkey: $contactPubkey, ')
          ..write('name: $name, ')
          ..write('lastKnownLat: $lastKnownLat, ')
          ..write('lastKnownLon: $lastKnownLon, ')
          ..write('lastRefreshed: $lastRefreshed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      contactPubkey, name, lastKnownLat, lastKnownLon, lastRefreshed);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KnownContact &&
          other.contactPubkey == this.contactPubkey &&
          other.name == this.name &&
          other.lastKnownLat == this.lastKnownLat &&
          other.lastKnownLon == this.lastKnownLon &&
          other.lastRefreshed == this.lastRefreshed);
}

class KnownContactsCompanion extends UpdateCompanion<KnownContact> {
  final Value<String> contactPubkey;
  final Value<String> name;
  final Value<double?> lastKnownLat;
  final Value<double?> lastKnownLon;
  final Value<int> lastRefreshed;
  final Value<int> rowid;
  const KnownContactsCompanion({
    this.contactPubkey = const Value.absent(),
    this.name = const Value.absent(),
    this.lastKnownLat = const Value.absent(),
    this.lastKnownLon = const Value.absent(),
    this.lastRefreshed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KnownContactsCompanion.insert({
    required String contactPubkey,
    required String name,
    this.lastKnownLat = const Value.absent(),
    this.lastKnownLon = const Value.absent(),
    required int lastRefreshed,
    this.rowid = const Value.absent(),
  })  : contactPubkey = Value(contactPubkey),
        name = Value(name),
        lastRefreshed = Value(lastRefreshed);
  static Insertable<KnownContact> custom({
    Expression<String>? contactPubkey,
    Expression<String>? name,
    Expression<double>? lastKnownLat,
    Expression<double>? lastKnownLon,
    Expression<int>? lastRefreshed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (contactPubkey != null) 'contact_pubkey': contactPubkey,
      if (name != null) 'name': name,
      if (lastKnownLat != null) 'last_known_lat': lastKnownLat,
      if (lastKnownLon != null) 'last_known_lon': lastKnownLon,
      if (lastRefreshed != null) 'last_refreshed': lastRefreshed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KnownContactsCompanion copyWith(
      {Value<String>? contactPubkey,
      Value<String>? name,
      Value<double?>? lastKnownLat,
      Value<double?>? lastKnownLon,
      Value<int>? lastRefreshed,
      Value<int>? rowid}) {
    return KnownContactsCompanion(
      contactPubkey: contactPubkey ?? this.contactPubkey,
      name: name ?? this.name,
      lastKnownLat: lastKnownLat ?? this.lastKnownLat,
      lastKnownLon: lastKnownLon ?? this.lastKnownLon,
      lastRefreshed: lastRefreshed ?? this.lastRefreshed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (contactPubkey.present) {
      map['contact_pubkey'] = Variable<String>(contactPubkey.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (lastKnownLat.present) {
      map['last_known_lat'] = Variable<double>(lastKnownLat.value);
    }
    if (lastKnownLon.present) {
      map['last_known_lon'] = Variable<double>(lastKnownLon.value);
    }
    if (lastRefreshed.present) {
      map['last_refreshed'] = Variable<int>(lastRefreshed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KnownContactsCompanion(')
          ..write('contactPubkey: $contactPubkey, ')
          ..write('name: $name, ')
          ..write('lastKnownLat: $lastKnownLat, ')
          ..write('lastKnownLon: $lastKnownLon, ')
          ..write('lastRefreshed: $lastRefreshed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GraphMetaTable extends GraphMeta
    with TableInfo<$GraphMetaTable, GraphMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GraphMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'graph_meta';
  @override
  VerificationContext validateIntegrity(Insertable<GraphMetaData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  GraphMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GraphMetaData(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $GraphMetaTable createAlias(String alias) {
    return $GraphMetaTable(attachedDatabase, alias);
  }
}

class GraphMetaData extends DataClass implements Insertable<GraphMetaData> {
  final String key;
  final String value;
  const GraphMetaData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  GraphMetaCompanion toCompanion(bool nullToAbsent) {
    return GraphMetaCompanion(
      key: Value(key),
      value: Value(value),
    );
  }

  factory GraphMetaData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GraphMetaData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  GraphMetaData copyWith({String? key, String? value}) => GraphMetaData(
        key: key ?? this.key,
        value: value ?? this.value,
      );
  GraphMetaData copyWithCompanion(GraphMetaCompanion data) {
    return GraphMetaData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GraphMetaData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GraphMetaData &&
          other.key == this.key &&
          other.value == this.value);
}

class GraphMetaCompanion extends UpdateCompanion<GraphMetaData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const GraphMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GraphMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        value = Value(value);
  static Insertable<GraphMetaData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GraphMetaCompanion copyWith(
      {Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return GraphMetaCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GraphMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlaceDoorstepsTable extends PlaceDoorsteps
    with TableInfo<$PlaceDoorstepsTable, PlaceDoorstep> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaceDoorstepsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _selfPubkeyMeta =
      const VerificationMeta('selfPubkey');
  @override
  late final GeneratedColumn<String> selfPubkey = GeneratedColumn<String>(
      'self_pubkey', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _cellMeta = const VerificationMeta('cell');
  @override
  late final GeneratedColumn<String> cell = GeneratedColumn<String>(
      'cell', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _repeaterHashMeta =
      const VerificationMeta('repeaterHash');
  @override
  late final GeneratedColumn<String> repeaterHash = GeneratedColumn<String>(
      'repeater_hash', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _uplinkSnrMeta =
      const VerificationMeta('uplinkSnr');
  @override
  late final GeneratedColumn<double> uplinkSnr = GeneratedColumn<double>(
      'uplink_snr', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _seenCountMeta =
      const VerificationMeta('seenCount');
  @override
  late final GeneratedColumn<int> seenCount = GeneratedColumn<int>(
      'seen_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastSeenDayMeta =
      const VerificationMeta('lastSeenDay');
  @override
  late final GeneratedColumn<int> lastSeenDay = GeneratedColumn<int>(
      'last_seen_day', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _failedHereMeta =
      const VerificationMeta('failedHere');
  @override
  late final GeneratedColumn<bool> failedHere = GeneratedColumn<bool>(
      'failed_here', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("failed_here" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        selfPubkey,
        cell,
        repeaterHash,
        uplinkSnr,
        seenCount,
        lastSeenDay,
        failedHere
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'place_doorsteps';
  @override
  VerificationContext validateIntegrity(Insertable<PlaceDoorstep> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('self_pubkey')) {
      context.handle(
          _selfPubkeyMeta,
          selfPubkey.isAcceptableOrUnknown(
              data['self_pubkey']!, _selfPubkeyMeta));
    } else if (isInserting) {
      context.missing(_selfPubkeyMeta);
    }
    if (data.containsKey('cell')) {
      context.handle(
          _cellMeta, cell.isAcceptableOrUnknown(data['cell']!, _cellMeta));
    } else if (isInserting) {
      context.missing(_cellMeta);
    }
    if (data.containsKey('repeater_hash')) {
      context.handle(
          _repeaterHashMeta,
          repeaterHash.isAcceptableOrUnknown(
              data['repeater_hash']!, _repeaterHashMeta));
    } else if (isInserting) {
      context.missing(_repeaterHashMeta);
    }
    if (data.containsKey('uplink_snr')) {
      context.handle(_uplinkSnrMeta,
          uplinkSnr.isAcceptableOrUnknown(data['uplink_snr']!, _uplinkSnrMeta));
    }
    if (data.containsKey('seen_count')) {
      context.handle(_seenCountMeta,
          seenCount.isAcceptableOrUnknown(data['seen_count']!, _seenCountMeta));
    }
    if (data.containsKey('last_seen_day')) {
      context.handle(
          _lastSeenDayMeta,
          lastSeenDay.isAcceptableOrUnknown(
              data['last_seen_day']!, _lastSeenDayMeta));
    } else if (isInserting) {
      context.missing(_lastSeenDayMeta);
    }
    if (data.containsKey('failed_here')) {
      context.handle(
          _failedHereMeta,
          failedHere.isAcceptableOrUnknown(
              data['failed_here']!, _failedHereMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {selfPubkey, cell, repeaterHash};
  @override
  PlaceDoorstep map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaceDoorstep(
      selfPubkey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}self_pubkey'])!,
      cell: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cell'])!,
      repeaterHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}repeater_hash'])!,
      uplinkSnr: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}uplink_snr']),
      seenCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}seen_count'])!,
      lastSeenDay: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}last_seen_day'])!,
      failedHere: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}failed_here'])!,
    );
  }

  @override
  $PlaceDoorstepsTable createAlias(String alias) {
    return $PlaceDoorstepsTable(attachedDatabase, alias);
  }
}

class PlaceDoorstep extends DataClass implements Insertable<PlaceDoorstep> {
  final String selfPubkey;
  final String cell;
  final String repeaterHash;
  final double? uplinkSnr;
  final int seenCount;
  final int lastSeenDay;
  final bool failedHere;
  const PlaceDoorstep(
      {required this.selfPubkey,
      required this.cell,
      required this.repeaterHash,
      this.uplinkSnr,
      required this.seenCount,
      required this.lastSeenDay,
      required this.failedHere});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['self_pubkey'] = Variable<String>(selfPubkey);
    map['cell'] = Variable<String>(cell);
    map['repeater_hash'] = Variable<String>(repeaterHash);
    if (!nullToAbsent || uplinkSnr != null) {
      map['uplink_snr'] = Variable<double>(uplinkSnr);
    }
    map['seen_count'] = Variable<int>(seenCount);
    map['last_seen_day'] = Variable<int>(lastSeenDay);
    map['failed_here'] = Variable<bool>(failedHere);
    return map;
  }

  PlaceDoorstepsCompanion toCompanion(bool nullToAbsent) {
    return PlaceDoorstepsCompanion(
      selfPubkey: Value(selfPubkey),
      cell: Value(cell),
      repeaterHash: Value(repeaterHash),
      uplinkSnr: uplinkSnr == null && nullToAbsent
          ? const Value.absent()
          : Value(uplinkSnr),
      seenCount: Value(seenCount),
      lastSeenDay: Value(lastSeenDay),
      failedHere: Value(failedHere),
    );
  }

  factory PlaceDoorstep.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaceDoorstep(
      selfPubkey: serializer.fromJson<String>(json['selfPubkey']),
      cell: serializer.fromJson<String>(json['cell']),
      repeaterHash: serializer.fromJson<String>(json['repeaterHash']),
      uplinkSnr: serializer.fromJson<double?>(json['uplinkSnr']),
      seenCount: serializer.fromJson<int>(json['seenCount']),
      lastSeenDay: serializer.fromJson<int>(json['lastSeenDay']),
      failedHere: serializer.fromJson<bool>(json['failedHere']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'selfPubkey': serializer.toJson<String>(selfPubkey),
      'cell': serializer.toJson<String>(cell),
      'repeaterHash': serializer.toJson<String>(repeaterHash),
      'uplinkSnr': serializer.toJson<double?>(uplinkSnr),
      'seenCount': serializer.toJson<int>(seenCount),
      'lastSeenDay': serializer.toJson<int>(lastSeenDay),
      'failedHere': serializer.toJson<bool>(failedHere),
    };
  }

  PlaceDoorstep copyWith(
          {String? selfPubkey,
          String? cell,
          String? repeaterHash,
          Value<double?> uplinkSnr = const Value.absent(),
          int? seenCount,
          int? lastSeenDay,
          bool? failedHere}) =>
      PlaceDoorstep(
        selfPubkey: selfPubkey ?? this.selfPubkey,
        cell: cell ?? this.cell,
        repeaterHash: repeaterHash ?? this.repeaterHash,
        uplinkSnr: uplinkSnr.present ? uplinkSnr.value : this.uplinkSnr,
        seenCount: seenCount ?? this.seenCount,
        lastSeenDay: lastSeenDay ?? this.lastSeenDay,
        failedHere: failedHere ?? this.failedHere,
      );
  PlaceDoorstep copyWithCompanion(PlaceDoorstepsCompanion data) {
    return PlaceDoorstep(
      selfPubkey:
          data.selfPubkey.present ? data.selfPubkey.value : this.selfPubkey,
      cell: data.cell.present ? data.cell.value : this.cell,
      repeaterHash: data.repeaterHash.present
          ? data.repeaterHash.value
          : this.repeaterHash,
      uplinkSnr: data.uplinkSnr.present ? data.uplinkSnr.value : this.uplinkSnr,
      seenCount: data.seenCount.present ? data.seenCount.value : this.seenCount,
      lastSeenDay:
          data.lastSeenDay.present ? data.lastSeenDay.value : this.lastSeenDay,
      failedHere:
          data.failedHere.present ? data.failedHere.value : this.failedHere,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaceDoorstep(')
          ..write('selfPubkey: $selfPubkey, ')
          ..write('cell: $cell, ')
          ..write('repeaterHash: $repeaterHash, ')
          ..write('uplinkSnr: $uplinkSnr, ')
          ..write('seenCount: $seenCount, ')
          ..write('lastSeenDay: $lastSeenDay, ')
          ..write('failedHere: $failedHere')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(selfPubkey, cell, repeaterHash, uplinkSnr,
      seenCount, lastSeenDay, failedHere);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaceDoorstep &&
          other.selfPubkey == this.selfPubkey &&
          other.cell == this.cell &&
          other.repeaterHash == this.repeaterHash &&
          other.uplinkSnr == this.uplinkSnr &&
          other.seenCount == this.seenCount &&
          other.lastSeenDay == this.lastSeenDay &&
          other.failedHere == this.failedHere);
}

class PlaceDoorstepsCompanion extends UpdateCompanion<PlaceDoorstep> {
  final Value<String> selfPubkey;
  final Value<String> cell;
  final Value<String> repeaterHash;
  final Value<double?> uplinkSnr;
  final Value<int> seenCount;
  final Value<int> lastSeenDay;
  final Value<bool> failedHere;
  final Value<int> rowid;
  const PlaceDoorstepsCompanion({
    this.selfPubkey = const Value.absent(),
    this.cell = const Value.absent(),
    this.repeaterHash = const Value.absent(),
    this.uplinkSnr = const Value.absent(),
    this.seenCount = const Value.absent(),
    this.lastSeenDay = const Value.absent(),
    this.failedHere = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaceDoorstepsCompanion.insert({
    required String selfPubkey,
    required String cell,
    required String repeaterHash,
    this.uplinkSnr = const Value.absent(),
    this.seenCount = const Value.absent(),
    required int lastSeenDay,
    this.failedHere = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : selfPubkey = Value(selfPubkey),
        cell = Value(cell),
        repeaterHash = Value(repeaterHash),
        lastSeenDay = Value(lastSeenDay);
  static Insertable<PlaceDoorstep> custom({
    Expression<String>? selfPubkey,
    Expression<String>? cell,
    Expression<String>? repeaterHash,
    Expression<double>? uplinkSnr,
    Expression<int>? seenCount,
    Expression<int>? lastSeenDay,
    Expression<bool>? failedHere,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (selfPubkey != null) 'self_pubkey': selfPubkey,
      if (cell != null) 'cell': cell,
      if (repeaterHash != null) 'repeater_hash': repeaterHash,
      if (uplinkSnr != null) 'uplink_snr': uplinkSnr,
      if (seenCount != null) 'seen_count': seenCount,
      if (lastSeenDay != null) 'last_seen_day': lastSeenDay,
      if (failedHere != null) 'failed_here': failedHere,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaceDoorstepsCompanion copyWith(
      {Value<String>? selfPubkey,
      Value<String>? cell,
      Value<String>? repeaterHash,
      Value<double?>? uplinkSnr,
      Value<int>? seenCount,
      Value<int>? lastSeenDay,
      Value<bool>? failedHere,
      Value<int>? rowid}) {
    return PlaceDoorstepsCompanion(
      selfPubkey: selfPubkey ?? this.selfPubkey,
      cell: cell ?? this.cell,
      repeaterHash: repeaterHash ?? this.repeaterHash,
      uplinkSnr: uplinkSnr ?? this.uplinkSnr,
      seenCount: seenCount ?? this.seenCount,
      lastSeenDay: lastSeenDay ?? this.lastSeenDay,
      failedHere: failedHere ?? this.failedHere,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (selfPubkey.present) {
      map['self_pubkey'] = Variable<String>(selfPubkey.value);
    }
    if (cell.present) {
      map['cell'] = Variable<String>(cell.value);
    }
    if (repeaterHash.present) {
      map['repeater_hash'] = Variable<String>(repeaterHash.value);
    }
    if (uplinkSnr.present) {
      map['uplink_snr'] = Variable<double>(uplinkSnr.value);
    }
    if (seenCount.present) {
      map['seen_count'] = Variable<int>(seenCount.value);
    }
    if (lastSeenDay.present) {
      map['last_seen_day'] = Variable<int>(lastSeenDay.value);
    }
    if (failedHere.present) {
      map['failed_here'] = Variable<bool>(failedHere.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaceDoorstepsCompanion(')
          ..write('selfPubkey: $selfPubkey, ')
          ..write('cell: $cell, ')
          ..write('repeaterHash: $repeaterHash, ')
          ..write('uplinkSnr: $uplinkSnr, ')
          ..write('seenCount: $seenCount, ')
          ..write('lastSeenDay: $lastSeenDay, ')
          ..write('failedHere: $failedHere, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$PathGraphDatabase extends GeneratedDatabase {
  _$PathGraphDatabase(QueryExecutor e) : super(e);
  $PathGraphDatabaseManager get managers => $PathGraphDatabaseManager(this);
  late final $GraphNodesTable graphNodes = $GraphNodesTable(this);
  late final $GraphEdgesTable graphEdges = $GraphEdgesTable(this);
  late final $ContactIngressTable contactIngress = $ContactIngressTable(this);
  late final $KnownContactsTable knownContacts = $KnownContactsTable(this);
  late final $GraphMetaTable graphMeta = $GraphMetaTable(this);
  late final $PlaceDoorstepsTable placeDoorsteps = $PlaceDoorstepsTable(this);
  late final Index idxEdgesFrom = Index('idx_edges_from',
      'CREATE INDEX idx_edges_from ON graph_edges (from_hash)');
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        graphNodes,
        graphEdges,
        contactIngress,
        knownContacts,
        graphMeta,
        placeDoorsteps,
        idxEdgesFrom
      ];
}

typedef $$GraphNodesTableCreateCompanionBuilder = GraphNodesCompanion Function({
  required String hashBytes,
  Value<String?> name,
  Value<String?> role,
  Value<double?> lat,
  Value<double?> lon,
  Value<int?> lastHeard,
  required String source,
  Value<String?> pubkey,
  Value<int?> movedAt,
  Value<String?> movingOverride,
  Value<int?> autoMovingAt,
  Value<int?> autoRidesWithMeAt,
  Value<int?> seenListened,
  Value<int> rowid,
});
typedef $$GraphNodesTableUpdateCompanionBuilder = GraphNodesCompanion Function({
  Value<String> hashBytes,
  Value<String?> name,
  Value<String?> role,
  Value<double?> lat,
  Value<double?> lon,
  Value<int?> lastHeard,
  Value<String> source,
  Value<String?> pubkey,
  Value<int?> movedAt,
  Value<String?> movingOverride,
  Value<int?> autoMovingAt,
  Value<int?> autoRidesWithMeAt,
  Value<int?> seenListened,
  Value<int> rowid,
});

class $$GraphNodesTableFilterComposer
    extends Composer<_$PathGraphDatabase, $GraphNodesTable> {
  $$GraphNodesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get hashBytes => $composableBuilder(
      column: $table.hashBytes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lat => $composableBuilder(
      column: $table.lat, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lon => $composableBuilder(
      column: $table.lon, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastHeard => $composableBuilder(
      column: $table.lastHeard, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get pubkey => $composableBuilder(
      column: $table.pubkey, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get movedAt => $composableBuilder(
      column: $table.movedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get movingOverride => $composableBuilder(
      column: $table.movingOverride,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get autoMovingAt => $composableBuilder(
      column: $table.autoMovingAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get autoRidesWithMeAt => $composableBuilder(
      column: $table.autoRidesWithMeAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get seenListened => $composableBuilder(
      column: $table.seenListened, builder: (column) => ColumnFilters(column));
}

class $$GraphNodesTableOrderingComposer
    extends Composer<_$PathGraphDatabase, $GraphNodesTable> {
  $$GraphNodesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get hashBytes => $composableBuilder(
      column: $table.hashBytes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lat => $composableBuilder(
      column: $table.lat, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lon => $composableBuilder(
      column: $table.lon, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastHeard => $composableBuilder(
      column: $table.lastHeard, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get pubkey => $composableBuilder(
      column: $table.pubkey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get movedAt => $composableBuilder(
      column: $table.movedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get movingOverride => $composableBuilder(
      column: $table.movingOverride,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get autoMovingAt => $composableBuilder(
      column: $table.autoMovingAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get autoRidesWithMeAt => $composableBuilder(
      column: $table.autoRidesWithMeAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get seenListened => $composableBuilder(
      column: $table.seenListened,
      builder: (column) => ColumnOrderings(column));
}

class $$GraphNodesTableAnnotationComposer
    extends Composer<_$PathGraphDatabase, $GraphNodesTable> {
  $$GraphNodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get hashBytes =>
      $composableBuilder(column: $table.hashBytes, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lon =>
      $composableBuilder(column: $table.lon, builder: (column) => column);

  GeneratedColumn<int> get lastHeard =>
      $composableBuilder(column: $table.lastHeard, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get pubkey =>
      $composableBuilder(column: $table.pubkey, builder: (column) => column);

  GeneratedColumn<int> get movedAt =>
      $composableBuilder(column: $table.movedAt, builder: (column) => column);

  GeneratedColumn<String> get movingOverride => $composableBuilder(
      column: $table.movingOverride, builder: (column) => column);

  GeneratedColumn<int> get autoMovingAt => $composableBuilder(
      column: $table.autoMovingAt, builder: (column) => column);

  GeneratedColumn<int> get autoRidesWithMeAt => $composableBuilder(
      column: $table.autoRidesWithMeAt, builder: (column) => column);

  GeneratedColumn<int> get seenListened => $composableBuilder(
      column: $table.seenListened, builder: (column) => column);
}

class $$GraphNodesTableTableManager extends RootTableManager<
    _$PathGraphDatabase,
    $GraphNodesTable,
    GraphNode,
    $$GraphNodesTableFilterComposer,
    $$GraphNodesTableOrderingComposer,
    $$GraphNodesTableAnnotationComposer,
    $$GraphNodesTableCreateCompanionBuilder,
    $$GraphNodesTableUpdateCompanionBuilder,
    (
      GraphNode,
      BaseReferences<_$PathGraphDatabase, $GraphNodesTable, GraphNode>
    ),
    GraphNode,
    PrefetchHooks Function()> {
  $$GraphNodesTableTableManager(_$PathGraphDatabase db, $GraphNodesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GraphNodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GraphNodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GraphNodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> hashBytes = const Value.absent(),
            Value<String?> name = const Value.absent(),
            Value<String?> role = const Value.absent(),
            Value<double?> lat = const Value.absent(),
            Value<double?> lon = const Value.absent(),
            Value<int?> lastHeard = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<String?> pubkey = const Value.absent(),
            Value<int?> movedAt = const Value.absent(),
            Value<String?> movingOverride = const Value.absent(),
            Value<int?> autoMovingAt = const Value.absent(),
            Value<int?> autoRidesWithMeAt = const Value.absent(),
            Value<int?> seenListened = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GraphNodesCompanion(
            hashBytes: hashBytes,
            name: name,
            role: role,
            lat: lat,
            lon: lon,
            lastHeard: lastHeard,
            source: source,
            pubkey: pubkey,
            movedAt: movedAt,
            movingOverride: movingOverride,
            autoMovingAt: autoMovingAt,
            autoRidesWithMeAt: autoRidesWithMeAt,
            seenListened: seenListened,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String hashBytes,
            Value<String?> name = const Value.absent(),
            Value<String?> role = const Value.absent(),
            Value<double?> lat = const Value.absent(),
            Value<double?> lon = const Value.absent(),
            Value<int?> lastHeard = const Value.absent(),
            required String source,
            Value<String?> pubkey = const Value.absent(),
            Value<int?> movedAt = const Value.absent(),
            Value<String?> movingOverride = const Value.absent(),
            Value<int?> autoMovingAt = const Value.absent(),
            Value<int?> autoRidesWithMeAt = const Value.absent(),
            Value<int?> seenListened = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GraphNodesCompanion.insert(
            hashBytes: hashBytes,
            name: name,
            role: role,
            lat: lat,
            lon: lon,
            lastHeard: lastHeard,
            source: source,
            pubkey: pubkey,
            movedAt: movedAt,
            movingOverride: movingOverride,
            autoMovingAt: autoMovingAt,
            autoRidesWithMeAt: autoRidesWithMeAt,
            seenListened: seenListened,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$GraphNodesTable, GraphNode>(table),
                    BaseReferences<_$PathGraphDatabase, $GraphNodesTable,
                        GraphNode>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$GraphNodesTableProcessedTableManager = ProcessedTableManager<
    _$PathGraphDatabase,
    $GraphNodesTable,
    GraphNode,
    $$GraphNodesTableFilterComposer,
    $$GraphNodesTableOrderingComposer,
    $$GraphNodesTableAnnotationComposer,
    $$GraphNodesTableCreateCompanionBuilder,
    $$GraphNodesTableUpdateCompanionBuilder,
    (
      GraphNode,
      BaseReferences<_$PathGraphDatabase, $GraphNodesTable, GraphNode>
    ),
    GraphNode,
    PrefetchHooks Function()>;
typedef $$GraphEdgesTableCreateCompanionBuilder = GraphEdgesCompanion Function({
  required String fromHash,
  required String toHash,
  Value<int> s,
  Value<int> n,
  Value<double> failWeight,
  Value<int?> lastFailed,
  Value<double> trafficWeight,
  Value<int?> lastObserved,
  Value<int> obsCount,
  required String source,
  Value<double?> measuredSnr,
  Value<int?> firstObserved,
  Value<int> rowid,
});
typedef $$GraphEdgesTableUpdateCompanionBuilder = GraphEdgesCompanion Function({
  Value<String> fromHash,
  Value<String> toHash,
  Value<int> s,
  Value<int> n,
  Value<double> failWeight,
  Value<int?> lastFailed,
  Value<double> trafficWeight,
  Value<int?> lastObserved,
  Value<int> obsCount,
  Value<String> source,
  Value<double?> measuredSnr,
  Value<int?> firstObserved,
  Value<int> rowid,
});

class $$GraphEdgesTableFilterComposer
    extends Composer<_$PathGraphDatabase, $GraphEdgesTable> {
  $$GraphEdgesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get fromHash => $composableBuilder(
      column: $table.fromHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get toHash => $composableBuilder(
      column: $table.toHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get s => $composableBuilder(
      column: $table.s, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get n => $composableBuilder(
      column: $table.n, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get failWeight => $composableBuilder(
      column: $table.failWeight, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastFailed => $composableBuilder(
      column: $table.lastFailed, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get trafficWeight => $composableBuilder(
      column: $table.trafficWeight, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastObserved => $composableBuilder(
      column: $table.lastObserved, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get obsCount => $composableBuilder(
      column: $table.obsCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get measuredSnr => $composableBuilder(
      column: $table.measuredSnr, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get firstObserved => $composableBuilder(
      column: $table.firstObserved, builder: (column) => ColumnFilters(column));
}

class $$GraphEdgesTableOrderingComposer
    extends Composer<_$PathGraphDatabase, $GraphEdgesTable> {
  $$GraphEdgesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get fromHash => $composableBuilder(
      column: $table.fromHash, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get toHash => $composableBuilder(
      column: $table.toHash, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get s => $composableBuilder(
      column: $table.s, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get n => $composableBuilder(
      column: $table.n, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get failWeight => $composableBuilder(
      column: $table.failWeight, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastFailed => $composableBuilder(
      column: $table.lastFailed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get trafficWeight => $composableBuilder(
      column: $table.trafficWeight,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastObserved => $composableBuilder(
      column: $table.lastObserved,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get obsCount => $composableBuilder(
      column: $table.obsCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get measuredSnr => $composableBuilder(
      column: $table.measuredSnr, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get firstObserved => $composableBuilder(
      column: $table.firstObserved,
      builder: (column) => ColumnOrderings(column));
}

class $$GraphEdgesTableAnnotationComposer
    extends Composer<_$PathGraphDatabase, $GraphEdgesTable> {
  $$GraphEdgesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get fromHash =>
      $composableBuilder(column: $table.fromHash, builder: (column) => column);

  GeneratedColumn<String> get toHash =>
      $composableBuilder(column: $table.toHash, builder: (column) => column);

  GeneratedColumn<int> get s =>
      $composableBuilder(column: $table.s, builder: (column) => column);

  GeneratedColumn<int> get n =>
      $composableBuilder(column: $table.n, builder: (column) => column);

  GeneratedColumn<double> get failWeight => $composableBuilder(
      column: $table.failWeight, builder: (column) => column);

  GeneratedColumn<int> get lastFailed => $composableBuilder(
      column: $table.lastFailed, builder: (column) => column);

  GeneratedColumn<double> get trafficWeight => $composableBuilder(
      column: $table.trafficWeight, builder: (column) => column);

  GeneratedColumn<int> get lastObserved => $composableBuilder(
      column: $table.lastObserved, builder: (column) => column);

  GeneratedColumn<int> get obsCount =>
      $composableBuilder(column: $table.obsCount, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<double> get measuredSnr => $composableBuilder(
      column: $table.measuredSnr, builder: (column) => column);

  GeneratedColumn<int> get firstObserved => $composableBuilder(
      column: $table.firstObserved, builder: (column) => column);
}

class $$GraphEdgesTableTableManager extends RootTableManager<
    _$PathGraphDatabase,
    $GraphEdgesTable,
    GraphEdge,
    $$GraphEdgesTableFilterComposer,
    $$GraphEdgesTableOrderingComposer,
    $$GraphEdgesTableAnnotationComposer,
    $$GraphEdgesTableCreateCompanionBuilder,
    $$GraphEdgesTableUpdateCompanionBuilder,
    (
      GraphEdge,
      BaseReferences<_$PathGraphDatabase, $GraphEdgesTable, GraphEdge>
    ),
    GraphEdge,
    PrefetchHooks Function()> {
  $$GraphEdgesTableTableManager(_$PathGraphDatabase db, $GraphEdgesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GraphEdgesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GraphEdgesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GraphEdgesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> fromHash = const Value.absent(),
            Value<String> toHash = const Value.absent(),
            Value<int> s = const Value.absent(),
            Value<int> n = const Value.absent(),
            Value<double> failWeight = const Value.absent(),
            Value<int?> lastFailed = const Value.absent(),
            Value<double> trafficWeight = const Value.absent(),
            Value<int?> lastObserved = const Value.absent(),
            Value<int> obsCount = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<double?> measuredSnr = const Value.absent(),
            Value<int?> firstObserved = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GraphEdgesCompanion(
            fromHash: fromHash,
            toHash: toHash,
            s: s,
            n: n,
            failWeight: failWeight,
            lastFailed: lastFailed,
            trafficWeight: trafficWeight,
            lastObserved: lastObserved,
            obsCount: obsCount,
            source: source,
            measuredSnr: measuredSnr,
            firstObserved: firstObserved,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String fromHash,
            required String toHash,
            Value<int> s = const Value.absent(),
            Value<int> n = const Value.absent(),
            Value<double> failWeight = const Value.absent(),
            Value<int?> lastFailed = const Value.absent(),
            Value<double> trafficWeight = const Value.absent(),
            Value<int?> lastObserved = const Value.absent(),
            Value<int> obsCount = const Value.absent(),
            required String source,
            Value<double?> measuredSnr = const Value.absent(),
            Value<int?> firstObserved = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GraphEdgesCompanion.insert(
            fromHash: fromHash,
            toHash: toHash,
            s: s,
            n: n,
            failWeight: failWeight,
            lastFailed: lastFailed,
            trafficWeight: trafficWeight,
            lastObserved: lastObserved,
            obsCount: obsCount,
            source: source,
            measuredSnr: measuredSnr,
            firstObserved: firstObserved,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$GraphEdgesTable, GraphEdge>(table),
                    BaseReferences<_$PathGraphDatabase, $GraphEdgesTable,
                        GraphEdge>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$GraphEdgesTableProcessedTableManager = ProcessedTableManager<
    _$PathGraphDatabase,
    $GraphEdgesTable,
    GraphEdge,
    $$GraphEdgesTableFilterComposer,
    $$GraphEdgesTableOrderingComposer,
    $$GraphEdgesTableAnnotationComposer,
    $$GraphEdgesTableCreateCompanionBuilder,
    $$GraphEdgesTableUpdateCompanionBuilder,
    (
      GraphEdge,
      BaseReferences<_$PathGraphDatabase, $GraphEdgesTable, GraphEdge>
    ),
    GraphEdge,
    PrefetchHooks Function()>;
typedef $$ContactIngressTableCreateCompanionBuilder = ContactIngressCompanion
    Function({
  required String ownerPubkey,
  required String repeaterHash,
  required double weight,
  required int lastSeen,
  required String evidence,
  Value<int?> provenAt,
  Value<double?> uplinkSnr,
  Value<double?> downlinkSnr,
  Value<int> finalCount,
  Value<int> penultimateCount,
  Value<int> provenCount,
  Value<int?> lastHeardAt,
  Value<int> failedSinceProof,
  Value<double> carried,
  Value<double> notHeard,
  Value<int> showings,
  Value<int?> shownAt,
  Value<bool?> inUse,
  Value<int> filed,
  Value<int?> listRank,
  Value<int> rowid,
});
typedef $$ContactIngressTableUpdateCompanionBuilder = ContactIngressCompanion
    Function({
  Value<String> ownerPubkey,
  Value<String> repeaterHash,
  Value<double> weight,
  Value<int> lastSeen,
  Value<String> evidence,
  Value<int?> provenAt,
  Value<double?> uplinkSnr,
  Value<double?> downlinkSnr,
  Value<int> finalCount,
  Value<int> penultimateCount,
  Value<int> provenCount,
  Value<int?> lastHeardAt,
  Value<int> failedSinceProof,
  Value<double> carried,
  Value<double> notHeard,
  Value<int> showings,
  Value<int?> shownAt,
  Value<bool?> inUse,
  Value<int> filed,
  Value<int?> listRank,
  Value<int> rowid,
});

class $$ContactIngressTableFilterComposer
    extends Composer<_$PathGraphDatabase, $ContactIngressTable> {
  $$ContactIngressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerPubkey => $composableBuilder(
      column: $table.ownerPubkey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get repeaterHash => $composableBuilder(
      column: $table.repeaterHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get weight => $composableBuilder(
      column: $table.weight, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastSeen => $composableBuilder(
      column: $table.lastSeen, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get evidence => $composableBuilder(
      column: $table.evidence, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get provenAt => $composableBuilder(
      column: $table.provenAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get uplinkSnr => $composableBuilder(
      column: $table.uplinkSnr, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get downlinkSnr => $composableBuilder(
      column: $table.downlinkSnr, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get finalCount => $composableBuilder(
      column: $table.finalCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get penultimateCount => $composableBuilder(
      column: $table.penultimateCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get provenCount => $composableBuilder(
      column: $table.provenCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastHeardAt => $composableBuilder(
      column: $table.lastHeardAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get failedSinceProof => $composableBuilder(
      column: $table.failedSinceProof,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get carried => $composableBuilder(
      column: $table.carried, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get notHeard => $composableBuilder(
      column: $table.notHeard, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get showings => $composableBuilder(
      column: $table.showings, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get shownAt => $composableBuilder(
      column: $table.shownAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get inUse => $composableBuilder(
      column: $table.inUse, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get filed => $composableBuilder(
      column: $table.filed, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get listRank => $composableBuilder(
      column: $table.listRank, builder: (column) => ColumnFilters(column));
}

class $$ContactIngressTableOrderingComposer
    extends Composer<_$PathGraphDatabase, $ContactIngressTable> {
  $$ContactIngressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerPubkey => $composableBuilder(
      column: $table.ownerPubkey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get repeaterHash => $composableBuilder(
      column: $table.repeaterHash,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get weight => $composableBuilder(
      column: $table.weight, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastSeen => $composableBuilder(
      column: $table.lastSeen, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get evidence => $composableBuilder(
      column: $table.evidence, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get provenAt => $composableBuilder(
      column: $table.provenAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get uplinkSnr => $composableBuilder(
      column: $table.uplinkSnr, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get downlinkSnr => $composableBuilder(
      column: $table.downlinkSnr, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get finalCount => $composableBuilder(
      column: $table.finalCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get penultimateCount => $composableBuilder(
      column: $table.penultimateCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get provenCount => $composableBuilder(
      column: $table.provenCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastHeardAt => $composableBuilder(
      column: $table.lastHeardAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get failedSinceProof => $composableBuilder(
      column: $table.failedSinceProof,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get carried => $composableBuilder(
      column: $table.carried, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get notHeard => $composableBuilder(
      column: $table.notHeard, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get showings => $composableBuilder(
      column: $table.showings, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get shownAt => $composableBuilder(
      column: $table.shownAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get inUse => $composableBuilder(
      column: $table.inUse, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get filed => $composableBuilder(
      column: $table.filed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get listRank => $composableBuilder(
      column: $table.listRank, builder: (column) => ColumnOrderings(column));
}

class $$ContactIngressTableAnnotationComposer
    extends Composer<_$PathGraphDatabase, $ContactIngressTable> {
  $$ContactIngressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerPubkey => $composableBuilder(
      column: $table.ownerPubkey, builder: (column) => column);

  GeneratedColumn<String> get repeaterHash => $composableBuilder(
      column: $table.repeaterHash, builder: (column) => column);

  GeneratedColumn<double> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  GeneratedColumn<int> get lastSeen =>
      $composableBuilder(column: $table.lastSeen, builder: (column) => column);

  GeneratedColumn<String> get evidence =>
      $composableBuilder(column: $table.evidence, builder: (column) => column);

  GeneratedColumn<int> get provenAt =>
      $composableBuilder(column: $table.provenAt, builder: (column) => column);

  GeneratedColumn<double> get uplinkSnr =>
      $composableBuilder(column: $table.uplinkSnr, builder: (column) => column);

  GeneratedColumn<double> get downlinkSnr => $composableBuilder(
      column: $table.downlinkSnr, builder: (column) => column);

  GeneratedColumn<int> get finalCount => $composableBuilder(
      column: $table.finalCount, builder: (column) => column);

  GeneratedColumn<int> get penultimateCount => $composableBuilder(
      column: $table.penultimateCount, builder: (column) => column);

  GeneratedColumn<int> get provenCount => $composableBuilder(
      column: $table.provenCount, builder: (column) => column);

  GeneratedColumn<int> get lastHeardAt => $composableBuilder(
      column: $table.lastHeardAt, builder: (column) => column);

  GeneratedColumn<int> get failedSinceProof => $composableBuilder(
      column: $table.failedSinceProof, builder: (column) => column);

  GeneratedColumn<double> get carried =>
      $composableBuilder(column: $table.carried, builder: (column) => column);

  GeneratedColumn<double> get notHeard =>
      $composableBuilder(column: $table.notHeard, builder: (column) => column);

  GeneratedColumn<int> get showings =>
      $composableBuilder(column: $table.showings, builder: (column) => column);

  GeneratedColumn<int> get shownAt =>
      $composableBuilder(column: $table.shownAt, builder: (column) => column);

  GeneratedColumn<bool> get inUse =>
      $composableBuilder(column: $table.inUse, builder: (column) => column);

  GeneratedColumn<int> get filed =>
      $composableBuilder(column: $table.filed, builder: (column) => column);

  GeneratedColumn<int> get listRank =>
      $composableBuilder(column: $table.listRank, builder: (column) => column);
}

class $$ContactIngressTableTableManager extends RootTableManager<
    _$PathGraphDatabase,
    $ContactIngressTable,
    ContactIngressData,
    $$ContactIngressTableFilterComposer,
    $$ContactIngressTableOrderingComposer,
    $$ContactIngressTableAnnotationComposer,
    $$ContactIngressTableCreateCompanionBuilder,
    $$ContactIngressTableUpdateCompanionBuilder,
    (
      ContactIngressData,
      BaseReferences<_$PathGraphDatabase, $ContactIngressTable,
          ContactIngressData>
    ),
    ContactIngressData,
    PrefetchHooks Function()> {
  $$ContactIngressTableTableManager(
      _$PathGraphDatabase db, $ContactIngressTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContactIngressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContactIngressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContactIngressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> ownerPubkey = const Value.absent(),
            Value<String> repeaterHash = const Value.absent(),
            Value<double> weight = const Value.absent(),
            Value<int> lastSeen = const Value.absent(),
            Value<String> evidence = const Value.absent(),
            Value<int?> provenAt = const Value.absent(),
            Value<double?> uplinkSnr = const Value.absent(),
            Value<double?> downlinkSnr = const Value.absent(),
            Value<int> finalCount = const Value.absent(),
            Value<int> penultimateCount = const Value.absent(),
            Value<int> provenCount = const Value.absent(),
            Value<int?> lastHeardAt = const Value.absent(),
            Value<int> failedSinceProof = const Value.absent(),
            Value<double> carried = const Value.absent(),
            Value<double> notHeard = const Value.absent(),
            Value<int> showings = const Value.absent(),
            Value<int?> shownAt = const Value.absent(),
            Value<bool?> inUse = const Value.absent(),
            Value<int> filed = const Value.absent(),
            Value<int?> listRank = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ContactIngressCompanion(
            ownerPubkey: ownerPubkey,
            repeaterHash: repeaterHash,
            weight: weight,
            lastSeen: lastSeen,
            evidence: evidence,
            provenAt: provenAt,
            uplinkSnr: uplinkSnr,
            downlinkSnr: downlinkSnr,
            finalCount: finalCount,
            penultimateCount: penultimateCount,
            provenCount: provenCount,
            lastHeardAt: lastHeardAt,
            failedSinceProof: failedSinceProof,
            carried: carried,
            notHeard: notHeard,
            showings: showings,
            shownAt: shownAt,
            inUse: inUse,
            filed: filed,
            listRank: listRank,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String ownerPubkey,
            required String repeaterHash,
            required double weight,
            required int lastSeen,
            required String evidence,
            Value<int?> provenAt = const Value.absent(),
            Value<double?> uplinkSnr = const Value.absent(),
            Value<double?> downlinkSnr = const Value.absent(),
            Value<int> finalCount = const Value.absent(),
            Value<int> penultimateCount = const Value.absent(),
            Value<int> provenCount = const Value.absent(),
            Value<int?> lastHeardAt = const Value.absent(),
            Value<int> failedSinceProof = const Value.absent(),
            Value<double> carried = const Value.absent(),
            Value<double> notHeard = const Value.absent(),
            Value<int> showings = const Value.absent(),
            Value<int?> shownAt = const Value.absent(),
            Value<bool?> inUse = const Value.absent(),
            Value<int> filed = const Value.absent(),
            Value<int?> listRank = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ContactIngressCompanion.insert(
            ownerPubkey: ownerPubkey,
            repeaterHash: repeaterHash,
            weight: weight,
            lastSeen: lastSeen,
            evidence: evidence,
            provenAt: provenAt,
            uplinkSnr: uplinkSnr,
            downlinkSnr: downlinkSnr,
            finalCount: finalCount,
            penultimateCount: penultimateCount,
            provenCount: provenCount,
            lastHeardAt: lastHeardAt,
            failedSinceProof: failedSinceProof,
            carried: carried,
            notHeard: notHeard,
            showings: showings,
            shownAt: shownAt,
            inUse: inUse,
            filed: filed,
            listRank: listRank,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ContactIngressTable, ContactIngressData>(
                        table),
                    BaseReferences<_$PathGraphDatabase, $ContactIngressTable,
                        ContactIngressData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ContactIngressTableProcessedTableManager = ProcessedTableManager<
    _$PathGraphDatabase,
    $ContactIngressTable,
    ContactIngressData,
    $$ContactIngressTableFilterComposer,
    $$ContactIngressTableOrderingComposer,
    $$ContactIngressTableAnnotationComposer,
    $$ContactIngressTableCreateCompanionBuilder,
    $$ContactIngressTableUpdateCompanionBuilder,
    (
      ContactIngressData,
      BaseReferences<_$PathGraphDatabase, $ContactIngressTable,
          ContactIngressData>
    ),
    ContactIngressData,
    PrefetchHooks Function()>;
typedef $$KnownContactsTableCreateCompanionBuilder = KnownContactsCompanion
    Function({
  required String contactPubkey,
  required String name,
  Value<double?> lastKnownLat,
  Value<double?> lastKnownLon,
  required int lastRefreshed,
  Value<int> rowid,
});
typedef $$KnownContactsTableUpdateCompanionBuilder = KnownContactsCompanion
    Function({
  Value<String> contactPubkey,
  Value<String> name,
  Value<double?> lastKnownLat,
  Value<double?> lastKnownLon,
  Value<int> lastRefreshed,
  Value<int> rowid,
});

class $$KnownContactsTableFilterComposer
    extends Composer<_$PathGraphDatabase, $KnownContactsTable> {
  $$KnownContactsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get contactPubkey => $composableBuilder(
      column: $table.contactPubkey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lastKnownLat => $composableBuilder(
      column: $table.lastKnownLat, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lastKnownLon => $composableBuilder(
      column: $table.lastKnownLon, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastRefreshed => $composableBuilder(
      column: $table.lastRefreshed, builder: (column) => ColumnFilters(column));
}

class $$KnownContactsTableOrderingComposer
    extends Composer<_$PathGraphDatabase, $KnownContactsTable> {
  $$KnownContactsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get contactPubkey => $composableBuilder(
      column: $table.contactPubkey,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lastKnownLat => $composableBuilder(
      column: $table.lastKnownLat,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lastKnownLon => $composableBuilder(
      column: $table.lastKnownLon,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastRefreshed => $composableBuilder(
      column: $table.lastRefreshed,
      builder: (column) => ColumnOrderings(column));
}

class $$KnownContactsTableAnnotationComposer
    extends Composer<_$PathGraphDatabase, $KnownContactsTable> {
  $$KnownContactsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get contactPubkey => $composableBuilder(
      column: $table.contactPubkey, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get lastKnownLat => $composableBuilder(
      column: $table.lastKnownLat, builder: (column) => column);

  GeneratedColumn<double> get lastKnownLon => $composableBuilder(
      column: $table.lastKnownLon, builder: (column) => column);

  GeneratedColumn<int> get lastRefreshed => $composableBuilder(
      column: $table.lastRefreshed, builder: (column) => column);
}

class $$KnownContactsTableTableManager extends RootTableManager<
    _$PathGraphDatabase,
    $KnownContactsTable,
    KnownContact,
    $$KnownContactsTableFilterComposer,
    $$KnownContactsTableOrderingComposer,
    $$KnownContactsTableAnnotationComposer,
    $$KnownContactsTableCreateCompanionBuilder,
    $$KnownContactsTableUpdateCompanionBuilder,
    (
      KnownContact,
      BaseReferences<_$PathGraphDatabase, $KnownContactsTable, KnownContact>
    ),
    KnownContact,
    PrefetchHooks Function()> {
  $$KnownContactsTableTableManager(
      _$PathGraphDatabase db, $KnownContactsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KnownContactsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KnownContactsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KnownContactsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> contactPubkey = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<double?> lastKnownLat = const Value.absent(),
            Value<double?> lastKnownLon = const Value.absent(),
            Value<int> lastRefreshed = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              KnownContactsCompanion(
            contactPubkey: contactPubkey,
            name: name,
            lastKnownLat: lastKnownLat,
            lastKnownLon: lastKnownLon,
            lastRefreshed: lastRefreshed,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String contactPubkey,
            required String name,
            Value<double?> lastKnownLat = const Value.absent(),
            Value<double?> lastKnownLon = const Value.absent(),
            required int lastRefreshed,
            Value<int> rowid = const Value.absent(),
          }) =>
              KnownContactsCompanion.insert(
            contactPubkey: contactPubkey,
            name: name,
            lastKnownLat: lastKnownLat,
            lastKnownLon: lastKnownLon,
            lastRefreshed: lastRefreshed,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$KnownContactsTable, KnownContact>(table),
                    BaseReferences<_$PathGraphDatabase, $KnownContactsTable,
                        KnownContact>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$KnownContactsTableProcessedTableManager = ProcessedTableManager<
    _$PathGraphDatabase,
    $KnownContactsTable,
    KnownContact,
    $$KnownContactsTableFilterComposer,
    $$KnownContactsTableOrderingComposer,
    $$KnownContactsTableAnnotationComposer,
    $$KnownContactsTableCreateCompanionBuilder,
    $$KnownContactsTableUpdateCompanionBuilder,
    (
      KnownContact,
      BaseReferences<_$PathGraphDatabase, $KnownContactsTable, KnownContact>
    ),
    KnownContact,
    PrefetchHooks Function()>;
typedef $$GraphMetaTableCreateCompanionBuilder = GraphMetaCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$GraphMetaTableUpdateCompanionBuilder = GraphMetaCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$GraphMetaTableFilterComposer
    extends Composer<_$PathGraphDatabase, $GraphMetaTable> {
  $$GraphMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$GraphMetaTableOrderingComposer
    extends Composer<_$PathGraphDatabase, $GraphMetaTable> {
  $$GraphMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$GraphMetaTableAnnotationComposer
    extends Composer<_$PathGraphDatabase, $GraphMetaTable> {
  $$GraphMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$GraphMetaTableTableManager extends RootTableManager<
    _$PathGraphDatabase,
    $GraphMetaTable,
    GraphMetaData,
    $$GraphMetaTableFilterComposer,
    $$GraphMetaTableOrderingComposer,
    $$GraphMetaTableAnnotationComposer,
    $$GraphMetaTableCreateCompanionBuilder,
    $$GraphMetaTableUpdateCompanionBuilder,
    (
      GraphMetaData,
      BaseReferences<_$PathGraphDatabase, $GraphMetaTable, GraphMetaData>
    ),
    GraphMetaData,
    PrefetchHooks Function()> {
  $$GraphMetaTableTableManager(_$PathGraphDatabase db, $GraphMetaTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GraphMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GraphMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GraphMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GraphMetaCompanion(
            key: key,
            value: value,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) =>
              GraphMetaCompanion.insert(
            key: key,
            value: value,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$GraphMetaTable, GraphMetaData>(table),
                    BaseReferences<_$PathGraphDatabase, $GraphMetaTable,
                        GraphMetaData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$GraphMetaTableProcessedTableManager = ProcessedTableManager<
    _$PathGraphDatabase,
    $GraphMetaTable,
    GraphMetaData,
    $$GraphMetaTableFilterComposer,
    $$GraphMetaTableOrderingComposer,
    $$GraphMetaTableAnnotationComposer,
    $$GraphMetaTableCreateCompanionBuilder,
    $$GraphMetaTableUpdateCompanionBuilder,
    (
      GraphMetaData,
      BaseReferences<_$PathGraphDatabase, $GraphMetaTable, GraphMetaData>
    ),
    GraphMetaData,
    PrefetchHooks Function()>;
typedef $$PlaceDoorstepsTableCreateCompanionBuilder = PlaceDoorstepsCompanion
    Function({
  required String selfPubkey,
  required String cell,
  required String repeaterHash,
  Value<double?> uplinkSnr,
  Value<int> seenCount,
  required int lastSeenDay,
  Value<bool> failedHere,
  Value<int> rowid,
});
typedef $$PlaceDoorstepsTableUpdateCompanionBuilder = PlaceDoorstepsCompanion
    Function({
  Value<String> selfPubkey,
  Value<String> cell,
  Value<String> repeaterHash,
  Value<double?> uplinkSnr,
  Value<int> seenCount,
  Value<int> lastSeenDay,
  Value<bool> failedHere,
  Value<int> rowid,
});

class $$PlaceDoorstepsTableFilterComposer
    extends Composer<_$PathGraphDatabase, $PlaceDoorstepsTable> {
  $$PlaceDoorstepsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get selfPubkey => $composableBuilder(
      column: $table.selfPubkey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cell => $composableBuilder(
      column: $table.cell, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get repeaterHash => $composableBuilder(
      column: $table.repeaterHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get uplinkSnr => $composableBuilder(
      column: $table.uplinkSnr, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get seenCount => $composableBuilder(
      column: $table.seenCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastSeenDay => $composableBuilder(
      column: $table.lastSeenDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get failedHere => $composableBuilder(
      column: $table.failedHere, builder: (column) => ColumnFilters(column));
}

class $$PlaceDoorstepsTableOrderingComposer
    extends Composer<_$PathGraphDatabase, $PlaceDoorstepsTable> {
  $$PlaceDoorstepsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get selfPubkey => $composableBuilder(
      column: $table.selfPubkey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cell => $composableBuilder(
      column: $table.cell, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get repeaterHash => $composableBuilder(
      column: $table.repeaterHash,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get uplinkSnr => $composableBuilder(
      column: $table.uplinkSnr, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get seenCount => $composableBuilder(
      column: $table.seenCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastSeenDay => $composableBuilder(
      column: $table.lastSeenDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get failedHere => $composableBuilder(
      column: $table.failedHere, builder: (column) => ColumnOrderings(column));
}

class $$PlaceDoorstepsTableAnnotationComposer
    extends Composer<_$PathGraphDatabase, $PlaceDoorstepsTable> {
  $$PlaceDoorstepsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get selfPubkey => $composableBuilder(
      column: $table.selfPubkey, builder: (column) => column);

  GeneratedColumn<String> get cell =>
      $composableBuilder(column: $table.cell, builder: (column) => column);

  GeneratedColumn<String> get repeaterHash => $composableBuilder(
      column: $table.repeaterHash, builder: (column) => column);

  GeneratedColumn<double> get uplinkSnr =>
      $composableBuilder(column: $table.uplinkSnr, builder: (column) => column);

  GeneratedColumn<int> get seenCount =>
      $composableBuilder(column: $table.seenCount, builder: (column) => column);

  GeneratedColumn<int> get lastSeenDay => $composableBuilder(
      column: $table.lastSeenDay, builder: (column) => column);

  GeneratedColumn<bool> get failedHere => $composableBuilder(
      column: $table.failedHere, builder: (column) => column);
}

class $$PlaceDoorstepsTableTableManager extends RootTableManager<
    _$PathGraphDatabase,
    $PlaceDoorstepsTable,
    PlaceDoorstep,
    $$PlaceDoorstepsTableFilterComposer,
    $$PlaceDoorstepsTableOrderingComposer,
    $$PlaceDoorstepsTableAnnotationComposer,
    $$PlaceDoorstepsTableCreateCompanionBuilder,
    $$PlaceDoorstepsTableUpdateCompanionBuilder,
    (
      PlaceDoorstep,
      BaseReferences<_$PathGraphDatabase, $PlaceDoorstepsTable, PlaceDoorstep>
    ),
    PlaceDoorstep,
    PrefetchHooks Function()> {
  $$PlaceDoorstepsTableTableManager(
      _$PathGraphDatabase db, $PlaceDoorstepsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaceDoorstepsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaceDoorstepsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaceDoorstepsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> selfPubkey = const Value.absent(),
            Value<String> cell = const Value.absent(),
            Value<String> repeaterHash = const Value.absent(),
            Value<double?> uplinkSnr = const Value.absent(),
            Value<int> seenCount = const Value.absent(),
            Value<int> lastSeenDay = const Value.absent(),
            Value<bool> failedHere = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PlaceDoorstepsCompanion(
            selfPubkey: selfPubkey,
            cell: cell,
            repeaterHash: repeaterHash,
            uplinkSnr: uplinkSnr,
            seenCount: seenCount,
            lastSeenDay: lastSeenDay,
            failedHere: failedHere,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String selfPubkey,
            required String cell,
            required String repeaterHash,
            Value<double?> uplinkSnr = const Value.absent(),
            Value<int> seenCount = const Value.absent(),
            required int lastSeenDay,
            Value<bool> failedHere = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PlaceDoorstepsCompanion.insert(
            selfPubkey: selfPubkey,
            cell: cell,
            repeaterHash: repeaterHash,
            uplinkSnr: uplinkSnr,
            seenCount: seenCount,
            lastSeenDay: lastSeenDay,
            failedHere: failedHere,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$PlaceDoorstepsTable, PlaceDoorstep>(table),
                    BaseReferences<_$PathGraphDatabase, $PlaceDoorstepsTable,
                        PlaceDoorstep>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PlaceDoorstepsTableProcessedTableManager = ProcessedTableManager<
    _$PathGraphDatabase,
    $PlaceDoorstepsTable,
    PlaceDoorstep,
    $$PlaceDoorstepsTableFilterComposer,
    $$PlaceDoorstepsTableOrderingComposer,
    $$PlaceDoorstepsTableAnnotationComposer,
    $$PlaceDoorstepsTableCreateCompanionBuilder,
    $$PlaceDoorstepsTableUpdateCompanionBuilder,
    (
      PlaceDoorstep,
      BaseReferences<_$PathGraphDatabase, $PlaceDoorstepsTable, PlaceDoorstep>
    ),
    PlaceDoorstep,
    PrefetchHooks Function()>;

class $PathGraphDatabaseManager {
  final _$PathGraphDatabase _db;
  $PathGraphDatabaseManager(this._db);
  $$GraphNodesTableTableManager get graphNodes =>
      $$GraphNodesTableTableManager(_db, _db.graphNodes);
  $$GraphEdgesTableTableManager get graphEdges =>
      $$GraphEdgesTableTableManager(_db, _db.graphEdges);
  $$ContactIngressTableTableManager get contactIngress =>
      $$ContactIngressTableTableManager(_db, _db.contactIngress);
  $$KnownContactsTableTableManager get knownContacts =>
      $$KnownContactsTableTableManager(_db, _db.knownContacts);
  $$GraphMetaTableTableManager get graphMeta =>
      $$GraphMetaTableTableManager(_db, _db.graphMeta);
  $$PlaceDoorstepsTableTableManager get placeDoorsteps =>
      $$PlaceDoorstepsTableTableManager(_db, _db.placeDoorsteps);
}
