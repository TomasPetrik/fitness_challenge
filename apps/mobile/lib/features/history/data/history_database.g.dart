// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_database.dart';

// ignore_for_file: type=lint
class $TrainingsTable extends Trainings
    with TableInfo<$TrainingsTable, Training> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrainingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _localIdMeta = const VerificationMeta(
    'localId',
  );
  @override
  late final GeneratedColumn<int> localId = GeneratedColumn<int>(
    'local_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _clientIdMeta = const VerificationMeta(
    'clientId',
  );
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originDeviceMeta = const VerificationMeta(
    'originDevice',
  );
  @override
  late final GeneratedColumn<String> originDevice = GeneratedColumn<String>(
    'origin_device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _cardioModeMeta = const VerificationMeta(
    'cardioMode',
  );
  @override
  late final GeneratedColumn<String> cardioMode = GeneratedColumn<String>(
    'cardio_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> startedAtUs =
      GeneratedColumn<int>(
        'started_at_us',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TrainingsTable.$converterstartedAtUs);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> endedAtUs =
      GeneratedColumn<int>(
        'ended_at_us',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TrainingsTable.$converterendedAtUsn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> deletedAtUs =
      GeneratedColumn<int>(
        'deleted_at_us',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TrainingsTable.$converterdeletedAtUsn);
  static const VerificationMeta _sampleCountMeta = const VerificationMeta(
    'sampleCount',
  );
  @override
  late final GeneratedColumn<int> sampleCount = GeneratedColumn<int>(
    'sample_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _avgBpmMeta = const VerificationMeta('avgBpm');
  @override
  late final GeneratedColumn<double> avgBpm = GeneratedColumn<double>(
    'avg_bpm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minBpmMeta = const VerificationMeta('minBpm');
  @override
  late final GeneratedColumn<int> minBpm = GeneratedColumn<int>(
    'min_bpm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxBpmMeta = const VerificationMeta('maxBpm');
  @override
  late final GeneratedColumn<int> maxBpm = GeneratedColumn<int>(
    'max_bpm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _syncedRevisionMeta = const VerificationMeta(
    'syncedRevision',
  );
  @override
  late final GeneratedColumn<int> syncedRevision = GeneratedColumn<int>(
    'synced_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _syncedFingerprintMeta = const VerificationMeta(
    'syncedFingerprint',
  );
  @override
  late final GeneratedColumn<String> syncedFingerprint =
      GeneratedColumn<String>(
        'synced_fingerprint',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _payloadPurgedMeta = const VerificationMeta(
    'payloadPurged',
  );
  @override
  late final GeneratedColumn<bool> payloadPurged = GeneratedColumn<bool>(
    'payload_purged',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("payload_purged" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    localId,
    clientId,
    originDevice,
    state,
    kind,
    cardioMode,
    startedAtUs,
    endedAtUs,
    deletedAtUs,
    sampleCount,
    avgBpm,
    minBpm,
    maxBpm,
    revision,
    syncedRevision,
    syncedFingerprint,
    payloadPurged,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trainings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Training> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('local_id')) {
      context.handle(
        _localIdMeta,
        localId.isAcceptableOrUnknown(data['local_id']!, _localIdMeta),
      );
    }
    if (data.containsKey('client_id')) {
      context.handle(
        _clientIdMeta,
        clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('origin_device')) {
      context.handle(
        _originDeviceMeta,
        originDevice.isAcceptableOrUnknown(
          data['origin_device']!,
          _originDeviceMeta,
        ),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('cardio_mode')) {
      context.handle(
        _cardioModeMeta,
        cardioMode.isAcceptableOrUnknown(data['cardio_mode']!, _cardioModeMeta),
      );
    }
    if (data.containsKey('sample_count')) {
      context.handle(
        _sampleCountMeta,
        sampleCount.isAcceptableOrUnknown(
          data['sample_count']!,
          _sampleCountMeta,
        ),
      );
    }
    if (data.containsKey('avg_bpm')) {
      context.handle(
        _avgBpmMeta,
        avgBpm.isAcceptableOrUnknown(data['avg_bpm']!, _avgBpmMeta),
      );
    }
    if (data.containsKey('min_bpm')) {
      context.handle(
        _minBpmMeta,
        minBpm.isAcceptableOrUnknown(data['min_bpm']!, _minBpmMeta),
      );
    }
    if (data.containsKey('max_bpm')) {
      context.handle(
        _maxBpmMeta,
        maxBpm.isAcceptableOrUnknown(data['max_bpm']!, _maxBpmMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('synced_revision')) {
      context.handle(
        _syncedRevisionMeta,
        syncedRevision.isAcceptableOrUnknown(
          data['synced_revision']!,
          _syncedRevisionMeta,
        ),
      );
    }
    if (data.containsKey('synced_fingerprint')) {
      context.handle(
        _syncedFingerprintMeta,
        syncedFingerprint.isAcceptableOrUnknown(
          data['synced_fingerprint']!,
          _syncedFingerprintMeta,
        ),
      );
    }
    if (data.containsKey('payload_purged')) {
      context.handle(
        _payloadPurgedMeta,
        payloadPurged.isAcceptableOrUnknown(
          data['payload_purged']!,
          _payloadPurgedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {localId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {originDevice, clientId},
  ];
  @override
  Training map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Training(
      localId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_id'],
      )!,
      clientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_id'],
      )!,
      originDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      cardioMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cardio_mode'],
      ),
      startedAtUs: $TrainingsTable.$converterstartedAtUs.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}started_at_us'],
        )!,
      ),
      endedAtUs: $TrainingsTable.$converterendedAtUsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}ended_at_us'],
        ),
      ),
      deletedAtUs: $TrainingsTable.$converterdeletedAtUsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}deleted_at_us'],
        ),
      ),
      sampleCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sample_count'],
      )!,
      avgBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}avg_bpm'],
      ),
      minBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_bpm'],
      ),
      maxBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_bpm'],
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      syncedRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synced_revision'],
      )!,
      syncedFingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}synced_fingerprint'],
      ),
      payloadPurged: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}payload_purged'],
      )!,
    );
  }

  @override
  $TrainingsTable createAlias(String alias) {
    return $TrainingsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterstartedAtUs =
      const UtcMicrosConverter();
  static TypeConverter<DateTime, int> $converterendedAtUs =
      const UtcMicrosConverter();
  static TypeConverter<DateTime?, int?> $converterendedAtUsn =
      NullAwareTypeConverter.wrap($converterendedAtUs);
  static TypeConverter<DateTime, int> $converterdeletedAtUs =
      const UtcMicrosConverter();
  static TypeConverter<DateTime?, int?> $converterdeletedAtUsn =
      NullAwareTypeConverter.wrap($converterdeletedAtUs);
}

class Training extends DataClass implements Insertable<Training> {
  final int localId;

  /// Today's training id. Sent to the server as `id`.
  final String clientId;

  /// Empty when this phone recorded the training. Otherwise the origin used
  /// when the row was downloaded.
  final String originDevice;

  /// `active`, `completed`, or `archived`.
  final String state;
  final String kind;
  final String? cardioMode;
  final DateTime startedAtUs;

  /// Null only while [state] is `active`.
  final DateTime? endedAtUs;
  final DateTime? deletedAtUs;
  final int sampleCount;
  final double? avgBpm;
  final int? minBpm;
  final int? maxBpm;
  final int revision;
  final int syncedRevision;

  /// Server `sync_digest` of the last confirmed copy.
  final String? syncedFingerprint;
  final bool payloadPurged;
  const Training({
    required this.localId,
    required this.clientId,
    required this.originDevice,
    required this.state,
    required this.kind,
    this.cardioMode,
    required this.startedAtUs,
    this.endedAtUs,
    this.deletedAtUs,
    required this.sampleCount,
    this.avgBpm,
    this.minBpm,
    this.maxBpm,
    required this.revision,
    required this.syncedRevision,
    this.syncedFingerprint,
    required this.payloadPurged,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['local_id'] = Variable<int>(localId);
    map['client_id'] = Variable<String>(clientId);
    map['origin_device'] = Variable<String>(originDevice);
    map['state'] = Variable<String>(state);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || cardioMode != null) {
      map['cardio_mode'] = Variable<String>(cardioMode);
    }
    {
      map['started_at_us'] = Variable<int>(
        $TrainingsTable.$converterstartedAtUs.toSql(startedAtUs),
      );
    }
    if (!nullToAbsent || endedAtUs != null) {
      map['ended_at_us'] = Variable<int>(
        $TrainingsTable.$converterendedAtUsn.toSql(endedAtUs),
      );
    }
    if (!nullToAbsent || deletedAtUs != null) {
      map['deleted_at_us'] = Variable<int>(
        $TrainingsTable.$converterdeletedAtUsn.toSql(deletedAtUs),
      );
    }
    map['sample_count'] = Variable<int>(sampleCount);
    if (!nullToAbsent || avgBpm != null) {
      map['avg_bpm'] = Variable<double>(avgBpm);
    }
    if (!nullToAbsent || minBpm != null) {
      map['min_bpm'] = Variable<int>(minBpm);
    }
    if (!nullToAbsent || maxBpm != null) {
      map['max_bpm'] = Variable<int>(maxBpm);
    }
    map['revision'] = Variable<int>(revision);
    map['synced_revision'] = Variable<int>(syncedRevision);
    if (!nullToAbsent || syncedFingerprint != null) {
      map['synced_fingerprint'] = Variable<String>(syncedFingerprint);
    }
    map['payload_purged'] = Variable<bool>(payloadPurged);
    return map;
  }

