// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ChannelMessageRowsTable extends ChannelMessageRows
    with TableInfo<$ChannelMessageRowsTable, ChannelMessageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChannelMessageRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nodeScopeMeta = const VerificationMeta(
    'nodeScope',
  );
  @override
  late final GeneratedColumn<String> nodeScope = GeneratedColumn<String>(
    'node_scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _channelIdKeyMeta = const VerificationMeta(
    'channelIdKey',
  );
  @override
  late final GeneratedColumn<String> channelIdKey = GeneratedColumn<String>(
    'channel_id_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMsMeta = const VerificationMeta(
    'timestampMs',
  );
  @override
  late final GeneratedColumn<int> timestampMs = GeneratedColumn<int>(
    'timestamp_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAtUsMeta = const VerificationMeta(
    'receivedAtUs',
  );
  @override
  late final GeneratedColumn<int> receivedAtUs = GeneratedColumn<int>(
    'received_at_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _packetHashMeta = const VerificationMeta(
    'packetHash',
  );
  @override
  late final GeneratedColumn<String> packetHash = GeneratedColumn<String>(
    'packet_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isOutgoingMeta = const VerificationMeta(
    'isOutgoing',
  );
  @override
  late final GeneratedColumn<bool> isOutgoing = GeneratedColumn<bool>(
    'is_outgoing',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_outgoing" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _unreadEligibleMeta = const VerificationMeta(
    'unreadEligible',
  );
  @override
  late final GeneratedColumn<bool> unreadEligible = GeneratedColumn<bool>(
    'unread_eligible',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("unread_eligible" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wireSecsMeta = const VerificationMeta(
    'wireSecs',
  );
  @override
  late final GeneratedColumn<int> wireSecs = GeneratedColumn<int>(
    'wire_secs',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _senderNameMeta = const VerificationMeta(
    'senderName',
  );
  @override
  late final GeneratedColumn<String> senderName = GeneratedColumn<String>(
    'sender_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _textKeyMeta = const VerificationMeta(
    'textKey',
  );
  @override
  late final GeneratedColumn<String> textKey = GeneratedColumn<String>(
    'text_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _msgKindMeta = const VerificationMeta(
    'msgKind',
  );
  @override
  late final GeneratedColumn<int> msgKind = GeneratedColumn<int>(
    'msg_kind',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _photoKeyMeta = const VerificationMeta(
    'photoKey',
  );
  @override
  late final GeneratedColumn<String> photoKey = GeneratedColumn<String>(
    'photo_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nodeScope,
    channelIdKey,
    messageId,
    timestampMs,
    receivedAtUs,
    packetHash,
    isOutgoing,
    unreadEligible,
    payload,
    wireSecs,
    senderName,
    textKey,
    msgKind,
    photoKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'channel_message_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChannelMessageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('node_scope')) {
      context.handle(
        _nodeScopeMeta,
        nodeScope.isAcceptableOrUnknown(data['node_scope']!, _nodeScopeMeta),
      );
    } else if (isInserting) {
      context.missing(_nodeScopeMeta);
    }
    if (data.containsKey('channel_id_key')) {
      context.handle(
        _channelIdKeyMeta,
        channelIdKey.isAcceptableOrUnknown(
          data['channel_id_key']!,
          _channelIdKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_channelIdKeyMeta);
    }
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('timestamp_ms')) {
      context.handle(
        _timestampMsMeta,
        timestampMs.isAcceptableOrUnknown(
          data['timestamp_ms']!,
          _timestampMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timestampMsMeta);
    }
    if (data.containsKey('received_at_us')) {
      context.handle(
        _receivedAtUsMeta,
        receivedAtUs.isAcceptableOrUnknown(
          data['received_at_us']!,
          _receivedAtUsMeta,
        ),
      );
    }
    if (data.containsKey('packet_hash')) {
      context.handle(
        _packetHashMeta,
        packetHash.isAcceptableOrUnknown(data['packet_hash']!, _packetHashMeta),
      );
    }
    if (data.containsKey('is_outgoing')) {
      context.handle(
        _isOutgoingMeta,
        isOutgoing.isAcceptableOrUnknown(data['is_outgoing']!, _isOutgoingMeta),
      );
    }
    if (data.containsKey('unread_eligible')) {
      context.handle(
        _unreadEligibleMeta,
        unreadEligible.isAcceptableOrUnknown(
          data['unread_eligible']!,
          _unreadEligibleMeta,
        ),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('wire_secs')) {
      context.handle(
        _wireSecsMeta,
        wireSecs.isAcceptableOrUnknown(data['wire_secs']!, _wireSecsMeta),
      );
    }
    if (data.containsKey('sender_name')) {
      context.handle(
        _senderNameMeta,
        senderName.isAcceptableOrUnknown(data['sender_name']!, _senderNameMeta),
      );
    }
    if (data.containsKey('text_key')) {
      context.handle(
        _textKeyMeta,
        textKey.isAcceptableOrUnknown(data['text_key']!, _textKeyMeta),
      );
    }
    if (data.containsKey('msg_kind')) {
      context.handle(
        _msgKindMeta,
        msgKind.isAcceptableOrUnknown(data['msg_kind']!, _msgKindMeta),
      );
    }
    if (data.containsKey('photo_key')) {
      context.handle(
        _photoKeyMeta,
        photoKey.isAcceptableOrUnknown(data['photo_key']!, _photoKeyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {nodeScope, channelIdKey, messageId},
  ];
  @override
  ChannelMessageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChannelMessageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nodeScope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_scope'],
      )!,
      channelIdKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}channel_id_key'],
      )!,
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      timestampMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timestamp_ms'],
      )!,
      receivedAtUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}received_at_us'],
      )!,
      packetHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}packet_hash'],
      ),
      isOutgoing: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_outgoing'],
      )!,
      unreadEligible: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}unread_eligible'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      wireSecs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wire_secs'],
      ),
      senderName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_name'],
      ),
      textKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_key'],
      ),
      msgKind: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}msg_kind'],
      )!,
      photoKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_key'],
      ),
    );
  }

  @override
  $ChannelMessageRowsTable createAlias(String alias) {
    return $ChannelMessageRowsTable(attachedDatabase, alias);
  }
}

class ChannelMessageRow extends DataClass
    implements Insertable<ChannelMessageRow> {
  final int id;

  /// Scope: the connected node's pubkey prefix (one phone, many radios).
  final String nodeScope;

  /// Channel identity (Channel.idKey == pskHex) — never a slot index.
  final String channelIdKey;
  final String messageId;

  /// When the SENDER says it sent this. Display only, and not trustworthy:
  /// mesh clocks drift, reset on a flat battery, and the firmware refuses to
  /// wind one backwards. Ingest also rewrites this when it looks implausible.
  /// Chats show messages in this order (idx_channel_shown_order); unread,
  /// the read mark and deduplication never use it.
  final int timestampMs;

  /// When THIS app first saw the message, in microseconds. The radio hands
  /// its offline queue over strictly in receive order, so this is a fact we
  /// know even when the sender's clock is nonsense — which makes it the only
  /// sound basis for ordering a conversation (v6).
  ///
  /// Written once, at first insert, and preserved by every later upsert: a
  /// status change must not move a message in the chat.
  final int receivedAtUs;

  /// Firmware packet hash when known — repeat/echo dedup is a SQL lookup,
  /// not an in-memory scan (v3).
  final String? packetHash;

  /// Promoted so ordering/unread queries never parse JSON (v3).
  final bool isOutgoing;

  /// Decided ONCE at ingest: true only for messages that should count
  /// toward unread (not outgoing, not authored by this node) (v3).
  final bool unreadEligible;

  /// Remaining message fields as JSON. Keys live in real columns; promoting
  /// more fields to columns later is an additive migration.
  final String payload;

  /// The time the message went on the air, in seconds.
  final int? wireSecs;
  final String? senderName;

  /// A stable hash of the text as sent; null until written or backfilled,
  /// '' for a row that can't be read.
  final String? textKey;

  /// 0 text, 1 SOS, 2 photo.
  final int msgKind;

  /// A photo's sender and number, the same on every companion.
  final String? photoKey;
  const ChannelMessageRow({
    required this.id,
    required this.nodeScope,
    required this.channelIdKey,
    required this.messageId,
    required this.timestampMs,
    required this.receivedAtUs,
    this.packetHash,
    required this.isOutgoing,
    required this.unreadEligible,
    required this.payload,
    this.wireSecs,
    this.senderName,
    this.textKey,
    required this.msgKind,
    this.photoKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['node_scope'] = Variable<String>(nodeScope);
    map['channel_id_key'] = Variable<String>(channelIdKey);
    map['message_id'] = Variable<String>(messageId);
    map['timestamp_ms'] = Variable<int>(timestampMs);
    map['received_at_us'] = Variable<int>(receivedAtUs);
    if (!nullToAbsent || packetHash != null) {
      map['packet_hash'] = Variable<String>(packetHash);
    }
    map['is_outgoing'] = Variable<bool>(isOutgoing);
    map['unread_eligible'] = Variable<bool>(unreadEligible);
    map['payload'] = Variable<String>(payload);
    if (!nullToAbsent || wireSecs != null) {
      map['wire_secs'] = Variable<int>(wireSecs);
    }
    if (!nullToAbsent || senderName != null) {
      map['sender_name'] = Variable<String>(senderName);
    }
    if (!nullToAbsent || textKey != null) {
      map['text_key'] = Variable<String>(textKey);
    }
    map['msg_kind'] = Variable<int>(msgKind);
    if (!nullToAbsent || photoKey != null) {
      map['photo_key'] = Variable<String>(photoKey);
    }
    return map;
  }

  ChannelMessageRowsCompanion toCompanion(bool nullToAbsent) {
    return ChannelMessageRowsCompanion(
      id: Value(id),
      nodeScope: Value(nodeScope),
      channelIdKey: Value(channelIdKey),
      messageId: Value(messageId),
      timestampMs: Value(timestampMs),
      receivedAtUs: Value(receivedAtUs),
      packetHash: packetHash == null && nullToAbsent
          ? const Value.absent()
          : Value(packetHash),
      isOutgoing: Value(isOutgoing),
      unreadEligible: Value(unreadEligible),
      payload: Value(payload),
      wireSecs: wireSecs == null && nullToAbsent
          ? const Value.absent()
          : Value(wireSecs),
      senderName: senderName == null && nullToAbsent
          ? const Value.absent()
          : Value(senderName),
      textKey: textKey == null && nullToAbsent
          ? const Value.absent()
          : Value(textKey),
      msgKind: Value(msgKind),
      photoKey: photoKey == null && nullToAbsent
          ? const Value.absent()
          : Value(photoKey),
    );
  }

  factory ChannelMessageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChannelMessageRow(
      id: serializer.fromJson<int>(json['id']),
      nodeScope: serializer.fromJson<String>(json['nodeScope']),
      channelIdKey: serializer.fromJson<String>(json['channelIdKey']),
      messageId: serializer.fromJson<String>(json['messageId']),
      timestampMs: serializer.fromJson<int>(json['timestampMs']),
      receivedAtUs: serializer.fromJson<int>(json['receivedAtUs']),
      packetHash: serializer.fromJson<String?>(json['packetHash']),
      isOutgoing: serializer.fromJson<bool>(json['isOutgoing']),
      unreadEligible: serializer.fromJson<bool>(json['unreadEligible']),
      payload: serializer.fromJson<String>(json['payload']),
      wireSecs: serializer.fromJson<int?>(json['wireSecs']),
      senderName: serializer.fromJson<String?>(json['senderName']),
      textKey: serializer.fromJson<String?>(json['textKey']),
      msgKind: serializer.fromJson<int>(json['msgKind']),
      photoKey: serializer.fromJson<String?>(json['photoKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nodeScope': serializer.toJson<String>(nodeScope),
      'channelIdKey': serializer.toJson<String>(channelIdKey),
      'messageId': serializer.toJson<String>(messageId),
      'timestampMs': serializer.toJson<int>(timestampMs),
      'receivedAtUs': serializer.toJson<int>(receivedAtUs),
      'packetHash': serializer.toJson<String?>(packetHash),
      'isOutgoing': serializer.toJson<bool>(isOutgoing),
      'unreadEligible': serializer.toJson<bool>(unreadEligible),
      'payload': serializer.toJson<String>(payload),
      'wireSecs': serializer.toJson<int?>(wireSecs),
      'senderName': serializer.toJson<String?>(senderName),
      'textKey': serializer.toJson<String?>(textKey),
      'msgKind': serializer.toJson<int>(msgKind),
      'photoKey': serializer.toJson<String?>(photoKey),
    };
  }

  ChannelMessageRow copyWith({
    int? id,
    String? nodeScope,
    String? channelIdKey,
    String? messageId,
    int? timestampMs,
    int? receivedAtUs,
    Value<String?> packetHash = const Value.absent(),
    bool? isOutgoing,
    bool? unreadEligible,
    String? payload,
    Value<int?> wireSecs = const Value.absent(),
    Value<String?> senderName = const Value.absent(),
    Value<String?> textKey = const Value.absent(),
    int? msgKind,
    Value<String?> photoKey = const Value.absent(),
  }) => ChannelMessageRow(
    id: id ?? this.id,
    nodeScope: nodeScope ?? this.nodeScope,
    channelIdKey: channelIdKey ?? this.channelIdKey,
    messageId: messageId ?? this.messageId,
    timestampMs: timestampMs ?? this.timestampMs,
    receivedAtUs: receivedAtUs ?? this.receivedAtUs,
    packetHash: packetHash.present ? packetHash.value : this.packetHash,
    isOutgoing: isOutgoing ?? this.isOutgoing,
    unreadEligible: unreadEligible ?? this.unreadEligible,
    payload: payload ?? this.payload,
    wireSecs: wireSecs.present ? wireSecs.value : this.wireSecs,
    senderName: senderName.present ? senderName.value : this.senderName,
    textKey: textKey.present ? textKey.value : this.textKey,
    msgKind: msgKind ?? this.msgKind,
    photoKey: photoKey.present ? photoKey.value : this.photoKey,
  );
  ChannelMessageRow copyWithCompanion(ChannelMessageRowsCompanion data) {
    return ChannelMessageRow(
      id: data.id.present ? data.id.value : this.id,
      nodeScope: data.nodeScope.present ? data.nodeScope.value : this.nodeScope,
      channelIdKey: data.channelIdKey.present
          ? data.channelIdKey.value
          : this.channelIdKey,
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      timestampMs: data.timestampMs.present
          ? data.timestampMs.value
          : this.timestampMs,
      receivedAtUs: data.receivedAtUs.present
          ? data.receivedAtUs.value
          : this.receivedAtUs,
      packetHash: data.packetHash.present
          ? data.packetHash.value
          : this.packetHash,
      isOutgoing: data.isOutgoing.present
          ? data.isOutgoing.value
          : this.isOutgoing,
      unreadEligible: data.unreadEligible.present
          ? data.unreadEligible.value
          : this.unreadEligible,
      payload: data.payload.present ? data.payload.value : this.payload,
      wireSecs: data.wireSecs.present ? data.wireSecs.value : this.wireSecs,
      senderName: data.senderName.present
          ? data.senderName.value
          : this.senderName,
      textKey: data.textKey.present ? data.textKey.value : this.textKey,
      msgKind: data.msgKind.present ? data.msgKind.value : this.msgKind,
      photoKey: data.photoKey.present ? data.photoKey.value : this.photoKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChannelMessageRow(')
          ..write('id: $id, ')
          ..write('nodeScope: $nodeScope, ')
          ..write('channelIdKey: $channelIdKey, ')
          ..write('messageId: $messageId, ')
          ..write('timestampMs: $timestampMs, ')
          ..write('receivedAtUs: $receivedAtUs, ')
          ..write('packetHash: $packetHash, ')
          ..write('isOutgoing: $isOutgoing, ')
          ..write('unreadEligible: $unreadEligible, ')
          ..write('payload: $payload, ')
          ..write('wireSecs: $wireSecs, ')
          ..write('senderName: $senderName, ')
          ..write('textKey: $textKey, ')
          ..write('msgKind: $msgKind, ')
          ..write('photoKey: $photoKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nodeScope,
    channelIdKey,
    messageId,
    timestampMs,
    receivedAtUs,
    packetHash,
    isOutgoing,
    unreadEligible,
    payload,
    wireSecs,
    senderName,
    textKey,
    msgKind,
    photoKey,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChannelMessageRow &&
          other.id == this.id &&
          other.nodeScope == this.nodeScope &&
          other.channelIdKey == this.channelIdKey &&
          other.messageId == this.messageId &&
          other.timestampMs == this.timestampMs &&
          other.receivedAtUs == this.receivedAtUs &&
          other.packetHash == this.packetHash &&
          other.isOutgoing == this.isOutgoing &&
          other.unreadEligible == this.unreadEligible &&
          other.payload == this.payload &&
          other.wireSecs == this.wireSecs &&
          other.senderName == this.senderName &&
          other.textKey == this.textKey &&
          other.msgKind == this.msgKind &&
          other.photoKey == this.photoKey);
}

class ChannelMessageRowsCompanion extends UpdateCompanion<ChannelMessageRow> {
  final Value<int> id;
  final Value<String> nodeScope;
  final Value<String> channelIdKey;
  final Value<String> messageId;
  final Value<int> timestampMs;
  final Value<int> receivedAtUs;
  final Value<String?> packetHash;
  final Value<bool> isOutgoing;
  final Value<bool> unreadEligible;
  final Value<String> payload;
  final Value<int?> wireSecs;
  final Value<String?> senderName;
  final Value<String?> textKey;
  final Value<int> msgKind;
  final Value<String?> photoKey;
  const ChannelMessageRowsCompanion({
    this.id = const Value.absent(),
    this.nodeScope = const Value.absent(),
    this.channelIdKey = const Value.absent(),
    this.messageId = const Value.absent(),
    this.timestampMs = const Value.absent(),
    this.receivedAtUs = const Value.absent(),
    this.packetHash = const Value.absent(),
    this.isOutgoing = const Value.absent(),
    this.unreadEligible = const Value.absent(),
    this.payload = const Value.absent(),
    this.wireSecs = const Value.absent(),
    this.senderName = const Value.absent(),
    this.textKey = const Value.absent(),
    this.msgKind = const Value.absent(),
    this.photoKey = const Value.absent(),
  });
  ChannelMessageRowsCompanion.insert({
    this.id = const Value.absent(),
    required String nodeScope,
    required String channelIdKey,
    required String messageId,
    required int timestampMs,
    this.receivedAtUs = const Value.absent(),
    this.packetHash = const Value.absent(),
    this.isOutgoing = const Value.absent(),
    this.unreadEligible = const Value.absent(),
    required String payload,
    this.wireSecs = const Value.absent(),
    this.senderName = const Value.absent(),
    this.textKey = const Value.absent(),
    this.msgKind = const Value.absent(),
    this.photoKey = const Value.absent(),
  }) : nodeScope = Value(nodeScope),
       channelIdKey = Value(channelIdKey),
       messageId = Value(messageId),
       timestampMs = Value(timestampMs),
       payload = Value(payload);
  static Insertable<ChannelMessageRow> custom({
    Expression<int>? id,
    Expression<String>? nodeScope,
    Expression<String>? channelIdKey,
    Expression<String>? messageId,
    Expression<int>? timestampMs,
    Expression<int>? receivedAtUs,
    Expression<String>? packetHash,
    Expression<bool>? isOutgoing,
    Expression<bool>? unreadEligible,
    Expression<String>? payload,
    Expression<int>? wireSecs,
    Expression<String>? senderName,
    Expression<String>? textKey,
    Expression<int>? msgKind,
    Expression<String>? photoKey,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nodeScope != null) 'node_scope': nodeScope,
      if (channelIdKey != null) 'channel_id_key': channelIdKey,
      if (messageId != null) 'message_id': messageId,
      if (timestampMs != null) 'timestamp_ms': timestampMs,
      if (receivedAtUs != null) 'received_at_us': receivedAtUs,
      if (packetHash != null) 'packet_hash': packetHash,
      if (isOutgoing != null) 'is_outgoing': isOutgoing,
      if (unreadEligible != null) 'unread_eligible': unreadEligible,
      if (payload != null) 'payload': payload,
      if (wireSecs != null) 'wire_secs': wireSecs,
      if (senderName != null) 'sender_name': senderName,
      if (textKey != null) 'text_key': textKey,
      if (msgKind != null) 'msg_kind': msgKind,
      if (photoKey != null) 'photo_key': photoKey,
    });
  }

  ChannelMessageRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? nodeScope,
    Value<String>? channelIdKey,
    Value<String>? messageId,
    Value<int>? timestampMs,
    Value<int>? receivedAtUs,
    Value<String?>? packetHash,
    Value<bool>? isOutgoing,
    Value<bool>? unreadEligible,
    Value<String>? payload,
    Value<int?>? wireSecs,
    Value<String?>? senderName,
    Value<String?>? textKey,
    Value<int>? msgKind,
    Value<String?>? photoKey,
  }) {
    return ChannelMessageRowsCompanion(
      id: id ?? this.id,
      nodeScope: nodeScope ?? this.nodeScope,
      channelIdKey: channelIdKey ?? this.channelIdKey,
      messageId: messageId ?? this.messageId,
      timestampMs: timestampMs ?? this.timestampMs,
      receivedAtUs: receivedAtUs ?? this.receivedAtUs,
      packetHash: packetHash ?? this.packetHash,
      isOutgoing: isOutgoing ?? this.isOutgoing,
      unreadEligible: unreadEligible ?? this.unreadEligible,
      payload: payload ?? this.payload,
      wireSecs: wireSecs ?? this.wireSecs,
      senderName: senderName ?? this.senderName,
      textKey: textKey ?? this.textKey,
      msgKind: msgKind ?? this.msgKind,
      photoKey: photoKey ?? this.photoKey,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nodeScope.present) {
      map['node_scope'] = Variable<String>(nodeScope.value);
    }
    if (channelIdKey.present) {
      map['channel_id_key'] = Variable<String>(channelIdKey.value);
    }
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (timestampMs.present) {
      map['timestamp_ms'] = Variable<int>(timestampMs.value);
    }
    if (receivedAtUs.present) {
      map['received_at_us'] = Variable<int>(receivedAtUs.value);
    }
    if (packetHash.present) {
      map['packet_hash'] = Variable<String>(packetHash.value);
    }
    if (isOutgoing.present) {
      map['is_outgoing'] = Variable<bool>(isOutgoing.value);
    }
    if (unreadEligible.present) {
      map['unread_eligible'] = Variable<bool>(unreadEligible.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (wireSecs.present) {
      map['wire_secs'] = Variable<int>(wireSecs.value);
    }
    if (senderName.present) {
      map['sender_name'] = Variable<String>(senderName.value);
    }
    if (textKey.present) {
      map['text_key'] = Variable<String>(textKey.value);
    }
    if (msgKind.present) {
      map['msg_kind'] = Variable<int>(msgKind.value);
    }
    if (photoKey.present) {
      map['photo_key'] = Variable<String>(photoKey.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChannelMessageRowsCompanion(')
          ..write('id: $id, ')
          ..write('nodeScope: $nodeScope, ')
          ..write('channelIdKey: $channelIdKey, ')
          ..write('messageId: $messageId, ')
          ..write('timestampMs: $timestampMs, ')
          ..write('receivedAtUs: $receivedAtUs, ')
          ..write('packetHash: $packetHash, ')
          ..write('isOutgoing: $isOutgoing, ')
          ..write('unreadEligible: $unreadEligible, ')
          ..write('payload: $payload, ')
          ..write('wireSecs: $wireSecs, ')
          ..write('senderName: $senderName, ')
          ..write('textKey: $textKey, ')
          ..write('msgKind: $msgKind, ')
          ..write('photoKey: $photoKey')
          ..write(')'))
        .toString();
  }
}

class $ContactMessageRowsTable extends ContactMessageRows
    with TableInfo<$ContactMessageRowsTable, ContactMessageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContactMessageRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nodeScopeMeta = const VerificationMeta(
    'nodeScope',
  );
  @override
  late final GeneratedColumn<String> nodeScope = GeneratedColumn<String>(
    'node_scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contactKeyMeta = const VerificationMeta(
    'contactKey',
  );
  @override
  late final GeneratedColumn<String> contactKey = GeneratedColumn<String>(
    'contact_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMsMeta = const VerificationMeta(
    'timestampMs',
  );
  @override
  late final GeneratedColumn<int> timestampMs = GeneratedColumn<int>(
    'timestamp_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAtUsMeta = const VerificationMeta(
    'receivedAtUs',
  );
  @override
  late final GeneratedColumn<int> receivedAtUs = GeneratedColumn<int>(
    'received_at_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isOutgoingMeta = const VerificationMeta(
    'isOutgoing',
  );
  @override
  late final GeneratedColumn<bool> isOutgoing = GeneratedColumn<bool>(
    'is_outgoing',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_outgoing" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _unreadEligibleMeta = const VerificationMeta(
    'unreadEligible',
  );
  @override
  late final GeneratedColumn<bool> unreadEligible = GeneratedColumn<bool>(
    'unread_eligible',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("unread_eligible" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nodeScope,
    contactKey,
    messageId,
    timestampMs,
    receivedAtUs,
    isOutgoing,
    unreadEligible,
    payload,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contact_message_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContactMessageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('node_scope')) {
      context.handle(
        _nodeScopeMeta,
        nodeScope.isAcceptableOrUnknown(data['node_scope']!, _nodeScopeMeta),
      );
    } else if (isInserting) {
      context.missing(_nodeScopeMeta);
    }
    if (data.containsKey('contact_key')) {
      context.handle(
        _contactKeyMeta,
        contactKey.isAcceptableOrUnknown(data['contact_key']!, _contactKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_contactKeyMeta);
    }
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('timestamp_ms')) {
      context.handle(
        _timestampMsMeta,
        timestampMs.isAcceptableOrUnknown(
          data['timestamp_ms']!,
          _timestampMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timestampMsMeta);
    }
    if (data.containsKey('received_at_us')) {
      context.handle(
        _receivedAtUsMeta,
        receivedAtUs.isAcceptableOrUnknown(
          data['received_at_us']!,
          _receivedAtUsMeta,
        ),
      );
    }
    if (data.containsKey('is_outgoing')) {
      context.handle(
        _isOutgoingMeta,
        isOutgoing.isAcceptableOrUnknown(data['is_outgoing']!, _isOutgoingMeta),
      );
    }
    if (data.containsKey('unread_eligible')) {
      context.handle(
        _unreadEligibleMeta,
        unreadEligible.isAcceptableOrUnknown(
          data['unread_eligible']!,
          _unreadEligibleMeta,
        ),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {nodeScope, contactKey, messageId},
  ];
  @override
  ContactMessageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContactMessageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nodeScope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_scope'],
      )!,
      contactKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contact_key'],
      )!,
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      timestampMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timestamp_ms'],
      )!,
      receivedAtUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}received_at_us'],
      )!,
      isOutgoing: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_outgoing'],
      )!,
      unreadEligible: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}unread_eligible'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $ContactMessageRowsTable createAlias(String alias) {
    return $ContactMessageRowsTable(attachedDatabase, alias);
  }
}

class ContactMessageRow extends DataClass
    implements Insertable<ContactMessageRow> {
  final int id;

  /// Scope: the connected node's pubkey prefix (one phone, many radios).
  final String nodeScope;

  /// The other party's full pubkey hex — contacts' stable identity.
  final String contactKey;
  final String messageId;

  /// The sender's claimed send time — display only. See the note on
  /// ChannelMessageRows.timestampMs.
  final int timestampMs;

  /// When THIS app first saw the message, in microseconds (v6). DMs drain
  /// from the same receive-ordered offline queue as channel messages, so they
  /// have the same problem and the same fix.
  final int receivedAtUs;

  /// Promoted so unread/ordering queries never parse JSON (v4).
  final bool isOutgoing;

  /// Decided ONCE at ingest: counts toward unread only when not outgoing,
  /// not CLI traffic, and the contact tracks unread (v4).
  final bool unreadEligible;

  /// Remaining message fields as JSON; keys live in real columns.
  final String payload;
  const ContactMessageRow({
    required this.id,
    required this.nodeScope,
    required this.contactKey,
    required this.messageId,
    required this.timestampMs,
    required this.receivedAtUs,
    required this.isOutgoing,
    required this.unreadEligible,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['node_scope'] = Variable<String>(nodeScope);
    map['contact_key'] = Variable<String>(contactKey);
    map['message_id'] = Variable<String>(messageId);
    map['timestamp_ms'] = Variable<int>(timestampMs);
    map['received_at_us'] = Variable<int>(receivedAtUs);
    map['is_outgoing'] = Variable<bool>(isOutgoing);
    map['unread_eligible'] = Variable<bool>(unreadEligible);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  ContactMessageRowsCompanion toCompanion(bool nullToAbsent) {
    return ContactMessageRowsCompanion(
      id: Value(id),
      nodeScope: Value(nodeScope),
      contactKey: Value(contactKey),
      messageId: Value(messageId),
      timestampMs: Value(timestampMs),
      receivedAtUs: Value(receivedAtUs),
      isOutgoing: Value(isOutgoing),
      unreadEligible: Value(unreadEligible),
      payload: Value(payload),
    );
  }

  factory ContactMessageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContactMessageRow(
      id: serializer.fromJson<int>(json['id']),
      nodeScope: serializer.fromJson<String>(json['nodeScope']),
      contactKey: serializer.fromJson<String>(json['contactKey']),
      messageId: serializer.fromJson<String>(json['messageId']),
      timestampMs: serializer.fromJson<int>(json['timestampMs']),
      receivedAtUs: serializer.fromJson<int>(json['receivedAtUs']),
      isOutgoing: serializer.fromJson<bool>(json['isOutgoing']),
      unreadEligible: serializer.fromJson<bool>(json['unreadEligible']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nodeScope': serializer.toJson<String>(nodeScope),
      'contactKey': serializer.toJson<String>(contactKey),
      'messageId': serializer.toJson<String>(messageId),
      'timestampMs': serializer.toJson<int>(timestampMs),
      'receivedAtUs': serializer.toJson<int>(receivedAtUs),
      'isOutgoing': serializer.toJson<bool>(isOutgoing),
      'unreadEligible': serializer.toJson<bool>(unreadEligible),
      'payload': serializer.toJson<String>(payload),
    };
  }

  ContactMessageRow copyWith({
    int? id,
    String? nodeScope,
    String? contactKey,
    String? messageId,
    int? timestampMs,
    int? receivedAtUs,
    bool? isOutgoing,
    bool? unreadEligible,
    String? payload,
  }) => ContactMessageRow(
    id: id ?? this.id,
    nodeScope: nodeScope ?? this.nodeScope,
    contactKey: contactKey ?? this.contactKey,
    messageId: messageId ?? this.messageId,
    timestampMs: timestampMs ?? this.timestampMs,
    receivedAtUs: receivedAtUs ?? this.receivedAtUs,
    isOutgoing: isOutgoing ?? this.isOutgoing,
    unreadEligible: unreadEligible ?? this.unreadEligible,
    payload: payload ?? this.payload,
  );
  ContactMessageRow copyWithCompanion(ContactMessageRowsCompanion data) {
    return ContactMessageRow(
      id: data.id.present ? data.id.value : this.id,
      nodeScope: data.nodeScope.present ? data.nodeScope.value : this.nodeScope,
      contactKey: data.contactKey.present
          ? data.contactKey.value
          : this.contactKey,
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      timestampMs: data.timestampMs.present
          ? data.timestampMs.value
          : this.timestampMs,
      receivedAtUs: data.receivedAtUs.present
          ? data.receivedAtUs.value
          : this.receivedAtUs,
      isOutgoing: data.isOutgoing.present
          ? data.isOutgoing.value
          : this.isOutgoing,
      unreadEligible: data.unreadEligible.present
          ? data.unreadEligible.value
          : this.unreadEligible,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContactMessageRow(')
          ..write('id: $id, ')
          ..write('nodeScope: $nodeScope, ')
          ..write('contactKey: $contactKey, ')
          ..write('messageId: $messageId, ')
          ..write('timestampMs: $timestampMs, ')
          ..write('receivedAtUs: $receivedAtUs, ')
          ..write('isOutgoing: $isOutgoing, ')
          ..write('unreadEligible: $unreadEligible, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nodeScope,
    contactKey,
    messageId,
    timestampMs,
    receivedAtUs,
    isOutgoing,
    unreadEligible,
    payload,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContactMessageRow &&
          other.id == this.id &&
          other.nodeScope == this.nodeScope &&
          other.contactKey == this.contactKey &&
          other.messageId == this.messageId &&
          other.timestampMs == this.timestampMs &&
          other.receivedAtUs == this.receivedAtUs &&
          other.isOutgoing == this.isOutgoing &&
          other.unreadEligible == this.unreadEligible &&
          other.payload == this.payload);
}

class ContactMessageRowsCompanion extends UpdateCompanion<ContactMessageRow> {
  final Value<int> id;
  final Value<String> nodeScope;
  final Value<String> contactKey;
  final Value<String> messageId;
  final Value<int> timestampMs;
  final Value<int> receivedAtUs;
  final Value<bool> isOutgoing;
  final Value<bool> unreadEligible;
  final Value<String> payload;
  const ContactMessageRowsCompanion({
    this.id = const Value.absent(),
    this.nodeScope = const Value.absent(),
    this.contactKey = const Value.absent(),
    this.messageId = const Value.absent(),
    this.timestampMs = const Value.absent(),
    this.receivedAtUs = const Value.absent(),
    this.isOutgoing = const Value.absent(),
    this.unreadEligible = const Value.absent(),
    this.payload = const Value.absent(),
  });
  ContactMessageRowsCompanion.insert({
    this.id = const Value.absent(),
    required String nodeScope,
    required String contactKey,
    required String messageId,
    required int timestampMs,
    this.receivedAtUs = const Value.absent(),
    this.isOutgoing = const Value.absent(),
    this.unreadEligible = const Value.absent(),
    required String payload,
  }) : nodeScope = Value(nodeScope),
       contactKey = Value(contactKey),
       messageId = Value(messageId),
       timestampMs = Value(timestampMs),
       payload = Value(payload);
  static Insertable<ContactMessageRow> custom({
    Expression<int>? id,
    Expression<String>? nodeScope,
    Expression<String>? contactKey,
    Expression<String>? messageId,
    Expression<int>? timestampMs,
    Expression<int>? receivedAtUs,
    Expression<bool>? isOutgoing,
    Expression<bool>? unreadEligible,
    Expression<String>? payload,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nodeScope != null) 'node_scope': nodeScope,
      if (contactKey != null) 'contact_key': contactKey,
      if (messageId != null) 'message_id': messageId,
      if (timestampMs != null) 'timestamp_ms': timestampMs,
      if (receivedAtUs != null) 'received_at_us': receivedAtUs,
      if (isOutgoing != null) 'is_outgoing': isOutgoing,
      if (unreadEligible != null) 'unread_eligible': unreadEligible,
      if (payload != null) 'payload': payload,
    });
  }

  ContactMessageRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? nodeScope,
    Value<String>? contactKey,
    Value<String>? messageId,
    Value<int>? timestampMs,
    Value<int>? receivedAtUs,
    Value<bool>? isOutgoing,
    Value<bool>? unreadEligible,
    Value<String>? payload,
  }) {
    return ContactMessageRowsCompanion(
      id: id ?? this.id,
      nodeScope: nodeScope ?? this.nodeScope,
      contactKey: contactKey ?? this.contactKey,
      messageId: messageId ?? this.messageId,
      timestampMs: timestampMs ?? this.timestampMs,
      receivedAtUs: receivedAtUs ?? this.receivedAtUs,
      isOutgoing: isOutgoing ?? this.isOutgoing,
      unreadEligible: unreadEligible ?? this.unreadEligible,
      payload: payload ?? this.payload,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nodeScope.present) {
      map['node_scope'] = Variable<String>(nodeScope.value);
    }
    if (contactKey.present) {
      map['contact_key'] = Variable<String>(contactKey.value);
    }
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (timestampMs.present) {
      map['timestamp_ms'] = Variable<int>(timestampMs.value);
    }
    if (receivedAtUs.present) {
      map['received_at_us'] = Variable<int>(receivedAtUs.value);
    }
    if (isOutgoing.present) {
      map['is_outgoing'] = Variable<bool>(isOutgoing.value);
    }
    if (unreadEligible.present) {
      map['unread_eligible'] = Variable<bool>(unreadEligible.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContactMessageRowsCompanion(')
          ..write('id: $id, ')
          ..write('nodeScope: $nodeScope, ')
          ..write('contactKey: $contactKey, ')
          ..write('messageId: $messageId, ')
          ..write('timestampMs: $timestampMs, ')
          ..write('receivedAtUs: $receivedAtUs, ')
          ..write('isOutgoing: $isOutgoing, ')
          ..write('unreadEligible: $unreadEligible, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }
}

class $ChannelReadMarksTable extends ChannelReadMarks
    with TableInfo<$ChannelReadMarksTable, ChannelReadMark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChannelReadMarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nodeScopeMeta = const VerificationMeta(
    'nodeScope',
  );
  @override
  late final GeneratedColumn<String> nodeScope = GeneratedColumn<String>(
    'node_scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idKeyMeta = const VerificationMeta('idKey');
  @override
  late final GeneratedColumn<String> idKey = GeneratedColumn<String>(
    'id_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastReadMsMeta = const VerificationMeta(
    'lastReadMs',
  );
  @override
  late final GeneratedColumn<int> lastReadMs = GeneratedColumn<int>(
    'last_read_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastReadSeqMeta = const VerificationMeta(
    'lastReadSeq',
  );
  @override
  late final GeneratedColumn<int> lastReadSeq = GeneratedColumn<int>(
    'last_read_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    nodeScope,
    idKey,
    lastReadMs,
    lastReadSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'channel_read_marks';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChannelReadMark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('node_scope')) {
      context.handle(
        _nodeScopeMeta,
        nodeScope.isAcceptableOrUnknown(data['node_scope']!, _nodeScopeMeta),
      );
    } else if (isInserting) {
      context.missing(_nodeScopeMeta);
    }
    if (data.containsKey('id_key')) {
      context.handle(
        _idKeyMeta,
        idKey.isAcceptableOrUnknown(data['id_key']!, _idKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_idKeyMeta);
    }
    if (data.containsKey('last_read_ms')) {
      context.handle(
        _lastReadMsMeta,
        lastReadMs.isAcceptableOrUnknown(
          data['last_read_ms']!,
          _lastReadMsMeta,
        ),
      );
    }
    if (data.containsKey('last_read_seq')) {
      context.handle(
        _lastReadSeqMeta,
        lastReadSeq.isAcceptableOrUnknown(
          data['last_read_seq']!,
          _lastReadSeqMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {nodeScope, idKey};
  @override
  ChannelReadMark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChannelReadMark(
      nodeScope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_scope'],
      )!,
      idKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_key'],
      )!,
      lastReadMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_read_ms'],
      )!,
      lastReadSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_read_seq'],
      )!,
    );
  }

  @override
  $ChannelReadMarksTable createAlias(String alias) {
    return $ChannelReadMarksTable(attachedDatabase, alias);
  }
}

class ChannelReadMark extends DataClass implements Insertable<ChannelReadMark> {
  final String nodeScope;
  final String idKey;
  final int lastReadMs;

  /// The watermark in the same units the rows are ordered by (v6). Unread is
  /// a comparison, so it has to move to arrival time along with the messages
  /// or every badge goes wrong the moment ordering changes.
  final int lastReadSeq;
  const ChannelReadMark({
    required this.nodeScope,
    required this.idKey,
    required this.lastReadMs,
    required this.lastReadSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['node_scope'] = Variable<String>(nodeScope);
    map['id_key'] = Variable<String>(idKey);
    map['last_read_ms'] = Variable<int>(lastReadMs);
    map['last_read_seq'] = Variable<int>(lastReadSeq);
    return map;
  }

  ChannelReadMarksCompanion toCompanion(bool nullToAbsent) {
    return ChannelReadMarksCompanion(
      nodeScope: Value(nodeScope),
      idKey: Value(idKey),
      lastReadMs: Value(lastReadMs),
      lastReadSeq: Value(lastReadSeq),
    );
  }

  factory ChannelReadMark.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChannelReadMark(
      nodeScope: serializer.fromJson<String>(json['nodeScope']),
      idKey: serializer.fromJson<String>(json['idKey']),
      lastReadMs: serializer.fromJson<int>(json['lastReadMs']),
      lastReadSeq: serializer.fromJson<int>(json['lastReadSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'nodeScope': serializer.toJson<String>(nodeScope),
      'idKey': serializer.toJson<String>(idKey),
      'lastReadMs': serializer.toJson<int>(lastReadMs),
      'lastReadSeq': serializer.toJson<int>(lastReadSeq),
    };
  }

  ChannelReadMark copyWith({
    String? nodeScope,
    String? idKey,
    int? lastReadMs,
    int? lastReadSeq,
  }) => ChannelReadMark(
    nodeScope: nodeScope ?? this.nodeScope,
    idKey: idKey ?? this.idKey,
    lastReadMs: lastReadMs ?? this.lastReadMs,
    lastReadSeq: lastReadSeq ?? this.lastReadSeq,
  );
  ChannelReadMark copyWithCompanion(ChannelReadMarksCompanion data) {
    return ChannelReadMark(
      nodeScope: data.nodeScope.present ? data.nodeScope.value : this.nodeScope,
      idKey: data.idKey.present ? data.idKey.value : this.idKey,
      lastReadMs: data.lastReadMs.present
          ? data.lastReadMs.value
          : this.lastReadMs,
      lastReadSeq: data.lastReadSeq.present
          ? data.lastReadSeq.value
          : this.lastReadSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChannelReadMark(')
          ..write('nodeScope: $nodeScope, ')
          ..write('idKey: $idKey, ')
          ..write('lastReadMs: $lastReadMs, ')
          ..write('lastReadSeq: $lastReadSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(nodeScope, idKey, lastReadMs, lastReadSeq);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChannelReadMark &&
          other.nodeScope == this.nodeScope &&
          other.idKey == this.idKey &&
          other.lastReadMs == this.lastReadMs &&
          other.lastReadSeq == this.lastReadSeq);
}

class ChannelReadMarksCompanion extends UpdateCompanion<ChannelReadMark> {
  final Value<String> nodeScope;
  final Value<String> idKey;
  final Value<int> lastReadMs;
  final Value<int> lastReadSeq;
  final Value<int> rowid;
  const ChannelReadMarksCompanion({
    this.nodeScope = const Value.absent(),
    this.idKey = const Value.absent(),
    this.lastReadMs = const Value.absent(),
    this.lastReadSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChannelReadMarksCompanion.insert({
    required String nodeScope,
    required String idKey,
    this.lastReadMs = const Value.absent(),
    this.lastReadSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nodeScope = Value(nodeScope),
       idKey = Value(idKey);
  static Insertable<ChannelReadMark> custom({
    Expression<String>? nodeScope,
    Expression<String>? idKey,
    Expression<int>? lastReadMs,
    Expression<int>? lastReadSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (nodeScope != null) 'node_scope': nodeScope,
      if (idKey != null) 'id_key': idKey,
      if (lastReadMs != null) 'last_read_ms': lastReadMs,
      if (lastReadSeq != null) 'last_read_seq': lastReadSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChannelReadMarksCompanion copyWith({
    Value<String>? nodeScope,
    Value<String>? idKey,
    Value<int>? lastReadMs,
    Value<int>? lastReadSeq,
    Value<int>? rowid,
  }) {
    return ChannelReadMarksCompanion(
      nodeScope: nodeScope ?? this.nodeScope,
      idKey: idKey ?? this.idKey,
      lastReadMs: lastReadMs ?? this.lastReadMs,
      lastReadSeq: lastReadSeq ?? this.lastReadSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (nodeScope.present) {
      map['node_scope'] = Variable<String>(nodeScope.value);
    }
    if (idKey.present) {
      map['id_key'] = Variable<String>(idKey.value);
    }
    if (lastReadMs.present) {
      map['last_read_ms'] = Variable<int>(lastReadMs.value);
    }
    if (lastReadSeq.present) {
      map['last_read_seq'] = Variable<int>(lastReadSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChannelReadMarksCompanion(')
          ..write('nodeScope: $nodeScope, ')
          ..write('idKey: $idKey, ')
          ..write('lastReadMs: $lastReadMs, ')
          ..write('lastReadSeq: $lastReadSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ContactReadMarksTable extends ContactReadMarks
    with TableInfo<$ContactReadMarksTable, ContactReadMark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContactReadMarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nodeScopeMeta = const VerificationMeta(
    'nodeScope',
  );
  @override
  late final GeneratedColumn<String> nodeScope = GeneratedColumn<String>(
    'node_scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contactKeyMeta = const VerificationMeta(
    'contactKey',
  );
  @override
  late final GeneratedColumn<String> contactKey = GeneratedColumn<String>(
    'contact_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastReadMsMeta = const VerificationMeta(
    'lastReadMs',
  );
  @override
  late final GeneratedColumn<int> lastReadMs = GeneratedColumn<int>(
    'last_read_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastReadSeqMeta = const VerificationMeta(
    'lastReadSeq',
  );
  @override
  late final GeneratedColumn<int> lastReadSeq = GeneratedColumn<int>(
    'last_read_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    nodeScope,
    contactKey,
    lastReadMs,
    lastReadSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contact_read_marks';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContactReadMark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('node_scope')) {
      context.handle(
        _nodeScopeMeta,
        nodeScope.isAcceptableOrUnknown(data['node_scope']!, _nodeScopeMeta),
      );
    } else if (isInserting) {
      context.missing(_nodeScopeMeta);
    }
    if (data.containsKey('contact_key')) {
      context.handle(
        _contactKeyMeta,
        contactKey.isAcceptableOrUnknown(data['contact_key']!, _contactKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_contactKeyMeta);
    }
    if (data.containsKey('last_read_ms')) {
      context.handle(
        _lastReadMsMeta,
        lastReadMs.isAcceptableOrUnknown(
          data['last_read_ms']!,
          _lastReadMsMeta,
        ),
      );
    }
    if (data.containsKey('last_read_seq')) {
      context.handle(
        _lastReadSeqMeta,
        lastReadSeq.isAcceptableOrUnknown(
          data['last_read_seq']!,
          _lastReadSeqMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {nodeScope, contactKey};
  @override
  ContactReadMark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContactReadMark(
      nodeScope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_scope'],
      )!,
      contactKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contact_key'],
      )!,
      lastReadMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_read_ms'],
      )!,
      lastReadSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_read_seq'],
      )!,
    );
  }

  @override
  $ContactReadMarksTable createAlias(String alias) {
    return $ContactReadMarksTable(attachedDatabase, alias);
  }
}

class ContactReadMark extends DataClass implements Insertable<ContactReadMark> {
  final String nodeScope;
  final String contactKey;
  final int lastReadMs;

  /// Arrival-time watermark, mirroring ChannelReadMarks (v6).
  final int lastReadSeq;
  const ContactReadMark({
    required this.nodeScope,
    required this.contactKey,
    required this.lastReadMs,
    required this.lastReadSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['node_scope'] = Variable<String>(nodeScope);
    map['contact_key'] = Variable<String>(contactKey);
    map['last_read_ms'] = Variable<int>(lastReadMs);
    map['last_read_seq'] = Variable<int>(lastReadSeq);
    return map;
  }

  ContactReadMarksCompanion toCompanion(bool nullToAbsent) {
    return ContactReadMarksCompanion(
      nodeScope: Value(nodeScope),
      contactKey: Value(contactKey),
      lastReadMs: Value(lastReadMs),
      lastReadSeq: Value(lastReadSeq),
    );
  }

  factory ContactReadMark.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContactReadMark(
      nodeScope: serializer.fromJson<String>(json['nodeScope']),
      contactKey: serializer.fromJson<String>(json['contactKey']),
      lastReadMs: serializer.fromJson<int>(json['lastReadMs']),
      lastReadSeq: serializer.fromJson<int>(json['lastReadSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'nodeScope': serializer.toJson<String>(nodeScope),
      'contactKey': serializer.toJson<String>(contactKey),
      'lastReadMs': serializer.toJson<int>(lastReadMs),
      'lastReadSeq': serializer.toJson<int>(lastReadSeq),
    };
  }

  ContactReadMark copyWith({
    String? nodeScope,
    String? contactKey,
    int? lastReadMs,
    int? lastReadSeq,
  }) => ContactReadMark(
    nodeScope: nodeScope ?? this.nodeScope,
    contactKey: contactKey ?? this.contactKey,
    lastReadMs: lastReadMs ?? this.lastReadMs,
    lastReadSeq: lastReadSeq ?? this.lastReadSeq,
  );
  ContactReadMark copyWithCompanion(ContactReadMarksCompanion data) {
    return ContactReadMark(
      nodeScope: data.nodeScope.present ? data.nodeScope.value : this.nodeScope,
      contactKey: data.contactKey.present
          ? data.contactKey.value
          : this.contactKey,
      lastReadMs: data.lastReadMs.present
          ? data.lastReadMs.value
          : this.lastReadMs,
      lastReadSeq: data.lastReadSeq.present
          ? data.lastReadSeq.value
          : this.lastReadSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContactReadMark(')
          ..write('nodeScope: $nodeScope, ')
          ..write('contactKey: $contactKey, ')
          ..write('lastReadMs: $lastReadMs, ')
          ..write('lastReadSeq: $lastReadSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(nodeScope, contactKey, lastReadMs, lastReadSeq);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContactReadMark &&
          other.nodeScope == this.nodeScope &&
          other.contactKey == this.contactKey &&
          other.lastReadMs == this.lastReadMs &&
          other.lastReadSeq == this.lastReadSeq);
}

class ContactReadMarksCompanion extends UpdateCompanion<ContactReadMark> {
  final Value<String> nodeScope;
  final Value<String> contactKey;
  final Value<int> lastReadMs;
  final Value<int> lastReadSeq;
  final Value<int> rowid;
  const ContactReadMarksCompanion({
    this.nodeScope = const Value.absent(),
    this.contactKey = const Value.absent(),
    this.lastReadMs = const Value.absent(),
    this.lastReadSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContactReadMarksCompanion.insert({
    required String nodeScope,
    required String contactKey,
    this.lastReadMs = const Value.absent(),
    this.lastReadSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nodeScope = Value(nodeScope),
       contactKey = Value(contactKey);
  static Insertable<ContactReadMark> custom({
    Expression<String>? nodeScope,
    Expression<String>? contactKey,
    Expression<int>? lastReadMs,
    Expression<int>? lastReadSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (nodeScope != null) 'node_scope': nodeScope,
      if (contactKey != null) 'contact_key': contactKey,
      if (lastReadMs != null) 'last_read_ms': lastReadMs,
      if (lastReadSeq != null) 'last_read_seq': lastReadSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContactReadMarksCompanion copyWith({
    Value<String>? nodeScope,
    Value<String>? contactKey,
    Value<int>? lastReadMs,
    Value<int>? lastReadSeq,
    Value<int>? rowid,
  }) {
    return ContactReadMarksCompanion(
      nodeScope: nodeScope ?? this.nodeScope,
      contactKey: contactKey ?? this.contactKey,
      lastReadMs: lastReadMs ?? this.lastReadMs,
      lastReadSeq: lastReadSeq ?? this.lastReadSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (nodeScope.present) {
      map['node_scope'] = Variable<String>(nodeScope.value);
    }
    if (contactKey.present) {
      map['contact_key'] = Variable<String>(contactKey.value);
    }
    if (lastReadMs.present) {
      map['last_read_ms'] = Variable<int>(lastReadMs.value);
    }
    if (lastReadSeq.present) {
      map['last_read_seq'] = Variable<int>(lastReadSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContactReadMarksCompanion(')
          ..write('nodeScope: $nodeScope, ')
          ..write('contactKey: $contactKey, ')
          ..write('lastReadMs: $lastReadMs, ')
          ..write('lastReadSeq: $lastReadSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ContactRowsTable extends ContactRows
    with TableInfo<$ContactRowsTable, ContactRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContactRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nodeScopeMeta = const VerificationMeta(
    'nodeScope',
  );
  @override
  late final GeneratedColumn<String> nodeScope = GeneratedColumn<String>(
    'node_scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publicKeyHexMeta = const VerificationMeta(
    'publicKeyHex',
  );
  @override
  late final GeneratedColumn<String> publicKeyHex = GeneratedColumn<String>(
    'public_key_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [nodeScope, publicKeyHex, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contact_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContactRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('node_scope')) {
      context.handle(
        _nodeScopeMeta,
        nodeScope.isAcceptableOrUnknown(data['node_scope']!, _nodeScopeMeta),
      );
    } else if (isInserting) {
      context.missing(_nodeScopeMeta);
    }
    if (data.containsKey('public_key_hex')) {
      context.handle(
        _publicKeyHexMeta,
        publicKeyHex.isAcceptableOrUnknown(
          data['public_key_hex']!,
          _publicKeyHexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_publicKeyHexMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {nodeScope, publicKeyHex};
  @override
  ContactRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContactRow(
      nodeScope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_scope'],
      )!,
      publicKeyHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}public_key_hex'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $ContactRowsTable createAlias(String alias) {
    return $ContactRowsTable(attachedDatabase, alias);
  }
}

class ContactRow extends DataClass implements Insertable<ContactRow> {
  final String nodeScope;
  final String publicKeyHex;
  final String payload;
  const ContactRow({
    required this.nodeScope,
    required this.publicKeyHex,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['node_scope'] = Variable<String>(nodeScope);
    map['public_key_hex'] = Variable<String>(publicKeyHex);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  ContactRowsCompanion toCompanion(bool nullToAbsent) {
    return ContactRowsCompanion(
      nodeScope: Value(nodeScope),
      publicKeyHex: Value(publicKeyHex),
      payload: Value(payload),
    );
  }

  factory ContactRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContactRow(
      nodeScope: serializer.fromJson<String>(json['nodeScope']),
      publicKeyHex: serializer.fromJson<String>(json['publicKeyHex']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'nodeScope': serializer.toJson<String>(nodeScope),
      'publicKeyHex': serializer.toJson<String>(publicKeyHex),
      'payload': serializer.toJson<String>(payload),
    };
  }

  ContactRow copyWith({
    String? nodeScope,
    String? publicKeyHex,
    String? payload,
  }) => ContactRow(
    nodeScope: nodeScope ?? this.nodeScope,
    publicKeyHex: publicKeyHex ?? this.publicKeyHex,
    payload: payload ?? this.payload,
  );
  ContactRow copyWithCompanion(ContactRowsCompanion data) {
    return ContactRow(
      nodeScope: data.nodeScope.present ? data.nodeScope.value : this.nodeScope,
      publicKeyHex: data.publicKeyHex.present
          ? data.publicKeyHex.value
          : this.publicKeyHex,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContactRow(')
          ..write('nodeScope: $nodeScope, ')
          ..write('publicKeyHex: $publicKeyHex, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(nodeScope, publicKeyHex, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContactRow &&
          other.nodeScope == this.nodeScope &&
          other.publicKeyHex == this.publicKeyHex &&
          other.payload == this.payload);
}

class ContactRowsCompanion extends UpdateCompanion<ContactRow> {
  final Value<String> nodeScope;
  final Value<String> publicKeyHex;
  final Value<String> payload;
  final Value<int> rowid;
  const ContactRowsCompanion({
    this.nodeScope = const Value.absent(),
    this.publicKeyHex = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContactRowsCompanion.insert({
    required String nodeScope,
    required String publicKeyHex,
    required String payload,
    this.rowid = const Value.absent(),
  }) : nodeScope = Value(nodeScope),
       publicKeyHex = Value(publicKeyHex),
       payload = Value(payload);
  static Insertable<ContactRow> custom({
    Expression<String>? nodeScope,
    Expression<String>? publicKeyHex,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (nodeScope != null) 'node_scope': nodeScope,
      if (publicKeyHex != null) 'public_key_hex': publicKeyHex,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContactRowsCompanion copyWith({
    Value<String>? nodeScope,
    Value<String>? publicKeyHex,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return ContactRowsCompanion(
      nodeScope: nodeScope ?? this.nodeScope,
      publicKeyHex: publicKeyHex ?? this.publicKeyHex,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (nodeScope.present) {
      map['node_scope'] = Variable<String>(nodeScope.value);
    }
    if (publicKeyHex.present) {
      map['public_key_hex'] = Variable<String>(publicKeyHex.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContactRowsCompanion(')
          ..write('nodeScope: $nodeScope, ')
          ..write('publicKeyHex: $publicKeyHex, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DiscoveredContactRowsTable extends DiscoveredContactRows
    with TableInfo<$DiscoveredContactRowsTable, DiscoveredContactRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DiscoveredContactRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nodeScopeMeta = const VerificationMeta(
    'nodeScope',
  );
  @override
  late final GeneratedColumn<String> nodeScope = GeneratedColumn<String>(
    'node_scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publicKeyHexMeta = const VerificationMeta(
    'publicKeyHex',
  );
  @override
  late final GeneratedColumn<String> publicKeyHex = GeneratedColumn<String>(
    'public_key_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [nodeScope, publicKeyHex, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'discovered_contact_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<DiscoveredContactRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('node_scope')) {
      context.handle(
        _nodeScopeMeta,
        nodeScope.isAcceptableOrUnknown(data['node_scope']!, _nodeScopeMeta),
      );
    } else if (isInserting) {
      context.missing(_nodeScopeMeta);
    }
    if (data.containsKey('public_key_hex')) {
      context.handle(
        _publicKeyHexMeta,
        publicKeyHex.isAcceptableOrUnknown(
          data['public_key_hex']!,
          _publicKeyHexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_publicKeyHexMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {nodeScope, publicKeyHex};
  @override
  DiscoveredContactRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DiscoveredContactRow(
      nodeScope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_scope'],
      )!,
      publicKeyHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}public_key_hex'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $DiscoveredContactRowsTable createAlias(String alias) {
    return $DiscoveredContactRowsTable(attachedDatabase, alias);
  }
}

class DiscoveredContactRow extends DataClass
    implements Insertable<DiscoveredContactRow> {
  final String nodeScope;
  final String publicKeyHex;
  final String payload;
  const DiscoveredContactRow({
    required this.nodeScope,
    required this.publicKeyHex,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['node_scope'] = Variable<String>(nodeScope);
    map['public_key_hex'] = Variable<String>(publicKeyHex);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  DiscoveredContactRowsCompanion toCompanion(bool nullToAbsent) {
    return DiscoveredContactRowsCompanion(
      nodeScope: Value(nodeScope),
      publicKeyHex: Value(publicKeyHex),
      payload: Value(payload),
    );
  }

  factory DiscoveredContactRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DiscoveredContactRow(
      nodeScope: serializer.fromJson<String>(json['nodeScope']),
      publicKeyHex: serializer.fromJson<String>(json['publicKeyHex']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'nodeScope': serializer.toJson<String>(nodeScope),
      'publicKeyHex': serializer.toJson<String>(publicKeyHex),
      'payload': serializer.toJson<String>(payload),
    };
  }

  DiscoveredContactRow copyWith({
    String? nodeScope,
    String? publicKeyHex,
    String? payload,
  }) => DiscoveredContactRow(
    nodeScope: nodeScope ?? this.nodeScope,
    publicKeyHex: publicKeyHex ?? this.publicKeyHex,
    payload: payload ?? this.payload,
  );
  DiscoveredContactRow copyWithCompanion(DiscoveredContactRowsCompanion data) {
    return DiscoveredContactRow(
      nodeScope: data.nodeScope.present ? data.nodeScope.value : this.nodeScope,
      publicKeyHex: data.publicKeyHex.present
          ? data.publicKeyHex.value
          : this.publicKeyHex,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DiscoveredContactRow(')
          ..write('nodeScope: $nodeScope, ')
          ..write('publicKeyHex: $publicKeyHex, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(nodeScope, publicKeyHex, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DiscoveredContactRow &&
          other.nodeScope == this.nodeScope &&
          other.publicKeyHex == this.publicKeyHex &&
          other.payload == this.payload);
}

class DiscoveredContactRowsCompanion
    extends UpdateCompanion<DiscoveredContactRow> {
  final Value<String> nodeScope;
  final Value<String> publicKeyHex;
  final Value<String> payload;
  final Value<int> rowid;
  const DiscoveredContactRowsCompanion({
    this.nodeScope = const Value.absent(),
    this.publicKeyHex = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DiscoveredContactRowsCompanion.insert({
    required String nodeScope,
    required String publicKeyHex,
    required String payload,
    this.rowid = const Value.absent(),
  }) : nodeScope = Value(nodeScope),
       publicKeyHex = Value(publicKeyHex),
       payload = Value(payload);
  static Insertable<DiscoveredContactRow> custom({
    Expression<String>? nodeScope,
    Expression<String>? publicKeyHex,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (nodeScope != null) 'node_scope': nodeScope,
      if (publicKeyHex != null) 'public_key_hex': publicKeyHex,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DiscoveredContactRowsCompanion copyWith({
    Value<String>? nodeScope,
    Value<String>? publicKeyHex,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return DiscoveredContactRowsCompanion(
      nodeScope: nodeScope ?? this.nodeScope,
      publicKeyHex: publicKeyHex ?? this.publicKeyHex,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (nodeScope.present) {
      map['node_scope'] = Variable<String>(nodeScope.value);
    }
    if (publicKeyHex.present) {
      map['public_key_hex'] = Variable<String>(publicKeyHex.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DiscoveredContactRowsCompanion(')
          ..write('nodeScope: $nodeScope, ')
          ..write('publicKeyHex: $publicKeyHex, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedChannelRowsTable extends CachedChannelRows
    with TableInfo<$CachedChannelRowsTable, CachedChannelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedChannelRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nodeScopeMeta = const VerificationMeta(
    'nodeScope',
  );
  @override
  late final GeneratedColumn<String> nodeScope = GeneratedColumn<String>(
    'node_scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slotIndexMeta = const VerificationMeta(
    'slotIndex',
  );
  @override
  late final GeneratedColumn<int> slotIndex = GeneratedColumn<int>(
    'slot_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [nodeScope, slotIndex, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_channel_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedChannelRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('node_scope')) {
      context.handle(
        _nodeScopeMeta,
        nodeScope.isAcceptableOrUnknown(data['node_scope']!, _nodeScopeMeta),
      );
    } else if (isInserting) {
      context.missing(_nodeScopeMeta);
    }
    if (data.containsKey('slot_index')) {
      context.handle(
        _slotIndexMeta,
        slotIndex.isAcceptableOrUnknown(data['slot_index']!, _slotIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_slotIndexMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {nodeScope, slotIndex};
  @override
  CachedChannelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedChannelRow(
      nodeScope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_scope'],
      )!,
      slotIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot_index'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $CachedChannelRowsTable createAlias(String alias) {
    return $CachedChannelRowsTable(attachedDatabase, alias);
  }
}

class CachedChannelRow extends DataClass
    implements Insertable<CachedChannelRow> {
  final String nodeScope;
  final int slotIndex;
  final String payload;
  const CachedChannelRow({
    required this.nodeScope,
    required this.slotIndex,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['node_scope'] = Variable<String>(nodeScope);
    map['slot_index'] = Variable<int>(slotIndex);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  CachedChannelRowsCompanion toCompanion(bool nullToAbsent) {
    return CachedChannelRowsCompanion(
      nodeScope: Value(nodeScope),
      slotIndex: Value(slotIndex),
      payload: Value(payload),
    );
  }

  factory CachedChannelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedChannelRow(
      nodeScope: serializer.fromJson<String>(json['nodeScope']),
      slotIndex: serializer.fromJson<int>(json['slotIndex']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'nodeScope': serializer.toJson<String>(nodeScope),
      'slotIndex': serializer.toJson<int>(slotIndex),
      'payload': serializer.toJson<String>(payload),
    };
  }

  CachedChannelRow copyWith({
    String? nodeScope,
    int? slotIndex,
    String? payload,
  }) => CachedChannelRow(
    nodeScope: nodeScope ?? this.nodeScope,
    slotIndex: slotIndex ?? this.slotIndex,
    payload: payload ?? this.payload,
  );
  CachedChannelRow copyWithCompanion(CachedChannelRowsCompanion data) {
    return CachedChannelRow(
      nodeScope: data.nodeScope.present ? data.nodeScope.value : this.nodeScope,
      slotIndex: data.slotIndex.present ? data.slotIndex.value : this.slotIndex,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedChannelRow(')
          ..write('nodeScope: $nodeScope, ')
          ..write('slotIndex: $slotIndex, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(nodeScope, slotIndex, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedChannelRow &&
          other.nodeScope == this.nodeScope &&
          other.slotIndex == this.slotIndex &&
          other.payload == this.payload);
}

class CachedChannelRowsCompanion extends UpdateCompanion<CachedChannelRow> {
  final Value<String> nodeScope;
  final Value<int> slotIndex;
  final Value<String> payload;
  final Value<int> rowid;
  const CachedChannelRowsCompanion({
    this.nodeScope = const Value.absent(),
    this.slotIndex = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedChannelRowsCompanion.insert({
    required String nodeScope,
    required int slotIndex,
    required String payload,
    this.rowid = const Value.absent(),
  }) : nodeScope = Value(nodeScope),
       slotIndex = Value(slotIndex),
       payload = Value(payload);
  static Insertable<CachedChannelRow> custom({
    Expression<String>? nodeScope,
    Expression<int>? slotIndex,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (nodeScope != null) 'node_scope': nodeScope,
      if (slotIndex != null) 'slot_index': slotIndex,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedChannelRowsCompanion copyWith({
    Value<String>? nodeScope,
    Value<int>? slotIndex,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return CachedChannelRowsCompanion(
      nodeScope: nodeScope ?? this.nodeScope,
      slotIndex: slotIndex ?? this.slotIndex,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (nodeScope.present) {
      map['node_scope'] = Variable<String>(nodeScope.value);
    }
    if (slotIndex.present) {
      map['slot_index'] = Variable<int>(slotIndex.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedChannelRowsCompanion(')
          ..write('nodeScope: $nodeScope, ')
          ..write('slotIndex: $slotIndex, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ContactNoteRowsTable extends ContactNoteRows
    with TableInfo<$ContactNoteRowsTable, ContactNoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContactNoteRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _publicKeyHexMeta = const VerificationMeta(
    'publicKeyHex',
  );
  @override
  late final GeneratedColumn<String> publicKeyHex = GeneratedColumn<String>(
    'public_key_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _realNameMeta = const VerificationMeta(
    'realName',
  );
  @override
  late final GeneratedColumn<String> realName = GeneratedColumn<String>(
    'real_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _nicknameMeta = const VerificationMeta(
    'nickname',
  );
  @override
  late final GeneratedColumn<String> nickname = GeneratedColumn<String>(
    'nickname',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    publicKeyHex,
    realName,
    note,
    nickname,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contact_note_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContactNoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('public_key_hex')) {
      context.handle(
        _publicKeyHexMeta,
        publicKeyHex.isAcceptableOrUnknown(
          data['public_key_hex']!,
          _publicKeyHexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_publicKeyHexMeta);
    }
    if (data.containsKey('real_name')) {
      context.handle(
        _realNameMeta,
        realName.isAcceptableOrUnknown(data['real_name']!, _realNameMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('nickname')) {
      context.handle(
        _nicknameMeta,
        nickname.isAcceptableOrUnknown(data['nickname']!, _nicknameMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {publicKeyHex};
  @override
  ContactNoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContactNoteRow(
      publicKeyHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}public_key_hex'],
      )!,
      realName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}real_name'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      nickname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nickname'],
      )!,
    );
  }

  @override
  $ContactNoteRowsTable createAlias(String alias) {
    return $ContactNoteRowsTable(attachedDatabase, alias);
  }
}

class ContactNoteRow extends DataClass implements Insertable<ContactNoteRow> {
  final String publicKeyHex;
  final String realName;
  final String note;
  final String nickname;
  const ContactNoteRow({
    required this.publicKeyHex,
    required this.realName,
    required this.note,
    required this.nickname,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['public_key_hex'] = Variable<String>(publicKeyHex);
    map['real_name'] = Variable<String>(realName);
    map['note'] = Variable<String>(note);
    map['nickname'] = Variable<String>(nickname);
    return map;
  }

  ContactNoteRowsCompanion toCompanion(bool nullToAbsent) {
    return ContactNoteRowsCompanion(
      publicKeyHex: Value(publicKeyHex),
      realName: Value(realName),
      note: Value(note),
      nickname: Value(nickname),
    );
  }

  factory ContactNoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContactNoteRow(
      publicKeyHex: serializer.fromJson<String>(json['publicKeyHex']),
      realName: serializer.fromJson<String>(json['realName']),
      note: serializer.fromJson<String>(json['note']),
      nickname: serializer.fromJson<String>(json['nickname']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'publicKeyHex': serializer.toJson<String>(publicKeyHex),
      'realName': serializer.toJson<String>(realName),
      'note': serializer.toJson<String>(note),
      'nickname': serializer.toJson<String>(nickname),
    };
  }

  ContactNoteRow copyWith({
    String? publicKeyHex,
    String? realName,
    String? note,
    String? nickname,
  }) => ContactNoteRow(
    publicKeyHex: publicKeyHex ?? this.publicKeyHex,
    realName: realName ?? this.realName,
    note: note ?? this.note,
    nickname: nickname ?? this.nickname,
  );
  ContactNoteRow copyWithCompanion(ContactNoteRowsCompanion data) {
    return ContactNoteRow(
      publicKeyHex: data.publicKeyHex.present
          ? data.publicKeyHex.value
          : this.publicKeyHex,
      realName: data.realName.present ? data.realName.value : this.realName,
      note: data.note.present ? data.note.value : this.note,
      nickname: data.nickname.present ? data.nickname.value : this.nickname,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContactNoteRow(')
          ..write('publicKeyHex: $publicKeyHex, ')
          ..write('realName: $realName, ')
          ..write('note: $note, ')
          ..write('nickname: $nickname')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(publicKeyHex, realName, note, nickname);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContactNoteRow &&
          other.publicKeyHex == this.publicKeyHex &&
          other.realName == this.realName &&
          other.note == this.note &&
          other.nickname == this.nickname);
}

class ContactNoteRowsCompanion extends UpdateCompanion<ContactNoteRow> {
  final Value<String> publicKeyHex;
  final Value<String> realName;
  final Value<String> note;
  final Value<String> nickname;
  final Value<int> rowid;
  const ContactNoteRowsCompanion({
    this.publicKeyHex = const Value.absent(),
    this.realName = const Value.absent(),
    this.note = const Value.absent(),
    this.nickname = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContactNoteRowsCompanion.insert({
    required String publicKeyHex,
    this.realName = const Value.absent(),
    this.note = const Value.absent(),
    this.nickname = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : publicKeyHex = Value(publicKeyHex);
  static Insertable<ContactNoteRow> custom({
    Expression<String>? publicKeyHex,
    Expression<String>? realName,
    Expression<String>? note,
    Expression<String>? nickname,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (publicKeyHex != null) 'public_key_hex': publicKeyHex,
      if (realName != null) 'real_name': realName,
      if (note != null) 'note': note,
      if (nickname != null) 'nickname': nickname,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContactNoteRowsCompanion copyWith({
    Value<String>? publicKeyHex,
    Value<String>? realName,
    Value<String>? note,
    Value<String>? nickname,
    Value<int>? rowid,
  }) {
    return ContactNoteRowsCompanion(
      publicKeyHex: publicKeyHex ?? this.publicKeyHex,
      realName: realName ?? this.realName,
      note: note ?? this.note,
      nickname: nickname ?? this.nickname,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (publicKeyHex.present) {
      map['public_key_hex'] = Variable<String>(publicKeyHex.value);
    }
    if (realName.present) {
      map['real_name'] = Variable<String>(realName.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (nickname.present) {
      map['nickname'] = Variable<String>(nickname.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContactNoteRowsCompanion(')
          ..write('publicKeyHex: $publicKeyHex, ')
          ..write('realName: $realName, ')
          ..write('note: $note, ')
          ..write('nickname: $nickname, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CompanionRowsTable extends CompanionRows
    with TableInfo<$CompanionRowsTable, CompanionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CompanionRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _scopeMeta = const VerificationMeta('scope');
  @override
  late final GeneratedColumn<String> scope = GeneratedColumn<String>(
    'scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publicKeyHexMeta = const VerificationMeta(
    'publicKeyHex',
  );
  @override
  late final GeneratedColumn<String> publicKeyHex = GeneratedColumn<String>(
    'public_key_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nodeNameMeta = const VerificationMeta(
    'nodeName',
  );
  @override
  late final GeneratedColumn<String> nodeName = GeneratedColumn<String>(
    'node_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _transportMeta = const VerificationMeta(
    'transport',
  );
  @override
  late final GeneratedColumn<String> transport = GeneratedColumn<String>(
    'transport',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceRefMeta = const VerificationMeta(
    'deviceRef',
  );
  @override
  late final GeneratedColumn<String> deviceRef = GeneratedColumn<String>(
    'device_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstConnectedUsMeta = const VerificationMeta(
    'firstConnectedUs',
  );
  @override
  late final GeneratedColumn<int> firstConnectedUs = GeneratedColumn<int>(
    'first_connected_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastConnectedUsMeta = const VerificationMeta(
    'lastConnectedUs',
  );
  @override
  late final GeneratedColumn<int> lastConnectedUs = GeneratedColumn<int>(
    'last_connected_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    scope,
    publicKeyHex,
    nodeName,
    transport,
    deviceRef,
    firstConnectedUs,
    lastConnectedUs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'companion_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<CompanionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('scope')) {
      context.handle(
        _scopeMeta,
        scope.isAcceptableOrUnknown(data['scope']!, _scopeMeta),
      );
    } else if (isInserting) {
      context.missing(_scopeMeta);
    }
    if (data.containsKey('public_key_hex')) {
      context.handle(
        _publicKeyHexMeta,
        publicKeyHex.isAcceptableOrUnknown(
          data['public_key_hex']!,
          _publicKeyHexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_publicKeyHexMeta);
    }
    if (data.containsKey('node_name')) {
      context.handle(
        _nodeNameMeta,
        nodeName.isAcceptableOrUnknown(data['node_name']!, _nodeNameMeta),
      );
    }
    if (data.containsKey('transport')) {
      context.handle(
        _transportMeta,
        transport.isAcceptableOrUnknown(data['transport']!, _transportMeta),
      );
    } else if (isInserting) {
      context.missing(_transportMeta);
    }
    if (data.containsKey('device_ref')) {
      context.handle(
        _deviceRefMeta,
        deviceRef.isAcceptableOrUnknown(data['device_ref']!, _deviceRefMeta),
      );
    }
    if (data.containsKey('first_connected_us')) {
      context.handle(
        _firstConnectedUsMeta,
        firstConnectedUs.isAcceptableOrUnknown(
          data['first_connected_us']!,
          _firstConnectedUsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstConnectedUsMeta);
    }
    if (data.containsKey('last_connected_us')) {
      context.handle(
        _lastConnectedUsMeta,
        lastConnectedUs.isAcceptableOrUnknown(
          data['last_connected_us']!,
          _lastConnectedUsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastConnectedUsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {scope};
  @override
  CompanionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CompanionRow(
      scope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope'],
      )!,
      publicKeyHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}public_key_hex'],
      )!,
      nodeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_name'],
      )!,
      transport: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transport'],
      )!,
      deviceRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_ref'],
      ),
      firstConnectedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_connected_us'],
      )!,
      lastConnectedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_connected_us'],
      )!,
    );
  }

  @override
  $CompanionRowsTable createAlias(String alias) {
    return $CompanionRowsTable(attachedDatabase, alias);
  }
}

class CompanionRow extends DataClass implements Insertable<CompanionRow> {
  /// The first 10 hex characters of the public key, as node_scope.
  final String scope;
  final String publicKeyHex;
  final String nodeName;

  /// 'ble', 'usb' or 'tcp'.
  final String transport;

  /// What reconnects use: the Bluetooth id, the USB port, or host:port.
  final String? deviceRef;
  final int firstConnectedUs;
  final int lastConnectedUs;
  const CompanionRow({
    required this.scope,
    required this.publicKeyHex,
    required this.nodeName,
    required this.transport,
    this.deviceRef,
    required this.firstConnectedUs,
    required this.lastConnectedUs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['scope'] = Variable<String>(scope);
    map['public_key_hex'] = Variable<String>(publicKeyHex);
    map['node_name'] = Variable<String>(nodeName);
    map['transport'] = Variable<String>(transport);
    if (!nullToAbsent || deviceRef != null) {
      map['device_ref'] = Variable<String>(deviceRef);
    }
    map['first_connected_us'] = Variable<int>(firstConnectedUs);
    map['last_connected_us'] = Variable<int>(lastConnectedUs);
    return map;
  }

  CompanionRowsCompanion toCompanion(bool nullToAbsent) {
    return CompanionRowsCompanion(
      scope: Value(scope),
      publicKeyHex: Value(publicKeyHex),
      nodeName: Value(nodeName),
      transport: Value(transport),
      deviceRef: deviceRef == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceRef),
      firstConnectedUs: Value(firstConnectedUs),
      lastConnectedUs: Value(lastConnectedUs),
    );
  }

  factory CompanionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CompanionRow(
      scope: serializer.fromJson<String>(json['scope']),
      publicKeyHex: serializer.fromJson<String>(json['publicKeyHex']),
      nodeName: serializer.fromJson<String>(json['nodeName']),
      transport: serializer.fromJson<String>(json['transport']),
      deviceRef: serializer.fromJson<String?>(json['deviceRef']),
      firstConnectedUs: serializer.fromJson<int>(json['firstConnectedUs']),
      lastConnectedUs: serializer.fromJson<int>(json['lastConnectedUs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'scope': serializer.toJson<String>(scope),
      'publicKeyHex': serializer.toJson<String>(publicKeyHex),
      'nodeName': serializer.toJson<String>(nodeName),
      'transport': serializer.toJson<String>(transport),
      'deviceRef': serializer.toJson<String?>(deviceRef),
      'firstConnectedUs': serializer.toJson<int>(firstConnectedUs),
      'lastConnectedUs': serializer.toJson<int>(lastConnectedUs),
    };
  }

  CompanionRow copyWith({
    String? scope,
    String? publicKeyHex,
    String? nodeName,
    String? transport,
    Value<String?> deviceRef = const Value.absent(),
    int? firstConnectedUs,
    int? lastConnectedUs,
  }) => CompanionRow(
    scope: scope ?? this.scope,
    publicKeyHex: publicKeyHex ?? this.publicKeyHex,
    nodeName: nodeName ?? this.nodeName,
    transport: transport ?? this.transport,
    deviceRef: deviceRef.present ? deviceRef.value : this.deviceRef,
    firstConnectedUs: firstConnectedUs ?? this.firstConnectedUs,
    lastConnectedUs: lastConnectedUs ?? this.lastConnectedUs,
  );
  CompanionRow copyWithCompanion(CompanionRowsCompanion data) {
    return CompanionRow(
      scope: data.scope.present ? data.scope.value : this.scope,
      publicKeyHex: data.publicKeyHex.present
          ? data.publicKeyHex.value
          : this.publicKeyHex,
      nodeName: data.nodeName.present ? data.nodeName.value : this.nodeName,
      transport: data.transport.present ? data.transport.value : this.transport,
      deviceRef: data.deviceRef.present ? data.deviceRef.value : this.deviceRef,
      firstConnectedUs: data.firstConnectedUs.present
          ? data.firstConnectedUs.value
          : this.firstConnectedUs,
      lastConnectedUs: data.lastConnectedUs.present
          ? data.lastConnectedUs.value
          : this.lastConnectedUs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CompanionRow(')
          ..write('scope: $scope, ')
          ..write('publicKeyHex: $publicKeyHex, ')
          ..write('nodeName: $nodeName, ')
          ..write('transport: $transport, ')
          ..write('deviceRef: $deviceRef, ')
          ..write('firstConnectedUs: $firstConnectedUs, ')
          ..write('lastConnectedUs: $lastConnectedUs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    scope,
    publicKeyHex,
    nodeName,
    transport,
    deviceRef,
    firstConnectedUs,
    lastConnectedUs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CompanionRow &&
          other.scope == this.scope &&
          other.publicKeyHex == this.publicKeyHex &&
          other.nodeName == this.nodeName &&
          other.transport == this.transport &&
          other.deviceRef == this.deviceRef &&
          other.firstConnectedUs == this.firstConnectedUs &&
          other.lastConnectedUs == this.lastConnectedUs);
}

class CompanionRowsCompanion extends UpdateCompanion<CompanionRow> {
  final Value<String> scope;
  final Value<String> publicKeyHex;
  final Value<String> nodeName;
  final Value<String> transport;
  final Value<String?> deviceRef;
  final Value<int> firstConnectedUs;
  final Value<int> lastConnectedUs;
  final Value<int> rowid;
  const CompanionRowsCompanion({
    this.scope = const Value.absent(),
    this.publicKeyHex = const Value.absent(),
    this.nodeName = const Value.absent(),
    this.transport = const Value.absent(),
    this.deviceRef = const Value.absent(),
    this.firstConnectedUs = const Value.absent(),
    this.lastConnectedUs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CompanionRowsCompanion.insert({
    required String scope,
    required String publicKeyHex,
    this.nodeName = const Value.absent(),
    required String transport,
    this.deviceRef = const Value.absent(),
    required int firstConnectedUs,
    required int lastConnectedUs,
    this.rowid = const Value.absent(),
  }) : scope = Value(scope),
       publicKeyHex = Value(publicKeyHex),
       transport = Value(transport),
       firstConnectedUs = Value(firstConnectedUs),
       lastConnectedUs = Value(lastConnectedUs);
  static Insertable<CompanionRow> custom({
    Expression<String>? scope,
    Expression<String>? publicKeyHex,
    Expression<String>? nodeName,
    Expression<String>? transport,
    Expression<String>? deviceRef,
    Expression<int>? firstConnectedUs,
    Expression<int>? lastConnectedUs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (scope != null) 'scope': scope,
      if (publicKeyHex != null) 'public_key_hex': publicKeyHex,
      if (nodeName != null) 'node_name': nodeName,
      if (transport != null) 'transport': transport,
      if (deviceRef != null) 'device_ref': deviceRef,
      if (firstConnectedUs != null) 'first_connected_us': firstConnectedUs,
      if (lastConnectedUs != null) 'last_connected_us': lastConnectedUs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CompanionRowsCompanion copyWith({
    Value<String>? scope,
    Value<String>? publicKeyHex,
    Value<String>? nodeName,
    Value<String>? transport,
    Value<String?>? deviceRef,
    Value<int>? firstConnectedUs,
    Value<int>? lastConnectedUs,
    Value<int>? rowid,
  }) {
    return CompanionRowsCompanion(
      scope: scope ?? this.scope,
      publicKeyHex: publicKeyHex ?? this.publicKeyHex,
      nodeName: nodeName ?? this.nodeName,
      transport: transport ?? this.transport,
      deviceRef: deviceRef ?? this.deviceRef,
      firstConnectedUs: firstConnectedUs ?? this.firstConnectedUs,
      lastConnectedUs: lastConnectedUs ?? this.lastConnectedUs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (scope.present) {
      map['scope'] = Variable<String>(scope.value);
    }
    if (publicKeyHex.present) {
      map['public_key_hex'] = Variable<String>(publicKeyHex.value);
    }
    if (nodeName.present) {
      map['node_name'] = Variable<String>(nodeName.value);
    }
    if (transport.present) {
      map['transport'] = Variable<String>(transport.value);
    }
    if (deviceRef.present) {
      map['device_ref'] = Variable<String>(deviceRef.value);
    }
    if (firstConnectedUs.present) {
      map['first_connected_us'] = Variable<int>(firstConnectedUs.value);
    }
    if (lastConnectedUs.present) {
      map['last_connected_us'] = Variable<int>(lastConnectedUs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CompanionRowsCompanion(')
          ..write('scope: $scope, ')
          ..write('publicKeyHex: $publicKeyHex, ')
          ..write('nodeName: $nodeName, ')
          ..write('transport: $transport, ')
          ..write('deviceRef: $deviceRef, ')
          ..write('firstConnectedUs: $firstConnectedUs, ')
          ..write('lastConnectedUs: $lastConnectedUs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConversationClearRowsTable extends ConversationClearRows
    with TableInfo<$ConversationClearRowsTable, ConversationClearRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConversationClearRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _convKeyMeta = const VerificationMeta(
    'convKey',
  );
  @override
  late final GeneratedColumn<String> convKey = GeneratedColumn<String>(
    'conv_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nodeScopeMeta = const VerificationMeta(
    'nodeScope',
  );
  @override
  late final GeneratedColumn<String> nodeScope = GeneratedColumn<String>(
    'node_scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _beforeUsMeta = const VerificationMeta(
    'beforeUs',
  );
  @override
  late final GeneratedColumn<int> beforeUs = GeneratedColumn<int>(
    'before_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atUsMeta = const VerificationMeta('atUs');
  @override
  late final GeneratedColumn<int> atUs = GeneratedColumn<int>(
    'at_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    convKey,
    nodeScope,
    action,
    beforeUs,
    atUs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conversation_clear_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConversationClearRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('conv_key')) {
      context.handle(
        _convKeyMeta,
        convKey.isAcceptableOrUnknown(data['conv_key']!, _convKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_convKeyMeta);
    }
    if (data.containsKey('node_scope')) {
      context.handle(
        _nodeScopeMeta,
        nodeScope.isAcceptableOrUnknown(data['node_scope']!, _nodeScopeMeta),
      );
    } else if (isInserting) {
      context.missing(_nodeScopeMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('before_us')) {
      context.handle(
        _beforeUsMeta,
        beforeUs.isAcceptableOrUnknown(data['before_us']!, _beforeUsMeta),
      );
    } else if (isInserting) {
      context.missing(_beforeUsMeta);
    }
    if (data.containsKey('at_us')) {
      context.handle(
        _atUsMeta,
        atUs.isAcceptableOrUnknown(data['at_us']!, _atUsMeta),
      );
    } else if (isInserting) {
      context.missing(_atUsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConversationClearRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConversationClearRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      convKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conv_key'],
      )!,
      nodeScope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_scope'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      beforeUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}before_us'],
      )!,
      atUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at_us'],
      )!,
    );
  }

  @override
  $ConversationClearRowsTable createAlias(String alias) {
    return $ConversationClearRowsTable(attachedDatabase, alias);
  }
}

class ConversationClearRow extends DataClass
    implements Insertable<ConversationClearRow> {
  final int id;

  /// 'channel' or 'contact'.
  final String kind;

  /// The channel's idKey, or the contact's public key hex.
  final String convKey;
  final String nodeScope;

  /// 'clear', 'older_than' or 'channel_deleted'.
  final String action;

  /// Rows that arrived before this (received_at_us) are cleared.
  final int beforeUs;
  final int atUs;
  const ConversationClearRow({
    required this.id,
    required this.kind,
    required this.convKey,
    required this.nodeScope,
    required this.action,
    required this.beforeUs,
    required this.atUs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    map['conv_key'] = Variable<String>(convKey);
    map['node_scope'] = Variable<String>(nodeScope);
    map['action'] = Variable<String>(action);
    map['before_us'] = Variable<int>(beforeUs);
    map['at_us'] = Variable<int>(atUs);
    return map;
  }

  ConversationClearRowsCompanion toCompanion(bool nullToAbsent) {
    return ConversationClearRowsCompanion(
      id: Value(id),
      kind: Value(kind),
      convKey: Value(convKey),
      nodeScope: Value(nodeScope),
      action: Value(action),
      beforeUs: Value(beforeUs),
      atUs: Value(atUs),
    );
  }

  factory ConversationClearRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConversationClearRow(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      convKey: serializer.fromJson<String>(json['convKey']),
      nodeScope: serializer.fromJson<String>(json['nodeScope']),
      action: serializer.fromJson<String>(json['action']),
      beforeUs: serializer.fromJson<int>(json['beforeUs']),
      atUs: serializer.fromJson<int>(json['atUs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'convKey': serializer.toJson<String>(convKey),
      'nodeScope': serializer.toJson<String>(nodeScope),
      'action': serializer.toJson<String>(action),
      'beforeUs': serializer.toJson<int>(beforeUs),
      'atUs': serializer.toJson<int>(atUs),
    };
  }

  ConversationClearRow copyWith({
    int? id,
    String? kind,
    String? convKey,
    String? nodeScope,
    String? action,
    int? beforeUs,
    int? atUs,
  }) => ConversationClearRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    convKey: convKey ?? this.convKey,
    nodeScope: nodeScope ?? this.nodeScope,
    action: action ?? this.action,
    beforeUs: beforeUs ?? this.beforeUs,
    atUs: atUs ?? this.atUs,
  );
  ConversationClearRow copyWithCompanion(ConversationClearRowsCompanion data) {
    return ConversationClearRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      convKey: data.convKey.present ? data.convKey.value : this.convKey,
      nodeScope: data.nodeScope.present ? data.nodeScope.value : this.nodeScope,
      action: data.action.present ? data.action.value : this.action,
      beforeUs: data.beforeUs.present ? data.beforeUs.value : this.beforeUs,
      atUs: data.atUs.present ? data.atUs.value : this.atUs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConversationClearRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('convKey: $convKey, ')
          ..write('nodeScope: $nodeScope, ')
          ..write('action: $action, ')
          ..write('beforeUs: $beforeUs, ')
          ..write('atUs: $atUs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, kind, convKey, nodeScope, action, beforeUs, atUs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConversationClearRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.convKey == this.convKey &&
          other.nodeScope == this.nodeScope &&
          other.action == this.action &&
          other.beforeUs == this.beforeUs &&
          other.atUs == this.atUs);
}

class ConversationClearRowsCompanion
    extends UpdateCompanion<ConversationClearRow> {
  final Value<int> id;
  final Value<String> kind;
  final Value<String> convKey;
  final Value<String> nodeScope;
  final Value<String> action;
  final Value<int> beforeUs;
  final Value<int> atUs;
  const ConversationClearRowsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.convKey = const Value.absent(),
    this.nodeScope = const Value.absent(),
    this.action = const Value.absent(),
    this.beforeUs = const Value.absent(),
    this.atUs = const Value.absent(),
  });
  ConversationClearRowsCompanion.insert({
    this.id = const Value.absent(),
    required String kind,
    required String convKey,
    required String nodeScope,
    required String action,
    required int beforeUs,
    required int atUs,
  }) : kind = Value(kind),
       convKey = Value(convKey),
       nodeScope = Value(nodeScope),
       action = Value(action),
       beforeUs = Value(beforeUs),
       atUs = Value(atUs);
  static Insertable<ConversationClearRow> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<String>? convKey,
    Expression<String>? nodeScope,
    Expression<String>? action,
    Expression<int>? beforeUs,
    Expression<int>? atUs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (convKey != null) 'conv_key': convKey,
      if (nodeScope != null) 'node_scope': nodeScope,
      if (action != null) 'action': action,
      if (beforeUs != null) 'before_us': beforeUs,
      if (atUs != null) 'at_us': atUs,
    });
  }

  ConversationClearRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? kind,
    Value<String>? convKey,
    Value<String>? nodeScope,
    Value<String>? action,
    Value<int>? beforeUs,
    Value<int>? atUs,
  }) {
    return ConversationClearRowsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      convKey: convKey ?? this.convKey,
      nodeScope: nodeScope ?? this.nodeScope,
      action: action ?? this.action,
      beforeUs: beforeUs ?? this.beforeUs,
      atUs: atUs ?? this.atUs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (convKey.present) {
      map['conv_key'] = Variable<String>(convKey.value);
    }
    if (nodeScope.present) {
      map['node_scope'] = Variable<String>(nodeScope.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (beforeUs.present) {
      map['before_us'] = Variable<int>(beforeUs.value);
    }
    if (atUs.present) {
      map['at_us'] = Variable<int>(atUs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConversationClearRowsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('convKey: $convKey, ')
          ..write('nodeScope: $nodeScope, ')
          ..write('action: $action, ')
          ..write('beforeUs: $beforeUs, ')
          ..write('atUs: $atUs')
          ..write(')'))
        .toString();
  }
}

class $MessageDeleteRowsTable extends MessageDeleteRows
    with TableInfo<$MessageDeleteRowsTable, MessageDeleteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessageDeleteRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _convKeyMeta = const VerificationMeta(
    'convKey',
  );
  @override
  late final GeneratedColumn<String> convKey = GeneratedColumn<String>(
    'conv_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nodeScopeMeta = const VerificationMeta(
    'nodeScope',
  );
  @override
  late final GeneratedColumn<String> nodeScope = GeneratedColumn<String>(
    'node_scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wireSecsMeta = const VerificationMeta(
    'wireSecs',
  );
  @override
  late final GeneratedColumn<int> wireSecs = GeneratedColumn<int>(
    'wire_secs',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _senderNameMeta = const VerificationMeta(
    'senderName',
  );
  @override
  late final GeneratedColumn<String> senderName = GeneratedColumn<String>(
    'sender_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _textKeyMeta = const VerificationMeta(
    'textKey',
  );
  @override
  late final GeneratedColumn<String> textKey = GeneratedColumn<String>(
    'text_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoKeyMeta = const VerificationMeta(
    'photoKey',
  );
  @override
  late final GeneratedColumn<String> photoKey = GeneratedColumn<String>(
    'photo_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _atUsMeta = const VerificationMeta('atUs');
  @override
  late final GeneratedColumn<int> atUs = GeneratedColumn<int>(
    'at_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    convKey,
    nodeScope,
    messageId,
    wireSecs,
    senderName,
    textKey,
    photoKey,
    atUs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'message_delete_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<MessageDeleteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('conv_key')) {
      context.handle(
        _convKeyMeta,
        convKey.isAcceptableOrUnknown(data['conv_key']!, _convKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_convKeyMeta);
    }
    if (data.containsKey('node_scope')) {
      context.handle(
        _nodeScopeMeta,
        nodeScope.isAcceptableOrUnknown(data['node_scope']!, _nodeScopeMeta),
      );
    } else if (isInserting) {
      context.missing(_nodeScopeMeta);
    }
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('wire_secs')) {
      context.handle(
        _wireSecsMeta,
        wireSecs.isAcceptableOrUnknown(data['wire_secs']!, _wireSecsMeta),
      );
    }
    if (data.containsKey('sender_name')) {
      context.handle(
        _senderNameMeta,
        senderName.isAcceptableOrUnknown(data['sender_name']!, _senderNameMeta),
      );
    }
    if (data.containsKey('text_key')) {
      context.handle(
        _textKeyMeta,
        textKey.isAcceptableOrUnknown(data['text_key']!, _textKeyMeta),
      );
    }
    if (data.containsKey('photo_key')) {
      context.handle(
        _photoKeyMeta,
        photoKey.isAcceptableOrUnknown(data['photo_key']!, _photoKeyMeta),
      );
    }
    if (data.containsKey('at_us')) {
      context.handle(
        _atUsMeta,
        atUs.isAcceptableOrUnknown(data['at_us']!, _atUsMeta),
      );
    } else if (isInserting) {
      context.missing(_atUsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MessageDeleteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MessageDeleteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      convKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conv_key'],
      )!,
      nodeScope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_scope'],
      )!,
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      wireSecs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wire_secs'],
      ),
      senderName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_name'],
      ),
      textKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_key'],
      ),
      photoKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_key'],
      ),
      atUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at_us'],
      )!,
    );
  }

  @override
  $MessageDeleteRowsTable createAlias(String alias) {
    return $MessageDeleteRowsTable(attachedDatabase, alias);
  }
}

class MessageDeleteRow extends DataClass
    implements Insertable<MessageDeleteRow> {
  final int id;

  /// 'channel' or 'contact'.
  final String kind;
  final String convKey;
  final String nodeScope;
  final String messageId;
  final int? wireSecs;
  final String? senderName;
  final String? textKey;
  final String? photoKey;
  final int atUs;
  const MessageDeleteRow({
    required this.id,
    required this.kind,
    required this.convKey,
    required this.nodeScope,
    required this.messageId,
    this.wireSecs,
    this.senderName,
    this.textKey,
    this.photoKey,
    required this.atUs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    map['conv_key'] = Variable<String>(convKey);
    map['node_scope'] = Variable<String>(nodeScope);
    map['message_id'] = Variable<String>(messageId);
    if (!nullToAbsent || wireSecs != null) {
      map['wire_secs'] = Variable<int>(wireSecs);
    }
    if (!nullToAbsent || senderName != null) {
      map['sender_name'] = Variable<String>(senderName);
    }
    if (!nullToAbsent || textKey != null) {
      map['text_key'] = Variable<String>(textKey);
    }
    if (!nullToAbsent || photoKey != null) {
      map['photo_key'] = Variable<String>(photoKey);
    }
    map['at_us'] = Variable<int>(atUs);
    return map;
  }

  MessageDeleteRowsCompanion toCompanion(bool nullToAbsent) {
    return MessageDeleteRowsCompanion(
      id: Value(id),
      kind: Value(kind),
      convKey: Value(convKey),
      nodeScope: Value(nodeScope),
      messageId: Value(messageId),
      wireSecs: wireSecs == null && nullToAbsent
          ? const Value.absent()
          : Value(wireSecs),
      senderName: senderName == null && nullToAbsent
          ? const Value.absent()
          : Value(senderName),
      textKey: textKey == null && nullToAbsent
          ? const Value.absent()
          : Value(textKey),
      photoKey: photoKey == null && nullToAbsent
          ? const Value.absent()
          : Value(photoKey),
      atUs: Value(atUs),
    );
  }

  factory MessageDeleteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MessageDeleteRow(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      convKey: serializer.fromJson<String>(json['convKey']),
      nodeScope: serializer.fromJson<String>(json['nodeScope']),
      messageId: serializer.fromJson<String>(json['messageId']),
      wireSecs: serializer.fromJson<int?>(json['wireSecs']),
      senderName: serializer.fromJson<String?>(json['senderName']),
      textKey: serializer.fromJson<String?>(json['textKey']),
      photoKey: serializer.fromJson<String?>(json['photoKey']),
      atUs: serializer.fromJson<int>(json['atUs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'convKey': serializer.toJson<String>(convKey),
      'nodeScope': serializer.toJson<String>(nodeScope),
      'messageId': serializer.toJson<String>(messageId),
      'wireSecs': serializer.toJson<int?>(wireSecs),
      'senderName': serializer.toJson<String?>(senderName),
      'textKey': serializer.toJson<String?>(textKey),
      'photoKey': serializer.toJson<String?>(photoKey),
      'atUs': serializer.toJson<int>(atUs),
    };
  }

  MessageDeleteRow copyWith({
    int? id,
    String? kind,
    String? convKey,
    String? nodeScope,
    String? messageId,
    Value<int?> wireSecs = const Value.absent(),
    Value<String?> senderName = const Value.absent(),
    Value<String?> textKey = const Value.absent(),
    Value<String?> photoKey = const Value.absent(),
    int? atUs,
  }) => MessageDeleteRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    convKey: convKey ?? this.convKey,
    nodeScope: nodeScope ?? this.nodeScope,
    messageId: messageId ?? this.messageId,
    wireSecs: wireSecs.present ? wireSecs.value : this.wireSecs,
    senderName: senderName.present ? senderName.value : this.senderName,
    textKey: textKey.present ? textKey.value : this.textKey,
    photoKey: photoKey.present ? photoKey.value : this.photoKey,
    atUs: atUs ?? this.atUs,
  );
  MessageDeleteRow copyWithCompanion(MessageDeleteRowsCompanion data) {
    return MessageDeleteRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      convKey: data.convKey.present ? data.convKey.value : this.convKey,
      nodeScope: data.nodeScope.present ? data.nodeScope.value : this.nodeScope,
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      wireSecs: data.wireSecs.present ? data.wireSecs.value : this.wireSecs,
      senderName: data.senderName.present
          ? data.senderName.value
          : this.senderName,
      textKey: data.textKey.present ? data.textKey.value : this.textKey,
      photoKey: data.photoKey.present ? data.photoKey.value : this.photoKey,
      atUs: data.atUs.present ? data.atUs.value : this.atUs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MessageDeleteRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('convKey: $convKey, ')
          ..write('nodeScope: $nodeScope, ')
          ..write('messageId: $messageId, ')
          ..write('wireSecs: $wireSecs, ')
          ..write('senderName: $senderName, ')
          ..write('textKey: $textKey, ')
          ..write('photoKey: $photoKey, ')
          ..write('atUs: $atUs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    convKey,
    nodeScope,
    messageId,
    wireSecs,
    senderName,
    textKey,
    photoKey,
    atUs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MessageDeleteRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.convKey == this.convKey &&
          other.nodeScope == this.nodeScope &&
          other.messageId == this.messageId &&
          other.wireSecs == this.wireSecs &&
          other.senderName == this.senderName &&
          other.textKey == this.textKey &&
          other.photoKey == this.photoKey &&
          other.atUs == this.atUs);
}

class MessageDeleteRowsCompanion extends UpdateCompanion<MessageDeleteRow> {
  final Value<int> id;
  final Value<String> kind;
  final Value<String> convKey;
  final Value<String> nodeScope;
  final Value<String> messageId;
  final Value<int?> wireSecs;
  final Value<String?> senderName;
  final Value<String?> textKey;
  final Value<String?> photoKey;
  final Value<int> atUs;
  const MessageDeleteRowsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.convKey = const Value.absent(),
    this.nodeScope = const Value.absent(),
    this.messageId = const Value.absent(),
    this.wireSecs = const Value.absent(),
    this.senderName = const Value.absent(),
    this.textKey = const Value.absent(),
    this.photoKey = const Value.absent(),
    this.atUs = const Value.absent(),
  });
  MessageDeleteRowsCompanion.insert({
    this.id = const Value.absent(),
    required String kind,
    required String convKey,
    required String nodeScope,
    required String messageId,
    this.wireSecs = const Value.absent(),
    this.senderName = const Value.absent(),
    this.textKey = const Value.absent(),
    this.photoKey = const Value.absent(),
    required int atUs,
  }) : kind = Value(kind),
       convKey = Value(convKey),
       nodeScope = Value(nodeScope),
       messageId = Value(messageId),
       atUs = Value(atUs);
  static Insertable<MessageDeleteRow> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<String>? convKey,
    Expression<String>? nodeScope,
    Expression<String>? messageId,
    Expression<int>? wireSecs,
    Expression<String>? senderName,
    Expression<String>? textKey,
    Expression<String>? photoKey,
    Expression<int>? atUs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (convKey != null) 'conv_key': convKey,
      if (nodeScope != null) 'node_scope': nodeScope,
      if (messageId != null) 'message_id': messageId,
      if (wireSecs != null) 'wire_secs': wireSecs,
      if (senderName != null) 'sender_name': senderName,
      if (textKey != null) 'text_key': textKey,
      if (photoKey != null) 'photo_key': photoKey,
      if (atUs != null) 'at_us': atUs,
    });
  }

  MessageDeleteRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? kind,
    Value<String>? convKey,
    Value<String>? nodeScope,
    Value<String>? messageId,
    Value<int?>? wireSecs,
    Value<String?>? senderName,
    Value<String?>? textKey,
    Value<String?>? photoKey,
    Value<int>? atUs,
  }) {
    return MessageDeleteRowsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      convKey: convKey ?? this.convKey,
      nodeScope: nodeScope ?? this.nodeScope,
      messageId: messageId ?? this.messageId,
      wireSecs: wireSecs ?? this.wireSecs,
      senderName: senderName ?? this.senderName,
      textKey: textKey ?? this.textKey,
      photoKey: photoKey ?? this.photoKey,
      atUs: atUs ?? this.atUs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (convKey.present) {
      map['conv_key'] = Variable<String>(convKey.value);
    }
    if (nodeScope.present) {
      map['node_scope'] = Variable<String>(nodeScope.value);
    }
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (wireSecs.present) {
      map['wire_secs'] = Variable<int>(wireSecs.value);
    }
    if (senderName.present) {
      map['sender_name'] = Variable<String>(senderName.value);
    }
    if (textKey.present) {
      map['text_key'] = Variable<String>(textKey.value);
    }
    if (photoKey.present) {
      map['photo_key'] = Variable<String>(photoKey.value);
    }
    if (atUs.present) {
      map['at_us'] = Variable<int>(atUs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessageDeleteRowsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('convKey: $convKey, ')
          ..write('nodeScope: $nodeScope, ')
          ..write('messageId: $messageId, ')
          ..write('wireSecs: $wireSecs, ')
          ..write('senderName: $senderName, ')
          ..write('textKey: $textKey, ')
          ..write('photoKey: $photoKey, ')
          ..write('atUs: $atUs')
          ..write(')'))
        .toString();
  }
}

class $TrexRowsTable extends TrexRows with TableInfo<$TrexRowsTable, TrexRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrexRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _colourMeta = const VerificationMeta('colour');
  @override
  late final GeneratedColumn<int> colour = GeneratedColumn<int>(
    'colour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceTextMeta = const VerificationMeta(
    'sourceText',
  );
  @override
  late final GeneratedColumn<String> sourceText = GeneratedColumn<String>(
    'source_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _straightMeta = const VerificationMeta(
    'straight',
  );
  @override
  late final GeneratedColumn<Uint8List> straight = GeneratedColumn<Uint8List>(
    'straight',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lineMeta = const VerificationMeta('line');
  @override
  late final GeneratedColumn<Uint8List> line = GeneratedColumn<Uint8List>(
    'line',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lengthMMeta = const VerificationMeta(
    'lengthM',
  );
  @override
  late final GeneratedColumn<double> lengthM = GeneratedColumn<double>(
    'length_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minLatMeta = const VerificationMeta('minLat');
  @override
  late final GeneratedColumn<double> minLat = GeneratedColumn<double>(
    'min_lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minLonMeta = const VerificationMeta('minLon');
  @override
  late final GeneratedColumn<double> minLon = GeneratedColumn<double>(
    'min_lon',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maxLatMeta = const VerificationMeta('maxLat');
  @override
  late final GeneratedColumn<double> maxLat = GeneratedColumn<double>(
    'max_lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maxLonMeta = const VerificationMeta('maxLon');
  @override
  late final GeneratedColumn<double> maxLon = GeneratedColumn<double>(
    'max_lon',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightsMeta = const VerificationMeta(
    'heights',
  );
  @override
  late final GeneratedColumn<Uint8List> heights = GeneratedColumn<Uint8List>(
    'heights',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightStepMMeta = const VerificationMeta(
    'heightStepM',
  );
  @override
  late final GeneratedColumn<double> heightStepM = GeneratedColumn<double>(
    'height_step_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(30),
  );
  static const VerificationMeta _climbMMeta = const VerificationMeta('climbM');
  @override
  late final GeneratedColumn<double> climbM = GeneratedColumn<double>(
    'climb_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descentMMeta = const VerificationMeta(
    'descentM',
  );
  @override
  late final GeneratedColumn<double> descentM = GeneratedColumn<double>(
    'descent_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _highestMMeta = const VerificationMeta(
    'highestM',
  );
  @override
  late final GeneratedColumn<double> highestM = GeneratedColumn<double>(
    'highest_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lowestMMeta = const VerificationMeta(
    'lowestM',
  );
  @override
  late final GeneratedColumn<double> lowestM = GeneratedColumn<double>(
    'lowest_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightsUnknownMMeta = const VerificationMeta(
    'heightsUnknownM',
  );
  @override
  late final GeneratedColumn<double> heightsUnknownM = GeneratedColumn<double>(
    'heights_unknown_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightsAtLeastMeta = const VerificationMeta(
    'heightsAtLeast',
  );
  @override
  late final GeneratedColumn<bool> heightsAtLeast = GeneratedColumn<bool>(
    'heights_at_least',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("heights_at_least" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _heightsFromMeta = const VerificationMeta(
    'heightsFrom',
  );
  @override
  late final GeneratedColumn<String> heightsFrom = GeneratedColumn<String>(
    'heights_from',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _coverPhotoIdMeta = const VerificationMeta(
    'coverPhotoId',
  );
  @override
  late final GeneratedColumn<String> coverPhotoId = GeneratedColumn<String>(
    'cover_photo_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    notes,
    colour,
    source,
    sourceText,
    straight,
    line,
    lengthM,
    minLat,
    minLon,
    maxLat,
    maxLon,
    heights,
    heightStepM,
    climbM,
    descentM,
    highestM,
    lowestM,
    heightsUnknownM,
    heightsAtLeast,
    heightsFrom,
    coverPhotoId,
    createdAtMs,
    updatedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trex_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrexRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('colour')) {
      context.handle(
        _colourMeta,
        colour.isAcceptableOrUnknown(data['colour']!, _colourMeta),
      );
    } else if (isInserting) {
      context.missing(_colourMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('source_text')) {
      context.handle(
        _sourceTextMeta,
        sourceText.isAcceptableOrUnknown(data['source_text']!, _sourceTextMeta),
      );
    }
    if (data.containsKey('straight')) {
      context.handle(
        _straightMeta,
        straight.isAcceptableOrUnknown(data['straight']!, _straightMeta),
      );
    }
    if (data.containsKey('line')) {
      context.handle(
        _lineMeta,
        line.isAcceptableOrUnknown(data['line']!, _lineMeta),
      );
    } else if (isInserting) {
      context.missing(_lineMeta);
    }
    if (data.containsKey('length_m')) {
      context.handle(
        _lengthMMeta,
        lengthM.isAcceptableOrUnknown(data['length_m']!, _lengthMMeta),
      );
    } else if (isInserting) {
      context.missing(_lengthMMeta);
    }
    if (data.containsKey('min_lat')) {
      context.handle(
        _minLatMeta,
        minLat.isAcceptableOrUnknown(data['min_lat']!, _minLatMeta),
      );
    } else if (isInserting) {
      context.missing(_minLatMeta);
    }
    if (data.containsKey('min_lon')) {
      context.handle(
        _minLonMeta,
        minLon.isAcceptableOrUnknown(data['min_lon']!, _minLonMeta),
      );
    } else if (isInserting) {
      context.missing(_minLonMeta);
    }
    if (data.containsKey('max_lat')) {
      context.handle(
        _maxLatMeta,
        maxLat.isAcceptableOrUnknown(data['max_lat']!, _maxLatMeta),
      );
    } else if (isInserting) {
      context.missing(_maxLatMeta);
    }
    if (data.containsKey('max_lon')) {
      context.handle(
        _maxLonMeta,
        maxLon.isAcceptableOrUnknown(data['max_lon']!, _maxLonMeta),
      );
    } else if (isInserting) {
      context.missing(_maxLonMeta);
    }
    if (data.containsKey('heights')) {
      context.handle(
        _heightsMeta,
        heights.isAcceptableOrUnknown(data['heights']!, _heightsMeta),
      );
    }
    if (data.containsKey('height_step_m')) {
      context.handle(
        _heightStepMMeta,
        heightStepM.isAcceptableOrUnknown(
          data['height_step_m']!,
          _heightStepMMeta,
        ),
      );
    }
    if (data.containsKey('climb_m')) {
      context.handle(
        _climbMMeta,
        climbM.isAcceptableOrUnknown(data['climb_m']!, _climbMMeta),
      );
    }
    if (data.containsKey('descent_m')) {
      context.handle(
        _descentMMeta,
        descentM.isAcceptableOrUnknown(data['descent_m']!, _descentMMeta),
      );
    }
    if (data.containsKey('highest_m')) {
      context.handle(
        _highestMMeta,
        highestM.isAcceptableOrUnknown(data['highest_m']!, _highestMMeta),
      );
    }
    if (data.containsKey('lowest_m')) {
      context.handle(
        _lowestMMeta,
        lowestM.isAcceptableOrUnknown(data['lowest_m']!, _lowestMMeta),
      );
    }
    if (data.containsKey('heights_unknown_m')) {
      context.handle(
        _heightsUnknownMMeta,
        heightsUnknownM.isAcceptableOrUnknown(
          data['heights_unknown_m']!,
          _heightsUnknownMMeta,
        ),
      );
    }
    if (data.containsKey('heights_at_least')) {
      context.handle(
        _heightsAtLeastMeta,
        heightsAtLeast.isAcceptableOrUnknown(
          data['heights_at_least']!,
          _heightsAtLeastMeta,
        ),
      );
    }
    if (data.containsKey('heights_from')) {
      context.handle(
        _heightsFromMeta,
        heightsFrom.isAcceptableOrUnknown(
          data['heights_from']!,
          _heightsFromMeta,
        ),
      );
    }
    if (data.containsKey('cover_photo_id')) {
      context.handle(
        _coverPhotoIdMeta,
        coverPhotoId.isAcceptableOrUnknown(
          data['cover_photo_id']!,
          _coverPhotoIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrexRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrexRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      colour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}colour'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      sourceText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_text'],
      )!,
      straight: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}straight'],
      ),
      line: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}line'],
      )!,
      lengthM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}length_m'],
      )!,
      minLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}min_lat'],
      )!,
      minLon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}min_lon'],
      )!,
      maxLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_lat'],
      )!,
      maxLon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_lon'],
      )!,
      heights: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}heights'],
      ),
      heightStepM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}height_step_m'],
      )!,
      climbM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}climb_m'],
      ),
      descentM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}descent_m'],
      ),
      highestM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}highest_m'],
      ),
      lowestM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lowest_m'],
      ),
      heightsUnknownM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}heights_unknown_m'],
      ),
      heightsAtLeast: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}heights_at_least'],
      )!,
      heightsFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}heights_from'],
      )!,
      coverPhotoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_photo_id'],
      ),
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
    );
  }

  @override
  $TrexRowsTable createAlias(String alias) {
    return $TrexRowsTable(attachedDatabase, alias);
  }
}

class TrexRow extends DataClass implements Insertable<TrexRow> {
  final String id;
  final String name;
  final String notes;
  final int colour;

  /// Where it came from: gpx, trax, built, found or radio.
  final String source;

  /// The file's name and its author, copyright and link lines, or the
  /// sender's name.
  final String sourceText;

  /// The line's edges that run straight, off paths, as
  /// `TrexLine.encodeStraight` stores them; null when none do.
  final Uint8List? straight;
  final Uint8List line;
  final double lengthM;
  final double minLat;
  final double minLon;
  final double maxLat;
  final double maxLon;

  /// Null until worked out from the contours packs.
  final Uint8List? heights;
  final double heightStepM;
  final double? climbM;
  final double? descentM;
  final double? highestM;
  final double? lowestM;
  final double? heightsUnknownM;
  final bool heightsAtLeast;

  /// The contours packs the heights came from, so a newer pack starts the
  /// sum again.
  final String heightsFrom;

  /// The photo its card shows; null for the picture of its line.
  final String? coverPhotoId;
  final int createdAtMs;
  final int updatedAtMs;
  const TrexRow({
    required this.id,
    required this.name,
    required this.notes,
    required this.colour,
    required this.source,
    required this.sourceText,
    this.straight,
    required this.line,
    required this.lengthM,
    required this.minLat,
    required this.minLon,
    required this.maxLat,
    required this.maxLon,
    this.heights,
    required this.heightStepM,
    this.climbM,
    this.descentM,
    this.highestM,
    this.lowestM,
    this.heightsUnknownM,
    required this.heightsAtLeast,
    required this.heightsFrom,
    this.coverPhotoId,
    required this.createdAtMs,
    required this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['notes'] = Variable<String>(notes);
    map['colour'] = Variable<int>(colour);
    map['source'] = Variable<String>(source);
    map['source_text'] = Variable<String>(sourceText);
    if (!nullToAbsent || straight != null) {
      map['straight'] = Variable<Uint8List>(straight);
    }
    map['line'] = Variable<Uint8List>(line);
    map['length_m'] = Variable<double>(lengthM);
    map['min_lat'] = Variable<double>(minLat);
    map['min_lon'] = Variable<double>(minLon);
    map['max_lat'] = Variable<double>(maxLat);
    map['max_lon'] = Variable<double>(maxLon);
    if (!nullToAbsent || heights != null) {
      map['heights'] = Variable<Uint8List>(heights);
    }
    map['height_step_m'] = Variable<double>(heightStepM);
    if (!nullToAbsent || climbM != null) {
      map['climb_m'] = Variable<double>(climbM);
    }
    if (!nullToAbsent || descentM != null) {
      map['descent_m'] = Variable<double>(descentM);
    }
    if (!nullToAbsent || highestM != null) {
      map['highest_m'] = Variable<double>(highestM);
    }
    if (!nullToAbsent || lowestM != null) {
      map['lowest_m'] = Variable<double>(lowestM);
    }
    if (!nullToAbsent || heightsUnknownM != null) {
      map['heights_unknown_m'] = Variable<double>(heightsUnknownM);
    }
    map['heights_at_least'] = Variable<bool>(heightsAtLeast);
    map['heights_from'] = Variable<String>(heightsFrom);
    if (!nullToAbsent || coverPhotoId != null) {
      map['cover_photo_id'] = Variable<String>(coverPhotoId);
    }
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  TrexRowsCompanion toCompanion(bool nullToAbsent) {
    return TrexRowsCompanion(
      id: Value(id),
      name: Value(name),
      notes: Value(notes),
      colour: Value(colour),
      source: Value(source),
      sourceText: Value(sourceText),
      straight: straight == null && nullToAbsent
          ? const Value.absent()
          : Value(straight),
      line: Value(line),
      lengthM: Value(lengthM),
      minLat: Value(minLat),
      minLon: Value(minLon),
      maxLat: Value(maxLat),
      maxLon: Value(maxLon),
      heights: heights == null && nullToAbsent
          ? const Value.absent()
          : Value(heights),
      heightStepM: Value(heightStepM),
      climbM: climbM == null && nullToAbsent
          ? const Value.absent()
          : Value(climbM),
      descentM: descentM == null && nullToAbsent
          ? const Value.absent()
          : Value(descentM),
      highestM: highestM == null && nullToAbsent
          ? const Value.absent()
          : Value(highestM),
      lowestM: lowestM == null && nullToAbsent
          ? const Value.absent()
          : Value(lowestM),
      heightsUnknownM: heightsUnknownM == null && nullToAbsent
          ? const Value.absent()
          : Value(heightsUnknownM),
      heightsAtLeast: Value(heightsAtLeast),
      heightsFrom: Value(heightsFrom),
      coverPhotoId: coverPhotoId == null && nullToAbsent
          ? const Value.absent()
          : Value(coverPhotoId),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory TrexRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrexRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      notes: serializer.fromJson<String>(json['notes']),
      colour: serializer.fromJson<int>(json['colour']),
      source: serializer.fromJson<String>(json['source']),
      sourceText: serializer.fromJson<String>(json['sourceText']),
      straight: serializer.fromJson<Uint8List?>(json['straight']),
      line: serializer.fromJson<Uint8List>(json['line']),
      lengthM: serializer.fromJson<double>(json['lengthM']),
      minLat: serializer.fromJson<double>(json['minLat']),
      minLon: serializer.fromJson<double>(json['minLon']),
      maxLat: serializer.fromJson<double>(json['maxLat']),
      maxLon: serializer.fromJson<double>(json['maxLon']),
      heights: serializer.fromJson<Uint8List?>(json['heights']),
      heightStepM: serializer.fromJson<double>(json['heightStepM']),
      climbM: serializer.fromJson<double?>(json['climbM']),
      descentM: serializer.fromJson<double?>(json['descentM']),
      highestM: serializer.fromJson<double?>(json['highestM']),
      lowestM: serializer.fromJson<double?>(json['lowestM']),
      heightsUnknownM: serializer.fromJson<double?>(json['heightsUnknownM']),
      heightsAtLeast: serializer.fromJson<bool>(json['heightsAtLeast']),
      heightsFrom: serializer.fromJson<String>(json['heightsFrom']),
      coverPhotoId: serializer.fromJson<String?>(json['coverPhotoId']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'notes': serializer.toJson<String>(notes),
      'colour': serializer.toJson<int>(colour),
      'source': serializer.toJson<String>(source),
      'sourceText': serializer.toJson<String>(sourceText),
      'straight': serializer.toJson<Uint8List?>(straight),
      'line': serializer.toJson<Uint8List>(line),
      'lengthM': serializer.toJson<double>(lengthM),
      'minLat': serializer.toJson<double>(minLat),
      'minLon': serializer.toJson<double>(minLon),
      'maxLat': serializer.toJson<double>(maxLat),
      'maxLon': serializer.toJson<double>(maxLon),
      'heights': serializer.toJson<Uint8List?>(heights),
      'heightStepM': serializer.toJson<double>(heightStepM),
      'climbM': serializer.toJson<double?>(climbM),
      'descentM': serializer.toJson<double?>(descentM),
      'highestM': serializer.toJson<double?>(highestM),
      'lowestM': serializer.toJson<double?>(lowestM),
      'heightsUnknownM': serializer.toJson<double?>(heightsUnknownM),
      'heightsAtLeast': serializer.toJson<bool>(heightsAtLeast),
      'heightsFrom': serializer.toJson<String>(heightsFrom),
      'coverPhotoId': serializer.toJson<String?>(coverPhotoId),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  TrexRow copyWith({
    String? id,
    String? name,
    String? notes,
    int? colour,
    String? source,
    String? sourceText,
    Value<Uint8List?> straight = const Value.absent(),
    Uint8List? line,
    double? lengthM,
    double? minLat,
    double? minLon,
    double? maxLat,
    double? maxLon,
    Value<Uint8List?> heights = const Value.absent(),
    double? heightStepM,
    Value<double?> climbM = const Value.absent(),
    Value<double?> descentM = const Value.absent(),
    Value<double?> highestM = const Value.absent(),
    Value<double?> lowestM = const Value.absent(),
    Value<double?> heightsUnknownM = const Value.absent(),
    bool? heightsAtLeast,
    String? heightsFrom,
    Value<String?> coverPhotoId = const Value.absent(),
    int? createdAtMs,
    int? updatedAtMs,
  }) => TrexRow(
    id: id ?? this.id,
    name: name ?? this.name,
    notes: notes ?? this.notes,
    colour: colour ?? this.colour,
    source: source ?? this.source,
    sourceText: sourceText ?? this.sourceText,
    straight: straight.present ? straight.value : this.straight,
    line: line ?? this.line,
    lengthM: lengthM ?? this.lengthM,
    minLat: minLat ?? this.minLat,
    minLon: minLon ?? this.minLon,
    maxLat: maxLat ?? this.maxLat,
    maxLon: maxLon ?? this.maxLon,
    heights: heights.present ? heights.value : this.heights,
    heightStepM: heightStepM ?? this.heightStepM,
    climbM: climbM.present ? climbM.value : this.climbM,
    descentM: descentM.present ? descentM.value : this.descentM,
    highestM: highestM.present ? highestM.value : this.highestM,
    lowestM: lowestM.present ? lowestM.value : this.lowestM,
    heightsUnknownM: heightsUnknownM.present
        ? heightsUnknownM.value
        : this.heightsUnknownM,
    heightsAtLeast: heightsAtLeast ?? this.heightsAtLeast,
    heightsFrom: heightsFrom ?? this.heightsFrom,
    coverPhotoId: coverPhotoId.present ? coverPhotoId.value : this.coverPhotoId,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );
  TrexRow copyWithCompanion(TrexRowsCompanion data) {
    return TrexRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      notes: data.notes.present ? data.notes.value : this.notes,
      colour: data.colour.present ? data.colour.value : this.colour,
      source: data.source.present ? data.source.value : this.source,
      sourceText: data.sourceText.present
          ? data.sourceText.value
          : this.sourceText,
      straight: data.straight.present ? data.straight.value : this.straight,
      line: data.line.present ? data.line.value : this.line,
      lengthM: data.lengthM.present ? data.lengthM.value : this.lengthM,
      minLat: data.minLat.present ? data.minLat.value : this.minLat,
      minLon: data.minLon.present ? data.minLon.value : this.minLon,
      maxLat: data.maxLat.present ? data.maxLat.value : this.maxLat,
      maxLon: data.maxLon.present ? data.maxLon.value : this.maxLon,
      heights: data.heights.present ? data.heights.value : this.heights,
      heightStepM: data.heightStepM.present
          ? data.heightStepM.value
          : this.heightStepM,
      climbM: data.climbM.present ? data.climbM.value : this.climbM,
      descentM: data.descentM.present ? data.descentM.value : this.descentM,
      highestM: data.highestM.present ? data.highestM.value : this.highestM,
      lowestM: data.lowestM.present ? data.lowestM.value : this.lowestM,
      heightsUnknownM: data.heightsUnknownM.present
          ? data.heightsUnknownM.value
          : this.heightsUnknownM,
      heightsAtLeast: data.heightsAtLeast.present
          ? data.heightsAtLeast.value
          : this.heightsAtLeast,
      heightsFrom: data.heightsFrom.present
          ? data.heightsFrom.value
          : this.heightsFrom,
      coverPhotoId: data.coverPhotoId.present
          ? data.coverPhotoId.value
          : this.coverPhotoId,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrexRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('notes: $notes, ')
          ..write('colour: $colour, ')
          ..write('source: $source, ')
          ..write('sourceText: $sourceText, ')
          ..write('straight: $straight, ')
          ..write('line: $line, ')
          ..write('lengthM: $lengthM, ')
          ..write('minLat: $minLat, ')
          ..write('minLon: $minLon, ')
          ..write('maxLat: $maxLat, ')
          ..write('maxLon: $maxLon, ')
          ..write('heights: $heights, ')
          ..write('heightStepM: $heightStepM, ')
          ..write('climbM: $climbM, ')
          ..write('descentM: $descentM, ')
          ..write('highestM: $highestM, ')
          ..write('lowestM: $lowestM, ')
          ..write('heightsUnknownM: $heightsUnknownM, ')
          ..write('heightsAtLeast: $heightsAtLeast, ')
          ..write('heightsFrom: $heightsFrom, ')
          ..write('coverPhotoId: $coverPhotoId, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    name,
    notes,
    colour,
    source,
    sourceText,
    $driftBlobEquality.hash(straight),
    $driftBlobEquality.hash(line),
    lengthM,
    minLat,
    minLon,
    maxLat,
    maxLon,
    $driftBlobEquality.hash(heights),
    heightStepM,
    climbM,
    descentM,
    highestM,
    lowestM,
    heightsUnknownM,
    heightsAtLeast,
    heightsFrom,
    coverPhotoId,
    createdAtMs,
    updatedAtMs,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrexRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.notes == this.notes &&
          other.colour == this.colour &&
          other.source == this.source &&
          other.sourceText == this.sourceText &&
          $driftBlobEquality.equals(other.straight, this.straight) &&
          $driftBlobEquality.equals(other.line, this.line) &&
          other.lengthM == this.lengthM &&
          other.minLat == this.minLat &&
          other.minLon == this.minLon &&
          other.maxLat == this.maxLat &&
          other.maxLon == this.maxLon &&
          $driftBlobEquality.equals(other.heights, this.heights) &&
          other.heightStepM == this.heightStepM &&
          other.climbM == this.climbM &&
          other.descentM == this.descentM &&
          other.highestM == this.highestM &&
          other.lowestM == this.lowestM &&
          other.heightsUnknownM == this.heightsUnknownM &&
          other.heightsAtLeast == this.heightsAtLeast &&
          other.heightsFrom == this.heightsFrom &&
          other.coverPhotoId == this.coverPhotoId &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs);
}

class TrexRowsCompanion extends UpdateCompanion<TrexRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> notes;
  final Value<int> colour;
  final Value<String> source;
  final Value<String> sourceText;
  final Value<Uint8List?> straight;
  final Value<Uint8List> line;
  final Value<double> lengthM;
  final Value<double> minLat;
  final Value<double> minLon;
  final Value<double> maxLat;
  final Value<double> maxLon;
  final Value<Uint8List?> heights;
  final Value<double> heightStepM;
  final Value<double?> climbM;
  final Value<double?> descentM;
  final Value<double?> highestM;
  final Value<double?> lowestM;
  final Value<double?> heightsUnknownM;
  final Value<bool> heightsAtLeast;
  final Value<String> heightsFrom;
  final Value<String?> coverPhotoId;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const TrexRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.notes = const Value.absent(),
    this.colour = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceText = const Value.absent(),
    this.straight = const Value.absent(),
    this.line = const Value.absent(),
    this.lengthM = const Value.absent(),
    this.minLat = const Value.absent(),
    this.minLon = const Value.absent(),
    this.maxLat = const Value.absent(),
    this.maxLon = const Value.absent(),
    this.heights = const Value.absent(),
    this.heightStepM = const Value.absent(),
    this.climbM = const Value.absent(),
    this.descentM = const Value.absent(),
    this.highestM = const Value.absent(),
    this.lowestM = const Value.absent(),
    this.heightsUnknownM = const Value.absent(),
    this.heightsAtLeast = const Value.absent(),
    this.heightsFrom = const Value.absent(),
    this.coverPhotoId = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrexRowsCompanion.insert({
    required String id,
    required String name,
    this.notes = const Value.absent(),
    required int colour,
    required String source,
    this.sourceText = const Value.absent(),
    this.straight = const Value.absent(),
    required Uint8List line,
    required double lengthM,
    required double minLat,
    required double minLon,
    required double maxLat,
    required double maxLon,
    this.heights = const Value.absent(),
    this.heightStepM = const Value.absent(),
    this.climbM = const Value.absent(),
    this.descentM = const Value.absent(),
    this.highestM = const Value.absent(),
    this.lowestM = const Value.absent(),
    this.heightsUnknownM = const Value.absent(),
    this.heightsAtLeast = const Value.absent(),
    this.heightsFrom = const Value.absent(),
    this.coverPhotoId = const Value.absent(),
    required int createdAtMs,
    required int updatedAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       colour = Value(colour),
       source = Value(source),
       line = Value(line),
       lengthM = Value(lengthM),
       minLat = Value(minLat),
       minLon = Value(minLon),
       maxLat = Value(maxLat),
       maxLon = Value(maxLon),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<TrexRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? notes,
    Expression<int>? colour,
    Expression<String>? source,
    Expression<String>? sourceText,
    Expression<Uint8List>? straight,
    Expression<Uint8List>? line,
    Expression<double>? lengthM,
    Expression<double>? minLat,
    Expression<double>? minLon,
    Expression<double>? maxLat,
    Expression<double>? maxLon,
    Expression<Uint8List>? heights,
    Expression<double>? heightStepM,
    Expression<double>? climbM,
    Expression<double>? descentM,
    Expression<double>? highestM,
    Expression<double>? lowestM,
    Expression<double>? heightsUnknownM,
    Expression<bool>? heightsAtLeast,
    Expression<String>? heightsFrom,
    Expression<String>? coverPhotoId,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (notes != null) 'notes': notes,
      if (colour != null) 'colour': colour,
      if (source != null) 'source': source,
      if (sourceText != null) 'source_text': sourceText,
      if (straight != null) 'straight': straight,
      if (line != null) 'line': line,
      if (lengthM != null) 'length_m': lengthM,
      if (minLat != null) 'min_lat': minLat,
      if (minLon != null) 'min_lon': minLon,
      if (maxLat != null) 'max_lat': maxLat,
      if (maxLon != null) 'max_lon': maxLon,
      if (heights != null) 'heights': heights,
      if (heightStepM != null) 'height_step_m': heightStepM,
      if (climbM != null) 'climb_m': climbM,
      if (descentM != null) 'descent_m': descentM,
      if (highestM != null) 'highest_m': highestM,
      if (lowestM != null) 'lowest_m': lowestM,
      if (heightsUnknownM != null) 'heights_unknown_m': heightsUnknownM,
      if (heightsAtLeast != null) 'heights_at_least': heightsAtLeast,
      if (heightsFrom != null) 'heights_from': heightsFrom,
      if (coverPhotoId != null) 'cover_photo_id': coverPhotoId,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrexRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? notes,
    Value<int>? colour,
    Value<String>? source,
    Value<String>? sourceText,
    Value<Uint8List?>? straight,
    Value<Uint8List>? line,
    Value<double>? lengthM,
    Value<double>? minLat,
    Value<double>? minLon,
    Value<double>? maxLat,
    Value<double>? maxLon,
    Value<Uint8List?>? heights,
    Value<double>? heightStepM,
    Value<double?>? climbM,
    Value<double?>? descentM,
    Value<double?>? highestM,
    Value<double?>? lowestM,
    Value<double?>? heightsUnknownM,
    Value<bool>? heightsAtLeast,
    Value<String>? heightsFrom,
    Value<String?>? coverPhotoId,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int>? rowid,
  }) {
    return TrexRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      notes: notes ?? this.notes,
      colour: colour ?? this.colour,
      source: source ?? this.source,
      sourceText: sourceText ?? this.sourceText,
      straight: straight ?? this.straight,
      line: line ?? this.line,
      lengthM: lengthM ?? this.lengthM,
      minLat: minLat ?? this.minLat,
      minLon: minLon ?? this.minLon,
      maxLat: maxLat ?? this.maxLat,
      maxLon: maxLon ?? this.maxLon,
      heights: heights ?? this.heights,
      heightStepM: heightStepM ?? this.heightStepM,
      climbM: climbM ?? this.climbM,
      descentM: descentM ?? this.descentM,
      highestM: highestM ?? this.highestM,
      lowestM: lowestM ?? this.lowestM,
      heightsUnknownM: heightsUnknownM ?? this.heightsUnknownM,
      heightsAtLeast: heightsAtLeast ?? this.heightsAtLeast,
      heightsFrom: heightsFrom ?? this.heightsFrom,
      coverPhotoId: coverPhotoId ?? this.coverPhotoId,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (colour.present) {
      map['colour'] = Variable<int>(colour.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (sourceText.present) {
      map['source_text'] = Variable<String>(sourceText.value);
    }
    if (straight.present) {
      map['straight'] = Variable<Uint8List>(straight.value);
    }
    if (line.present) {
      map['line'] = Variable<Uint8List>(line.value);
    }
    if (lengthM.present) {
      map['length_m'] = Variable<double>(lengthM.value);
    }
    if (minLat.present) {
      map['min_lat'] = Variable<double>(minLat.value);
    }
    if (minLon.present) {
      map['min_lon'] = Variable<double>(minLon.value);
    }
    if (maxLat.present) {
      map['max_lat'] = Variable<double>(maxLat.value);
    }
    if (maxLon.present) {
      map['max_lon'] = Variable<double>(maxLon.value);
    }
    if (heights.present) {
      map['heights'] = Variable<Uint8List>(heights.value);
    }
    if (heightStepM.present) {
      map['height_step_m'] = Variable<double>(heightStepM.value);
    }
    if (climbM.present) {
      map['climb_m'] = Variable<double>(climbM.value);
    }
    if (descentM.present) {
      map['descent_m'] = Variable<double>(descentM.value);
    }
    if (highestM.present) {
      map['highest_m'] = Variable<double>(highestM.value);
    }
    if (lowestM.present) {
      map['lowest_m'] = Variable<double>(lowestM.value);
    }
    if (heightsUnknownM.present) {
      map['heights_unknown_m'] = Variable<double>(heightsUnknownM.value);
    }
    if (heightsAtLeast.present) {
      map['heights_at_least'] = Variable<bool>(heightsAtLeast.value);
    }
    if (heightsFrom.present) {
      map['heights_from'] = Variable<String>(heightsFrom.value);
    }
    if (coverPhotoId.present) {
      map['cover_photo_id'] = Variable<String>(coverPhotoId.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrexRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('notes: $notes, ')
          ..write('colour: $colour, ')
          ..write('source: $source, ')
          ..write('sourceText: $sourceText, ')
          ..write('straight: $straight, ')
          ..write('line: $line, ')
          ..write('lengthM: $lengthM, ')
          ..write('minLat: $minLat, ')
          ..write('minLon: $minLon, ')
          ..write('maxLat: $maxLat, ')
          ..write('maxLon: $maxLon, ')
          ..write('heights: $heights, ')
          ..write('heightStepM: $heightStepM, ')
          ..write('climbM: $climbM, ')
          ..write('descentM: $descentM, ')
          ..write('highestM: $highestM, ')
          ..write('lowestM: $lowestM, ')
          ..write('heightsUnknownM: $heightsUnknownM, ')
          ..write('heightsAtLeast: $heightsAtLeast, ')
          ..write('heightsFrom: $heightsFrom, ')
          ..write('coverPhotoId: $coverPhotoId, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrexWaypointRowsTable extends TrexWaypointRows
    with TableInfo<$TrexWaypointRowsTable, TrexWaypointRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrexWaypointRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _trexIdMeta = const VerificationMeta('trexId');
  @override
  late final GeneratedColumn<String> trexId = GeneratedColumn<String>(
    'trex_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _symbolMeta = const VerificationMeta('symbol');
  @override
  late final GeneratedColumn<String> symbol = GeneratedColumn<String>(
    'symbol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lonMeta = const VerificationMeta('lon');
  @override
  late final GeneratedColumn<double> lon = GeneratedColumn<double>(
    'lon',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _alongMMeta = const VerificationMeta('alongM');
  @override
  late final GeneratedColumn<double> alongM = GeneratedColumn<double>(
    'along_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _offMMeta = const VerificationMeta('offM');
  @override
  late final GeneratedColumn<double> offM = GeneratedColumn<double>(
    'off_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    trexId,
    name,
    note,
    symbol,
    lat,
    lon,
    alongM,
    offM,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trex_waypoint_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrexWaypointRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('trex_id')) {
      context.handle(
        _trexIdMeta,
        trexId.isAcceptableOrUnknown(data['trex_id']!, _trexIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trexIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('symbol')) {
      context.handle(
        _symbolMeta,
        symbol.isAcceptableOrUnknown(data['symbol']!, _symbolMeta),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    } else if (isInserting) {
      context.missing(_latMeta);
    }
    if (data.containsKey('lon')) {
      context.handle(
        _lonMeta,
        lon.isAcceptableOrUnknown(data['lon']!, _lonMeta),
      );
    } else if (isInserting) {
      context.missing(_lonMeta);
    }
    if (data.containsKey('along_m')) {
      context.handle(
        _alongMMeta,
        alongM.isAcceptableOrUnknown(data['along_m']!, _alongMMeta),
      );
    } else if (isInserting) {
      context.missing(_alongMMeta);
    }
    if (data.containsKey('off_m')) {
      context.handle(
        _offMMeta,
        offM.isAcceptableOrUnknown(data['off_m']!, _offMMeta),
      );
    } else if (isInserting) {
      context.missing(_offMMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrexWaypointRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrexWaypointRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      trexId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trex_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      symbol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symbol'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      )!,
      lon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lon'],
      )!,
      alongM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}along_m'],
      )!,
      offM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}off_m'],
      )!,
    );
  }

  @override
  $TrexWaypointRowsTable createAlias(String alias) {
    return $TrexWaypointRowsTable(attachedDatabase, alias);
  }
}

class TrexWaypointRow extends DataClass implements Insertable<TrexWaypointRow> {
  final int id;
  final String trexId;
  final String name;
  final String note;

  /// The GPX file's `sym`, which the app maps onto an icon.
  final String symbol;
  final double lat;
  final double lon;

  /// Metres from the start of the line to its point nearest the waypoint,
  /// and how far off the line the waypoint is.
  final double alongM;
  final double offM;
  const TrexWaypointRow({
    required this.id,
    required this.trexId,
    required this.name,
    required this.note,
    required this.symbol,
    required this.lat,
    required this.lon,
    required this.alongM,
    required this.offM,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['trex_id'] = Variable<String>(trexId);
    map['name'] = Variable<String>(name);
    map['note'] = Variable<String>(note);
    map['symbol'] = Variable<String>(symbol);
    map['lat'] = Variable<double>(lat);
    map['lon'] = Variable<double>(lon);
    map['along_m'] = Variable<double>(alongM);
    map['off_m'] = Variable<double>(offM);
    return map;
  }

  TrexWaypointRowsCompanion toCompanion(bool nullToAbsent) {
    return TrexWaypointRowsCompanion(
      id: Value(id),
      trexId: Value(trexId),
      name: Value(name),
      note: Value(note),
      symbol: Value(symbol),
      lat: Value(lat),
      lon: Value(lon),
      alongM: Value(alongM),
      offM: Value(offM),
    );
  }

  factory TrexWaypointRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrexWaypointRow(
      id: serializer.fromJson<int>(json['id']),
      trexId: serializer.fromJson<String>(json['trexId']),
      name: serializer.fromJson<String>(json['name']),
      note: serializer.fromJson<String>(json['note']),
      symbol: serializer.fromJson<String>(json['symbol']),
      lat: serializer.fromJson<double>(json['lat']),
      lon: serializer.fromJson<double>(json['lon']),
      alongM: serializer.fromJson<double>(json['alongM']),
      offM: serializer.fromJson<double>(json['offM']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'trexId': serializer.toJson<String>(trexId),
      'name': serializer.toJson<String>(name),
      'note': serializer.toJson<String>(note),
      'symbol': serializer.toJson<String>(symbol),
      'lat': serializer.toJson<double>(lat),
      'lon': serializer.toJson<double>(lon),
      'alongM': serializer.toJson<double>(alongM),
      'offM': serializer.toJson<double>(offM),
    };
  }

  TrexWaypointRow copyWith({
    int? id,
    String? trexId,
    String? name,
    String? note,
    String? symbol,
    double? lat,
    double? lon,
    double? alongM,
    double? offM,
  }) => TrexWaypointRow(
    id: id ?? this.id,
    trexId: trexId ?? this.trexId,
    name: name ?? this.name,
    note: note ?? this.note,
    symbol: symbol ?? this.symbol,
    lat: lat ?? this.lat,
    lon: lon ?? this.lon,
    alongM: alongM ?? this.alongM,
    offM: offM ?? this.offM,
  );
  TrexWaypointRow copyWithCompanion(TrexWaypointRowsCompanion data) {
    return TrexWaypointRow(
      id: data.id.present ? data.id.value : this.id,
      trexId: data.trexId.present ? data.trexId.value : this.trexId,
      name: data.name.present ? data.name.value : this.name,
      note: data.note.present ? data.note.value : this.note,
      symbol: data.symbol.present ? data.symbol.value : this.symbol,
      lat: data.lat.present ? data.lat.value : this.lat,
      lon: data.lon.present ? data.lon.value : this.lon,
      alongM: data.alongM.present ? data.alongM.value : this.alongM,
      offM: data.offM.present ? data.offM.value : this.offM,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrexWaypointRow(')
          ..write('id: $id, ')
          ..write('trexId: $trexId, ')
          ..write('name: $name, ')
          ..write('note: $note, ')
          ..write('symbol: $symbol, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('alongM: $alongM, ')
          ..write('offM: $offM')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, trexId, name, note, symbol, lat, lon, alongM, offM);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrexWaypointRow &&
          other.id == this.id &&
          other.trexId == this.trexId &&
          other.name == this.name &&
          other.note == this.note &&
          other.symbol == this.symbol &&
          other.lat == this.lat &&
          other.lon == this.lon &&
          other.alongM == this.alongM &&
          other.offM == this.offM);
}

class TrexWaypointRowsCompanion extends UpdateCompanion<TrexWaypointRow> {
  final Value<int> id;
  final Value<String> trexId;
  final Value<String> name;
  final Value<String> note;
  final Value<String> symbol;
  final Value<double> lat;
  final Value<double> lon;
  final Value<double> alongM;
  final Value<double> offM;
  const TrexWaypointRowsCompanion({
    this.id = const Value.absent(),
    this.trexId = const Value.absent(),
    this.name = const Value.absent(),
    this.note = const Value.absent(),
    this.symbol = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.alongM = const Value.absent(),
    this.offM = const Value.absent(),
  });
  TrexWaypointRowsCompanion.insert({
    this.id = const Value.absent(),
    required String trexId,
    this.name = const Value.absent(),
    this.note = const Value.absent(),
    this.symbol = const Value.absent(),
    required double lat,
    required double lon,
    required double alongM,
    required double offM,
  }) : trexId = Value(trexId),
       lat = Value(lat),
       lon = Value(lon),
       alongM = Value(alongM),
       offM = Value(offM);
  static Insertable<TrexWaypointRow> custom({
    Expression<int>? id,
    Expression<String>? trexId,
    Expression<String>? name,
    Expression<String>? note,
    Expression<String>? symbol,
    Expression<double>? lat,
    Expression<double>? lon,
    Expression<double>? alongM,
    Expression<double>? offM,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (trexId != null) 'trex_id': trexId,
      if (name != null) 'name': name,
      if (note != null) 'note': note,
      if (symbol != null) 'symbol': symbol,
      if (lat != null) 'lat': lat,
      if (lon != null) 'lon': lon,
      if (alongM != null) 'along_m': alongM,
      if (offM != null) 'off_m': offM,
    });
  }

  TrexWaypointRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? trexId,
    Value<String>? name,
    Value<String>? note,
    Value<String>? symbol,
    Value<double>? lat,
    Value<double>? lon,
    Value<double>? alongM,
    Value<double>? offM,
  }) {
    return TrexWaypointRowsCompanion(
      id: id ?? this.id,
      trexId: trexId ?? this.trexId,
      name: name ?? this.name,
      note: note ?? this.note,
      symbol: symbol ?? this.symbol,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      alongM: alongM ?? this.alongM,
      offM: offM ?? this.offM,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (trexId.present) {
      map['trex_id'] = Variable<String>(trexId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (symbol.present) {
      map['symbol'] = Variable<String>(symbol.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lon.present) {
      map['lon'] = Variable<double>(lon.value);
    }
    if (alongM.present) {
      map['along_m'] = Variable<double>(alongM.value);
    }
    if (offM.present) {
      map['off_m'] = Variable<double>(offM.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrexWaypointRowsCompanion(')
          ..write('id: $id, ')
          ..write('trexId: $trexId, ')
          ..write('name: $name, ')
          ..write('note: $note, ')
          ..write('symbol: $symbol, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('alongM: $alongM, ')
          ..write('offM: $offM')
          ..write(')'))
        .toString();
  }
}

class $TrexPhotoRowsTable extends TrexPhotoRows
    with TableInfo<$TrexPhotoRowsTable, TrexPhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrexPhotoRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trexIdMeta = const VerificationMeta('trexId');
  @override
  late final GeneratedColumn<String> trexId = GeneratedColumn<String>(
    'trex_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileMeta = const VerificationMeta('file');
  @override
  late final GeneratedColumn<String> file = GeneratedColumn<String>(
    'file',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _captionMeta = const VerificationMeta(
    'caption',
  );
  @override
  late final GeneratedColumn<String> caption = GeneratedColumn<String>(
    'caption',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lonMeta = const VerificationMeta('lon');
  @override
  late final GeneratedColumn<double> lon = GeneratedColumn<double>(
    'lon',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _alongMMeta = const VerificationMeta('alongM');
  @override
  late final GeneratedColumn<double> alongM = GeneratedColumn<double>(
    'along_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _offMMeta = const VerificationMeta('offM');
  @override
  late final GeneratedColumn<double> offM = GeneratedColumn<double>(
    'off_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    trexId,
    file,
    caption,
    lat,
    lon,
    alongM,
    offM,
    createdAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trex_photo_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrexPhotoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('trex_id')) {
      context.handle(
        _trexIdMeta,
        trexId.isAcceptableOrUnknown(data['trex_id']!, _trexIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trexIdMeta);
    }
    if (data.containsKey('file')) {
      context.handle(
        _fileMeta,
        file.isAcceptableOrUnknown(data['file']!, _fileMeta),
      );
    } else if (isInserting) {
      context.missing(_fileMeta);
    }
    if (data.containsKey('caption')) {
      context.handle(
        _captionMeta,
        caption.isAcceptableOrUnknown(data['caption']!, _captionMeta),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    } else if (isInserting) {
      context.missing(_latMeta);
    }
    if (data.containsKey('lon')) {
      context.handle(
        _lonMeta,
        lon.isAcceptableOrUnknown(data['lon']!, _lonMeta),
      );
    } else if (isInserting) {
      context.missing(_lonMeta);
    }
    if (data.containsKey('along_m')) {
      context.handle(
        _alongMMeta,
        alongM.isAcceptableOrUnknown(data['along_m']!, _alongMMeta),
      );
    } else if (isInserting) {
      context.missing(_alongMMeta);
    }
    if (data.containsKey('off_m')) {
      context.handle(
        _offMMeta,
        offM.isAcceptableOrUnknown(data['off_m']!, _offMMeta),
      );
    } else if (isInserting) {
      context.missing(_offMMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrexPhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrexPhotoRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      trexId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trex_id'],
      )!,
      file: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file'],
      )!,
      caption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}caption'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      )!,
      lon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lon'],
      )!,
      alongM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}along_m'],
      )!,
      offM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}off_m'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
    );
  }

  @override
  $TrexPhotoRowsTable createAlias(String alias) {
    return $TrexPhotoRowsTable(attachedDatabase, alias);
  }
}

class TrexPhotoRow extends DataClass implements Insertable<TrexPhotoRow> {
  final String id;
  final String trexId;

  /// Its file's name in trex_photos/.
  final String file;
  final String caption;
  final double lat;
  final double lon;

  /// Metres from the start of the line to its point nearest the photo,
  /// and how far off the line the photo is.
  final double alongM;
  final double offM;
  final int createdAtMs;
  const TrexPhotoRow({
    required this.id,
    required this.trexId,
    required this.file,
    required this.caption,
    required this.lat,
    required this.lon,
    required this.alongM,
    required this.offM,
    required this.createdAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['trex_id'] = Variable<String>(trexId);
    map['file'] = Variable<String>(file);
    map['caption'] = Variable<String>(caption);
    map['lat'] = Variable<double>(lat);
    map['lon'] = Variable<double>(lon);
    map['along_m'] = Variable<double>(alongM);
    map['off_m'] = Variable<double>(offM);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    return map;
  }

  TrexPhotoRowsCompanion toCompanion(bool nullToAbsent) {
    return TrexPhotoRowsCompanion(
      id: Value(id),
      trexId: Value(trexId),
      file: Value(file),
      caption: Value(caption),
      lat: Value(lat),
      lon: Value(lon),
      alongM: Value(alongM),
      offM: Value(offM),
      createdAtMs: Value(createdAtMs),
    );
  }

  factory TrexPhotoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrexPhotoRow(
      id: serializer.fromJson<String>(json['id']),
      trexId: serializer.fromJson<String>(json['trexId']),
      file: serializer.fromJson<String>(json['file']),
      caption: serializer.fromJson<String>(json['caption']),
      lat: serializer.fromJson<double>(json['lat']),
      lon: serializer.fromJson<double>(json['lon']),
      alongM: serializer.fromJson<double>(json['alongM']),
      offM: serializer.fromJson<double>(json['offM']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'trexId': serializer.toJson<String>(trexId),
      'file': serializer.toJson<String>(file),
      'caption': serializer.toJson<String>(caption),
      'lat': serializer.toJson<double>(lat),
      'lon': serializer.toJson<double>(lon),
      'alongM': serializer.toJson<double>(alongM),
      'offM': serializer.toJson<double>(offM),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
    };
  }

  TrexPhotoRow copyWith({
    String? id,
    String? trexId,
    String? file,
    String? caption,
    double? lat,
    double? lon,
    double? alongM,
    double? offM,
    int? createdAtMs,
  }) => TrexPhotoRow(
    id: id ?? this.id,
    trexId: trexId ?? this.trexId,
    file: file ?? this.file,
    caption: caption ?? this.caption,
    lat: lat ?? this.lat,
    lon: lon ?? this.lon,
    alongM: alongM ?? this.alongM,
    offM: offM ?? this.offM,
    createdAtMs: createdAtMs ?? this.createdAtMs,
  );
  TrexPhotoRow copyWithCompanion(TrexPhotoRowsCompanion data) {
    return TrexPhotoRow(
      id: data.id.present ? data.id.value : this.id,
      trexId: data.trexId.present ? data.trexId.value : this.trexId,
      file: data.file.present ? data.file.value : this.file,
      caption: data.caption.present ? data.caption.value : this.caption,
      lat: data.lat.present ? data.lat.value : this.lat,
      lon: data.lon.present ? data.lon.value : this.lon,
      alongM: data.alongM.present ? data.alongM.value : this.alongM,
      offM: data.offM.present ? data.offM.value : this.offM,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrexPhotoRow(')
          ..write('id: $id, ')
          ..write('trexId: $trexId, ')
          ..write('file: $file, ')
          ..write('caption: $caption, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('alongM: $alongM, ')
          ..write('offM: $offM, ')
          ..write('createdAtMs: $createdAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    trexId,
    file,
    caption,
    lat,
    lon,
    alongM,
    offM,
    createdAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrexPhotoRow &&
          other.id == this.id &&
          other.trexId == this.trexId &&
          other.file == this.file &&
          other.caption == this.caption &&
          other.lat == this.lat &&
          other.lon == this.lon &&
          other.alongM == this.alongM &&
          other.offM == this.offM &&
          other.createdAtMs == this.createdAtMs);
}

class TrexPhotoRowsCompanion extends UpdateCompanion<TrexPhotoRow> {
  final Value<String> id;
  final Value<String> trexId;
  final Value<String> file;
  final Value<String> caption;
  final Value<double> lat;
  final Value<double> lon;
  final Value<double> alongM;
  final Value<double> offM;
  final Value<int> createdAtMs;
  final Value<int> rowid;
  const TrexPhotoRowsCompanion({
    this.id = const Value.absent(),
    this.trexId = const Value.absent(),
    this.file = const Value.absent(),
    this.caption = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.alongM = const Value.absent(),
    this.offM = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrexPhotoRowsCompanion.insert({
    required String id,
    required String trexId,
    required String file,
    this.caption = const Value.absent(),
    required double lat,
    required double lon,
    required double alongM,
    required double offM,
    required int createdAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       trexId = Value(trexId),
       file = Value(file),
       lat = Value(lat),
       lon = Value(lon),
       alongM = Value(alongM),
       offM = Value(offM),
       createdAtMs = Value(createdAtMs);
  static Insertable<TrexPhotoRow> custom({
    Expression<String>? id,
    Expression<String>? trexId,
    Expression<String>? file,
    Expression<String>? caption,
    Expression<double>? lat,
    Expression<double>? lon,
    Expression<double>? alongM,
    Expression<double>? offM,
    Expression<int>? createdAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (trexId != null) 'trex_id': trexId,
      if (file != null) 'file': file,
      if (caption != null) 'caption': caption,
      if (lat != null) 'lat': lat,
      if (lon != null) 'lon': lon,
      if (alongM != null) 'along_m': alongM,
      if (offM != null) 'off_m': offM,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrexPhotoRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? trexId,
    Value<String>? file,
    Value<String>? caption,
    Value<double>? lat,
    Value<double>? lon,
    Value<double>? alongM,
    Value<double>? offM,
    Value<int>? createdAtMs,
    Value<int>? rowid,
  }) {
    return TrexPhotoRowsCompanion(
      id: id ?? this.id,
      trexId: trexId ?? this.trexId,
      file: file ?? this.file,
      caption: caption ?? this.caption,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      alongM: alongM ?? this.alongM,
      offM: offM ?? this.offM,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (trexId.present) {
      map['trex_id'] = Variable<String>(trexId.value);
    }
    if (file.present) {
      map['file'] = Variable<String>(file.value);
    }
    if (caption.present) {
      map['caption'] = Variable<String>(caption.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lon.present) {
      map['lon'] = Variable<double>(lon.value);
    }
    if (alongM.present) {
      map['along_m'] = Variable<double>(alongM.value);
    }
    if (offM.present) {
      map['off_m'] = Variable<double>(offM.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrexPhotoRowsCompanion(')
          ..write('id: $id, ')
          ..write('trexId: $trexId, ')
          ..write('file: $file, ')
          ..write('caption: $caption, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('alongM: $alongM, ')
          ..write('offM: $offM, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ChannelMessageRowsTable channelMessageRows =
      $ChannelMessageRowsTable(this);
  late final $ContactMessageRowsTable contactMessageRows =
      $ContactMessageRowsTable(this);
  late final $ChannelReadMarksTable channelReadMarks = $ChannelReadMarksTable(
    this,
  );
  late final $ContactReadMarksTable contactReadMarks = $ContactReadMarksTable(
    this,
  );
  late final $ContactRowsTable contactRows = $ContactRowsTable(this);
  late final $DiscoveredContactRowsTable discoveredContactRows =
      $DiscoveredContactRowsTable(this);
  late final $CachedChannelRowsTable cachedChannelRows =
      $CachedChannelRowsTable(this);
  late final $ContactNoteRowsTable contactNoteRows = $ContactNoteRowsTable(
    this,
  );
  late final $CompanionRowsTable companionRows = $CompanionRowsTable(this);
  late final $ConversationClearRowsTable conversationClearRows =
      $ConversationClearRowsTable(this);
  late final $MessageDeleteRowsTable messageDeleteRows =
      $MessageDeleteRowsTable(this);
  late final $TrexRowsTable trexRows = $TrexRowsTable(this);
  late final $TrexWaypointRowsTable trexWaypointRows = $TrexWaypointRowsTable(
    this,
  );
  late final $TrexPhotoRowsTable trexPhotoRows = $TrexPhotoRowsTable(this);
  late final Index idxChannelPacketHash = Index(
    'idx_channel_packet_hash',
    'CREATE INDEX idx_channel_packet_hash ON channel_message_rows (node_scope, channel_id_key, packet_hash)',
  );
  late final Index idxChannelArrival = Index(
    'idx_channel_arrival',
    'CREATE INDEX idx_channel_arrival ON channel_message_rows (node_scope, channel_id_key, received_at_us)',
  );
  late final Index idxChannelShownOrder = Index(
    'idx_channel_shown_order',
    'CREATE INDEX idx_channel_shown_order ON channel_message_rows (node_scope, channel_id_key, timestamp_ms, received_at_us)',
  );
  late final Index idxContactArrival = Index(
    'idx_contact_arrival',
    'CREATE INDEX idx_contact_arrival ON contact_message_rows (node_scope, contact_key, received_at_us)',
  );
  late final Index idxTrexWaypointTrex = Index(
    'idx_trex_waypoint_trex',
    'CREATE INDEX idx_trex_waypoint_trex ON trex_waypoint_rows (trex_id, along_m)',
  );
  late final Index idxTrexPhotoTrex = Index(
    'idx_trex_photo_trex',
    'CREATE INDEX idx_trex_photo_trex ON trex_photo_rows (trex_id, along_m)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    channelMessageRows,
    contactMessageRows,
    channelReadMarks,
    contactReadMarks,
    contactRows,
    discoveredContactRows,
    cachedChannelRows,
    contactNoteRows,
    companionRows,
    conversationClearRows,
    messageDeleteRows,
    trexRows,
    trexWaypointRows,
    trexPhotoRows,
    idxChannelPacketHash,
    idxChannelArrival,
    idxChannelShownOrder,
    idxContactArrival,
    idxTrexWaypointTrex,
    idxTrexPhotoTrex,
  ];
}

typedef $$ChannelMessageRowsTableCreateCompanionBuilder =
    ChannelMessageRowsCompanion Function({
      Value<int> id,
      required String nodeScope,
      required String channelIdKey,
      required String messageId,
      required int timestampMs,
      Value<int> receivedAtUs,
      Value<String?> packetHash,
      Value<bool> isOutgoing,
      Value<bool> unreadEligible,
      required String payload,
      Value<int?> wireSecs,
      Value<String?> senderName,
      Value<String?> textKey,
      Value<int> msgKind,
      Value<String?> photoKey,
    });
typedef $$ChannelMessageRowsTableUpdateCompanionBuilder =
    ChannelMessageRowsCompanion Function({
      Value<int> id,
      Value<String> nodeScope,
      Value<String> channelIdKey,
      Value<String> messageId,
      Value<int> timestampMs,
      Value<int> receivedAtUs,
      Value<String?> packetHash,
      Value<bool> isOutgoing,
      Value<bool> unreadEligible,
      Value<String> payload,
      Value<int?> wireSecs,
      Value<String?> senderName,
      Value<String?> textKey,
      Value<int> msgKind,
      Value<String?> photoKey,
    });

class $$ChannelMessageRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ChannelMessageRowsTable> {
  $$ChannelMessageRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nodeScope => $composableBuilder(
    column: $table.nodeScope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get channelIdKey => $composableBuilder(
    column: $table.channelIdKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timestampMs => $composableBuilder(
    column: $table.timestampMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get receivedAtUs => $composableBuilder(
    column: $table.receivedAtUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packetHash => $composableBuilder(
    column: $table.packetHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOutgoing => $composableBuilder(
    column: $table.isOutgoing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get unreadEligible => $composableBuilder(
    column: $table.unreadEligible,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wireSecs => $composableBuilder(
    column: $table.wireSecs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderName => $composableBuilder(
    column: $table.senderName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textKey => $composableBuilder(
    column: $table.textKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get msgKind => $composableBuilder(
    column: $table.msgKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoKey => $composableBuilder(
    column: $table.photoKey,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChannelMessageRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChannelMessageRowsTable> {
  $$ChannelMessageRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nodeScope => $composableBuilder(
    column: $table.nodeScope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get channelIdKey => $composableBuilder(
    column: $table.channelIdKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timestampMs => $composableBuilder(
    column: $table.timestampMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get receivedAtUs => $composableBuilder(
    column: $table.receivedAtUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packetHash => $composableBuilder(
    column: $table.packetHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOutgoing => $composableBuilder(
    column: $table.isOutgoing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get unreadEligible => $composableBuilder(
    column: $table.unreadEligible,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wireSecs => $composableBuilder(
    column: $table.wireSecs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderName => $composableBuilder(
    column: $table.senderName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textKey => $composableBuilder(
    column: $table.textKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get msgKind => $composableBuilder(
    column: $table.msgKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoKey => $composableBuilder(
    column: $table.photoKey,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChannelMessageRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChannelMessageRowsTable> {
  $$ChannelMessageRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nodeScope =>
      $composableBuilder(column: $table.nodeScope, builder: (column) => column);

  GeneratedColumn<String> get channelIdKey => $composableBuilder(
    column: $table.channelIdKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get messageId =>
      $composableBuilder(column: $table.messageId, builder: (column) => column);

  GeneratedColumn<int> get timestampMs => $composableBuilder(
    column: $table.timestampMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get receivedAtUs => $composableBuilder(
    column: $table.receivedAtUs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get packetHash => $composableBuilder(
    column: $table.packetHash,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isOutgoing => $composableBuilder(
    column: $table.isOutgoing,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get unreadEligible => $composableBuilder(
    column: $table.unreadEligible,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get wireSecs =>
      $composableBuilder(column: $table.wireSecs, builder: (column) => column);

  GeneratedColumn<String> get senderName => $composableBuilder(
    column: $table.senderName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textKey =>
      $composableBuilder(column: $table.textKey, builder: (column) => column);

  GeneratedColumn<int> get msgKind =>
      $composableBuilder(column: $table.msgKind, builder: (column) => column);

  GeneratedColumn<String> get photoKey =>
      $composableBuilder(column: $table.photoKey, builder: (column) => column);
}

class $$ChannelMessageRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChannelMessageRowsTable,
          ChannelMessageRow,
          $$ChannelMessageRowsTableFilterComposer,
          $$ChannelMessageRowsTableOrderingComposer,
          $$ChannelMessageRowsTableAnnotationComposer,
          $$ChannelMessageRowsTableCreateCompanionBuilder,
          $$ChannelMessageRowsTableUpdateCompanionBuilder,
          (
            ChannelMessageRow,
            BaseReferences<
              _$AppDatabase,
              $ChannelMessageRowsTable,
              ChannelMessageRow
            >,
          ),
          ChannelMessageRow,
          PrefetchHooks Function()
        > {
  $$ChannelMessageRowsTableTableManager(
    _$AppDatabase db,
    $ChannelMessageRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChannelMessageRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChannelMessageRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChannelMessageRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nodeScope = const Value.absent(),
                Value<String> channelIdKey = const Value.absent(),
                Value<String> messageId = const Value.absent(),
                Value<int> timestampMs = const Value.absent(),
                Value<int> receivedAtUs = const Value.absent(),
                Value<String?> packetHash = const Value.absent(),
                Value<bool> isOutgoing = const Value.absent(),
                Value<bool> unreadEligible = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int?> wireSecs = const Value.absent(),
                Value<String?> senderName = const Value.absent(),
                Value<String?> textKey = const Value.absent(),
                Value<int> msgKind = const Value.absent(),
                Value<String?> photoKey = const Value.absent(),
              }) => ChannelMessageRowsCompanion(
                id: id,
                nodeScope: nodeScope,
                channelIdKey: channelIdKey,
                messageId: messageId,
                timestampMs: timestampMs,
                receivedAtUs: receivedAtUs,
                packetHash: packetHash,
                isOutgoing: isOutgoing,
                unreadEligible: unreadEligible,
                payload: payload,
                wireSecs: wireSecs,
                senderName: senderName,
                textKey: textKey,
                msgKind: msgKind,
                photoKey: photoKey,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nodeScope,
                required String channelIdKey,
                required String messageId,
                required int timestampMs,
                Value<int> receivedAtUs = const Value.absent(),
                Value<String?> packetHash = const Value.absent(),
                Value<bool> isOutgoing = const Value.absent(),
                Value<bool> unreadEligible = const Value.absent(),
                required String payload,
                Value<int?> wireSecs = const Value.absent(),
                Value<String?> senderName = const Value.absent(),
                Value<String?> textKey = const Value.absent(),
                Value<int> msgKind = const Value.absent(),
                Value<String?> photoKey = const Value.absent(),
              }) => ChannelMessageRowsCompanion.insert(
                id: id,
                nodeScope: nodeScope,
                channelIdKey: channelIdKey,
                messageId: messageId,
                timestampMs: timestampMs,
                receivedAtUs: receivedAtUs,
                packetHash: packetHash,
                isOutgoing: isOutgoing,
                unreadEligible: unreadEligible,
                payload: payload,
                wireSecs: wireSecs,
                senderName: senderName,
                textKey: textKey,
                msgKind: msgKind,
                photoKey: photoKey,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChannelMessageRowsTable, ChannelMessageRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ChannelMessageRowsTable,
                    ChannelMessageRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChannelMessageRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChannelMessageRowsTable,
      ChannelMessageRow,
      $$ChannelMessageRowsTableFilterComposer,
      $$ChannelMessageRowsTableOrderingComposer,
      $$ChannelMessageRowsTableAnnotationComposer,
      $$ChannelMessageRowsTableCreateCompanionBuilder,
      $$ChannelMessageRowsTableUpdateCompanionBuilder,
      (
        ChannelMessageRow,
        BaseReferences<
          _$AppDatabase,
          $ChannelMessageRowsTable,
          ChannelMessageRow
        >,
      ),
      ChannelMessageRow,
      PrefetchHooks Function()
    >;
typedef $$ContactMessageRowsTableCreateCompanionBuilder =
    ContactMessageRowsCompanion Function({
      Value<int> id,
      required String nodeScope,
      required String contactKey,
      required String messageId,
      required int timestampMs,
      Value<int> receivedAtUs,
      Value<bool> isOutgoing,
      Value<bool> unreadEligible,
      required String payload,
    });
typedef $$ContactMessageRowsTableUpdateCompanionBuilder =
    ContactMessageRowsCompanion Function({
      Value<int> id,
      Value<String> nodeScope,
      Value<String> contactKey,
      Value<String> messageId,
      Value<int> timestampMs,
      Value<int> receivedAtUs,
      Value<bool> isOutgoing,
      Value<bool> unreadEligible,
      Value<String> payload,
    });

class $$ContactMessageRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ContactMessageRowsTable> {
  $$ContactMessageRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nodeScope => $composableBuilder(
    column: $table.nodeScope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contactKey => $composableBuilder(
    column: $table.contactKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timestampMs => $composableBuilder(
    column: $table.timestampMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get receivedAtUs => $composableBuilder(
    column: $table.receivedAtUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOutgoing => $composableBuilder(
    column: $table.isOutgoing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get unreadEligible => $composableBuilder(
    column: $table.unreadEligible,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ContactMessageRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ContactMessageRowsTable> {
  $$ContactMessageRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nodeScope => $composableBuilder(
    column: $table.nodeScope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contactKey => $composableBuilder(
    column: $table.contactKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timestampMs => $composableBuilder(
    column: $table.timestampMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get receivedAtUs => $composableBuilder(
    column: $table.receivedAtUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOutgoing => $composableBuilder(
    column: $table.isOutgoing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get unreadEligible => $composableBuilder(
    column: $table.unreadEligible,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContactMessageRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContactMessageRowsTable> {
  $$ContactMessageRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nodeScope =>
      $composableBuilder(column: $table.nodeScope, builder: (column) => column);

  GeneratedColumn<String> get contactKey => $composableBuilder(
    column: $table.contactKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get messageId =>
      $composableBuilder(column: $table.messageId, builder: (column) => column);

  GeneratedColumn<int> get timestampMs => $composableBuilder(
    column: $table.timestampMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get receivedAtUs => $composableBuilder(
    column: $table.receivedAtUs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isOutgoing => $composableBuilder(
    column: $table.isOutgoing,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get unreadEligible => $composableBuilder(
    column: $table.unreadEligible,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$ContactMessageRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContactMessageRowsTable,
          ContactMessageRow,
          $$ContactMessageRowsTableFilterComposer,
          $$ContactMessageRowsTableOrderingComposer,
          $$ContactMessageRowsTableAnnotationComposer,
          $$ContactMessageRowsTableCreateCompanionBuilder,
          $$ContactMessageRowsTableUpdateCompanionBuilder,
          (
            ContactMessageRow,
            BaseReferences<
              _$AppDatabase,
              $ContactMessageRowsTable,
              ContactMessageRow
            >,
          ),
          ContactMessageRow,
          PrefetchHooks Function()
        > {
  $$ContactMessageRowsTableTableManager(
    _$AppDatabase db,
    $ContactMessageRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContactMessageRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContactMessageRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContactMessageRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nodeScope = const Value.absent(),
                Value<String> contactKey = const Value.absent(),
                Value<String> messageId = const Value.absent(),
                Value<int> timestampMs = const Value.absent(),
                Value<int> receivedAtUs = const Value.absent(),
                Value<bool> isOutgoing = const Value.absent(),
                Value<bool> unreadEligible = const Value.absent(),
                Value<String> payload = const Value.absent(),
              }) => ContactMessageRowsCompanion(
                id: id,
                nodeScope: nodeScope,
                contactKey: contactKey,
                messageId: messageId,
                timestampMs: timestampMs,
                receivedAtUs: receivedAtUs,
                isOutgoing: isOutgoing,
                unreadEligible: unreadEligible,
                payload: payload,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nodeScope,
                required String contactKey,
                required String messageId,
                required int timestampMs,
                Value<int> receivedAtUs = const Value.absent(),
                Value<bool> isOutgoing = const Value.absent(),
                Value<bool> unreadEligible = const Value.absent(),
                required String payload,
              }) => ContactMessageRowsCompanion.insert(
                id: id,
                nodeScope: nodeScope,
                contactKey: contactKey,
                messageId: messageId,
                timestampMs: timestampMs,
                receivedAtUs: receivedAtUs,
                isOutgoing: isOutgoing,
                unreadEligible: unreadEligible,
                payload: payload,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContactMessageRowsTable, ContactMessageRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ContactMessageRowsTable,
                    ContactMessageRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ContactMessageRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContactMessageRowsTable,
      ContactMessageRow,
      $$ContactMessageRowsTableFilterComposer,
      $$ContactMessageRowsTableOrderingComposer,
      $$ContactMessageRowsTableAnnotationComposer,
      $$ContactMessageRowsTableCreateCompanionBuilder,
      $$ContactMessageRowsTableUpdateCompanionBuilder,
      (
        ContactMessageRow,
        BaseReferences<
          _$AppDatabase,
          $ContactMessageRowsTable,
          ContactMessageRow
        >,
      ),
      ContactMessageRow,
      PrefetchHooks Function()
    >;
typedef $$ChannelReadMarksTableCreateCompanionBuilder =
    ChannelReadMarksCompanion Function({
      required String nodeScope,
      required String idKey,
      Value<int> lastReadMs,
      Value<int> lastReadSeq,
      Value<int> rowid,
    });
typedef $$ChannelReadMarksTableUpdateCompanionBuilder =
    ChannelReadMarksCompanion Function({
      Value<String> nodeScope,
      Value<String> idKey,
      Value<int> lastReadMs,
      Value<int> lastReadSeq,
      Value<int> rowid,
    });

class $$ChannelReadMarksTableFilterComposer
    extends Composer<_$AppDatabase, $ChannelReadMarksTable> {
  $$ChannelReadMarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get nodeScope => $composableBuilder(
    column: $table.nodeScope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idKey => $composableBuilder(
    column: $table.idKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastReadMs => $composableBuilder(
    column: $table.lastReadMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastReadSeq => $composableBuilder(
    column: $table.lastReadSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChannelReadMarksTableOrderingComposer
    extends Composer<_$AppDatabase, $ChannelReadMarksTable> {
  $$ChannelReadMarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get nodeScope => $composableBuilder(
    column: $table.nodeScope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idKey => $composableBuilder(
    column: $table.idKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReadMs => $composableBuilder(
    column: $table.lastReadMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReadSeq => $composableBuilder(
    column: $table.lastReadSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChannelReadMarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChannelReadMarksTable> {
  $$ChannelReadMarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get nodeScope =>
      $composableBuilder(column: $table.nodeScope, builder: (column) => column);

  GeneratedColumn<String> get idKey =>
      $composableBuilder(column: $table.idKey, builder: (column) => column);

  GeneratedColumn<int> get lastReadMs => $composableBuilder(
    column: $table.lastReadMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastReadSeq => $composableBuilder(
    column: $table.lastReadSeq,
    builder: (column) => column,
  );
}

class $$ChannelReadMarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChannelReadMarksTable,
          ChannelReadMark,
          $$ChannelReadMarksTableFilterComposer,
          $$ChannelReadMarksTableOrderingComposer,
          $$ChannelReadMarksTableAnnotationComposer,
          $$ChannelReadMarksTableCreateCompanionBuilder,
          $$ChannelReadMarksTableUpdateCompanionBuilder,
          (
            ChannelReadMark,
            BaseReferences<
              _$AppDatabase,
              $ChannelReadMarksTable,
              ChannelReadMark
            >,
          ),
          ChannelReadMark,
          PrefetchHooks Function()
        > {
  $$ChannelReadMarksTableTableManager(
    _$AppDatabase db,
    $ChannelReadMarksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChannelReadMarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChannelReadMarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChannelReadMarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> nodeScope = const Value.absent(),
                Value<String> idKey = const Value.absent(),
                Value<int> lastReadMs = const Value.absent(),
                Value<int> lastReadSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChannelReadMarksCompanion(
                nodeScope: nodeScope,
                idKey: idKey,
                lastReadMs: lastReadMs,
                lastReadSeq: lastReadSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String nodeScope,
                required String idKey,
                Value<int> lastReadMs = const Value.absent(),
                Value<int> lastReadSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChannelReadMarksCompanion.insert(
                nodeScope: nodeScope,
                idKey: idKey,
                lastReadMs: lastReadMs,
                lastReadSeq: lastReadSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChannelReadMarksTable, ChannelReadMark>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ChannelReadMarksTable,
                    ChannelReadMark
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChannelReadMarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChannelReadMarksTable,
      ChannelReadMark,
      $$ChannelReadMarksTableFilterComposer,
      $$ChannelReadMarksTableOrderingComposer,
      $$ChannelReadMarksTableAnnotationComposer,
      $$ChannelReadMarksTableCreateCompanionBuilder,
      $$ChannelReadMarksTableUpdateCompanionBuilder,
      (
        ChannelReadMark,
        BaseReferences<_$AppDatabase, $ChannelReadMarksTable, ChannelReadMark>,
      ),
      ChannelReadMark,
      PrefetchHooks Function()
    >;
typedef $$ContactReadMarksTableCreateCompanionBuilder =
    ContactReadMarksCompanion Function({
      required String nodeScope,
      required String contactKey,
      Value<int> lastReadMs,
      Value<int> lastReadSeq,
      Value<int> rowid,
    });
typedef $$ContactReadMarksTableUpdateCompanionBuilder =
    ContactReadMarksCompanion Function({
      Value<String> nodeScope,
      Value<String> contactKey,
      Value<int> lastReadMs,
      Value<int> lastReadSeq,
      Value<int> rowid,
    });

class $$ContactReadMarksTableFilterComposer
    extends Composer<_$AppDatabase, $ContactReadMarksTable> {
  $$ContactReadMarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get nodeScope => $composableBuilder(
    column: $table.nodeScope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contactKey => $composableBuilder(
    column: $table.contactKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastReadMs => $composableBuilder(
    column: $table.lastReadMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastReadSeq => $composableBuilder(
    column: $table.lastReadSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ContactReadMarksTableOrderingComposer
    extends Composer<_$AppDatabase, $ContactReadMarksTable> {
  $$ContactReadMarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get nodeScope => $composableBuilder(
    column: $table.nodeScope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contactKey => $composableBuilder(
    column: $table.contactKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReadMs => $composableBuilder(
    column: $table.lastReadMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReadSeq => $composableBuilder(
    column: $table.lastReadSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContactReadMarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContactReadMarksTable> {
  $$ContactReadMarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get nodeScope =>
      $composableBuilder(column: $table.nodeScope, builder: (column) => column);

  GeneratedColumn<String> get contactKey => $composableBuilder(
    column: $table.contactKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastReadMs => $composableBuilder(
    column: $table.lastReadMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastReadSeq => $composableBuilder(
    column: $table.lastReadSeq,
    builder: (column) => column,
  );
}

class $$ContactReadMarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContactReadMarksTable,
          ContactReadMark,
          $$ContactReadMarksTableFilterComposer,
          $$ContactReadMarksTableOrderingComposer,
          $$ContactReadMarksTableAnnotationComposer,
          $$ContactReadMarksTableCreateCompanionBuilder,
          $$ContactReadMarksTableUpdateCompanionBuilder,
          (
            ContactReadMark,
            BaseReferences<
              _$AppDatabase,
              $ContactReadMarksTable,
              ContactReadMark
            >,
          ),
          ContactReadMark,
          PrefetchHooks Function()
        > {
  $$ContactReadMarksTableTableManager(
    _$AppDatabase db,
    $ContactReadMarksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContactReadMarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContactReadMarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContactReadMarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> nodeScope = const Value.absent(),
                Value<String> contactKey = const Value.absent(),
                Value<int> lastReadMs = const Value.absent(),
                Value<int> lastReadSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContactReadMarksCompanion(
                nodeScope: nodeScope,
                contactKey: contactKey,
                lastReadMs: lastReadMs,
                lastReadSeq: lastReadSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String nodeScope,
                required String contactKey,
                Value<int> lastReadMs = const Value.absent(),
                Value<int> lastReadSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContactReadMarksCompanion.insert(
                nodeScope: nodeScope,
                contactKey: contactKey,
                lastReadMs: lastReadMs,
                lastReadSeq: lastReadSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContactReadMarksTable, ContactReadMark>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ContactReadMarksTable,
                    ContactReadMark
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ContactReadMarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContactReadMarksTable,
      ContactReadMark,
      $$ContactReadMarksTableFilterComposer,
      $$ContactReadMarksTableOrderingComposer,
      $$ContactReadMarksTableAnnotationComposer,
      $$ContactReadMarksTableCreateCompanionBuilder,
      $$ContactReadMarksTableUpdateCompanionBuilder,
      (
        ContactReadMark,
        BaseReferences<_$AppDatabase, $ContactReadMarksTable, ContactReadMark>,
      ),
      ContactReadMark,
      PrefetchHooks Function()
    >;
typedef $$ContactRowsTableCreateCompanionBuilder =
    ContactRowsCompanion Function({
      required String nodeScope,
      required String publicKeyHex,
      required String payload,
      Value<int> rowid,
    });
typedef $$ContactRowsTableUpdateCompanionBuilder =
    ContactRowsCompanion Function({
      Value<String> nodeScope,
      Value<String> publicKeyHex,
      Value<String> payload,
      Value<int> rowid,
    });

class $$ContactRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ContactRowsTable> {
  $$ContactRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get nodeScope => $composableBuilder(
    column: $table.nodeScope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publicKeyHex => $composableBuilder(
    column: $table.publicKeyHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ContactRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ContactRowsTable> {
  $$ContactRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get nodeScope => $composableBuilder(
    column: $table.nodeScope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publicKeyHex => $composableBuilder(
    column: $table.publicKeyHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContactRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContactRowsTable> {
  $$ContactRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get nodeScope =>
      $composableBuilder(column: $table.nodeScope, builder: (column) => column);

  GeneratedColumn<String> get publicKeyHex => $composableBuilder(
    column: $table.publicKeyHex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$ContactRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContactRowsTable,
          ContactRow,
          $$ContactRowsTableFilterComposer,
          $$ContactRowsTableOrderingComposer,
          $$ContactRowsTableAnnotationComposer,
          $$ContactRowsTableCreateCompanionBuilder,
          $$ContactRowsTableUpdateCompanionBuilder,
          (
            ContactRow,
            BaseReferences<_$AppDatabase, $ContactRowsTable, ContactRow>,
          ),
          ContactRow,
          PrefetchHooks Function()
        > {
  $$ContactRowsTableTableManager(_$AppDatabase db, $ContactRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContactRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContactRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContactRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> nodeScope = const Value.absent(),
                Value<String> publicKeyHex = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContactRowsCompanion(
                nodeScope: nodeScope,
                publicKeyHex: publicKeyHex,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String nodeScope,
                required String publicKeyHex,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => ContactRowsCompanion.insert(
                nodeScope: nodeScope,
                publicKeyHex: publicKeyHex,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContactRowsTable, ContactRow>(table),
                  BaseReferences<_$AppDatabase, $ContactRowsTable, ContactRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ContactRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContactRowsTable,
      ContactRow,
      $$ContactRowsTableFilterComposer,
      $$ContactRowsTableOrderingComposer,
      $$ContactRowsTableAnnotationComposer,
      $$ContactRowsTableCreateCompanionBuilder,
      $$ContactRowsTableUpdateCompanionBuilder,
      (
        ContactRow,
        BaseReferences<_$AppDatabase, $ContactRowsTable, ContactRow>,
      ),
      ContactRow,
      PrefetchHooks Function()
    >;
typedef $$DiscoveredContactRowsTableCreateCompanionBuilder =
    DiscoveredContactRowsCompanion Function({
      required String nodeScope,
      required String publicKeyHex,
      required String payload,
      Value<int> rowid,
    });
typedef $$DiscoveredContactRowsTableUpdateCompanionBuilder =
    DiscoveredContactRowsCompanion Function({
      Value<String> nodeScope,
      Value<String> publicKeyHex,
      Value<String> payload,
      Value<int> rowid,
    });

class $$DiscoveredContactRowsTableFilterComposer
    extends Composer<_$AppDatabase, $DiscoveredContactRowsTable> {
  $$DiscoveredContactRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get nodeScope => $composableBuilder(
    column: $table.nodeScope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publicKeyHex => $composableBuilder(
    column: $table.publicKeyHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DiscoveredContactRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $DiscoveredContactRowsTable> {
  $$DiscoveredContactRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get nodeScope => $composableBuilder(
    column: $table.nodeScope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publicKeyHex => $composableBuilder(
    column: $table.publicKeyHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DiscoveredContactRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DiscoveredContactRowsTable> {
  $$DiscoveredContactRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get nodeScope =>
      $composableBuilder(column: $table.nodeScope, builder: (column) => column);

  GeneratedColumn<String> get publicKeyHex => $composableBuilder(
    column: $table.publicKeyHex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$DiscoveredContactRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DiscoveredContactRowsTable,
          DiscoveredContactRow,
          $$DiscoveredContactRowsTableFilterComposer,
          $$DiscoveredContactRowsTableOrderingComposer,
          $$DiscoveredContactRowsTableAnnotationComposer,
          $$DiscoveredContactRowsTableCreateCompanionBuilder,
          $$DiscoveredContactRowsTableUpdateCompanionBuilder,
          (
            DiscoveredContactRow,
            BaseReferences<
              _$AppDatabase,
              $DiscoveredContactRowsTable,
              DiscoveredContactRow
            >,
          ),
          DiscoveredContactRow,
          PrefetchHooks Function()
        > {
  $$DiscoveredContactRowsTableTableManager(
    _$AppDatabase db,
    $DiscoveredContactRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DiscoveredContactRowsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DiscoveredContactRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DiscoveredContactRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> nodeScope = const Value.absent(),
                Value<String> publicKeyHex = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DiscoveredContactRowsCompanion(
                nodeScope: nodeScope,
                publicKeyHex: publicKeyHex,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String nodeScope,
                required String publicKeyHex,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => DiscoveredContactRowsCompanion.insert(
                nodeScope: nodeScope,
                publicKeyHex: publicKeyHex,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $DiscoveredContactRowsTable,
                    DiscoveredContactRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DiscoveredContactRowsTable,
                    DiscoveredContactRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DiscoveredContactRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DiscoveredContactRowsTable,
      DiscoveredContactRow,
      $$DiscoveredContactRowsTableFilterComposer,
      $$DiscoveredContactRowsTableOrderingComposer,
      $$DiscoveredContactRowsTableAnnotationComposer,
      $$DiscoveredContactRowsTableCreateCompanionBuilder,
      $$DiscoveredContactRowsTableUpdateCompanionBuilder,
      (
        DiscoveredContactRow,
        BaseReferences<
          _$AppDatabase,
          $DiscoveredContactRowsTable,
          DiscoveredContactRow
        >,
      ),
      DiscoveredContactRow,
      PrefetchHooks Function()
    >;
typedef $$CachedChannelRowsTableCreateCompanionBuilder =
    CachedChannelRowsCompanion Function({
      required String nodeScope,
      required int slotIndex,
      required String payload,
      Value<int> rowid,
    });
typedef $$CachedChannelRowsTableUpdateCompanionBuilder =
    CachedChannelRowsCompanion Function({
      Value<String> nodeScope,
      Value<int> slotIndex,
      Value<String> payload,
      Value<int> rowid,
    });

class $$CachedChannelRowsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedChannelRowsTable> {
  $$CachedChannelRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get nodeScope => $composableBuilder(
    column: $table.nodeScope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get slotIndex => $composableBuilder(
    column: $table.slotIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedChannelRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedChannelRowsTable> {
  $$CachedChannelRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get nodeScope => $composableBuilder(
    column: $table.nodeScope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get slotIndex => $composableBuilder(
    column: $table.slotIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedChannelRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedChannelRowsTable> {
  $$CachedChannelRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get nodeScope =>
      $composableBuilder(column: $table.nodeScope, builder: (column) => column);

  GeneratedColumn<int> get slotIndex =>
      $composableBuilder(column: $table.slotIndex, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$CachedChannelRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedChannelRowsTable,
          CachedChannelRow,
          $$CachedChannelRowsTableFilterComposer,
          $$CachedChannelRowsTableOrderingComposer,
          $$CachedChannelRowsTableAnnotationComposer,
          $$CachedChannelRowsTableCreateCompanionBuilder,
          $$CachedChannelRowsTableUpdateCompanionBuilder,
          (
            CachedChannelRow,
            BaseReferences<
              _$AppDatabase,
              $CachedChannelRowsTable,
              CachedChannelRow
            >,
          ),
          CachedChannelRow,
          PrefetchHooks Function()
        > {
  $$CachedChannelRowsTableTableManager(
    _$AppDatabase db,
    $CachedChannelRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedChannelRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedChannelRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedChannelRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> nodeScope = const Value.absent(),
                Value<int> slotIndex = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedChannelRowsCompanion(
                nodeScope: nodeScope,
                slotIndex: slotIndex,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String nodeScope,
                required int slotIndex,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => CachedChannelRowsCompanion.insert(
                nodeScope: nodeScope,
                slotIndex: slotIndex,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedChannelRowsTable, CachedChannelRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedChannelRowsTable,
                    CachedChannelRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedChannelRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedChannelRowsTable,
      CachedChannelRow,
      $$CachedChannelRowsTableFilterComposer,
      $$CachedChannelRowsTableOrderingComposer,
      $$CachedChannelRowsTableAnnotationComposer,
      $$CachedChannelRowsTableCreateCompanionBuilder,
      $$CachedChannelRowsTableUpdateCompanionBuilder,
      (
        CachedChannelRow,
        BaseReferences<
          _$AppDatabase,
          $CachedChannelRowsTable,
          CachedChannelRow
        >,
      ),
      CachedChannelRow,
      PrefetchHooks Function()
    >;
typedef $$ContactNoteRowsTableCreateCompanionBuilder =
    ContactNoteRowsCompanion Function({
      required String publicKeyHex,
      Value<String> realName,
      Value<String> note,
      Value<String> nickname,
      Value<int> rowid,
    });
typedef $$ContactNoteRowsTableUpdateCompanionBuilder =
    ContactNoteRowsCompanion Function({
      Value<String> publicKeyHex,
      Value<String> realName,
      Value<String> note,
      Value<String> nickname,
      Value<int> rowid,
    });

class $$ContactNoteRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ContactNoteRowsTable> {
  $$ContactNoteRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get publicKeyHex => $composableBuilder(
    column: $table.publicKeyHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get realName => $composableBuilder(
    column: $table.realName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ContactNoteRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ContactNoteRowsTable> {
  $$ContactNoteRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get publicKeyHex => $composableBuilder(
    column: $table.publicKeyHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get realName => $composableBuilder(
    column: $table.realName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContactNoteRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContactNoteRowsTable> {
  $$ContactNoteRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get publicKeyHex => $composableBuilder(
    column: $table.publicKeyHex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get realName =>
      $composableBuilder(column: $table.realName, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get nickname =>
      $composableBuilder(column: $table.nickname, builder: (column) => column);
}

class $$ContactNoteRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContactNoteRowsTable,
          ContactNoteRow,
          $$ContactNoteRowsTableFilterComposer,
          $$ContactNoteRowsTableOrderingComposer,
          $$ContactNoteRowsTableAnnotationComposer,
          $$ContactNoteRowsTableCreateCompanionBuilder,
          $$ContactNoteRowsTableUpdateCompanionBuilder,
          (
            ContactNoteRow,
            BaseReferences<
              _$AppDatabase,
              $ContactNoteRowsTable,
              ContactNoteRow
            >,
          ),
          ContactNoteRow,
          PrefetchHooks Function()
        > {
  $$ContactNoteRowsTableTableManager(
    _$AppDatabase db,
    $ContactNoteRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContactNoteRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContactNoteRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContactNoteRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> publicKeyHex = const Value.absent(),
                Value<String> realName = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> nickname = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContactNoteRowsCompanion(
                publicKeyHex: publicKeyHex,
                realName: realName,
                note: note,
                nickname: nickname,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String publicKeyHex,
                Value<String> realName = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> nickname = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContactNoteRowsCompanion.insert(
                publicKeyHex: publicKeyHex,
                realName: realName,
                note: note,
                nickname: nickname,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContactNoteRowsTable, ContactNoteRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ContactNoteRowsTable,
                    ContactNoteRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ContactNoteRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContactNoteRowsTable,
      ContactNoteRow,
      $$ContactNoteRowsTableFilterComposer,
      $$ContactNoteRowsTableOrderingComposer,
      $$ContactNoteRowsTableAnnotationComposer,
      $$ContactNoteRowsTableCreateCompanionBuilder,
      $$ContactNoteRowsTableUpdateCompanionBuilder,
      (
        ContactNoteRow,
        BaseReferences<_$AppDatabase, $ContactNoteRowsTable, ContactNoteRow>,
      ),
      ContactNoteRow,
      PrefetchHooks Function()
    >;
typedef $$CompanionRowsTableCreateCompanionBuilder =
    CompanionRowsCompanion Function({
      required String scope,
      required String publicKeyHex,
      Value<String> nodeName,
      required String transport,
      Value<String?> deviceRef,
      required int firstConnectedUs,
      required int lastConnectedUs,
      Value<int> rowid,
    });
typedef $$CompanionRowsTableUpdateCompanionBuilder =
    CompanionRowsCompanion Function({
      Value<String> scope,
      Value<String> publicKeyHex,
      Value<String> nodeName,
      Value<String> transport,
      Value<String?> deviceRef,
      Value<int> firstConnectedUs,
      Value<int> lastConnectedUs,
      Value<int> rowid,
    });

class $$CompanionRowsTableFilterComposer
    extends Composer<_$AppDatabase, $CompanionRowsTable> {
  $$CompanionRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publicKeyHex => $composableBuilder(
    column: $table.publicKeyHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nodeName => $composableBuilder(
    column: $table.nodeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transport => $composableBuilder(
    column: $table.transport,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceRef => $composableBuilder(
    column: $table.deviceRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstConnectedUs => $composableBuilder(
    column: $table.firstConnectedUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastConnectedUs => $composableBuilder(
    column: $table.lastConnectedUs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CompanionRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $CompanionRowsTable> {
  $$CompanionRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publicKeyHex => $composableBuilder(
    column: $table.publicKeyHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nodeName => $composableBuilder(
    column: $table.nodeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transport => $composableBuilder(
    column: $table.transport,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceRef => $composableBuilder(
    column: $table.deviceRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstConnectedUs => $composableBuilder(
    column: $table.firstConnectedUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastConnectedUs => $composableBuilder(
    column: $table.lastConnectedUs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CompanionRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CompanionRowsTable> {
  $$CompanionRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get scope =>
      $composableBuilder(column: $table.scope, builder: (column) => column);

  GeneratedColumn<String> get publicKeyHex => $composableBuilder(
    column: $table.publicKeyHex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nodeName =>
      $composableBuilder(column: $table.nodeName, builder: (column) => column);

  GeneratedColumn<String> get transport =>
      $composableBuilder(column: $table.transport, builder: (column) => column);

  GeneratedColumn<String> get deviceRef =>
      $composableBuilder(column: $table.deviceRef, builder: (column) => column);

  GeneratedColumn<int> get firstConnectedUs => $composableBuilder(
    column: $table.firstConnectedUs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastConnectedUs => $composableBuilder(
    column: $table.lastConnectedUs,
    builder: (column) => column,
  );
}

class $$CompanionRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CompanionRowsTable,
          CompanionRow,
          $$CompanionRowsTableFilterComposer,
          $$CompanionRowsTableOrderingComposer,
          $$CompanionRowsTableAnnotationComposer,
          $$CompanionRowsTableCreateCompanionBuilder,
          $$CompanionRowsTableUpdateCompanionBuilder,
          (
            CompanionRow,
            BaseReferences<_$AppDatabase, $CompanionRowsTable, CompanionRow>,
          ),
          CompanionRow,
          PrefetchHooks Function()
        > {
  $$CompanionRowsTableTableManager(_$AppDatabase db, $CompanionRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CompanionRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CompanionRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CompanionRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> scope = const Value.absent(),
                Value<String> publicKeyHex = const Value.absent(),
                Value<String> nodeName = const Value.absent(),
                Value<String> transport = const Value.absent(),
                Value<String?> deviceRef = const Value.absent(),
                Value<int> firstConnectedUs = const Value.absent(),
                Value<int> lastConnectedUs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CompanionRowsCompanion(
                scope: scope,
                publicKeyHex: publicKeyHex,
                nodeName: nodeName,
                transport: transport,
                deviceRef: deviceRef,
                firstConnectedUs: firstConnectedUs,
                lastConnectedUs: lastConnectedUs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String scope,
                required String publicKeyHex,
                Value<String> nodeName = const Value.absent(),
                required String transport,
                Value<String?> deviceRef = const Value.absent(),
                required int firstConnectedUs,
                required int lastConnectedUs,
                Value<int> rowid = const Value.absent(),
              }) => CompanionRowsCompanion.insert(
                scope: scope,
                publicKeyHex: publicKeyHex,
                nodeName: nodeName,
                transport: transport,
                deviceRef: deviceRef,
                firstConnectedUs: firstConnectedUs,
                lastConnectedUs: lastConnectedUs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CompanionRowsTable, CompanionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CompanionRowsTable,
                    CompanionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CompanionRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CompanionRowsTable,
      CompanionRow,
      $$CompanionRowsTableFilterComposer,
      $$CompanionRowsTableOrderingComposer,
      $$CompanionRowsTableAnnotationComposer,
      $$CompanionRowsTableCreateCompanionBuilder,
      $$CompanionRowsTableUpdateCompanionBuilder,
      (
        CompanionRow,
        BaseReferences<_$AppDatabase, $CompanionRowsTable, CompanionRow>,
      ),
      CompanionRow,
      PrefetchHooks Function()
    >;
typedef $$ConversationClearRowsTableCreateCompanionBuilder =
    ConversationClearRowsCompanion Function({
      Value<int> id,
      required String kind,
      required String convKey,
      required String nodeScope,
      required String action,
      required int beforeUs,
      required int atUs,
    });
typedef $$ConversationClearRowsTableUpdateCompanionBuilder =
    ConversationClearRowsCompanion Function({
      Value<int> id,
      Value<String> kind,
      Value<String> convKey,
      Value<String> nodeScope,
      Value<String> action,
      Value<int> beforeUs,
      Value<int> atUs,
    });

class $$ConversationClearRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ConversationClearRowsTable> {
  $$ConversationClearRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get convKey => $composableBuilder(
    column: $table.convKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nodeScope => $composableBuilder(
    column: $table.nodeScope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get beforeUs => $composableBuilder(
    column: $table.beforeUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get atUs => $composableBuilder(
    column: $table.atUs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConversationClearRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConversationClearRowsTable> {
  $$ConversationClearRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get convKey => $composableBuilder(
    column: $table.convKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nodeScope => $composableBuilder(
    column: $table.nodeScope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get beforeUs => $composableBuilder(
    column: $table.beforeUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get atUs => $composableBuilder(
    column: $table.atUs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConversationClearRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConversationClearRowsTable> {
  $$ConversationClearRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get convKey =>
      $composableBuilder(column: $table.convKey, builder: (column) => column);

  GeneratedColumn<String> get nodeScope =>
      $composableBuilder(column: $table.nodeScope, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<int> get beforeUs =>
      $composableBuilder(column: $table.beforeUs, builder: (column) => column);

  GeneratedColumn<int> get atUs =>
      $composableBuilder(column: $table.atUs, builder: (column) => column);
}

class $$ConversationClearRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConversationClearRowsTable,
          ConversationClearRow,
          $$ConversationClearRowsTableFilterComposer,
          $$ConversationClearRowsTableOrderingComposer,
          $$ConversationClearRowsTableAnnotationComposer,
          $$ConversationClearRowsTableCreateCompanionBuilder,
          $$ConversationClearRowsTableUpdateCompanionBuilder,
          (
            ConversationClearRow,
            BaseReferences<
              _$AppDatabase,
              $ConversationClearRowsTable,
              ConversationClearRow
            >,
          ),
          ConversationClearRow,
          PrefetchHooks Function()
        > {
  $$ConversationClearRowsTableTableManager(
    _$AppDatabase db,
    $ConversationClearRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConversationClearRowsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ConversationClearRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ConversationClearRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> convKey = const Value.absent(),
                Value<String> nodeScope = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<int> beforeUs = const Value.absent(),
                Value<int> atUs = const Value.absent(),
              }) => ConversationClearRowsCompanion(
                id: id,
                kind: kind,
                convKey: convKey,
                nodeScope: nodeScope,
                action: action,
                beforeUs: beforeUs,
                atUs: atUs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kind,
                required String convKey,
                required String nodeScope,
                required String action,
                required int beforeUs,
                required int atUs,
              }) => ConversationClearRowsCompanion.insert(
                id: id,
                kind: kind,
                convKey: convKey,
                nodeScope: nodeScope,
                action: action,
                beforeUs: beforeUs,
                atUs: atUs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ConversationClearRowsTable,
                    ConversationClearRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ConversationClearRowsTable,
                    ConversationClearRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConversationClearRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConversationClearRowsTable,
      ConversationClearRow,
      $$ConversationClearRowsTableFilterComposer,
      $$ConversationClearRowsTableOrderingComposer,
      $$ConversationClearRowsTableAnnotationComposer,
      $$ConversationClearRowsTableCreateCompanionBuilder,
      $$ConversationClearRowsTableUpdateCompanionBuilder,
      (
        ConversationClearRow,
        BaseReferences<
          _$AppDatabase,
          $ConversationClearRowsTable,
          ConversationClearRow
        >,
      ),
      ConversationClearRow,
      PrefetchHooks Function()
    >;
typedef $$MessageDeleteRowsTableCreateCompanionBuilder =
    MessageDeleteRowsCompanion Function({
      Value<int> id,
      required String kind,
      required String convKey,
      required String nodeScope,
      required String messageId,
      Value<int?> wireSecs,
      Value<String?> senderName,
      Value<String?> textKey,
      Value<String?> photoKey,
      required int atUs,
    });
typedef $$MessageDeleteRowsTableUpdateCompanionBuilder =
    MessageDeleteRowsCompanion Function({
      Value<int> id,
      Value<String> kind,
      Value<String> convKey,
      Value<String> nodeScope,
      Value<String> messageId,
      Value<int?> wireSecs,
      Value<String?> senderName,
      Value<String?> textKey,
      Value<String?> photoKey,
      Value<int> atUs,
    });

class $$MessageDeleteRowsTableFilterComposer
    extends Composer<_$AppDatabase, $MessageDeleteRowsTable> {
  $$MessageDeleteRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get convKey => $composableBuilder(
    column: $table.convKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nodeScope => $composableBuilder(
    column: $table.nodeScope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wireSecs => $composableBuilder(
    column: $table.wireSecs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderName => $composableBuilder(
    column: $table.senderName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textKey => $composableBuilder(
    column: $table.textKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoKey => $composableBuilder(
    column: $table.photoKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get atUs => $composableBuilder(
    column: $table.atUs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MessageDeleteRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $MessageDeleteRowsTable> {
  $$MessageDeleteRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get convKey => $composableBuilder(
    column: $table.convKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nodeScope => $composableBuilder(
    column: $table.nodeScope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wireSecs => $composableBuilder(
    column: $table.wireSecs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderName => $composableBuilder(
    column: $table.senderName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textKey => $composableBuilder(
    column: $table.textKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoKey => $composableBuilder(
    column: $table.photoKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get atUs => $composableBuilder(
    column: $table.atUs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MessageDeleteRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MessageDeleteRowsTable> {
  $$MessageDeleteRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get convKey =>
      $composableBuilder(column: $table.convKey, builder: (column) => column);

  GeneratedColumn<String> get nodeScope =>
      $composableBuilder(column: $table.nodeScope, builder: (column) => column);

  GeneratedColumn<String> get messageId =>
      $composableBuilder(column: $table.messageId, builder: (column) => column);

  GeneratedColumn<int> get wireSecs =>
      $composableBuilder(column: $table.wireSecs, builder: (column) => column);

  GeneratedColumn<String> get senderName => $composableBuilder(
    column: $table.senderName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textKey =>
      $composableBuilder(column: $table.textKey, builder: (column) => column);

  GeneratedColumn<String> get photoKey =>
      $composableBuilder(column: $table.photoKey, builder: (column) => column);

  GeneratedColumn<int> get atUs =>
      $composableBuilder(column: $table.atUs, builder: (column) => column);
}

class $$MessageDeleteRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MessageDeleteRowsTable,
          MessageDeleteRow,
          $$MessageDeleteRowsTableFilterComposer,
          $$MessageDeleteRowsTableOrderingComposer,
          $$MessageDeleteRowsTableAnnotationComposer,
          $$MessageDeleteRowsTableCreateCompanionBuilder,
          $$MessageDeleteRowsTableUpdateCompanionBuilder,
          (
            MessageDeleteRow,
            BaseReferences<
              _$AppDatabase,
              $MessageDeleteRowsTable,
              MessageDeleteRow
            >,
          ),
          MessageDeleteRow,
          PrefetchHooks Function()
        > {
  $$MessageDeleteRowsTableTableManager(
    _$AppDatabase db,
    $MessageDeleteRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessageDeleteRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessageDeleteRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessageDeleteRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> convKey = const Value.absent(),
                Value<String> nodeScope = const Value.absent(),
                Value<String> messageId = const Value.absent(),
                Value<int?> wireSecs = const Value.absent(),
                Value<String?> senderName = const Value.absent(),
                Value<String?> textKey = const Value.absent(),
                Value<String?> photoKey = const Value.absent(),
                Value<int> atUs = const Value.absent(),
              }) => MessageDeleteRowsCompanion(
                id: id,
                kind: kind,
                convKey: convKey,
                nodeScope: nodeScope,
                messageId: messageId,
                wireSecs: wireSecs,
                senderName: senderName,
                textKey: textKey,
                photoKey: photoKey,
                atUs: atUs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kind,
                required String convKey,
                required String nodeScope,
                required String messageId,
                Value<int?> wireSecs = const Value.absent(),
                Value<String?> senderName = const Value.absent(),
                Value<String?> textKey = const Value.absent(),
                Value<String?> photoKey = const Value.absent(),
                required int atUs,
              }) => MessageDeleteRowsCompanion.insert(
                id: id,
                kind: kind,
                convKey: convKey,
                nodeScope: nodeScope,
                messageId: messageId,
                wireSecs: wireSecs,
                senderName: senderName,
                textKey: textKey,
                photoKey: photoKey,
                atUs: atUs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MessageDeleteRowsTable, MessageDeleteRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MessageDeleteRowsTable,
                    MessageDeleteRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MessageDeleteRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MessageDeleteRowsTable,
      MessageDeleteRow,
      $$MessageDeleteRowsTableFilterComposer,
      $$MessageDeleteRowsTableOrderingComposer,
      $$MessageDeleteRowsTableAnnotationComposer,
      $$MessageDeleteRowsTableCreateCompanionBuilder,
      $$MessageDeleteRowsTableUpdateCompanionBuilder,
      (
        MessageDeleteRow,
        BaseReferences<
          _$AppDatabase,
          $MessageDeleteRowsTable,
          MessageDeleteRow
        >,
      ),
      MessageDeleteRow,
      PrefetchHooks Function()
    >;
typedef $$TrexRowsTableCreateCompanionBuilder = TrexRowsCompanion Function({
  required String id,
  required String name,
  Value<String> notes,
  required int colour,
  required String source,
  Value<String> sourceText,
  Value<Uint8List?> straight,
  required Uint8List line,
  required double lengthM,
  required double minLat,
  required double minLon,
  required double maxLat,
  required double maxLon,
  Value<Uint8List?> heights,
  Value<double> heightStepM,
  Value<double?> climbM,
  Value<double?> descentM,
  Value<double?> highestM,
  Value<double?> lowestM,
  Value<double?> heightsUnknownM,
  Value<bool> heightsAtLeast,
  Value<String> heightsFrom,
  Value<String?> coverPhotoId,
  required int createdAtMs,
  required int updatedAtMs,
  Value<int> rowid,
});
typedef $$TrexRowsTableUpdateCompanionBuilder = TrexRowsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> notes,
  Value<int> colour,
  Value<String> source,
  Value<String> sourceText,
  Value<Uint8List?> straight,
  Value<Uint8List> line,
  Value<double> lengthM,
  Value<double> minLat,
  Value<double> minLon,
  Value<double> maxLat,
  Value<double> maxLon,
  Value<Uint8List?> heights,
  Value<double> heightStepM,
  Value<double?> climbM,
  Value<double?> descentM,
  Value<double?> highestM,
  Value<double?> lowestM,
  Value<double?> heightsUnknownM,
  Value<bool> heightsAtLeast,
  Value<String> heightsFrom,
  Value<String?> coverPhotoId,
  Value<int> createdAtMs,
  Value<int> updatedAtMs,
  Value<int> rowid,
});

class $$TrexRowsTableFilterComposer
    extends Composer<_$AppDatabase, $TrexRowsTable> {
  $$TrexRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceText => $composableBuilder(
    column: $table.sourceText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get straight => $composableBuilder(
    column: $table.straight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get line => $composableBuilder(
    column: $table.line,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lengthM => $composableBuilder(
    column: $table.lengthM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get minLat => $composableBuilder(
    column: $table.minLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get minLon => $composableBuilder(
    column: $table.minLon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxLat => $composableBuilder(
    column: $table.maxLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxLon => $composableBuilder(
    column: $table.maxLon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get heights => $composableBuilder(
    column: $table.heights,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get heightStepM => $composableBuilder(
    column: $table.heightStepM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get climbM => $composableBuilder(
    column: $table.climbM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get descentM => $composableBuilder(
    column: $table.descentM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get highestM => $composableBuilder(
    column: $table.highestM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lowestM => $composableBuilder(
    column: $table.lowestM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get heightsUnknownM => $composableBuilder(
    column: $table.heightsUnknownM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get heightsAtLeast => $composableBuilder(
    column: $table.heightsAtLeast,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get heightsFrom => $composableBuilder(
    column: $table.heightsFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverPhotoId => $composableBuilder(
    column: $table.coverPhotoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrexRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $TrexRowsTable> {
  $$TrexRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceText => $composableBuilder(
    column: $table.sourceText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get straight => $composableBuilder(
    column: $table.straight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get line => $composableBuilder(
    column: $table.line,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lengthM => $composableBuilder(
    column: $table.lengthM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get minLat => $composableBuilder(
    column: $table.minLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get minLon => $composableBuilder(
    column: $table.minLon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxLat => $composableBuilder(
    column: $table.maxLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxLon => $composableBuilder(
    column: $table.maxLon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get heights => $composableBuilder(
    column: $table.heights,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get heightStepM => $composableBuilder(
    column: $table.heightStepM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get climbM => $composableBuilder(
    column: $table.climbM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get descentM => $composableBuilder(
    column: $table.descentM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get highestM => $composableBuilder(
    column: $table.highestM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lowestM => $composableBuilder(
    column: $table.lowestM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get heightsUnknownM => $composableBuilder(
    column: $table.heightsUnknownM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get heightsAtLeast => $composableBuilder(
    column: $table.heightsAtLeast,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get heightsFrom => $composableBuilder(
    column: $table.heightsFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverPhotoId => $composableBuilder(
    column: $table.coverPhotoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrexRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrexRowsTable> {
  $$TrexRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get colour =>
      $composableBuilder(column: $table.colour, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get sourceText => $composableBuilder(
    column: $table.sourceText,
    builder: (column) => column,
  );

  GeneratedColumn<Uint8List> get straight =>
      $composableBuilder(column: $table.straight, builder: (column) => column);

  GeneratedColumn<Uint8List> get line =>
      $composableBuilder(column: $table.line, builder: (column) => column);

  GeneratedColumn<double> get lengthM =>
      $composableBuilder(column: $table.lengthM, builder: (column) => column);

  GeneratedColumn<double> get minLat =>
      $composableBuilder(column: $table.minLat, builder: (column) => column);

  GeneratedColumn<double> get minLon =>
      $composableBuilder(column: $table.minLon, builder: (column) => column);

  GeneratedColumn<double> get maxLat =>
      $composableBuilder(column: $table.maxLat, builder: (column) => column);

  GeneratedColumn<double> get maxLon =>
      $composableBuilder(column: $table.maxLon, builder: (column) => column);

  GeneratedColumn<Uint8List> get heights =>
      $composableBuilder(column: $table.heights, builder: (column) => column);

  GeneratedColumn<double> get heightStepM => $composableBuilder(
    column: $table.heightStepM,
    builder: (column) => column,
  );

  GeneratedColumn<double> get climbM =>
      $composableBuilder(column: $table.climbM, builder: (column) => column);

  GeneratedColumn<double> get descentM =>
      $composableBuilder(column: $table.descentM, builder: (column) => column);

  GeneratedColumn<double> get highestM =>
      $composableBuilder(column: $table.highestM, builder: (column) => column);

  GeneratedColumn<double> get lowestM =>
      $composableBuilder(column: $table.lowestM, builder: (column) => column);

  GeneratedColumn<double> get heightsUnknownM => $composableBuilder(
    column: $table.heightsUnknownM,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get heightsAtLeast => $composableBuilder(
    column: $table.heightsAtLeast,
    builder: (column) => column,
  );

  GeneratedColumn<String> get heightsFrom => $composableBuilder(
    column: $table.heightsFrom,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverPhotoId => $composableBuilder(
    column: $table.coverPhotoId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );
}

class $$TrexRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrexRowsTable,
          TrexRow,
          $$TrexRowsTableFilterComposer,
          $$TrexRowsTableOrderingComposer,
          $$TrexRowsTableAnnotationComposer,
          $$TrexRowsTableCreateCompanionBuilder,
          $$TrexRowsTableUpdateCompanionBuilder,
          (TrexRow, BaseReferences<_$AppDatabase, $TrexRowsTable, TrexRow>),
          TrexRow,
          PrefetchHooks Function()
        > {
  $$TrexRowsTableTableManager(_$AppDatabase db, $TrexRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrexRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrexRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrexRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> colour = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> sourceText = const Value.absent(),
                Value<Uint8List?> straight = const Value.absent(),
                Value<Uint8List> line = const Value.absent(),
                Value<double> lengthM = const Value.absent(),
                Value<double> minLat = const Value.absent(),
                Value<double> minLon = const Value.absent(),
                Value<double> maxLat = const Value.absent(),
                Value<double> maxLon = const Value.absent(),
                Value<Uint8List?> heights = const Value.absent(),
                Value<double> heightStepM = const Value.absent(),
                Value<double?> climbM = const Value.absent(),
                Value<double?> descentM = const Value.absent(),
                Value<double?> highestM = const Value.absent(),
                Value<double?> lowestM = const Value.absent(),
                Value<double?> heightsUnknownM = const Value.absent(),
                Value<bool> heightsAtLeast = const Value.absent(),
                Value<String> heightsFrom = const Value.absent(),
                Value<String?> coverPhotoId = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrexRowsCompanion(
                id: id,
                name: name,
                notes: notes,
                colour: colour,
                source: source,
                sourceText: sourceText,
                straight: straight,
                line: line,
                lengthM: lengthM,
                minLat: minLat,
                minLon: minLon,
                maxLat: maxLat,
                maxLon: maxLon,
                heights: heights,
                heightStepM: heightStepM,
                climbM: climbM,
                descentM: descentM,
                highestM: highestM,
                lowestM: lowestM,
                heightsUnknownM: heightsUnknownM,
                heightsAtLeast: heightsAtLeast,
                heightsFrom: heightsFrom,
                coverPhotoId: coverPhotoId,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> notes = const Value.absent(),
                required int colour,
                required String source,
                Value<String> sourceText = const Value.absent(),
                Value<Uint8List?> straight = const Value.absent(),
                required Uint8List line,
                required double lengthM,
                required double minLat,
                required double minLon,
                required double maxLat,
                required double maxLon,
                Value<Uint8List?> heights = const Value.absent(),
                Value<double> heightStepM = const Value.absent(),
                Value<double?> climbM = const Value.absent(),
                Value<double?> descentM = const Value.absent(),
                Value<double?> highestM = const Value.absent(),
                Value<double?> lowestM = const Value.absent(),
                Value<double?> heightsUnknownM = const Value.absent(),
                Value<bool> heightsAtLeast = const Value.absent(),
                Value<String> heightsFrom = const Value.absent(),
                Value<String?> coverPhotoId = const Value.absent(),
                required int createdAtMs,
                required int updatedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => TrexRowsCompanion.insert(
                id: id,
                name: name,
                notes: notes,
                colour: colour,
                source: source,
                sourceText: sourceText,
                straight: straight,
                line: line,
                lengthM: lengthM,
                minLat: minLat,
                minLon: minLon,
                maxLat: maxLat,
                maxLon: maxLon,
                heights: heights,
                heightStepM: heightStepM,
                climbM: climbM,
                descentM: descentM,
                highestM: highestM,
                lowestM: lowestM,
                heightsUnknownM: heightsUnknownM,
                heightsAtLeast: heightsAtLeast,
                heightsFrom: heightsFrom,
                coverPhotoId: coverPhotoId,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrexRowsTable, TrexRow>(table),
                  BaseReferences<_$AppDatabase, $TrexRowsTable, TrexRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrexRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrexRowsTable,
      TrexRow,
      $$TrexRowsTableFilterComposer,
      $$TrexRowsTableOrderingComposer,
      $$TrexRowsTableAnnotationComposer,
      $$TrexRowsTableCreateCompanionBuilder,
      $$TrexRowsTableUpdateCompanionBuilder,
      (TrexRow, BaseReferences<_$AppDatabase, $TrexRowsTable, TrexRow>),
      TrexRow,
      PrefetchHooks Function()
    >;
typedef $$TrexWaypointRowsTableCreateCompanionBuilder =
    TrexWaypointRowsCompanion Function({
      Value<int> id,
      required String trexId,
      Value<String> name,
      Value<String> note,
      Value<String> symbol,
      required double lat,
      required double lon,
      required double alongM,
      required double offM,
    });
typedef $$TrexWaypointRowsTableUpdateCompanionBuilder =
    TrexWaypointRowsCompanion Function({
      Value<int> id,
      Value<String> trexId,
      Value<String> name,
      Value<String> note,
      Value<String> symbol,
      Value<double> lat,
      Value<double> lon,
      Value<double> alongM,
      Value<double> offM,
    });

class $$TrexWaypointRowsTableFilterComposer
    extends Composer<_$AppDatabase, $TrexWaypointRowsTable> {
  $$TrexWaypointRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trexId => $composableBuilder(
    column: $table.trexId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get alongM => $composableBuilder(
    column: $table.alongM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get offM => $composableBuilder(
    column: $table.offM,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrexWaypointRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $TrexWaypointRowsTable> {
  $$TrexWaypointRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trexId => $composableBuilder(
    column: $table.trexId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get alongM => $composableBuilder(
    column: $table.alongM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get offM => $composableBuilder(
    column: $table.offM,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrexWaypointRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrexWaypointRowsTable> {
  $$TrexWaypointRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get trexId =>
      $composableBuilder(column: $table.trexId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get symbol =>
      $composableBuilder(column: $table.symbol, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lon =>
      $composableBuilder(column: $table.lon, builder: (column) => column);

  GeneratedColumn<double> get alongM =>
      $composableBuilder(column: $table.alongM, builder: (column) => column);

  GeneratedColumn<double> get offM =>
      $composableBuilder(column: $table.offM, builder: (column) => column);
}

class $$TrexWaypointRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrexWaypointRowsTable,
          TrexWaypointRow,
          $$TrexWaypointRowsTableFilterComposer,
          $$TrexWaypointRowsTableOrderingComposer,
          $$TrexWaypointRowsTableAnnotationComposer,
          $$TrexWaypointRowsTableCreateCompanionBuilder,
          $$TrexWaypointRowsTableUpdateCompanionBuilder,
          (
            TrexWaypointRow,
            BaseReferences<
              _$AppDatabase,
              $TrexWaypointRowsTable,
              TrexWaypointRow
            >,
          ),
          TrexWaypointRow,
          PrefetchHooks Function()
        > {
  $$TrexWaypointRowsTableTableManager(
    _$AppDatabase db,
    $TrexWaypointRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrexWaypointRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrexWaypointRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrexWaypointRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> trexId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> symbol = const Value.absent(),
                Value<double> lat = const Value.absent(),
                Value<double> lon = const Value.absent(),
                Value<double> alongM = const Value.absent(),
                Value<double> offM = const Value.absent(),
              }) => TrexWaypointRowsCompanion(
                id: id,
                trexId: trexId,
                name: name,
                note: note,
                symbol: symbol,
                lat: lat,
                lon: lon,
                alongM: alongM,
                offM: offM,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String trexId,
                Value<String> name = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> symbol = const Value.absent(),
                required double lat,
                required double lon,
                required double alongM,
                required double offM,
              }) => TrexWaypointRowsCompanion.insert(
                id: id,
                trexId: trexId,
                name: name,
                note: note,
                symbol: symbol,
                lat: lat,
                lon: lon,
                alongM: alongM,
                offM: offM,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrexWaypointRowsTable, TrexWaypointRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TrexWaypointRowsTable,
                    TrexWaypointRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrexWaypointRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrexWaypointRowsTable,
      TrexWaypointRow,
      $$TrexWaypointRowsTableFilterComposer,
      $$TrexWaypointRowsTableOrderingComposer,
      $$TrexWaypointRowsTableAnnotationComposer,
      $$TrexWaypointRowsTableCreateCompanionBuilder,
      $$TrexWaypointRowsTableUpdateCompanionBuilder,
      (
        TrexWaypointRow,
        BaseReferences<_$AppDatabase, $TrexWaypointRowsTable, TrexWaypointRow>,
      ),
      TrexWaypointRow,
      PrefetchHooks Function()
    >;
typedef $$TrexPhotoRowsTableCreateCompanionBuilder =
    TrexPhotoRowsCompanion Function({
      required String id,
      required String trexId,
      required String file,
      Value<String> caption,
      required double lat,
      required double lon,
      required double alongM,
      required double offM,
      required int createdAtMs,
      Value<int> rowid,
    });
typedef $$TrexPhotoRowsTableUpdateCompanionBuilder =
    TrexPhotoRowsCompanion Function({
      Value<String> id,
      Value<String> trexId,
      Value<String> file,
      Value<String> caption,
      Value<double> lat,
      Value<double> lon,
      Value<double> alongM,
      Value<double> offM,
      Value<int> createdAtMs,
      Value<int> rowid,
    });

class $$TrexPhotoRowsTableFilterComposer
    extends Composer<_$AppDatabase, $TrexPhotoRowsTable> {
  $$TrexPhotoRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trexId => $composableBuilder(
    column: $table.trexId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get alongM => $composableBuilder(
    column: $table.alongM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get offM => $composableBuilder(
    column: $table.offM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrexPhotoRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $TrexPhotoRowsTable> {
  $$TrexPhotoRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trexId => $composableBuilder(
    column: $table.trexId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get alongM => $composableBuilder(
    column: $table.alongM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get offM => $composableBuilder(
    column: $table.offM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrexPhotoRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrexPhotoRowsTable> {
  $$TrexPhotoRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get trexId =>
      $composableBuilder(column: $table.trexId, builder: (column) => column);

  GeneratedColumn<String> get file =>
      $composableBuilder(column: $table.file, builder: (column) => column);

  GeneratedColumn<String> get caption =>
      $composableBuilder(column: $table.caption, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lon =>
      $composableBuilder(column: $table.lon, builder: (column) => column);

  GeneratedColumn<double> get alongM =>
      $composableBuilder(column: $table.alongM, builder: (column) => column);

  GeneratedColumn<double> get offM =>
      $composableBuilder(column: $table.offM, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );
}

class $$TrexPhotoRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrexPhotoRowsTable,
          TrexPhotoRow,
          $$TrexPhotoRowsTableFilterComposer,
          $$TrexPhotoRowsTableOrderingComposer,
          $$TrexPhotoRowsTableAnnotationComposer,
          $$TrexPhotoRowsTableCreateCompanionBuilder,
          $$TrexPhotoRowsTableUpdateCompanionBuilder,
          (
            TrexPhotoRow,
            BaseReferences<_$AppDatabase, $TrexPhotoRowsTable, TrexPhotoRow>,
          ),
          TrexPhotoRow,
          PrefetchHooks Function()
        > {
  $$TrexPhotoRowsTableTableManager(_$AppDatabase db, $TrexPhotoRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrexPhotoRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrexPhotoRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrexPhotoRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> trexId = const Value.absent(),
                Value<String> file = const Value.absent(),
                Value<String> caption = const Value.absent(),
                Value<double> lat = const Value.absent(),
                Value<double> lon = const Value.absent(),
                Value<double> alongM = const Value.absent(),
                Value<double> offM = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrexPhotoRowsCompanion(
                id: id,
                trexId: trexId,
                file: file,
                caption: caption,
                lat: lat,
                lon: lon,
                alongM: alongM,
                offM: offM,
                createdAtMs: createdAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String trexId,
                required String file,
                Value<String> caption = const Value.absent(),
                required double lat,
                required double lon,
                required double alongM,
                required double offM,
                required int createdAtMs,
                Value<int> rowid = const Value.absent(),
              }) => TrexPhotoRowsCompanion.insert(
                id: id,
                trexId: trexId,
                file: file,
                caption: caption,
                lat: lat,
                lon: lon,
                alongM: alongM,
                offM: offM,
                createdAtMs: createdAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrexPhotoRowsTable, TrexPhotoRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TrexPhotoRowsTable,
                    TrexPhotoRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrexPhotoRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrexPhotoRowsTable,
      TrexPhotoRow,
      $$TrexPhotoRowsTableFilterComposer,
      $$TrexPhotoRowsTableOrderingComposer,
      $$TrexPhotoRowsTableAnnotationComposer,
      $$TrexPhotoRowsTableCreateCompanionBuilder,
      $$TrexPhotoRowsTableUpdateCompanionBuilder,
      (
        TrexPhotoRow,
        BaseReferences<_$AppDatabase, $TrexPhotoRowsTable, TrexPhotoRow>,
      ),
      TrexPhotoRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ChannelMessageRowsTableTableManager get channelMessageRows =>
      $$ChannelMessageRowsTableTableManager(_db, _db.channelMessageRows);
  $$ContactMessageRowsTableTableManager get contactMessageRows =>
      $$ContactMessageRowsTableTableManager(_db, _db.contactMessageRows);
  $$ChannelReadMarksTableTableManager get channelReadMarks =>
      $$ChannelReadMarksTableTableManager(_db, _db.channelReadMarks);
  $$ContactReadMarksTableTableManager get contactReadMarks =>
      $$ContactReadMarksTableTableManager(_db, _db.contactReadMarks);
  $$ContactRowsTableTableManager get contactRows =>
      $$ContactRowsTableTableManager(_db, _db.contactRows);
  $$DiscoveredContactRowsTableTableManager get discoveredContactRows =>
      $$DiscoveredContactRowsTableTableManager(_db, _db.discoveredContactRows);
  $$CachedChannelRowsTableTableManager get cachedChannelRows =>
      $$CachedChannelRowsTableTableManager(_db, _db.cachedChannelRows);
  $$ContactNoteRowsTableTableManager get contactNoteRows =>
      $$ContactNoteRowsTableTableManager(_db, _db.contactNoteRows);
  $$CompanionRowsTableTableManager get companionRows =>
      $$CompanionRowsTableTableManager(_db, _db.companionRows);
  $$ConversationClearRowsTableTableManager get conversationClearRows =>
      $$ConversationClearRowsTableTableManager(_db, _db.conversationClearRows);
  $$MessageDeleteRowsTableTableManager get messageDeleteRows =>
      $$MessageDeleteRowsTableTableManager(_db, _db.messageDeleteRows);
  $$TrexRowsTableTableManager get trexRows =>
      $$TrexRowsTableTableManager(_db, _db.trexRows);
  $$TrexWaypointRowsTableTableManager get trexWaypointRows =>
      $$TrexWaypointRowsTableTableManager(_db, _db.trexWaypointRows);
  $$TrexPhotoRowsTableTableManager get trexPhotoRows =>
      $$TrexPhotoRowsTableTableManager(_db, _db.trexPhotoRows);
}