  TrainingsCompanion toCompanion(bool nullToAbsent) {
    return TrainingsCompanion(
      localId: Value(localId),
      clientId: Value(clientId),
      originDevice: Value(originDevice),
      state: Value(state),
      kind: Value(kind),
      cardioMode: cardioMode == null && nullToAbsent
          ? const Value.absent()
          : Value(cardioMode),
      startedAtUs: Value(startedAtUs),
      endedAtUs: endedAtUs == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAtUs),
      deletedAtUs: deletedAtUs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUs),
      sampleCount: Value(sampleCount),
      avgBpm: avgBpm == null && nullToAbsent
          ? const Value.absent()
          : Value(avgBpm),
      minBpm: minBpm == null && nullToAbsent
          ? const Value.absent()
          : Value(minBpm),
      maxBpm: maxBpm == null && nullToAbsent
          ? const Value.absent()
          : Value(maxBpm),
      revision: Value(revision),
      syncedRevision: Value(syncedRevision),
      syncedFingerprint: syncedFingerprint == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedFingerprint),
      payloadPurged: Value(payloadPurged),
    );
  }

  factory Training.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Training(
      localId: serializer.fromJson<int>(json['localId']),
      clientId: serializer.fromJson<String>(json['clientId']),
      originDevice: serializer.fromJson<String>(json['originDevice']),
      state: serializer.fromJson<String>(json['state']),
      kind: serializer.fromJson<String>(json['kind']),
      cardioMode: serializer.fromJson<String?>(json['cardioMode']),
      startedAtUs: serializer.fromJson<DateTime>(json['startedAtUs']),
      endedAtUs: serializer.fromJson<DateTime?>(json['endedAtUs']),
      deletedAtUs: serializer.fromJson<DateTime?>(json['deletedAtUs']),
      sampleCount: serializer.fromJson<int>(json['sampleCount']),
      avgBpm: serializer.fromJson<double?>(json['avgBpm']),
      minBpm: serializer.fromJson<int?>(json['minBpm']),
      maxBpm: serializer.fromJson<int?>(json['maxBpm']),
      revision: serializer.fromJson<int>(json['revision']),
      syncedRevision: serializer.fromJson<int>(json['syncedRevision']),
      syncedFingerprint: serializer.fromJson<String?>(
        json['syncedFingerprint'],
      ),
      payloadPurged: serializer.fromJson<bool>(json['payloadPurged']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'localId': serializer.toJson<int>(localId),
      'clientId': serializer.toJson<String>(clientId),
      'originDevice': serializer.toJson<String>(originDevice),
      'state': serializer.toJson<String>(state),
      'kind': serializer.toJson<String>(kind),
      'cardioMode': serializer.toJson<String?>(cardioMode),
      'startedAtUs': serializer.toJson<DateTime>(startedAtUs),
      'endedAtUs': serializer.toJson<DateTime?>(endedAtUs),
      'deletedAtUs': serializer.toJson<DateTime?>(deletedAtUs),
      'sampleCount': serializer.toJson<int>(sampleCount),
      'avgBpm': serializer.toJson<double?>(avgBpm),
      'minBpm': serializer.toJson<int?>(minBpm),
      'maxBpm': serializer.toJson<int?>(maxBpm),
      'revision': serializer.toJson<int>(revision),
      'syncedRevision': serializer.toJson<int>(syncedRevision),
      'syncedFingerprint': serializer.toJson<String?>(syncedFingerprint),
      'payloadPurged': serializer.toJson<bool>(payloadPurged),
    };
  }

  Training copyWith({
    int? localId,
    String? clientId,
    String? originDevice,
    String? state,
    String? kind,
    Value<String?> cardioMode = const Value.absent(),
    DateTime? startedAtUs,
    Value<DateTime?> endedAtUs = const Value.absent(),
    Value<DateTime?> deletedAtUs = const Value.absent(),
    int? sampleCount,
    Value<double?> avgBpm = const Value.absent(),
    Value<int?> minBpm = const Value.absent(),
    Value<int?> maxBpm = const Value.absent(),
    int? revision,
    int? syncedRevision,
    Value<String?> syncedFingerprint = const Value.absent(),
    bool? payloadPurged,
  }) => Training(
    localId: localId ?? this.localId,
    clientId: clientId ?? this.clientId,
    originDevice: originDevice ?? this.originDevice,
    state: state ?? this.state,
    kind: kind ?? this.kind,
    cardioMode: cardioMode.present ? cardioMode.value : this.cardioMode,
    startedAtUs: startedAtUs ?? this.startedAtUs,
    endedAtUs: endedAtUs.present ? endedAtUs.value : this.endedAtUs,
    deletedAtUs: deletedAtUs.present ? deletedAtUs.value : this.deletedAtUs,
    sampleCount: sampleCount ?? this.sampleCount,
    avgBpm: avgBpm.present ? avgBpm.value : this.avgBpm,
    minBpm: minBpm.present ? minBpm.value : this.minBpm,
    maxBpm: maxBpm.present ? maxBpm.value : this.maxBpm,
    revision: revision ?? this.revision,
    syncedRevision: syncedRevision ?? this.syncedRevision,
    syncedFingerprint: syncedFingerprint.present
        ? syncedFingerprint.value
        : this.syncedFingerprint,
    payloadPurged: payloadPurged ?? this.payloadPurged,
  );
  Training copyWithCompanion(TrainingsCompanion data) {
    return Training(
      localId: data.localId.present ? data.localId.value : this.localId,
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      originDevice: data.originDevice.present
          ? data.originDevice.value
          : this.originDevice,
      state: data.state.present ? data.state.value : this.state,
      kind: data.kind.present ? data.kind.value : this.kind,
      cardioMode: data.cardioMode.present
          ? data.cardioMode.value
          : this.cardioMode,
      startedAtUs: data.startedAtUs.present
          ? data.startedAtUs.value
          : this.startedAtUs,
      endedAtUs: data.endedAtUs.present ? data.endedAtUs.value : this.endedAtUs,
      deletedAtUs: data.deletedAtUs.present
          ? data.deletedAtUs.value
          : this.deletedAtUs,
      sampleCount: data.sampleCount.present
          ? data.sampleCount.value
          : this.sampleCount,
      avgBpm: data.avgBpm.present ? data.avgBpm.value : this.avgBpm,
      minBpm: data.minBpm.present ? data.minBpm.value : this.minBpm,
      maxBpm: data.maxBpm.present ? data.maxBpm.value : this.maxBpm,
      revision: data.revision.present ? data.revision.value : this.revision,
      syncedRevision: data.syncedRevision.present
          ? data.syncedRevision.value
          : this.syncedRevision,
      syncedFingerprint: data.syncedFingerprint.present
          ? data.syncedFingerprint.value
          : this.syncedFingerprint,
      payloadPurged: data.payloadPurged.present
          ? data.payloadPurged.value
          : this.payloadPurged,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Training(')
          ..write('localId: $localId, ')
          ..write('clientId: $clientId, ')
          ..write('originDevice: $originDevice, ')
          ..write('state: $state, ')
          ..write('kind: $kind, ')
          ..write('cardioMode: $cardioMode, ')
          ..write('startedAtUs: $startedAtUs, ')
          ..write('endedAtUs: $endedAtUs, ')
          ..write('deletedAtUs: $deletedAtUs, ')
          ..write('sampleCount: $sampleCount, ')
          ..write('avgBpm: $avgBpm, ')
          ..write('minBpm: $minBpm, ')
          ..write('maxBpm: $maxBpm, ')
          ..write('revision: $revision, ')
          ..write('syncedRevision: $syncedRevision, ')
          ..write('syncedFingerprint: $syncedFingerprint, ')
          ..write('payloadPurged: $payloadPurged')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    localId,
    clientId,
    originDevice,
    state,
    kind,
    cardioMode,
    startedAtUs,
    endedAtUs,
    deletedAtUs,
    sampleCount,
    avgBpm,
    minBpm,
    maxBpm,
    revision,
    syncedRevision,
    syncedFingerprint,
    payloadPurged,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Training &&
          other.localId == this.localId &&
          other.clientId == this.clientId &&
          other.originDevice == this.originDevice &&
          other.state == this.state &&
          other.kind == this.kind &&
          other.cardioMode == this.cardioMode &&
          other.startedAtUs == this.startedAtUs &&
          other.endedAtUs == this.endedAtUs &&
          other.deletedAtUs == this.deletedAtUs &&
          other.sampleCount == this.sampleCount &&
          other.avgBpm == this.avgBpm &&
          other.minBpm == this.minBpm &&
          other.maxBpm == this.maxBpm &&
          other.revision == this.revision &&
          other.syncedRevision == this.syncedRevision &&
          other.syncedFingerprint == this.syncedFingerprint &&
          other.payloadPurged == this.payloadPurged);
}

class TrainingsCompanion extends UpdateCompanion<Training> {
  final Value<int> localId;
  final Value<String> clientId;
  final Value<String> originDevice;
  final Value<String> state;
  final Value<String> kind;
  final Value<String?> cardioMode;
  final Value<DateTime> startedAtUs;
  final Value<DateTime?> endedAtUs;
  final Value<DateTime?> deletedAtUs;
  final Value<int> sampleCount;
  final Value<double?> avgBpm;
  final Value<int?> minBpm;
  final Value<int?> maxBpm;
  final Value<int> revision;
  final Value<int> syncedRevision;
  final Value<String?> syncedFingerprint;
  final Value<bool> payloadPurged;
  const TrainingsCompanion({
    this.localId = const Value.absent(),
    this.clientId = const Value.absent(),
    this.originDevice = const Value.absent(),
    this.state = const Value.absent(),
    this.kind = const Value.absent(),
    this.cardioMode = const Value.absent(),
    this.startedAtUs = const Value.absent(),
    this.endedAtUs = const Value.absent(),
    this.deletedAtUs = const Value.absent(),
    this.sampleCount = const Value.absent(),
    this.avgBpm = const Value.absent(),
    this.minBpm = const Value.absent(),
    this.maxBpm = const Value.absent(),
    this.revision = const Value.absent(),
    this.syncedRevision = const Value.absent(),
    this.syncedFingerprint = const Value.absent(),
    this.payloadPurged = const Value.absent(),
  });
  TrainingsCompanion.insert({
    this.localId = const Value.absent(),
    required String clientId,
    this.originDevice = const Value.absent(),
    required String state,
    required String kind,
    this.cardioMode = const Value.absent(),
    required DateTime startedAtUs,
    this.endedAtUs = const Value.absent(),
    this.deletedAtUs = const Value.absent(),
    this.sampleCount = const Value.absent(),
    this.avgBpm = const Value.absent(),
    this.minBpm = const Value.absent(),
    this.maxBpm = const Value.absent(),
    this.revision = const Value.absent(),
    this.syncedRevision = const Value.absent(),
    this.syncedFingerprint = const Value.absent(),
    this.payloadPurged = const Value.absent(),
  }) : clientId = Value(clientId),
       state = Value(state),
       kind = Value(kind),
       startedAtUs = Value(startedAtUs);
  static Insertable<Training> custom({
    Expression<int>? localId,
    Expression<String>? clientId,
    Expression<String>? originDevice,
    Expression<String>? state,
    Expression<String>? kind,
    Expression<String>? cardioMode,
    Expression<int>? startedAtUs,
    Expression<int>? endedAtUs,
    Expression<int>? deletedAtUs,
    Expression<int>? sampleCount,
    Expression<double>? avgBpm,
    Expression<int>? minBpm,
    Expression<int>? maxBpm,
    Expression<int>? revision,
    Expression<int>? syncedRevision,
    Expression<String>? syncedFingerprint,
    Expression<bool>? payloadPurged,
  }) {
    return RawValuesInsertable({
      if (localId != null) 'local_id': localId,
      if (clientId != null) 'client_id': clientId,
      if (originDevice != null) 'origin_device': originDevice,
      if (state != null) 'state': state,
      if (kind != null) 'kind': kind,
      if (cardioMode != null) 'cardio_mode': cardioMode,
      if (startedAtUs != null) 'started_at_us': startedAtUs,
      if (endedAtUs != null) 'ended_at_us': endedAtUs,
      if (deletedAtUs != null) 'deleted_at_us': deletedAtUs,
      if (sampleCount != null) 'sample_count': sampleCount,
      if (avgBpm != null) 'avg_bpm': avgBpm,
      if (minBpm != null) 'min_bpm': minBpm,
      if (maxBpm != null) 'max_bpm': maxBpm,
      if (revision != null) 'revision': revision,
      if (syncedRevision != null) 'synced_revision': syncedRevision,
      if (syncedFingerprint != null) 'synced_fingerprint': syncedFingerprint,
      if (payloadPurged != null) 'payload_purged': payloadPurged,
    });
  }

  TrainingsCompanion copyWith({
    Value<int>? localId,
    Value<String>? clientId,
    Value<String>? originDevice,
    Value<String>? state,
    Value<String>? kind,
    Value<String?>? cardioMode,
    Value<DateTime>? startedAtUs,
    Value<DateTime?>? endedAtUs,
    Value<DateTime?>? deletedAtUs,
    Value<int>? sampleCount,
    Value<double?>? avgBpm,
    Value<int?>? minBpm,
    Value<int?>? maxBpm,
    Value<int>? revision,
    Value<int>? syncedRevision,
    Value<String?>? syncedFingerprint,
    Value<bool>? payloadPurged,
  }) {
    return TrainingsCompanion(
      localId: localId ?? this.localId,
      clientId: clientId ?? this.clientId,
      originDevice: originDevice ?? this.originDevice,
      state: state ?? this.state,
      kind: kind ?? this.kind,
      cardioMode: cardioMode ?? this.cardioMode,
      startedAtUs: startedAtUs ?? this.startedAtUs,
      endedAtUs: endedAtUs ?? this.endedAtUs,
      deletedAtUs: deletedAtUs ?? this.deletedAtUs,
      sampleCount: sampleCount ?? this.sampleCount,
      avgBpm: avgBpm ?? this.avgBpm,
      minBpm: minBpm ?? this.minBpm,
      maxBpm: maxBpm ?? this.maxBpm,
      revision: revision ?? this.revision,
      syncedRevision: syncedRevision ?? this.syncedRevision,
      syncedFingerprint: syncedFingerprint ?? this.syncedFingerprint,
      payloadPurged: payloadPurged ?? this.payloadPurged,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (localId.present) {
      map['local_id'] = Variable<int>(localId.value);
    }
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (originDevice.present) {
      map['origin_device'] = Variable<String>(originDevice.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (cardioMode.present) {
      map['cardio_mode'] = Variable<String>(cardioMode.value);
    }
    if (startedAtUs.present) {
      map['started_at_us'] = Variable<int>(
        $TrainingsTable.$converterstartedAtUs.toSql(startedAtUs.value),
      );
    }
    if (endedAtUs.present) {
      map['ended_at_us'] = Variable<int>(
        $TrainingsTable.$converterendedAtUsn.toSql(endedAtUs.value),
      );
    }
    if (deletedAtUs.present) {
      map['deleted_at_us'] = Variable<int>(
        $TrainingsTable.$converterdeletedAtUsn.toSql(deletedAtUs.value),
      );
    }
    if (sampleCount.present) {
      map['sample_count'] = Variable<int>(sampleCount.value);
    }
    if (avgBpm.present) {
      map['avg_bpm'] = Variable<double>(avgBpm.value);
    }
    if (minBpm.present) {
      map['min_bpm'] = Variable<int>(minBpm.value);
    }
    if (maxBpm.present) {
      map['max_bpm'] = Variable<int>(maxBpm.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (syncedRevision.present) {
      map['synced_revision'] = Variable<int>(syncedRevision.value);
    }
    if (syncedFingerprint.present) {
      map['synced_fingerprint'] = Variable<String>(syncedFingerprint.value);
    }
    if (payloadPurged.present) {
      map['payload_purged'] = Variable<bool>(payloadPurged.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrainingsCompanion(')
          ..write('localId: $localId, ')
          ..write('clientId: $clientId, ')
          ..write('originDevice: $originDevice, ')
          ..write('state: $state, ')
          ..write('kind: $kind, ')
          ..write('cardioMode: $cardioMode, ')
          ..write('startedAtUs: $startedAtUs, ')
          ..write('endedAtUs: $endedAtUs, ')
          ..write('deletedAtUs: $deletedAtUs, ')
          ..write('sampleCount: $sampleCount, ')
          ..write('avgBpm: $avgBpm, ')
          ..write('minBpm: $minBpm, ')
          ..write('maxBpm: $maxBpm, ')
          ..write('revision: $revision, ')
          ..write('syncedRevision: $syncedRevision, ')
          ..write('syncedFingerprint: $syncedFingerprint, ')
          ..write('payloadPurged: $payloadPurged')
          ..write(')'))
        .toString();
  }
}

class $HeartRateSamplesTable extends HeartRateSamples
    with TableInfo<$HeartRateSamplesTable, HeartRateSample> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HeartRateSamplesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trainingIdMeta = const VerificationMeta(
    'trainingId',
  );
  @override
  late final GeneratedColumn<int> trainingId = GeneratedColumn<int>(
    'training_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trainings (local_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _offsetUsMeta = const VerificationMeta(
    'offsetUs',
  );
  @override
  late final GeneratedColumn<int> offsetUs = GeneratedColumn<int>(
    'offset_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bpmMeta = const VerificationMeta('bpm');
  @override
  late final GeneratedColumn<int> bpm = GeneratedColumn<int>(
    'bpm',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [trainingId, seq, offsetUs, bpm];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'heart_rate_samples';
  @override
  VerificationContext validateIntegrity(
    Insertable<HeartRateSample> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('training_id')) {
      context.handle(
        _trainingIdMeta,
        trainingId.isAcceptableOrUnknown(data['training_id']!, _trainingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trainingIdMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('offset_us')) {
      context.handle(
        _offsetUsMeta,
        offsetUs.isAcceptableOrUnknown(data['offset_us']!, _offsetUsMeta),
      );
    } else if (isInserting) {
      context.missing(_offsetUsMeta);
    }
    if (data.containsKey('bpm')) {
      context.handle(
        _bpmMeta,
        bpm.isAcceptableOrUnknown(data['bpm']!, _bpmMeta),
      );
    } else if (isInserting) {
      context.missing(_bpmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trainingId, seq};
  @override
  HeartRateSample map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HeartRateSample(
      trainingId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}training_id'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      offsetUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}offset_us'],
      )!,
      bpm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bpm'],
      )!,
    );
  }

  @override
  $HeartRateSamplesTable createAlias(String alias) {
    return $HeartRateSamplesTable(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
}

class HeartRateSample extends DataClass implements Insertable<HeartRateSample> {
  final int trainingId;
  final int seq;

  /// Microseconds from the training start. May be negative.
  final int offsetUs;
  final int bpm;
  const HeartRateSample({
    required this.trainingId,
    required this.seq,
    required this.offsetUs,
    required this.bpm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['training_id'] = Variable<int>(trainingId);
    map['seq'] = Variable<int>(seq);
    map['offset_us'] = Variable<int>(offsetUs);
    map['bpm'] = Variable<int>(bpm);
    return map;
  }

  HeartRateSamplesCompanion toCompanion(bool nullToAbsent) {
    return HeartRateSamplesCompanion(
      trainingId: Value(trainingId),
      seq: Value(seq),
      offsetUs: Value(offsetUs),
      bpm: Value(bpm),
    );
  }

  factory HeartRateSample.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HeartRateSample(
      trainingId: serializer.fromJson<int>(json['trainingId']),
      seq: serializer.fromJson<int>(json['seq']),
      offsetUs: serializer.fromJson<int>(json['offsetUs']),
      bpm: serializer.fromJson<int>(json['bpm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'trainingId': serializer.toJson<int>(trainingId),
      'seq': serializer.toJson<int>(seq),
      'offsetUs': serializer.toJson<int>(offsetUs),
      'bpm': serializer.toJson<int>(bpm),
    };
  }

  HeartRateSample copyWith({
    int? trainingId,
    int? seq,
    int? offsetUs,
    int? bpm,
  }) => HeartRateSample(
    trainingId: trainingId ?? this.trainingId,
    seq: seq ?? this.seq,
    offsetUs: offsetUs ?? this.offsetUs,
    bpm: bpm ?? this.bpm,
  );
  HeartRateSample copyWithCompanion(HeartRateSamplesCompanion data) {
    return HeartRateSample(
      trainingId: data.trainingId.present
          ? data.trainingId.value
          : this.trainingId,
      seq: data.seq.present ? data.seq.value : this.seq,
      offsetUs: data.offsetUs.present ? data.offsetUs.value : this.offsetUs,
      bpm: data.bpm.present ? data.bpm.value : this.bpm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HeartRateSample(')
          ..write('trainingId: $trainingId, ')
          ..write('seq: $seq, ')
          ..write('offsetUs: $offsetUs, ')
          ..write('bpm: $bpm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(trainingId, seq, offsetUs, bpm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HeartRateSample &&
          other.trainingId == this.trainingId &&
          other.seq == this.seq &&
          other.offsetUs == this.offsetUs &&
          other.bpm == this.bpm);
}

class HeartRateSamplesCompanion extends UpdateCompanion<HeartRateSample> {
  final Value<int> trainingId;
  final Value<int> seq;
  final Value<int> offsetUs;
  final Value<int> bpm;
  const HeartRateSamplesCompanion({
    this.trainingId = const Value.absent(),
    this.seq = const Value.absent(),
    this.offsetUs = const Value.absent(),
    this.bpm = const Value.absent(),
  });
  HeartRateSamplesCompanion.insert({
    required int trainingId,
    required int seq,
    required int offsetUs,
    required int bpm,
  }) : trainingId = Value(trainingId),
       seq = Value(seq),
       offsetUs = Value(offsetUs),
       bpm = Value(bpm);
  static Insertable<HeartRateSample> custom({
    Expression<int>? trainingId,
    Expression<int>? seq,
    Expression<int>? offsetUs,
    Expression<int>? bpm,
  }) {
    return RawValuesInsertable({
      if (trainingId != null) 'training_id': trainingId,
      if (seq != null) 'seq': seq,
      if (offsetUs != null) 'offset_us': offsetUs,
      if (bpm != null) 'bpm': bpm,
    });
  }

  HeartRateSamplesCompanion copyWith({
    Value<int>? trainingId,
    Value<int>? seq,
    Value<int>? offsetUs,
    Value<int>? bpm,
  }) {
    return HeartRateSamplesCompanion(
      trainingId: trainingId ?? this.trainingId,
      seq: seq ?? this.seq,
      offsetUs: offsetUs ?? this.offsetUs,
      bpm: bpm ?? this.bpm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trainingId.present) {
      map['training_id'] = Variable<int>(trainingId.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (offsetUs.present) {
      map['offset_us'] = Variable<int>(offsetUs.value);
    }
    if (bpm.present) {
      map['bpm'] = Variable<int>(bpm.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HeartRateSamplesCompanion(')
          ..write('trainingId: $trainingId, ')
          ..write('seq: $seq, ')
          ..write('offsetUs: $offsetUs, ')
          ..write('bpm: $bpm')
          ..write(')'))
        .toString();
  }
}

class $TrainingDetailsTable extends TrainingDetails
    with TableInfo<$TrainingDetailsTable, TrainingDetail> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrainingDetailsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trainingIdMeta = const VerificationMeta(
    'trainingId',
  );
  @override
  late final GeneratedColumn<int> trainingId = GeneratedColumn<int>(
    'training_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trainings (local_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _exercisesJsonMeta = const VerificationMeta(
    'exercisesJson',
  );
  @override
  late final GeneratedColumn<String> exercisesJson = GeneratedColumn<String>(
    'exercises_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _effortSpansJsonMeta = const VerificationMeta(
    'effortSpansJson',
  );
  @override
  late final GeneratedColumn<String> effortSpansJson = GeneratedColumn<String>(
    'effort_spans_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    trainingId,
    exercisesJson,
    effortSpansJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'training_details';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrainingDetail> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('training_id')) {
      context.handle(
        _trainingIdMeta,
        trainingId.isAcceptableOrUnknown(data['training_id']!, _trainingIdMeta),
      );
    }
    if (data.containsKey('exercises_json')) {
      context.handle(
        _exercisesJsonMeta,
        exercisesJson.isAcceptableOrUnknown(
          data['exercises_json']!,
          _exercisesJsonMeta,
        ),
      );
    }
    if (data.containsKey('effort_spans_json')) {
      context.handle(
        _effortSpansJsonMeta,
        effortSpansJson.isAcceptableOrUnknown(
          data['effort_spans_json']!,
          _effortSpansJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trainingId};
  @override
  TrainingDetail map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrainingDetail(
      trainingId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}training_id'],
      )!,
      exercisesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercises_json'],
      ),
      effortSpansJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effort_spans_json'],
      ),
    );
  }

  @override
  $TrainingDetailsTable createAlias(String alias) {
    return $TrainingDetailsTable(attachedDatabase, alias);
  }
}

class TrainingDetail extends DataClass implements Insertable<TrainingDetail> {
  final int trainingId;

  /// `exerciseReps`, `exerciseWeights`, `exerciseSetReps`, `emomCounts`,
  /// and `exerciseMoves`. Null and empty string stay distinct.
  final String? exercisesJson;
  final String? effortSpansJson;
  const TrainingDetail({
    required this.trainingId,
    this.exercisesJson,
    this.effortSpansJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['training_id'] = Variable<int>(trainingId);
    if (!nullToAbsent || exercisesJson != null) {
      map['exercises_json'] = Variable<String>(exercisesJson);
    }
    if (!nullToAbsent || effortSpansJson != null) {
      map['effort_spans_json'] = Variable<String>(effortSpansJson);
    }
    return map;
  }

  TrainingDetailsCompanion toCompanion(bool nullToAbsent) {
    return TrainingDetailsCompanion(
      trainingId: Value(trainingId),
      exercisesJson: exercisesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(exercisesJson),
      effortSpansJson: effortSpansJson == null && nullToAbsent
          ? const Value.absent()
          : Value(effortSpansJson),
    );
  }

  factory TrainingDetail.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrainingDetail(
      trainingId: serializer.fromJson<int>(json['trainingId']),
      exercisesJson: serializer.fromJson<String?>(json['exercisesJson']),
      effortSpansJson: serializer.fromJson<String?>(json['effortSpansJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'trainingId': serializer.toJson<int>(trainingId),
      'exercisesJson': serializer.toJson<String?>(exercisesJson),
      'effortSpansJson': serializer.toJson<String?>(effortSpansJson),
    };
  }

  TrainingDetail copyWith({
    int? trainingId,
    Value<String?> exercisesJson = const Value.absent(),
    Value<String?> effortSpansJson = const Value.absent(),
  }) => TrainingDetail(
    trainingId: trainingId ?? this.trainingId,
    exercisesJson: exercisesJson.present
        ? exercisesJson.value
        : this.exercisesJson,
    effortSpansJson: effortSpansJson.present
        ? effortSpansJson.value
        : this.effortSpansJson,
  );
  TrainingDetail copyWithCompanion(TrainingDetailsCompanion data) {
    return TrainingDetail(
      trainingId: data.trainingId.present
          ? data.trainingId.value
          : this.trainingId,
      exercisesJson: data.exercisesJson.present
          ? data.exercisesJson.value
          : this.exercisesJson,
      effortSpansJson: data.effortSpansJson.present
          ? data.effortSpansJson.value
          : this.effortSpansJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrainingDetail(')
          ..write('trainingId: $trainingId, ')
          ..write('exercisesJson: $exercisesJson, ')
          ..write('effortSpansJson: $effortSpansJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(trainingId, exercisesJson, effortSpansJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrainingDetail &&
          other.trainingId == this.trainingId &&
          other.exercisesJson == this.exercisesJson &&
          other.effortSpansJson == this.effortSpansJson);
}

class TrainingDetailsCompanion extends UpdateCompanion<TrainingDetail> {
  final Value<int> trainingId;
  final Value<String?> exercisesJson;
  final Value<String?> effortSpansJson;
  const TrainingDetailsCompanion({
    this.trainingId = const Value.absent(),
    this.exercisesJson = const Value.absent(),
    this.effortSpansJson = const Value.absent(),
  });
  TrainingDetailsCompanion.insert({
    this.trainingId = const Value.absent(),
    this.exercisesJson = const Value.absent(),
    this.effortSpansJson = const Value.absent(),
  });
  static Insertable<TrainingDetail> custom({
    Expression<int>? trainingId,
    Expression<String>? exercisesJson,
    Expression<String>? effortSpansJson,
  }) {
    return RawValuesInsertable({
      if (trainingId != null) 'training_id': trainingId,
      if (exercisesJson != null) 'exercises_json': exercisesJson,
      if (effortSpansJson != null) 'effort_spans_json': effortSpansJson,
    });
  }

  TrainingDetailsCompanion copyWith({
    Value<int>? trainingId,
    Value<String?>? exercisesJson,
    Value<String?>? effortSpansJson,
  }) {
    return TrainingDetailsCompanion(
      trainingId: trainingId ?? this.trainingId,
      exercisesJson: exercisesJson ?? this.exercisesJson,
      effortSpansJson: effortSpansJson ?? this.effortSpansJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trainingId.present) {
      map['training_id'] = Variable<int>(trainingId.value);
    }
    if (exercisesJson.present) {
      map['exercises_json'] = Variable<String>(exercisesJson.value);
    }
    if (effortSpansJson.present) {
      map['effort_spans_json'] = Variable<String>(effortSpansJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrainingDetailsCompanion(')
          ..write('trainingId: $trainingId, ')
          ..write('exercisesJson: $exercisesJson, ')
          ..write('effortSpansJson: $effortSpansJson')
          ..write(')'))
        .toString();
  }
}

class $HistoryMetaTable extends HistoryMeta
    with TableInfo<$HistoryMetaTable, HistoryMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistoryMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> lastPullAtUs =
      GeneratedColumn<int>(
        'last_pull_at_us',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($HistoryMetaTable.$converterlastPullAtUsn);
  @override
  List<GeneratedColumn> get $columns => [id, lastPullAtUs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'history_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<HistoryMetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HistoryMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HistoryMetaData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lastPullAtUs: $HistoryMetaTable.$converterlastPullAtUsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}last_pull_at_us'],
        ),
      ),
    );
  }

  @override
  $HistoryMetaTable createAlias(String alias) {
    return $HistoryMetaTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterlastPullAtUs =
      const UtcMicrosConverter();
  static TypeConverter<DateTime?, int?> $converterlastPullAtUsn =
      NullAwareTypeConverter.wrap($converterlastPullAtUs);
}

class HistoryMetaData extends DataClass implements Insertable<HistoryMetaData> {
  final int id;
  final DateTime? lastPullAtUs;
  const HistoryMetaData({required this.id, this.lastPullAtUs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || lastPullAtUs != null) {
      map['last_pull_at_us'] = Variable<int>(
        $HistoryMetaTable.$converterlastPullAtUsn.toSql(lastPullAtUs),
      );
    }
    return map;
  }

  HistoryMetaCompanion toCompanion(bool nullToAbsent) {
    return HistoryMetaCompanion(
      id: Value(id),
      lastPullAtUs: lastPullAtUs == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPullAtUs),
    );
  }

  factory HistoryMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HistoryMetaData(
      id: serializer.fromJson<int>(json['id']),
      lastPullAtUs: serializer.fromJson<DateTime?>(json['lastPullAtUs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lastPullAtUs': serializer.toJson<DateTime?>(lastPullAtUs),
    };
  }

  HistoryMetaData copyWith({
    int? id,
    Value<DateTime?> lastPullAtUs = const Value.absent(),
  }) => HistoryMetaData(
    id: id ?? this.id,
    lastPullAtUs: lastPullAtUs.present ? lastPullAtUs.value : this.lastPullAtUs,
  );
  HistoryMetaData copyWithCompanion(HistoryMetaCompanion data) {
    return HistoryMetaData(
      id: data.id.present ? data.id.value : this.id,
      lastPullAtUs: data.lastPullAtUs.present
          ? data.lastPullAtUs.value
          : this.lastPullAtUs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HistoryMetaData(')
          ..write('id: $id, ')
          ..write('lastPullAtUs: $lastPullAtUs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, lastPullAtUs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HistoryMetaData &&
          other.id == this.id &&
          other.lastPullAtUs == this.lastPullAtUs);
}

class HistoryMetaCompanion extends UpdateCompanion<HistoryMetaData> {
  final Value<int> id;
  final Value<DateTime?> lastPullAtUs;
  const HistoryMetaCompanion({
    this.id = const Value.absent(),
    this.lastPullAtUs = const Value.absent(),
  });
  HistoryMetaCompanion.insert({
    this.id = const Value.absent(),
    this.lastPullAtUs = const Value.absent(),
  });
  static Insertable<HistoryMetaData> custom({
    Expression<int>? id,
    Expression<int>? lastPullAtUs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lastPullAtUs != null) 'last_pull_at_us': lastPullAtUs,
    });
  }

  HistoryMetaCompanion copyWith({
    Value<int>? id,
    Value<DateTime?>? lastPullAtUs,
  }) {
    return HistoryMetaCompanion(
      id: id ?? this.id,
      lastPullAtUs: lastPullAtUs ?? this.lastPullAtUs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lastPullAtUs.present) {
      map['last_pull_at_us'] = Variable<int>(
        $HistoryMetaTable.$converterlastPullAtUsn.toSql(lastPullAtUs.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistoryMetaCompanion(')
          ..write('id: $id, ')
          ..write('lastPullAtUs: $lastPullAtUs')
          ..write(')'))
        .toString();
  }
}

abstract class _$HistoryDatabase extends GeneratedDatabase {
  _$HistoryDatabase(QueryExecutor e) : super(e);
  $HistoryDatabaseManager get managers => $HistoryDatabaseManager(this);
  late final $TrainingsTable trainings = $TrainingsTable(this);
  late final $HeartRateSamplesTable heartRateSamples = $HeartRateSamplesTable(
    this,
  );
  late final $TrainingDetailsTable trainingDetails = $TrainingDetailsTable(
    this,
  );
  late final $HistoryMetaTable historyMeta = $HistoryMetaTable(this);
  late final Index trainingsStateStartedAtUs = Index(
    'trainings_state_started_at_us',
    'CREATE INDEX trainings_state_started_at_us ON trainings (state, started_at_us)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    trainings,
    heartRateSamples,
    trainingDetails,
    historyMeta,
    trainingsStateStartedAtUs,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trainings',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('heart_rate_samples', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trainings',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('training_details', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$TrainingsTableCreateCompanionBuilder =
    TrainingsCompanion Function({
      Value<int> localId,
      required String clientId,
      Value<String> originDevice,
      required String state,
      required String kind,
      Value<String?> cardioMode,
      required DateTime startedAtUs,
      Value<DateTime?> endedAtUs,
      Value<DateTime?> deletedAtUs,
      Value<int> sampleCount,
      Value<double?> avgBpm,
      Value<int?> minBpm,
      Value<int?> maxBpm,
      Value<int> revision,
      Value<int> syncedRevision,
      Value<String?> syncedFingerprint,
      Value<bool> payloadPurged,
    });
typedef $$TrainingsTableUpdateCompanionBuilder =
    TrainingsCompanion Function({
      Value<int> localId,
      Value<String> clientId,
      Value<String> originDevice,
      Value<String> state,
      Value<String> kind,
      Value<String?> cardioMode,
      Value<DateTime> startedAtUs,
      Value<DateTime?> endedAtUs,
      Value<DateTime?> deletedAtUs,
      Value<int> sampleCount,
      Value<double?> avgBpm,
      Value<int?> minBpm,
      Value<int?> maxBpm,
      Value<int> revision,
      Value<int> syncedRevision,
      Value<String?> syncedFingerprint,
      Value<bool> payloadPurged,
    });

final class $$TrainingsTableReferences
    extends BaseReferences<_$HistoryDatabase, $TrainingsTable, Training> {
  $$TrainingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$HeartRateSamplesTable, List<HeartRateSample>>
  _heartRateSamplesRefsTable(_$HistoryDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.heartRateSamples,
        aliasName: 'trainings__local_id__heart_rate_samples__training_id',
      );

  $$HeartRateSamplesTableProcessedTableManager get heartRateSamplesRefs {
    final manager =
        $$HeartRateSamplesTableTableManager($_db, $_db.heartRateSamples).filter(
          (f) => f.trainingId.localId.sqlEquals($_itemColumn<int>('local_id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _heartRateSamplesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TrainingDetailsTable, List<TrainingDetail>>
  _trainingDetailsRefsTable(_$HistoryDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.trainingDetails,
        aliasName: 'trainings__local_id__training_details__training_id',
      );

  $$TrainingDetailsTableProcessedTableManager get trainingDetailsRefs {
    final manager =
        $$TrainingDetailsTableTableManager($_db, $_db.trainingDetails).filter(
          (f) => f.trainingId.localId.sqlEquals($_itemColumn<int>('local_id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _trainingDetailsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TrainingsTableFilterComposer
    extends Composer<_$HistoryDatabase, $TrainingsTable> {
  $$TrainingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clientId => $composableBuilder(
    column: $table.clientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDevice => $composableBuilder(
    column: $table.originDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cardioMode => $composableBuilder(
    column: $table.cardioMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get startedAtUs =>
      $composableBuilder(
        column: $table.startedAtUs,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get endedAtUs =>
      $composableBuilder(
        column: $table.endedAtUs,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get deletedAtUs =>
      $composableBuilder(
        column: $table.deletedAtUs,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get sampleCount => $composableBuilder(
    column: $table.sampleCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get avgBpm => $composableBuilder(
    column: $table.avgBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minBpm => $composableBuilder(
    column: $table.minBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxBpm => $composableBuilder(
    column: $table.maxBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncedRevision => $composableBuilder(
    column: $table.syncedRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncedFingerprint => $composableBuilder(
    column: $table.syncedFingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get payloadPurged => $composableBuilder(
    column: $table.payloadPurged,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> heartRateSamplesRefs(
    Expression<bool> Function($$HeartRateSamplesTableFilterComposer f) f,
  ) {
    final $$HeartRateSamplesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.localId,
      referencedTable: $db.heartRateSamples,
      getReferencedColumn: (t) => t.trainingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HeartRateSamplesTableFilterComposer(
            $db: $db,
            $table: $db.heartRateSamples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> trainingDetailsRefs(
    Expression<bool> Function($$TrainingDetailsTableFilterComposer f) f,
  ) {
    final $$TrainingDetailsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.localId,
      referencedTable: $db.trainingDetails,
      getReferencedColumn: (t) => t.trainingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrainingDetailsTableFilterComposer(
            $db: $db,
            $table: $db.trainingDetails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TrainingsTableOrderingComposer
    extends Composer<_$HistoryDatabase, $TrainingsTable> {
  $$TrainingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clientId => $composableBuilder(
    column: $table.clientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDevice => $composableBuilder(
    column: $table.originDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cardioMode => $composableBuilder(
    column: $table.cardioMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAtUs => $composableBuilder(
    column: $table.startedAtUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAtUs => $composableBuilder(
    column: $table.endedAtUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUs => $composableBuilder(
    column: $table.deletedAtUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sampleCount => $composableBuilder(
    column: $table.sampleCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get avgBpm => $composableBuilder(
    column: $table.avgBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minBpm => $composableBuilder(
    column: $table.minBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxBpm => $composableBuilder(
    column: $table.maxBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncedRevision => $composableBuilder(
    column: $table.syncedRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncedFingerprint => $composableBuilder(
    column: $table.syncedFingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get payloadPurged => $composableBuilder(
    column: $table.payloadPurged,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrainingsTableAnnotationComposer
    extends Composer<_$HistoryDatabase, $TrainingsTable> {
  $$TrainingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => column);

  GeneratedColumn<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => column);

  GeneratedColumn<String> get originDevice => $composableBuilder(
    column: $table.originDevice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get cardioMode => $composableBuilder(
    column: $table.cardioMode,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get startedAtUs =>
      $composableBuilder(
        column: $table.startedAtUs,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime?, int> get endedAtUs =>
      $composableBuilder(column: $table.endedAtUs, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get deletedAtUs =>
      $composableBuilder(
        column: $table.deletedAtUs,
        builder: (column) => column,
      );

  GeneratedColumn<int> get sampleCount => $composableBuilder(
    column: $table.sampleCount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get avgBpm =>
      $composableBuilder(column: $table.avgBpm, builder: (column) => column);

  GeneratedColumn<int> get minBpm =>
      $composableBuilder(column: $table.minBpm, builder: (column) => column);

  GeneratedColumn<int> get maxBpm =>
      $composableBuilder(column: $table.maxBpm, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get syncedRevision => $composableBuilder(
    column: $table.syncedRevision,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncedFingerprint => $composableBuilder(
    column: $table.syncedFingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get payloadPurged => $composableBuilder(
    column: $table.payloadPurged,
    builder: (column) => column,
  );

  Expression<T> heartRateSamplesRefs<T extends Object>(
    Expression<T> Function($$HeartRateSamplesTableAnnotationComposer a) f,
  ) {
    final $$HeartRateSamplesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.localId,
      referencedTable: $db.heartRateSamples,
      getReferencedColumn: (t) => t.trainingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HeartRateSamplesTableAnnotationComposer(
            $db: $db,
            $table: $db.heartRateSamples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> trainingDetailsRefs<T extends Object>(
    Expression<T> Function($$TrainingDetailsTableAnnotationComposer a) f,
  ) {
    final $$TrainingDetailsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.localId,
      referencedTable: $db.trainingDetails,
      getReferencedColumn: (t) => t.trainingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrainingDetailsTableAnnotationComposer(
            $db: $db,
            $table: $db.trainingDetails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TrainingsTableTableManager
    extends
        RootTableManager<
          _$HistoryDatabase,
          $TrainingsTable,
          Training,
          $$TrainingsTableFilterComposer,
          $$TrainingsTableOrderingComposer,
          $$TrainingsTableAnnotationComposer,
          $$TrainingsTableCreateCompanionBuilder,
          $$TrainingsTableUpdateCompanionBuilder,
          (Training, $$TrainingsTableReferences),
          Training,
          PrefetchHooks Function({
            bool heartRateSamplesRefs,
            bool trainingDetailsRefs,
          })
        > {
  $$TrainingsTableTableManager(_$HistoryDatabase db, $TrainingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrainingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrainingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrainingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> localId = const Value.absent(),
                Value<String> clientId = const Value.absent(),
                Value<String> originDevice = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> cardioMode = const Value.absent(),
                Value<DateTime> startedAtUs = const Value.absent(),
                Value<DateTime?> endedAtUs = const Value.absent(),
                Value<DateTime?> deletedAtUs = const Value.absent(),
                Value<int> sampleCount = const Value.absent(),
                Value<double?> avgBpm = const Value.absent(),
                Value<int?> minBpm = const Value.absent(),
                Value<int?> maxBpm = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int> syncedRevision = const Value.absent(),
                Value<String?> syncedFingerprint = const Value.absent(),
                Value<bool> payloadPurged = const Value.absent(),
              }) => TrainingsCompanion(
                localId: localId,
                clientId: clientId,
                originDevice: originDevice,
                state: state,
                kind: kind,
                cardioMode: cardioMode,
                startedAtUs: startedAtUs,
                endedAtUs: endedAtUs,
                deletedAtUs: deletedAtUs,
                sampleCount: sampleCount,
                avgBpm: avgBpm,
                minBpm: minBpm,
                maxBpm: maxBpm,
                revision: revision,
                syncedRevision: syncedRevision,
                syncedFingerprint: syncedFingerprint,
                payloadPurged: payloadPurged,
              ),
          createCompanionCallback:
              ({
                Value<int> localId = const Value.absent(),
                required String clientId,
                Value<String> originDevice = const Value.absent(),
                required String state,
                required String kind,
                Value<String?> cardioMode = const Value.absent(),
                required DateTime startedAtUs,
                Value<DateTime?> endedAtUs = const Value.absent(),
                Value<DateTime?> deletedAtUs = const Value.absent(),
                Value<int> sampleCount = const Value.absent(),
                Value<double?> avgBpm = const Value.absent(),
                Value<int?> minBpm = const Value.absent(),
                Value<int?> maxBpm = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int> syncedRevision = const Value.absent(),
                Value<String?> syncedFingerprint = const Value.absent(),
                Value<bool> payloadPurged = const Value.absent(),
              }) => TrainingsCompanion.insert(
                localId: localId,
                clientId: clientId,
                originDevice: originDevice,
                state: state,
                kind: kind,
                cardioMode: cardioMode,
                startedAtUs: startedAtUs,
                endedAtUs: endedAtUs,
                deletedAtUs: deletedAtUs,
                sampleCount: sampleCount,
                avgBpm: avgBpm,
                minBpm: minBpm,
                maxBpm: maxBpm,
                revision: revision,
                syncedRevision: syncedRevision,
                syncedFingerprint: syncedFingerprint,
                payloadPurged: payloadPurged,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrainingsTable, Training>(table),
                  $$TrainingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({heartRateSamplesRefs = false, trainingDetailsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (heartRateSamplesRefs) db.heartRateSamples,
                    if (trainingDetailsRefs) db.trainingDetails,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (heartRateSamplesRefs)
                        await $_getPrefetchedDataByColumns<
                          Training,
                          $TrainingsTable,
                          HeartRateSample,
                          $HeartRateSamplesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TrainingsTableReferences
                              ._heartRateSamplesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TrainingsTableReferences(
                                db,
                                table,
                                p0,
                              ).heartRateSamplesRefs,
                          currentColumn: 'local_id',
                          referencedColumn: 'training_id',
                          typedResults: items,
                        ),
                      if (trainingDetailsRefs)
                        await $_getPrefetchedDataByColumns<
                          Training,
                          $TrainingsTable,
                          TrainingDetail,
                          $TrainingDetailsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TrainingsTableReferences
                              ._trainingDetailsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TrainingsTableReferences(
                                db,
                                table,
                                p0,
                              ).trainingDetailsRefs,
                          currentColumn: 'local_id',
                          referencedColumn: 'training_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TrainingsTableProcessedTableManager =
    ProcessedTableManager<
      _$HistoryDatabase,
      $TrainingsTable,
      Training,
      $$TrainingsTableFilterComposer,
      $$TrainingsTableOrderingComposer,
      $$TrainingsTableAnnotationComposer,
      $$TrainingsTableCreateCompanionBuilder,
      $$TrainingsTableUpdateCompanionBuilder,
      (Training, $$TrainingsTableReferences),
      Training,
      PrefetchHooks Function({
        bool heartRateSamplesRefs,
        bool trainingDetailsRefs,
      })
    >;
typedef $$HeartRateSamplesTableCreateCompanionBuilder =
    HeartRateSamplesCompanion Function({
      required int trainingId,
      required int seq,
      required int offsetUs,
      required int bpm,
    });
typedef $$HeartRateSamplesTableUpdateCompanionBuilder =
    HeartRateSamplesCompanion Function({
      Value<int> trainingId,
      Value<int> seq,
      Value<int> offsetUs,
      Value<int> bpm,
    });

final class $$HeartRateSamplesTableReferences
    extends
        BaseReferences<
          _$HistoryDatabase,
          $HeartRateSamplesTable,
          HeartRateSample
        > {
  $$HeartRateSamplesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TrainingsTable _trainingIdTable(_$HistoryDatabase db) => db.trainings
      .createAlias('heart_rate_samples__training_id__trainings__local_id');

  $$TrainingsTableProcessedTableManager get trainingId {
    final $_column = $_itemColumn<int>('training_id')!;

    final manager = $$TrainingsTableTableManager(
      $_db,
      $_db.trainings,
    ).filter((f) => f.localId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_trainingIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HeartRateSamplesTableFilterComposer
    extends Composer<_$HistoryDatabase, $HeartRateSamplesTable> {
  $$HeartRateSamplesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get offsetUs => $composableBuilder(
    column: $table.offsetUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bpm => $composableBuilder(
    column: $table.bpm,
    builder: (column) => ColumnFilters(column),
  );

  $$TrainingsTableFilterComposer get trainingId {
    final $$TrainingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trainingId,
      referencedTable: $db.trainings,
      getReferencedColumn: (t) => t.localId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrainingsTableFilterComposer(
            $db: $db,
            $table: $db.trainings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HeartRateSamplesTableOrderingComposer
    extends Composer<_$HistoryDatabase, $HeartRateSamplesTable> {
  $$HeartRateSamplesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get offsetUs => $composableBuilder(
    column: $table.offsetUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bpm => $composableBuilder(
    column: $table.bpm,
    builder: (column) => ColumnOrderings(column),
  );

  $$TrainingsTableOrderingComposer get trainingId {
    final $$TrainingsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trainingId,
      referencedTable: $db.trainings,
      getReferencedColumn: (t) => t.localId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrainingsTableOrderingComposer(
            $db: $db,
            $table: $db.trainings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HeartRateSamplesTableAnnotationComposer
    extends Composer<_$HistoryDatabase, $HeartRateSamplesTable> {
  $$HeartRateSamplesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<int> get offsetUs =>
      $composableBuilder(column: $table.offsetUs, builder: (column) => column);

  GeneratedColumn<int> get bpm =>
      $composableBuilder(column: $table.bpm, builder: (column) => column);

  $$TrainingsTableAnnotationComposer get trainingId {
    final $$TrainingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trainingId,
      referencedTable: $db.trainings,
      getReferencedColumn: (t) => t.localId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrainingsTableAnnotationComposer(
            $db: $db,
            $table: $db.trainings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HeartRateSamplesTableTableManager
    extends
        RootTableManager<
          _$HistoryDatabase,
          $HeartRateSamplesTable,
          HeartRateSample,
          $$HeartRateSamplesTableFilterComposer,
          $$HeartRateSamplesTableOrderingComposer,
          $$HeartRateSamplesTableAnnotationComposer,
          $$HeartRateSamplesTableCreateCompanionBuilder,
          $$HeartRateSamplesTableUpdateCompanionBuilder,
          (HeartRateSample, $$HeartRateSamplesTableReferences),
          HeartRateSample,
          PrefetchHooks Function({bool trainingId})
        > {
  $$HeartRateSamplesTableTableManager(
    _$HistoryDatabase db,
    $HeartRateSamplesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HeartRateSamplesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HeartRateSamplesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HeartRateSamplesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> trainingId = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<int> offsetUs = const Value.absent(),
                Value<int> bpm = const Value.absent(),
              }) => HeartRateSamplesCompanion(
                trainingId: trainingId,
                seq: seq,
                offsetUs: offsetUs,
                bpm: bpm,
              ),
          createCompanionCallback:
              ({
                required int trainingId,
                required int seq,
                required int offsetUs,
                required int bpm,
              }) => HeartRateSamplesCompanion.insert(
                trainingId: trainingId,
                seq: seq,
                offsetUs: offsetUs,
                bpm: bpm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HeartRateSamplesTable, HeartRateSample>(table),
                  $$HeartRateSamplesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({trainingId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (trainingId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.trainingId,
                                referencedTable:
                                    $$HeartRateSamplesTableReferences
                                        ._trainingIdTable(db),
                                referencedColumn:
                                    $$HeartRateSamplesTableReferences
                                        ._trainingIdTable(db)
                                        .localId,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$HeartRateSamplesTableProcessedTableManager =
    ProcessedTableManager<
      _$HistoryDatabase,
      $HeartRateSamplesTable,
      HeartRateSample,
      $$HeartRateSamplesTableFilterComposer,
      $$HeartRateSamplesTableOrderingComposer,
      $$HeartRateSamplesTableAnnotationComposer,
      $$HeartRateSamplesTableCreateCompanionBuilder,
      $$HeartRateSamplesTableUpdateCompanionBuilder,
      (HeartRateSample, $$HeartRateSamplesTableReferences),
      HeartRateSample,
      PrefetchHooks Function({bool trainingId})
    >;
typedef $$TrainingDetailsTableCreateCompanionBuilder =
    TrainingDetailsCompanion Function({
      Value<int> trainingId,
      Value<String?> exercisesJson,
      Value<String?> effortSpansJson,
    });
typedef $$TrainingDetailsTableUpdateCompanionBuilder =
    TrainingDetailsCompanion Function({
      Value<int> trainingId,
      Value<String?> exercisesJson,
      Value<String?> effortSpansJson,
    });

final class $$TrainingDetailsTableReferences
    extends
        BaseReferences<
          _$HistoryDatabase,
          $TrainingDetailsTable,
          TrainingDetail
        > {
  $$TrainingDetailsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TrainingsTable _trainingIdTable(_$HistoryDatabase db) => db.trainings
      .createAlias('training_details__training_id__trainings__local_id');

  $$TrainingsTableProcessedTableManager get trainingId {
    final $_column = $_itemColumn<int>('training_id')!;

    final manager = $$TrainingsTableTableManager(
      $_db,
      $_db.trainings,
    ).filter((f) => f.localId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_trainingIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TrainingDetailsTableFilterComposer
    extends Composer<_$HistoryDatabase, $TrainingDetailsTable> {
  $$TrainingDetailsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get exercisesJson => $composableBuilder(
    column: $table.exercisesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effortSpansJson => $composableBuilder(
    column: $table.effortSpansJson,
    builder: (column) => ColumnFilters(column),
  );

  $$TrainingsTableFilterComposer get trainingId {
    final $$TrainingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trainingId,
      referencedTable: $db.trainings,
      getReferencedColumn: (t) => t.localId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrainingsTableFilterComposer(
            $db: $db,
            $table: $db.trainings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrainingDetailsTableOrderingComposer
    extends Composer<_$HistoryDatabase, $TrainingDetailsTable> {
  $$TrainingDetailsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get exercisesJson => $composableBuilder(
    column: $table.exercisesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effortSpansJson => $composableBuilder(
    column: $table.effortSpansJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$TrainingsTableOrderingComposer get trainingId {
    final $$TrainingsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trainingId,
      referencedTable: $db.trainings,
      getReferencedColumn: (t) => t.localId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrainingsTableOrderingComposer(
            $db: $db,
            $table: $db.trainings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrainingDetailsTableAnnotationComposer
    extends Composer<_$HistoryDatabase, $TrainingDetailsTable> {
  $$TrainingDetailsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get exercisesJson => $composableBuilder(
    column: $table.exercisesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get effortSpansJson => $composableBuilder(
    column: $table.effortSpansJson,
    builder: (column) => column,
  );

  $$TrainingsTableAnnotationComposer get trainingId {
    final $$TrainingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trainingId,
      referencedTable: $db.trainings,
      getReferencedColumn: (t) => t.localId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrainingsTableAnnotationComposer(
            $db: $db,
            $table: $db.trainings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrainingDetailsTableTableManager
    extends
        RootTableManager<
          _$HistoryDatabase,
          $TrainingDetailsTable,
          TrainingDetail,
          $$TrainingDetailsTableFilterComposer,
          $$TrainingDetailsTableOrderingComposer,
          $$TrainingDetailsTableAnnotationComposer,
          $$TrainingDetailsTableCreateCompanionBuilder,
          $$TrainingDetailsTableUpdateCompanionBuilder,
          (TrainingDetail, $$TrainingDetailsTableReferences),
          TrainingDetail,
          PrefetchHooks Function({bool trainingId})
        > {
  $$TrainingDetailsTableTableManager(
    _$HistoryDatabase db,
    $TrainingDetailsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrainingDetailsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrainingDetailsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrainingDetailsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> trainingId = const Value.absent(),
                Value<String?> exercisesJson = const Value.absent(),
                Value<String?> effortSpansJson = const Value.absent(),
              }) => TrainingDetailsCompanion(
                trainingId: trainingId,
                exercisesJson: exercisesJson,
                effortSpansJson: effortSpansJson,
              ),
          createCompanionCallback:
              ({
                Value<int> trainingId = const Value.absent(),
                Value<String?> exercisesJson = const Value.absent(),
                Value<String?> effortSpansJson = const Value.absent(),
              }) => TrainingDetailsCompanion.insert(
                trainingId: trainingId,
                exercisesJson: exercisesJson,
                effortSpansJson: effortSpansJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrainingDetailsTable, TrainingDetail>(table),
                  $$TrainingDetailsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({trainingId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (trainingId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.trainingId,
                                referencedTable:
                                    $$TrainingDetailsTableReferences
                                        ._trainingIdTable(db),
                                referencedColumn:
                                    $$TrainingDetailsTableReferences
                                        ._trainingIdTable(db)
                                        .localId,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TrainingDetailsTableProcessedTableManager =
    ProcessedTableManager<
      _$HistoryDatabase,
      $TrainingDetailsTable,
      TrainingDetail,
      $$TrainingDetailsTableFilterComposer,
      $$TrainingDetailsTableOrderingComposer,
      $$TrainingDetailsTableAnnotationComposer,
      $$TrainingDetailsTableCreateCompanionBuilder,
      $$TrainingDetailsTableUpdateCompanionBuilder,
      (TrainingDetail, $$TrainingDetailsTableReferences),
      TrainingDetail,
      PrefetchHooks Function({bool trainingId})
    >;
typedef $$HistoryMetaTableCreateCompanionBuilder =
    HistoryMetaCompanion Function({
      Value<int> id,
      Value<DateTime?> lastPullAtUs,
    });
typedef $$HistoryMetaTableUpdateCompanionBuilder =
    HistoryMetaCompanion Function({
      Value<int> id,
      Value<DateTime?> lastPullAtUs,
    });

class $$HistoryMetaTableFilterComposer
    extends Composer<_$HistoryDatabase, $HistoryMetaTable> {
  $$HistoryMetaTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get lastPullAtUs =>
      $composableBuilder(
        column: $table.lastPullAtUs,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$HistoryMetaTableOrderingComposer
    extends Composer<_$HistoryDatabase, $HistoryMetaTable> {
  $$HistoryMetaTableOrderingComposer({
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

  ColumnOrderings<int> get lastPullAtUs => $composableBuilder(
    column: $table.lastPullAtUs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HistoryMetaTableAnnotationComposer
    extends Composer<_$HistoryDatabase, $HistoryMetaTable> {
  $$HistoryMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get lastPullAtUs =>
      $composableBuilder(
        column: $table.lastPullAtUs,
        builder: (column) => column,
      );
}

class $$HistoryMetaTableTableManager
    extends
        RootTableManager<
          _$HistoryDatabase,
          $HistoryMetaTable,
          HistoryMetaData,
          $$HistoryMetaTableFilterComposer,
          $$HistoryMetaTableOrderingComposer,
          $$HistoryMetaTableAnnotationComposer,
          $$HistoryMetaTableCreateCompanionBuilder,
          $$HistoryMetaTableUpdateCompanionBuilder,
          (
            HistoryMetaData,
            BaseReferences<
              _$HistoryDatabase,
              $HistoryMetaTable,
              HistoryMetaData
            >,
          ),
          HistoryMetaData,
          PrefetchHooks Function()
        > {
  $$HistoryMetaTableTableManager(_$HistoryDatabase db, $HistoryMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HistoryMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HistoryMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HistoryMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime?> lastPullAtUs = const Value.absent(),
              }) => HistoryMetaCompanion(id: id, lastPullAtUs: lastPullAtUs),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime?> lastPullAtUs = const Value.absent(),
              }) => HistoryMetaCompanion.insert(
                id: id,
                lastPullAtUs: lastPullAtUs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HistoryMetaTable, HistoryMetaData>(table),
                  BaseReferences<
                    _$HistoryDatabase,
                    $HistoryMetaTable,
                    HistoryMetaData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HistoryMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$HistoryDatabase,
      $HistoryMetaTable,
      HistoryMetaData,
      $$HistoryMetaTableFilterComposer,
      $$HistoryMetaTableOrderingComposer,
      $$HistoryMetaTableAnnotationComposer,
      $$HistoryMetaTableCreateCompanionBuilder,
      $$HistoryMetaTableUpdateCompanionBuilder,
      (
        HistoryMetaData,
        BaseReferences<_$HistoryDatabase, $HistoryMetaTable, HistoryMetaData>,
      ),
      HistoryMetaData,
      PrefetchHooks Function()
    >;

class $HistoryDatabaseManager {
  final _$HistoryDatabase _db;
  $HistoryDatabaseManager(this._db);
  $$TrainingsTableTableManager get trainings =>
      $$TrainingsTableTableManager(_db, _db.trainings);
  $$HeartRateSamplesTableTableManager get heartRateSamples =>
      $$HeartRateSamplesTableTableManager(_db, _db.heartRateSamples);
  $$TrainingDetailsTableTableManager get trainingDetails =>
      $$TrainingDetailsTableTableManager(_db, _db.trainingDetails);
  $$HistoryMetaTableTableManager get historyMeta =>
      $$HistoryMetaTableTableManager(_db, _db.historyMeta);
}
