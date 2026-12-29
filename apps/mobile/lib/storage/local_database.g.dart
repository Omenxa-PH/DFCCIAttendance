// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_database.dart';

// ignore_for_file: type=lint
class $AuditEntriesTable extends AuditEntries
    with TableInfo<$AuditEntriesTable, AuditEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuditEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _churchIdMeta = const VerificationMeta(
    'churchId',
  );
  @override
  late final GeneratedColumn<String> churchId = GeneratedColumn<String>(
    'church_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actorIdMeta = const VerificationMeta(
    'actorId',
  );
  @override
  late final GeneratedColumn<String> actorId = GeneratedColumn<String>(
    'actor_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subjectIdMeta = const VerificationMeta(
    'subjectId',
  );
  @override
  late final GeneratedColumn<String> subjectId = GeneratedColumn<String>(
    'subject_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    action,
    recordedAt,
    churchId,
    actorId,
    subjectId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audit_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuditEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('church_id')) {
      context.handle(
        _churchIdMeta,
        churchId.isAcceptableOrUnknown(data['church_id']!, _churchIdMeta),
      );
    }
    if (data.containsKey('actor_id')) {
      context.handle(
        _actorIdMeta,
        actorId.isAcceptableOrUnknown(data['actor_id']!, _actorIdMeta),
      );
    }
    if (data.containsKey('subject_id')) {
      context.handle(
        _subjectIdMeta,
        subjectId.isAcceptableOrUnknown(data['subject_id']!, _subjectIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AuditEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuditEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      churchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}church_id'],
      ),
      actorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_id'],
      ),
      subjectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_id'],
      ),
    );
  }

  @override
  $AuditEntriesTable createAlias(String alias) {
    return $AuditEntriesTable(attachedDatabase, alias);
  }
}

class AuditEntry extends DataClass implements Insertable<AuditEntry> {
  final String id;
  final String action;
  final DateTime recordedAt;
  final String? churchId;
  final String? actorId;
  final String? subjectId;
  const AuditEntry({
    required this.id,
    required this.action,
    required this.recordedAt,
    this.churchId,
    this.actorId,
    this.subjectId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['action'] = Variable<String>(action);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    if (!nullToAbsent || churchId != null) {
      map['church_id'] = Variable<String>(churchId);
    }
    if (!nullToAbsent || actorId != null) {
      map['actor_id'] = Variable<String>(actorId);
    }
    if (!nullToAbsent || subjectId != null) {
      map['subject_id'] = Variable<String>(subjectId);
    }
    return map;
  }

  AuditEntriesCompanion toCompanion(bool nullToAbsent) {
    return AuditEntriesCompanion(
      id: Value(id),
      action: Value(action),
      recordedAt: Value(recordedAt),
      churchId: churchId == null && nullToAbsent
          ? const Value.absent()
          : Value(churchId),
      actorId: actorId == null && nullToAbsent
          ? const Value.absent()
          : Value(actorId),
      subjectId: subjectId == null && nullToAbsent
          ? const Value.absent()
          : Value(subjectId),
    );
  }

  factory AuditEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuditEntry(
      id: serializer.fromJson<String>(json['id']),
      action: serializer.fromJson<String>(json['action']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      churchId: serializer.fromJson<String?>(json['churchId']),
      actorId: serializer.fromJson<String?>(json['actorId']),
      subjectId: serializer.fromJson<String?>(json['subjectId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'action': serializer.toJson<String>(action),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'churchId': serializer.toJson<String?>(churchId),
      'actorId': serializer.toJson<String?>(actorId),
      'subjectId': serializer.toJson<String?>(subjectId),
    };
  }

  AuditEntry copyWith({
    String? id,
    String? action,
    DateTime? recordedAt,
    Value<String?> churchId = const Value.absent(),
    Value<String?> actorId = const Value.absent(),
    Value<String?> subjectId = const Value.absent(),
  }) => AuditEntry(
    id: id ?? this.id,
    action: action ?? this.action,
    recordedAt: recordedAt ?? this.recordedAt,
    churchId: churchId.present ? churchId.value : this.churchId,
    actorId: actorId.present ? actorId.value : this.actorId,
    subjectId: subjectId.present ? subjectId.value : this.subjectId,
  );
  AuditEntry copyWithCompanion(AuditEntriesCompanion data) {
    return AuditEntry(
      id: data.id.present ? data.id.value : this.id,
      action: data.action.present ? data.action.value : this.action,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      churchId: data.churchId.present ? data.churchId.value : this.churchId,
      actorId: data.actorId.present ? data.actorId.value : this.actorId,
      subjectId: data.subjectId.present ? data.subjectId.value : this.subjectId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuditEntry(')
          ..write('id: $id, ')
          ..write('action: $action, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('churchId: $churchId, ')
          ..write('actorId: $actorId, ')
          ..write('subjectId: $subjectId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, action, recordedAt, churchId, actorId, subjectId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuditEntry &&
          other.id == this.id &&
          other.action == this.action &&
          other.recordedAt == this.recordedAt &&
          other.churchId == this.churchId &&
          other.actorId == this.actorId &&
          other.subjectId == this.subjectId);
}

class AuditEntriesCompanion extends UpdateCompanion<AuditEntry> {
  final Value<String> id;
  final Value<String> action;
  final Value<DateTime> recordedAt;
  final Value<String?> churchId;
  final Value<String?> actorId;
  final Value<String?> subjectId;
  final Value<int> rowid;
  const AuditEntriesCompanion({
    this.id = const Value.absent(),
    this.action = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.churchId = const Value.absent(),
    this.actorId = const Value.absent(),
    this.subjectId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AuditEntriesCompanion.insert({
    required String id,
    required String action,
    required DateTime recordedAt,
    this.churchId = const Value.absent(),
    this.actorId = const Value.absent(),
    this.subjectId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       action = Value(action),
       recordedAt = Value(recordedAt);
  static Insertable<AuditEntry> custom({
    Expression<String>? id,
    Expression<String>? action,
    Expression<DateTime>? recordedAt,
    Expression<String>? churchId,
    Expression<String>? actorId,
    Expression<String>? subjectId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (action != null) 'action': action,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (churchId != null) 'church_id': churchId,
      if (actorId != null) 'actor_id': actorId,
      if (subjectId != null) 'subject_id': subjectId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AuditEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? action,
    Value<DateTime>? recordedAt,
    Value<String?>? churchId,
    Value<String?>? actorId,
    Value<String?>? subjectId,
    Value<int>? rowid,
  }) {
    return AuditEntriesCompanion(
      id: id ?? this.id,
      action: action ?? this.action,
      recordedAt: recordedAt ?? this.recordedAt,
      churchId: churchId ?? this.churchId,
      actorId: actorId ?? this.actorId,
      subjectId: subjectId ?? this.subjectId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (churchId.present) {
      map['church_id'] = Variable<String>(churchId.value);
    }
    if (actorId.present) {
      map['actor_id'] = Variable<String>(actorId.value);
    }
    if (subjectId.present) {
      map['subject_id'] = Variable<String>(subjectId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuditEntriesCompanion(')
          ..write('id: $id, ')
          ..write('action: $action, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('churchId: $churchId, ')
          ..write('actorId: $actorId, ')
          ..write('subjectId: $subjectId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxEntriesTable extends OutboxEntries
    with TableInfo<$OutboxEntriesTable, OutboxEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _churchIdMeta = const VerificationMeta(
    'churchId',
  );
  @override
  late final GeneratedColumn<String> churchId = GeneratedColumn<String>(
    'church_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationKindMeta = const VerificationMeta(
    'operationKind',
  );
  @override
  late final GeneratedColumn<String> operationKind = GeneratedColumn<String>(
    'operation_kind',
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
  static const VerificationMeta _queuedAtMeta = const VerificationMeta(
    'queuedAt',
  );
  @override
  late final GeneratedColumn<DateTime> queuedAt = GeneratedColumn<DateTime>(
    'queued_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    churchId,
    operationId,
    operationKind,
    payload,
    queuedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('church_id')) {
      context.handle(
        _churchIdMeta,
        churchId.isAcceptableOrUnknown(data['church_id']!, _churchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_churchIdMeta);
    }
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('operation_kind')) {
      context.handle(
        _operationKindMeta,
        operationKind.isAcceptableOrUnknown(
          data['operation_kind']!,
          _operationKindMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationKindMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('queued_at')) {
      context.handle(
        _queuedAtMeta,
        queuedAt.isAcceptableOrUnknown(data['queued_at']!, _queuedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_queuedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {churchId, operationId};
  @override
  OutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxEntry(
      churchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}church_id'],
      )!,
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      operationKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_kind'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      queuedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}queued_at'],
      )!,
    );
  }

  @override
  $OutboxEntriesTable createAlias(String alias) {
    return $OutboxEntriesTable(attachedDatabase, alias);
  }
}

class OutboxEntry extends DataClass implements Insertable<OutboxEntry> {
  final String churchId;
  final String operationId;
  final String operationKind;
  final String payload;
  final DateTime queuedAt;
  const OutboxEntry({
    required this.churchId,
    required this.operationId,
    required this.operationKind,
    required this.payload,
    required this.queuedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['church_id'] = Variable<String>(churchId);
    map['operation_id'] = Variable<String>(operationId);
    map['operation_kind'] = Variable<String>(operationKind);
    map['payload'] = Variable<String>(payload);
    map['queued_at'] = Variable<DateTime>(queuedAt);
    return map;
  }

  OutboxEntriesCompanion toCompanion(bool nullToAbsent) {
    return OutboxEntriesCompanion(
      churchId: Value(churchId),
      operationId: Value(operationId),
      operationKind: Value(operationKind),
      payload: Value(payload),
      queuedAt: Value(queuedAt),
    );
  }

  factory OutboxEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxEntry(
      churchId: serializer.fromJson<String>(json['churchId']),
      operationId: serializer.fromJson<String>(json['operationId']),
      operationKind: serializer.fromJson<String>(json['operationKind']),
      payload: serializer.fromJson<String>(json['payload']),
      queuedAt: serializer.fromJson<DateTime>(json['queuedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'churchId': serializer.toJson<String>(churchId),
      'operationId': serializer.toJson<String>(operationId),
      'operationKind': serializer.toJson<String>(operationKind),
      'payload': serializer.toJson<String>(payload),
      'queuedAt': serializer.toJson<DateTime>(queuedAt),
    };
  }

  OutboxEntry copyWith({
    String? churchId,
    String? operationId,
    String? operationKind,
    String? payload,
    DateTime? queuedAt,
  }) => OutboxEntry(
    churchId: churchId ?? this.churchId,
    operationId: operationId ?? this.operationId,
    operationKind: operationKind ?? this.operationKind,
    payload: payload ?? this.payload,
    queuedAt: queuedAt ?? this.queuedAt,
  );
  OutboxEntry copyWithCompanion(OutboxEntriesCompanion data) {
    return OutboxEntry(
      churchId: data.churchId.present ? data.churchId.value : this.churchId,
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      operationKind: data.operationKind.present
          ? data.operationKind.value
          : this.operationKind,
      payload: data.payload.present ? data.payload.value : this.payload,
      queuedAt: data.queuedAt.present ? data.queuedAt.value : this.queuedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntry(')
          ..write('churchId: $churchId, ')
          ..write('operationId: $operationId, ')
          ..write('operationKind: $operationKind, ')
          ..write('payload: $payload, ')
          ..write('queuedAt: $queuedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(churchId, operationId, operationKind, payload, queuedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxEntry &&
          other.churchId == this.churchId &&
          other.operationId == this.operationId &&
          other.operationKind == this.operationKind &&
          other.payload == this.payload &&
          other.queuedAt == this.queuedAt);
}

class OutboxEntriesCompanion extends UpdateCompanion<OutboxEntry> {
  final Value<String> churchId;
  final Value<String> operationId;
  final Value<String> operationKind;
  final Value<String> payload;
  final Value<DateTime> queuedAt;
  final Value<int> rowid;
  const OutboxEntriesCompanion({
    this.churchId = const Value.absent(),
    this.operationId = const Value.absent(),
    this.operationKind = const Value.absent(),
    this.payload = const Value.absent(),
    this.queuedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutboxEntriesCompanion.insert({
    required String churchId,
    required String operationId,
    required String operationKind,
    required String payload,
    required DateTime queuedAt,
    this.rowid = const Value.absent(),
  }) : churchId = Value(churchId),
       operationId = Value(operationId),
       operationKind = Value(operationKind),
       payload = Value(payload),
       queuedAt = Value(queuedAt);
  static Insertable<OutboxEntry> custom({
    Expression<String>? churchId,
    Expression<String>? operationId,
    Expression<String>? operationKind,
    Expression<String>? payload,
    Expression<DateTime>? queuedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (churchId != null) 'church_id': churchId,
      if (operationId != null) 'operation_id': operationId,
      if (operationKind != null) 'operation_kind': operationKind,
      if (payload != null) 'payload': payload,
      if (queuedAt != null) 'queued_at': queuedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutboxEntriesCompanion copyWith({
    Value<String>? churchId,
    Value<String>? operationId,
    Value<String>? operationKind,
    Value<String>? payload,
    Value<DateTime>? queuedAt,
    Value<int>? rowid,
  }) {
    return OutboxEntriesCompanion(
      churchId: churchId ?? this.churchId,
      operationId: operationId ?? this.operationId,
      operationKind: operationKind ?? this.operationKind,
      payload: payload ?? this.payload,
      queuedAt: queuedAt ?? this.queuedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (churchId.present) {
      map['church_id'] = Variable<String>(churchId.value);
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (operationKind.present) {
      map['operation_kind'] = Variable<String>(operationKind.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (queuedAt.present) {
      map['queued_at'] = Variable<DateTime>(queuedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntriesCompanion(')
          ..write('churchId: $churchId, ')
          ..write('operationId: $operationId, ')
          ..write('operationKind: $operationKind, ')
          ..write('payload: $payload, ')
          ..write('queuedAt: $queuedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalInstallationsTable extends LocalInstallations
    with TableInfo<$LocalInstallationsTable, LocalInstallation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalInstallationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL CHECK (slot = 1)',
  );
  static const VerificationMeta _churchIdMeta = const VerificationMeta(
    'churchId',
  );
  @override
  late final GeneratedColumn<String> churchId = GeneratedColumn<String>(
    'church_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _churchNameMeta = const VerificationMeta(
    'churchName',
  );
  @override
  late final GeneratedColumn<String> churchName = GeneratedColumn<String>(
    'church_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _campusIdMeta = const VerificationMeta(
    'campusId',
  );
  @override
  late final GeneratedColumn<String> campusId = GeneratedColumn<String>(
    'campus_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _campusNameMeta = const VerificationMeta(
    'campusName',
  );
  @override
  late final GeneratedColumn<String> campusName = GeneratedColumn<String>(
    'campus_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeZoneMeta = const VerificationMeta(
    'timeZone',
  );
  @override
  late final GeneratedColumn<String> timeZone = GeneratedColumn<String>(
    'time_zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recoveryDigestMeta = const VerificationMeta(
    'recoveryDigest',
  );
  @override
  late final GeneratedColumn<String> recoveryDigest = GeneratedColumn<String>(
    'recovery_digest',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    slot,
    churchId,
    churchName,
    campusId,
    campusName,
    deviceId,
    timeZone,
    recoveryDigest,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_installations';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalInstallation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    }
    if (data.containsKey('church_id')) {
      context.handle(
        _churchIdMeta,
        churchId.isAcceptableOrUnknown(data['church_id']!, _churchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_churchIdMeta);
    }
    if (data.containsKey('church_name')) {
      context.handle(
        _churchNameMeta,
        churchName.isAcceptableOrUnknown(data['church_name']!, _churchNameMeta),
      );
    } else if (isInserting) {
      context.missing(_churchNameMeta);
    }
    if (data.containsKey('campus_id')) {
      context.handle(
        _campusIdMeta,
        campusId.isAcceptableOrUnknown(data['campus_id']!, _campusIdMeta),
      );
    } else if (isInserting) {
      context.missing(_campusIdMeta);
    }
    if (data.containsKey('campus_name')) {
      context.handle(
        _campusNameMeta,
        campusName.isAcceptableOrUnknown(data['campus_name']!, _campusNameMeta),
      );
    } else if (isInserting) {
      context.missing(_campusNameMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('time_zone')) {
      context.handle(
        _timeZoneMeta,
        timeZone.isAcceptableOrUnknown(data['time_zone']!, _timeZoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timeZoneMeta);
    }
    if (data.containsKey('recovery_digest')) {
      context.handle(
        _recoveryDigestMeta,
        recoveryDigest.isAcceptableOrUnknown(
          data['recovery_digest']!,
          _recoveryDigestMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recoveryDigestMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {slot};
  @override
  LocalInstallation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalInstallation(
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
      churchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}church_id'],
      )!,
      churchName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}church_name'],
      )!,
      campusId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campus_id'],
      )!,
      campusName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campus_name'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      timeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone'],
      )!,
      recoveryDigest: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recovery_digest'],
      )!,
    );
  }

  @override
  $LocalInstallationsTable createAlias(String alias) {
    return $LocalInstallationsTable(attachedDatabase, alias);
  }
}

class LocalInstallation extends DataClass
    implements Insertable<LocalInstallation> {
  final int slot;
  final String churchId;
  final String churchName;
  final String campusId;
  final String campusName;
  final String deviceId;
  final String timeZone;
  final String recoveryDigest;
  const LocalInstallation({
    required this.slot,
    required this.churchId,
    required this.churchName,
    required this.campusId,
    required this.campusName,
    required this.deviceId,
    required this.timeZone,
    required this.recoveryDigest,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['slot'] = Variable<int>(slot);
    map['church_id'] = Variable<String>(churchId);
    map['church_name'] = Variable<String>(churchName);
    map['campus_id'] = Variable<String>(campusId);
    map['campus_name'] = Variable<String>(campusName);
    map['device_id'] = Variable<String>(deviceId);
    map['time_zone'] = Variable<String>(timeZone);
    map['recovery_digest'] = Variable<String>(recoveryDigest);
    return map;
  }

  LocalInstallationsCompanion toCompanion(bool nullToAbsent) {
    return LocalInstallationsCompanion(
      slot: Value(slot),
      churchId: Value(churchId),
      churchName: Value(churchName),
      campusId: Value(campusId),
      campusName: Value(campusName),
      deviceId: Value(deviceId),
      timeZone: Value(timeZone),
      recoveryDigest: Value(recoveryDigest),
    );
  }

  factory LocalInstallation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalInstallation(
      slot: serializer.fromJson<int>(json['slot']),
      churchId: serializer.fromJson<String>(json['churchId']),
      churchName: serializer.fromJson<String>(json['churchName']),
      campusId: serializer.fromJson<String>(json['campusId']),
      campusName: serializer.fromJson<String>(json['campusName']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      timeZone: serializer.fromJson<String>(json['timeZone']),
      recoveryDigest: serializer.fromJson<String>(json['recoveryDigest']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'slot': serializer.toJson<int>(slot),
      'churchId': serializer.toJson<String>(churchId),
      'churchName': serializer.toJson<String>(churchName),
      'campusId': serializer.toJson<String>(campusId),
      'campusName': serializer.toJson<String>(campusName),
      'deviceId': serializer.toJson<String>(deviceId),
      'timeZone': serializer.toJson<String>(timeZone),
      'recoveryDigest': serializer.toJson<String>(recoveryDigest),
    };
  }

  LocalInstallation copyWith({
    int? slot,
    String? churchId,
    String? churchName,
    String? campusId,
    String? campusName,
    String? deviceId,
    String? timeZone,
    String? recoveryDigest,
  }) => LocalInstallation(
    slot: slot ?? this.slot,
    churchId: churchId ?? this.churchId,
    churchName: churchName ?? this.churchName,
    campusId: campusId ?? this.campusId,
    campusName: campusName ?? this.campusName,
    deviceId: deviceId ?? this.deviceId,
    timeZone: timeZone ?? this.timeZone,
    recoveryDigest: recoveryDigest ?? this.recoveryDigest,
  );
  LocalInstallation copyWithCompanion(LocalInstallationsCompanion data) {
    return LocalInstallation(
      slot: data.slot.present ? data.slot.value : this.slot,
      churchId: data.churchId.present ? data.churchId.value : this.churchId,
      churchName: data.churchName.present
          ? data.churchName.value
          : this.churchName,
      campusId: data.campusId.present ? data.campusId.value : this.campusId,
      campusName: data.campusName.present
          ? data.campusName.value
          : this.campusName,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
      recoveryDigest: data.recoveryDigest.present
          ? data.recoveryDigest.value
          : this.recoveryDigest,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalInstallation(')
          ..write('slot: $slot, ')
          ..write('churchId: $churchId, ')
          ..write('churchName: $churchName, ')
          ..write('campusId: $campusId, ')
          ..write('campusName: $campusName, ')
          ..write('deviceId: $deviceId, ')
          ..write('timeZone: $timeZone, ')
          ..write('recoveryDigest: $recoveryDigest')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    slot,
    churchId,
    churchName,
    campusId,
    campusName,
    deviceId,
    timeZone,
    recoveryDigest,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalInstallation &&
          other.slot == this.slot &&
          other.churchId == this.churchId &&
          other.churchName == this.churchName &&
          other.campusId == this.campusId &&
          other.campusName == this.campusName &&
          other.deviceId == this.deviceId &&
          other.timeZone == this.timeZone &&
          other.recoveryDigest == this.recoveryDigest);
}

class LocalInstallationsCompanion extends UpdateCompanion<LocalInstallation> {
  final Value<int> slot;
  final Value<String> churchId;
  final Value<String> churchName;
  final Value<String> campusId;
  final Value<String> campusName;
  final Value<String> deviceId;
  final Value<String> timeZone;
  final Value<String> recoveryDigest;
  const LocalInstallationsCompanion({
    this.slot = const Value.absent(),
    this.churchId = const Value.absent(),
    this.churchName = const Value.absent(),
    this.campusId = const Value.absent(),
    this.campusName = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.recoveryDigest = const Value.absent(),
  });
  LocalInstallationsCompanion.insert({
    this.slot = const Value.absent(),
    required String churchId,
    required String churchName,
    required String campusId,
    required String campusName,
    required String deviceId,
    required String timeZone,
    required String recoveryDigest,
  }) : churchId = Value(churchId),
       churchName = Value(churchName),
       campusId = Value(campusId),
       campusName = Value(campusName),
       deviceId = Value(deviceId),
       timeZone = Value(timeZone),
       recoveryDigest = Value(recoveryDigest);
  static Insertable<LocalInstallation> custom({
    Expression<int>? slot,
    Expression<String>? churchId,
    Expression<String>? churchName,
    Expression<String>? campusId,
    Expression<String>? campusName,
    Expression<String>? deviceId,
    Expression<String>? timeZone,
    Expression<String>? recoveryDigest,
  }) {
    return RawValuesInsertable({
      if (slot != null) 'slot': slot,
      if (churchId != null) 'church_id': churchId,
      if (churchName != null) 'church_name': churchName,
      if (campusId != null) 'campus_id': campusId,
      if (campusName != null) 'campus_name': campusName,
      if (deviceId != null) 'device_id': deviceId,
      if (timeZone != null) 'time_zone': timeZone,
      if (recoveryDigest != null) 'recovery_digest': recoveryDigest,
    });
  }

  LocalInstallationsCompanion copyWith({
    Value<int>? slot,
    Value<String>? churchId,
    Value<String>? churchName,
    Value<String>? campusId,
    Value<String>? campusName,
    Value<String>? deviceId,
    Value<String>? timeZone,
    Value<String>? recoveryDigest,
  }) {
    return LocalInstallationsCompanion(
      slot: slot ?? this.slot,
      churchId: churchId ?? this.churchId,
      churchName: churchName ?? this.churchName,
      campusId: campusId ?? this.campusId,
      campusName: campusName ?? this.campusName,
      deviceId: deviceId ?? this.deviceId,
      timeZone: timeZone ?? this.timeZone,
      recoveryDigest: recoveryDigest ?? this.recoveryDigest,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (churchId.present) {
      map['church_id'] = Variable<String>(churchId.value);
    }
    if (churchName.present) {
      map['church_name'] = Variable<String>(churchName.value);
    }
    if (campusId.present) {
      map['campus_id'] = Variable<String>(campusId.value);
    }
    if (campusName.present) {
      map['campus_name'] = Variable<String>(campusName.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (timeZone.present) {
      map['time_zone'] = Variable<String>(timeZone.value);
    }
    if (recoveryDigest.present) {
      map['recovery_digest'] = Variable<String>(recoveryDigest.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalInstallationsCompanion(')
          ..write('slot: $slot, ')
          ..write('churchId: $churchId, ')
          ..write('churchName: $churchName, ')
          ..write('campusId: $campusId, ')
          ..write('campusName: $campusName, ')
          ..write('deviceId: $deviceId, ')
          ..write('timeZone: $timeZone, ')
          ..write('recoveryDigest: $recoveryDigest')
          ..write(')'))
        .toString();
  }
}

class $StaffAccountsTable extends StaffAccounts
    with TableInfo<$StaffAccountsTable, StaffAccount> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StaffAccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _churchIdMeta = const VerificationMeta(
    'churchId',
  );
  @override
  late final GeneratedColumn<String> churchId = GeneratedColumn<String>(
    'church_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verifierMeta = const VerificationMeta(
    'verifier',
  );
  @override
  late final GeneratedColumn<String> verifier = GeneratedColumn<String>(
    'verifier',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    churchId,
    username,
    role,
    verifier,
    revision,
    active,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'staff_accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<StaffAccount> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('church_id')) {
      context.handle(
        _churchIdMeta,
        churchId.isAcceptableOrUnknown(data['church_id']!, _churchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_churchIdMeta);
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('verifier')) {
      context.handle(
        _verifierMeta,
        verifier.isAcceptableOrUnknown(data['verifier']!, _verifierMeta),
      );
    } else if (isInserting) {
      context.missing(_verifierMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {churchId, username},
  ];
  @override
  StaffAccount map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StaffAccount(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      churchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}church_id'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      verifier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verifier'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
    );
  }

  @override
  $StaffAccountsTable createAlias(String alias) {
    return $StaffAccountsTable(attachedDatabase, alias);
  }
}

class StaffAccount extends DataClass implements Insertable<StaffAccount> {
  final String id;
  final String churchId;
  final String username;
  final String role;
  final String verifier;
  final int revision;
  final bool active;
  const StaffAccount({
    required this.id,
    required this.churchId,
    required this.username,
    required this.role,
    required this.verifier,
    required this.revision,
    required this.active,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['church_id'] = Variable<String>(churchId);
    map['username'] = Variable<String>(username);
    map['role'] = Variable<String>(role);
    map['verifier'] = Variable<String>(verifier);
    map['revision'] = Variable<int>(revision);
    map['active'] = Variable<bool>(active);
    return map;
  }

  StaffAccountsCompanion toCompanion(bool nullToAbsent) {
    return StaffAccountsCompanion(
      id: Value(id),
      churchId: Value(churchId),
      username: Value(username),
      role: Value(role),
      verifier: Value(verifier),
      revision: Value(revision),
      active: Value(active),
    );
  }

  factory StaffAccount.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StaffAccount(
      id: serializer.fromJson<String>(json['id']),
      churchId: serializer.fromJson<String>(json['churchId']),
      username: serializer.fromJson<String>(json['username']),
      role: serializer.fromJson<String>(json['role']),
      verifier: serializer.fromJson<String>(json['verifier']),
      revision: serializer.fromJson<int>(json['revision']),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'churchId': serializer.toJson<String>(churchId),
      'username': serializer.toJson<String>(username),
      'role': serializer.toJson<String>(role),
      'verifier': serializer.toJson<String>(verifier),
      'revision': serializer.toJson<int>(revision),
      'active': serializer.toJson<bool>(active),
    };
  }

  StaffAccount copyWith({
    String? id,
    String? churchId,
    String? username,
    String? role,
    String? verifier,
    int? revision,
    bool? active,
  }) => StaffAccount(
    id: id ?? this.id,
    churchId: churchId ?? this.churchId,
    username: username ?? this.username,
    role: role ?? this.role,
    verifier: verifier ?? this.verifier,
    revision: revision ?? this.revision,
    active: active ?? this.active,
  );
  StaffAccount copyWithCompanion(StaffAccountsCompanion data) {
    return StaffAccount(
      id: data.id.present ? data.id.value : this.id,
      churchId: data.churchId.present ? data.churchId.value : this.churchId,
      username: data.username.present ? data.username.value : this.username,
      role: data.role.present ? data.role.value : this.role,
      verifier: data.verifier.present ? data.verifier.value : this.verifier,
      revision: data.revision.present ? data.revision.value : this.revision,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StaffAccount(')
          ..write('id: $id, ')
          ..write('churchId: $churchId, ')
          ..write('username: $username, ')
          ..write('role: $role, ')
          ..write('verifier: $verifier, ')
          ..write('revision: $revision, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, churchId, username, role, verifier, revision, active);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StaffAccount &&
          other.id == this.id &&
          other.churchId == this.churchId &&
          other.username == this.username &&
          other.role == this.role &&
          other.verifier == this.verifier &&
          other.revision == this.revision &&
          other.active == this.active);
}

class StaffAccountsCompanion extends UpdateCompanion<StaffAccount> {
  final Value<String> id;
  final Value<String> churchId;
  final Value<String> username;
  final Value<String> role;
  final Value<String> verifier;
  final Value<int> revision;
  final Value<bool> active;
  final Value<int> rowid;
  const StaffAccountsCompanion({
    this.id = const Value.absent(),
    this.churchId = const Value.absent(),
    this.username = const Value.absent(),
    this.role = const Value.absent(),
    this.verifier = const Value.absent(),
    this.revision = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StaffAccountsCompanion.insert({
    required String id,
    required String churchId,
    required String username,
    required String role,
    required String verifier,
    this.revision = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       churchId = Value(churchId),
       username = Value(username),
       role = Value(role),
       verifier = Value(verifier);
  static Insertable<StaffAccount> custom({
    Expression<String>? id,
    Expression<String>? churchId,
    Expression<String>? username,
    Expression<String>? role,
    Expression<String>? verifier,
    Expression<int>? revision,
    Expression<bool>? active,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (churchId != null) 'church_id': churchId,
      if (username != null) 'username': username,
      if (role != null) 'role': role,
      if (verifier != null) 'verifier': verifier,
      if (revision != null) 'revision': revision,
      if (active != null) 'active': active,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StaffAccountsCompanion copyWith({
    Value<String>? id,
    Value<String>? churchId,
    Value<String>? username,
    Value<String>? role,
    Value<String>? verifier,
    Value<int>? revision,
    Value<bool>? active,
    Value<int>? rowid,
  }) {
    return StaffAccountsCompanion(
      id: id ?? this.id,
      churchId: churchId ?? this.churchId,
      username: username ?? this.username,
      role: role ?? this.role,
      verifier: verifier ?? this.verifier,
      revision: revision ?? this.revision,
      active: active ?? this.active,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (churchId.present) {
      map['church_id'] = Variable<String>(churchId.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (verifier.present) {
      map['verifier'] = Variable<String>(verifier.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StaffAccountsCompanion(')
          ..write('id: $id, ')
          ..write('churchId: $churchId, ')
          ..write('username: $username, ')
          ..write('role: $role, ')
          ..write('verifier: $verifier, ')
          ..write('revision: $revision, ')
          ..write('active: $active, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AccessAttemptsTable extends AccessAttempts
    with TableInfo<$AccessAttemptsTable, AccessAttempt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccessAttemptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _scopeMeta = const VerificationMeta('scope');
  @override
  late final GeneratedColumn<String> scope = GeneratedColumn<String>(
    'scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _failuresMeta = const VerificationMeta(
    'failures',
  );
  @override
  late final GeneratedColumn<int> failures = GeneratedColumn<int>(
    'failures',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _blockedUntilMeta = const VerificationMeta(
    'blockedUntil',
  );
  @override
  late final GeneratedColumn<int> blockedUntil = GeneratedColumn<int>(
    'blocked_until',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [scope, failures, blockedUntil];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'access_attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccessAttempt> instance, {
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
    if (data.containsKey('failures')) {
      context.handle(
        _failuresMeta,
        failures.isAcceptableOrUnknown(data['failures']!, _failuresMeta),
      );
    } else if (isInserting) {
      context.missing(_failuresMeta);
    }
    if (data.containsKey('blocked_until')) {
      context.handle(
        _blockedUntilMeta,
        blockedUntil.isAcceptableOrUnknown(
          data['blocked_until']!,
          _blockedUntilMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_blockedUntilMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {scope};
  @override
  AccessAttempt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccessAttempt(
      scope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope'],
      )!,
      failures: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}failures'],
      )!,
      blockedUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}blocked_until'],
      )!,
    );
  }

  @override
  $AccessAttemptsTable createAlias(String alias) {
    return $AccessAttemptsTable(attachedDatabase, alias);
  }
}

class AccessAttempt extends DataClass implements Insertable<AccessAttempt> {
  final String scope;
  final int failures;
  final int blockedUntil;
  const AccessAttempt({
    required this.scope,
    required this.failures,
    required this.blockedUntil,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['scope'] = Variable<String>(scope);
    map['failures'] = Variable<int>(failures);
    map['blocked_until'] = Variable<int>(blockedUntil);
    return map;
  }

  AccessAttemptsCompanion toCompanion(bool nullToAbsent) {
    return AccessAttemptsCompanion(
      scope: Value(scope),
      failures: Value(failures),
      blockedUntil: Value(blockedUntil),
    );
  }

  factory AccessAttempt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccessAttempt(
      scope: serializer.fromJson<String>(json['scope']),
      failures: serializer.fromJson<int>(json['failures']),
      blockedUntil: serializer.fromJson<int>(json['blockedUntil']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'scope': serializer.toJson<String>(scope),
      'failures': serializer.toJson<int>(failures),
      'blockedUntil': serializer.toJson<int>(blockedUntil),
    };
  }

  AccessAttempt copyWith({String? scope, int? failures, int? blockedUntil}) =>
      AccessAttempt(
        scope: scope ?? this.scope,
        failures: failures ?? this.failures,
        blockedUntil: blockedUntil ?? this.blockedUntil,
      );
  AccessAttempt copyWithCompanion(AccessAttemptsCompanion data) {
    return AccessAttempt(
      scope: data.scope.present ? data.scope.value : this.scope,
      failures: data.failures.present ? data.failures.value : this.failures,
      blockedUntil: data.blockedUntil.present
          ? data.blockedUntil.value
          : this.blockedUntil,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccessAttempt(')
          ..write('scope: $scope, ')
          ..write('failures: $failures, ')
          ..write('blockedUntil: $blockedUntil')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(scope, failures, blockedUntil);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccessAttempt &&
          other.scope == this.scope &&
          other.failures == this.failures &&
          other.blockedUntil == this.blockedUntil);
}

class AccessAttemptsCompanion extends UpdateCompanion<AccessAttempt> {
  final Value<String> scope;
  final Value<int> failures;
  final Value<int> blockedUntil;
  final Value<int> rowid;
  const AccessAttemptsCompanion({
    this.scope = const Value.absent(),
    this.failures = const Value.absent(),
    this.blockedUntil = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccessAttemptsCompanion.insert({
    required String scope,
    required int failures,
    required int blockedUntil,
    this.rowid = const Value.absent(),
  }) : scope = Value(scope),
       failures = Value(failures),
       blockedUntil = Value(blockedUntil);
  static Insertable<AccessAttempt> custom({
    Expression<String>? scope,
    Expression<int>? failures,
    Expression<int>? blockedUntil,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (scope != null) 'scope': scope,
      if (failures != null) 'failures': failures,
      if (blockedUntil != null) 'blocked_until': blockedUntil,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccessAttemptsCompanion copyWith({
    Value<String>? scope,
    Value<int>? failures,
    Value<int>? blockedUntil,
    Value<int>? rowid,
  }) {
    return AccessAttemptsCompanion(
      scope: scope ?? this.scope,
      failures: failures ?? this.failures,
      blockedUntil: blockedUntil ?? this.blockedUntil,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (scope.present) {
      map['scope'] = Variable<String>(scope.value);
    }
    if (failures.present) {
      map['failures'] = Variable<int>(failures.value);
    }
    if (blockedUntil.present) {
      map['blocked_until'] = Variable<int>(blockedUntil.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccessAttemptsCompanion(')
          ..write('scope: $scope, ')
          ..write('failures: $failures, ')
          ..write('blockedUntil: $blockedUntil, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PeopleTable extends People with TableInfo<$PeopleTable, PeopleData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PeopleTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _churchIdMeta = const VerificationMeta(
    'churchId',
  );
  @override
  late final GeneratedColumn<String> churchId = GeneratedColumn<String>(
    'church_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _campusIdMeta = const VerificationMeta(
    'campusId',
  );
  @override
  late final GeneratedColumn<String> campusId = GeneratedColumn<String>(
    'campus_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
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
  static const VerificationMeta _nameKeyMeta = const VerificationMeta(
    'nameKey',
  );
  @override
  late final GeneratedColumn<String> nameKey = GeneratedColumn<String>(
    'name_key',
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
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _contactMeta = const VerificationMeta(
    'contact',
  );
  @override
  late final GeneratedColumn<String> contact = GeneratedColumn<String>(
    'contact',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _registrationNoticeMeta =
      const VerificationMeta('registrationNotice');
  @override
  late final GeneratedColumn<String> registrationNotice =
      GeneratedColumn<String>(
        'registration_notice',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _registeredAtMeta = const VerificationMeta(
    'registeredAt',
  );
  @override
  late final GeneratedColumn<DateTime> registeredAt = GeneratedColumn<DateTime>(
    'registered_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
  static const VerificationMeta _qrDigestMeta = const VerificationMeta(
    'qrDigest',
  );
  @override
  late final GeneratedColumn<String> qrDigest = GeneratedColumn<String>(
    'qr_digest',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    churchId,
    campusId,
    code,
    name,
    nameKey,
    kind,
    active,
    contact,
    registrationNotice,
    registeredAt,
    revision,
    qrDigest,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'people';
  @override
  VerificationContext validateIntegrity(
    Insertable<PeopleData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('church_id')) {
      context.handle(
        _churchIdMeta,
        churchId.isAcceptableOrUnknown(data['church_id']!, _churchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_churchIdMeta);
    }
    if (data.containsKey('campus_id')) {
      context.handle(
        _campusIdMeta,
        campusId.isAcceptableOrUnknown(data['campus_id']!, _campusIdMeta),
      );
    } else if (isInserting) {
      context.missing(_campusIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('name_key')) {
      context.handle(
        _nameKeyMeta,
        nameKey.isAcceptableOrUnknown(data['name_key']!, _nameKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_nameKeyMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('contact')) {
      context.handle(
        _contactMeta,
        contact.isAcceptableOrUnknown(data['contact']!, _contactMeta),
      );
    }
    if (data.containsKey('registration_notice')) {
      context.handle(
        _registrationNoticeMeta,
        registrationNotice.isAcceptableOrUnknown(
          data['registration_notice']!,
          _registrationNoticeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_registrationNoticeMeta);
    }
    if (data.containsKey('registered_at')) {
      context.handle(
        _registeredAtMeta,
        registeredAt.isAcceptableOrUnknown(
          data['registered_at']!,
          _registeredAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_registeredAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('qr_digest')) {
      context.handle(
        _qrDigestMeta,
        qrDigest.isAcceptableOrUnknown(data['qr_digest']!, _qrDigestMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {churchId, code},
    {churchId, qrDigest},
  ];
  @override
  PeopleData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PeopleData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      churchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}church_id'],
      )!,
      campusId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campus_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      nameKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_key'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      contact: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contact'],
      ),
      registrationNotice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}registration_notice'],
      )!,
      registeredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}registered_at'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      qrDigest: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}qr_digest'],
      ),
    );
  }

  @override
  $PeopleTable createAlias(String alias) {
    return $PeopleTable(attachedDatabase, alias);
  }
}

class PeopleData extends DataClass implements Insertable<PeopleData> {
  final String id;
  final String churchId;
  final String campusId;
  final String code;
  final String name;
  final String nameKey;
  final String kind;
  final bool active;
  final String? contact;
  final String registrationNotice;
  final DateTime registeredAt;
  final int revision;
  final String? qrDigest;
  const PeopleData({
    required this.id,
    required this.churchId,
    required this.campusId,
    required this.code,
    required this.name,
    required this.nameKey,
    required this.kind,
    required this.active,
    this.contact,
    required this.registrationNotice,
    required this.registeredAt,
    required this.revision,
    this.qrDigest,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['church_id'] = Variable<String>(churchId);
    map['campus_id'] = Variable<String>(campusId);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['name_key'] = Variable<String>(nameKey);
    map['kind'] = Variable<String>(kind);
    map['active'] = Variable<bool>(active);
    if (!nullToAbsent || contact != null) {
      map['contact'] = Variable<String>(contact);
    }
    map['registration_notice'] = Variable<String>(registrationNotice);
    map['registered_at'] = Variable<DateTime>(registeredAt);
    map['revision'] = Variable<int>(revision);
    if (!nullToAbsent || qrDigest != null) {
      map['qr_digest'] = Variable<String>(qrDigest);
    }
    return map;
  }

  PeopleCompanion toCompanion(bool nullToAbsent) {
    return PeopleCompanion(
      id: Value(id),
      churchId: Value(churchId),
      campusId: Value(campusId),
      code: Value(code),
      name: Value(name),
      nameKey: Value(nameKey),
      kind: Value(kind),
      active: Value(active),
      contact: contact == null && nullToAbsent
          ? const Value.absent()
          : Value(contact),
      registrationNotice: Value(registrationNotice),
      registeredAt: Value(registeredAt),
      revision: Value(revision),
      qrDigest: qrDigest == null && nullToAbsent
          ? const Value.absent()
          : Value(qrDigest),
    );
  }

  factory PeopleData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PeopleData(
      id: serializer.fromJson<String>(json['id']),
      churchId: serializer.fromJson<String>(json['churchId']),
      campusId: serializer.fromJson<String>(json['campusId']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      nameKey: serializer.fromJson<String>(json['nameKey']),
      kind: serializer.fromJson<String>(json['kind']),
      active: serializer.fromJson<bool>(json['active']),
      contact: serializer.fromJson<String?>(json['contact']),
      registrationNotice: serializer.fromJson<String>(
        json['registrationNotice'],
      ),
      registeredAt: serializer.fromJson<DateTime>(json['registeredAt']),
      revision: serializer.fromJson<int>(json['revision']),
      qrDigest: serializer.fromJson<String?>(json['qrDigest']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'churchId': serializer.toJson<String>(churchId),
      'campusId': serializer.toJson<String>(campusId),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'nameKey': serializer.toJson<String>(nameKey),
      'kind': serializer.toJson<String>(kind),
      'active': serializer.toJson<bool>(active),
      'contact': serializer.toJson<String?>(contact),
      'registrationNotice': serializer.toJson<String>(registrationNotice),
      'registeredAt': serializer.toJson<DateTime>(registeredAt),
      'revision': serializer.toJson<int>(revision),
      'qrDigest': serializer.toJson<String?>(qrDigest),
    };
  }

  PeopleData copyWith({
    String? id,
    String? churchId,
    String? campusId,
    String? code,
    String? name,
    String? nameKey,
    String? kind,
    bool? active,
    Value<String?> contact = const Value.absent(),
    String? registrationNotice,
    DateTime? registeredAt,
    int? revision,
    Value<String?> qrDigest = const Value.absent(),
  }) => PeopleData(
    id: id ?? this.id,
    churchId: churchId ?? this.churchId,
    campusId: campusId ?? this.campusId,
    code: code ?? this.code,
    name: name ?? this.name,
    nameKey: nameKey ?? this.nameKey,
    kind: kind ?? this.kind,
    active: active ?? this.active,
    contact: contact.present ? contact.value : this.contact,
    registrationNotice: registrationNotice ?? this.registrationNotice,
    registeredAt: registeredAt ?? this.registeredAt,
    revision: revision ?? this.revision,
    qrDigest: qrDigest.present ? qrDigest.value : this.qrDigest,
  );
  PeopleData copyWithCompanion(PeopleCompanion data) {
    return PeopleData(
      id: data.id.present ? data.id.value : this.id,
      churchId: data.churchId.present ? data.churchId.value : this.churchId,
      campusId: data.campusId.present ? data.campusId.value : this.campusId,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      nameKey: data.nameKey.present ? data.nameKey.value : this.nameKey,
      kind: data.kind.present ? data.kind.value : this.kind,
      active: data.active.present ? data.active.value : this.active,
      contact: data.contact.present ? data.contact.value : this.contact,
      registrationNotice: data.registrationNotice.present
          ? data.registrationNotice.value
          : this.registrationNotice,
      registeredAt: data.registeredAt.present
          ? data.registeredAt.value
          : this.registeredAt,
      revision: data.revision.present ? data.revision.value : this.revision,
      qrDigest: data.qrDigest.present ? data.qrDigest.value : this.qrDigest,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PeopleData(')
          ..write('id: $id, ')
          ..write('churchId: $churchId, ')
          ..write('campusId: $campusId, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('nameKey: $nameKey, ')
          ..write('kind: $kind, ')
          ..write('active: $active, ')
          ..write('contact: $contact, ')
          ..write('registrationNotice: $registrationNotice, ')
          ..write('registeredAt: $registeredAt, ')
          ..write('revision: $revision, ')
          ..write('qrDigest: $qrDigest')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    churchId,
    campusId,
    code,
    name,
    nameKey,
    kind,
    active,
    contact,
    registrationNotice,
    registeredAt,
    revision,
    qrDigest,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PeopleData &&
          other.id == this.id &&
          other.churchId == this.churchId &&
          other.campusId == this.campusId &&
          other.code == this.code &&
          other.name == this.name &&
          other.nameKey == this.nameKey &&
          other.kind == this.kind &&
          other.active == this.active &&
          other.contact == this.contact &&
          other.registrationNotice == this.registrationNotice &&
          other.registeredAt == this.registeredAt &&
          other.revision == this.revision &&
          other.qrDigest == this.qrDigest);
}

class PeopleCompanion extends UpdateCompanion<PeopleData> {
  final Value<String> id;
  final Value<String> churchId;
  final Value<String> campusId;
  final Value<String> code;
  final Value<String> name;
  final Value<String> nameKey;
  final Value<String> kind;
  final Value<bool> active;
  final Value<String?> contact;
  final Value<String> registrationNotice;
  final Value<DateTime> registeredAt;
  final Value<int> revision;
  final Value<String?> qrDigest;
  final Value<int> rowid;
  const PeopleCompanion({
    this.id = const Value.absent(),
    this.churchId = const Value.absent(),
    this.campusId = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.nameKey = const Value.absent(),
    this.kind = const Value.absent(),
    this.active = const Value.absent(),
    this.contact = const Value.absent(),
    this.registrationNotice = const Value.absent(),
    this.registeredAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.qrDigest = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PeopleCompanion.insert({
    required String id,
    required String churchId,
    required String campusId,
    required String code,
    required String name,
    required String nameKey,
    required String kind,
    this.active = const Value.absent(),
    this.contact = const Value.absent(),
    required String registrationNotice,
    required DateTime registeredAt,
    this.revision = const Value.absent(),
    this.qrDigest = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       churchId = Value(churchId),
       campusId = Value(campusId),
       code = Value(code),
       name = Value(name),
       nameKey = Value(nameKey),
       kind = Value(kind),
       registrationNotice = Value(registrationNotice),
       registeredAt = Value(registeredAt);
  static Insertable<PeopleData> custom({
    Expression<String>? id,
    Expression<String>? churchId,
    Expression<String>? campusId,
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? nameKey,
    Expression<String>? kind,
    Expression<bool>? active,
    Expression<String>? contact,
    Expression<String>? registrationNotice,
    Expression<DateTime>? registeredAt,
    Expression<int>? revision,
    Expression<String>? qrDigest,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (churchId != null) 'church_id': churchId,
      if (campusId != null) 'campus_id': campusId,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (nameKey != null) 'name_key': nameKey,
      if (kind != null) 'kind': kind,
      if (active != null) 'active': active,
      if (contact != null) 'contact': contact,
      if (registrationNotice != null) 'registration_notice': registrationNotice,
      if (registeredAt != null) 'registered_at': registeredAt,
      if (revision != null) 'revision': revision,
      if (qrDigest != null) 'qr_digest': qrDigest,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PeopleCompanion copyWith({
    Value<String>? id,
    Value<String>? churchId,
    Value<String>? campusId,
    Value<String>? code,
    Value<String>? name,
    Value<String>? nameKey,
    Value<String>? kind,
    Value<bool>? active,
    Value<String?>? contact,
    Value<String>? registrationNotice,
    Value<DateTime>? registeredAt,
    Value<int>? revision,
    Value<String?>? qrDigest,
    Value<int>? rowid,
  }) {
    return PeopleCompanion(
      id: id ?? this.id,
      churchId: churchId ?? this.churchId,
      campusId: campusId ?? this.campusId,
      code: code ?? this.code,
      name: name ?? this.name,
      nameKey: nameKey ?? this.nameKey,
      kind: kind ?? this.kind,
      active: active ?? this.active,
      contact: contact ?? this.contact,
      registrationNotice: registrationNotice ?? this.registrationNotice,
      registeredAt: registeredAt ?? this.registeredAt,
      revision: revision ?? this.revision,
      qrDigest: qrDigest ?? this.qrDigest,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (churchId.present) {
      map['church_id'] = Variable<String>(churchId.value);
    }
    if (campusId.present) {
      map['campus_id'] = Variable<String>(campusId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nameKey.present) {
      map['name_key'] = Variable<String>(nameKey.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (contact.present) {
      map['contact'] = Variable<String>(contact.value);
    }
    if (registrationNotice.present) {
      map['registration_notice'] = Variable<String>(registrationNotice.value);
    }
    if (registeredAt.present) {
      map['registered_at'] = Variable<DateTime>(registeredAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (qrDigest.present) {
      map['qr_digest'] = Variable<String>(qrDigest.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PeopleCompanion(')
          ..write('id: $id, ')
          ..write('churchId: $churchId, ')
          ..write('campusId: $campusId, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('nameKey: $nameKey, ')
          ..write('kind: $kind, ')
          ..write('active: $active, ')
          ..write('contact: $contact, ')
          ..write('registrationNotice: $registrationNotice, ')
          ..write('registeredAt: $registeredAt, ')
          ..write('revision: $revision, ')
          ..write('qrDigest: $qrDigest, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FaceChoicesTable extends FaceChoices
    with TableInfo<$FaceChoicesTable, FaceChoice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FaceChoicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES people (id)',
    ),
  );
  static const VerificationMeta _actorIdMeta = const VerificationMeta(
    'actorId',
  );
  @override
  late final GeneratedColumn<String> actorId = GeneratedColumn<String>(
    'actor_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES staff_accounts (id)',
    ),
  );
  static const VerificationMeta _policyVersionMeta = const VerificationMeta(
    'policyVersion',
  );
  @override
  late final GeneratedColumn<String> policyVersion = GeneratedColumn<String>(
    'policy_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _decisionMeta = const VerificationMeta(
    'decision',
  );
  @override
  late final GeneratedColumn<String> decision = GeneratedColumn<String>(
    'decision',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    personId,
    actorId,
    policyVersion,
    decision,
    recordedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'face_choices';
  @override
  VerificationContext validateIntegrity(
    Insertable<FaceChoice> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('actor_id')) {
      context.handle(
        _actorIdMeta,
        actorId.isAcceptableOrUnknown(data['actor_id']!, _actorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_actorIdMeta);
    }
    if (data.containsKey('policy_version')) {
      context.handle(
        _policyVersionMeta,
        policyVersion.isAcceptableOrUnknown(
          data['policy_version']!,
          _policyVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_policyVersionMeta);
    }
    if (data.containsKey('decision')) {
      context.handle(
        _decisionMeta,
        decision.isAcceptableOrUnknown(data['decision']!, _decisionMeta),
      );
    } else if (isInserting) {
      context.missing(_decisionMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FaceChoice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FaceChoice(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
      actorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_id'],
      )!,
      policyVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}policy_version'],
      )!,
      decision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}decision'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
    );
  }

  @override
  $FaceChoicesTable createAlias(String alias) {
    return $FaceChoicesTable(attachedDatabase, alias);
  }
}

class FaceChoice extends DataClass implements Insertable<FaceChoice> {
  final String id;
  final String personId;
  final String actorId;
  final String policyVersion;
  final String decision;
  final DateTime recordedAt;
  const FaceChoice({
    required this.id,
    required this.personId,
    required this.actorId,
    required this.policyVersion,
    required this.decision,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['person_id'] = Variable<String>(personId);
    map['actor_id'] = Variable<String>(actorId);
    map['policy_version'] = Variable<String>(policyVersion);
    map['decision'] = Variable<String>(decision);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    return map;
  }

  FaceChoicesCompanion toCompanion(bool nullToAbsent) {
    return FaceChoicesCompanion(
      id: Value(id),
      personId: Value(personId),
      actorId: Value(actorId),
      policyVersion: Value(policyVersion),
      decision: Value(decision),
      recordedAt: Value(recordedAt),
    );
  }

  factory FaceChoice.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FaceChoice(
      id: serializer.fromJson<String>(json['id']),
      personId: serializer.fromJson<String>(json['personId']),
      actorId: serializer.fromJson<String>(json['actorId']),
      policyVersion: serializer.fromJson<String>(json['policyVersion']),
      decision: serializer.fromJson<String>(json['decision']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'personId': serializer.toJson<String>(personId),
      'actorId': serializer.toJson<String>(actorId),
      'policyVersion': serializer.toJson<String>(policyVersion),
      'decision': serializer.toJson<String>(decision),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
    };
  }

  FaceChoice copyWith({
    String? id,
    String? personId,
    String? actorId,
    String? policyVersion,
    String? decision,
    DateTime? recordedAt,
  }) => FaceChoice(
    id: id ?? this.id,
    personId: personId ?? this.personId,
    actorId: actorId ?? this.actorId,
    policyVersion: policyVersion ?? this.policyVersion,
    decision: decision ?? this.decision,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  FaceChoice copyWithCompanion(FaceChoicesCompanion data) {
    return FaceChoice(
      id: data.id.present ? data.id.value : this.id,
      personId: data.personId.present ? data.personId.value : this.personId,
      actorId: data.actorId.present ? data.actorId.value : this.actorId,
      policyVersion: data.policyVersion.present
          ? data.policyVersion.value
          : this.policyVersion,
      decision: data.decision.present ? data.decision.value : this.decision,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FaceChoice(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('actorId: $actorId, ')
          ..write('policyVersion: $policyVersion, ')
          ..write('decision: $decision, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, personId, actorId, policyVersion, decision, recordedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FaceChoice &&
          other.id == this.id &&
          other.personId == this.personId &&
          other.actorId == this.actorId &&
          other.policyVersion == this.policyVersion &&
          other.decision == this.decision &&
          other.recordedAt == this.recordedAt);
}

class FaceChoicesCompanion extends UpdateCompanion<FaceChoice> {
  final Value<String> id;
  final Value<String> personId;
  final Value<String> actorId;
  final Value<String> policyVersion;
  final Value<String> decision;
  final Value<DateTime> recordedAt;
  final Value<int> rowid;
  const FaceChoicesCompanion({
    this.id = const Value.absent(),
    this.personId = const Value.absent(),
    this.actorId = const Value.absent(),
    this.policyVersion = const Value.absent(),
    this.decision = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FaceChoicesCompanion.insert({
    required String id,
    required String personId,
    required String actorId,
    required String policyVersion,
    required String decision,
    required DateTime recordedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       personId = Value(personId),
       actorId = Value(actorId),
       policyVersion = Value(policyVersion),
       decision = Value(decision),
       recordedAt = Value(recordedAt);
  static Insertable<FaceChoice> custom({
    Expression<String>? id,
    Expression<String>? personId,
    Expression<String>? actorId,
    Expression<String>? policyVersion,
    Expression<String>? decision,
    Expression<DateTime>? recordedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (personId != null) 'person_id': personId,
      if (actorId != null) 'actor_id': actorId,
      if (policyVersion != null) 'policy_version': policyVersion,
      if (decision != null) 'decision': decision,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FaceChoicesCompanion copyWith({
    Value<String>? id,
    Value<String>? personId,
    Value<String>? actorId,
    Value<String>? policyVersion,
    Value<String>? decision,
    Value<DateTime>? recordedAt,
    Value<int>? rowid,
  }) {
    return FaceChoicesCompanion(
      id: id ?? this.id,
      personId: personId ?? this.personId,
      actorId: actorId ?? this.actorId,
      policyVersion: policyVersion ?? this.policyVersion,
      decision: decision ?? this.decision,
      recordedAt: recordedAt ?? this.recordedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (actorId.present) {
      map['actor_id'] = Variable<String>(actorId.value);
    }
    if (policyVersion.present) {
      map['policy_version'] = Variable<String>(policyVersion.value);
    }
    if (decision.present) {
      map['decision'] = Variable<String>(decision.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FaceChoicesCompanion(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('actorId: $actorId, ')
          ..write('policyVersion: $policyVersion, ')
          ..write('decision: $decision, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorshipOccurrencesTable extends WorshipOccurrences
    with TableInfo<$WorshipOccurrencesTable, WorshipOccurrence> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorshipOccurrencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _churchIdMeta = const VerificationMeta(
    'churchId',
  );
  @override
  late final GeneratedColumn<String> churchId = GeneratedColumn<String>(
    'church_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _campusIdMeta = const VerificationMeta(
    'campusId',
  );
  @override
  late final GeneratedColumn<String> campusId = GeneratedColumn<String>(
    'campus_id',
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
  static const VerificationMeta _zoneMeta = const VerificationMeta('zone');
  @override
  late final GeneratedColumn<String> zone = GeneratedColumn<String>(
    'zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startsAtMeta = const VerificationMeta(
    'startsAt',
  );
  @override
  late final GeneratedColumn<DateTime> startsAt = GeneratedColumn<DateTime>(
    'starts_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endsAtMeta = const VerificationMeta('endsAt');
  @override
  late final GeneratedColumn<DateTime> endsAt = GeneratedColumn<DateTime>(
    'ends_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkInStartsAtMeta = const VerificationMeta(
    'checkInStartsAt',
  );
  @override
  late final GeneratedColumn<DateTime> checkInStartsAt =
      GeneratedColumn<DateTime>(
        'check_in_starts_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _checkInEndsAtMeta = const VerificationMeta(
    'checkInEndsAt',
  );
  @override
  late final GeneratedColumn<DateTime> checkInEndsAt =
      GeneratedColumn<DateTime>(
        'check_in_ends_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('scheduled'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    churchId,
    campusId,
    name,
    zone,
    localDate,
    startsAt,
    endsAt,
    checkInStartsAt,
    checkInEndsAt,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'worship_occurrences';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorshipOccurrence> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('church_id')) {
      context.handle(
        _churchIdMeta,
        churchId.isAcceptableOrUnknown(data['church_id']!, _churchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_churchIdMeta);
    }
    if (data.containsKey('campus_id')) {
      context.handle(
        _campusIdMeta,
        campusId.isAcceptableOrUnknown(data['campus_id']!, _campusIdMeta),
      );
    } else if (isInserting) {
      context.missing(_campusIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('zone')) {
      context.handle(
        _zoneMeta,
        zone.isAcceptableOrUnknown(data['zone']!, _zoneMeta),
      );
    } else if (isInserting) {
      context.missing(_zoneMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('starts_at')) {
      context.handle(
        _startsAtMeta,
        startsAt.isAcceptableOrUnknown(data['starts_at']!, _startsAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startsAtMeta);
    }
    if (data.containsKey('ends_at')) {
      context.handle(
        _endsAtMeta,
        endsAt.isAcceptableOrUnknown(data['ends_at']!, _endsAtMeta),
      );
    } else if (isInserting) {
      context.missing(_endsAtMeta);
    }
    if (data.containsKey('check_in_starts_at')) {
      context.handle(
        _checkInStartsAtMeta,
        checkInStartsAt.isAcceptableOrUnknown(
          data['check_in_starts_at']!,
          _checkInStartsAtMeta,
        ),
      );
    }
    if (data.containsKey('check_in_ends_at')) {
      context.handle(
        _checkInEndsAtMeta,
        checkInEndsAt.isAcceptableOrUnknown(
          data['check_in_ends_at']!,
          _checkInEndsAtMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorshipOccurrence map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorshipOccurrence(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      churchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}church_id'],
      )!,
      campusId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campus_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      zone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zone'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      startsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}starts_at'],
      )!,
      endsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ends_at'],
      )!,
      checkInStartsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}check_in_starts_at'],
      ),
      checkInEndsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}check_in_ends_at'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $WorshipOccurrencesTable createAlias(String alias) {
    return $WorshipOccurrencesTable(attachedDatabase, alias);
  }
}

class WorshipOccurrence extends DataClass
    implements Insertable<WorshipOccurrence> {
  final String id;
  final String churchId;
  final String campusId;
  final String name;
  final String zone;
  final String localDate;
  final DateTime startsAt;
  final DateTime endsAt;
  final DateTime? checkInStartsAt;
  final DateTime? checkInEndsAt;
  final String status;
  const WorshipOccurrence({
    required this.id,
    required this.churchId,
    required this.campusId,
    required this.name,
    required this.zone,
    required this.localDate,
    required this.startsAt,
    required this.endsAt,
    this.checkInStartsAt,
    this.checkInEndsAt,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['church_id'] = Variable<String>(churchId);
    map['campus_id'] = Variable<String>(campusId);
    map['name'] = Variable<String>(name);
    map['zone'] = Variable<String>(zone);
    map['local_date'] = Variable<String>(localDate);
    map['starts_at'] = Variable<DateTime>(startsAt);
    map['ends_at'] = Variable<DateTime>(endsAt);
    if (!nullToAbsent || checkInStartsAt != null) {
      map['check_in_starts_at'] = Variable<DateTime>(checkInStartsAt);
    }
    if (!nullToAbsent || checkInEndsAt != null) {
      map['check_in_ends_at'] = Variable<DateTime>(checkInEndsAt);
    }
    map['status'] = Variable<String>(status);
    return map;
  }

  WorshipOccurrencesCompanion toCompanion(bool nullToAbsent) {
    return WorshipOccurrencesCompanion(
      id: Value(id),
      churchId: Value(churchId),
      campusId: Value(campusId),
      name: Value(name),
      zone: Value(zone),
      localDate: Value(localDate),
      startsAt: Value(startsAt),
      endsAt: Value(endsAt),
      checkInStartsAt: checkInStartsAt == null && nullToAbsent
          ? const Value.absent()
          : Value(checkInStartsAt),
      checkInEndsAt: checkInEndsAt == null && nullToAbsent
          ? const Value.absent()
          : Value(checkInEndsAt),
      status: Value(status),
    );
  }

  factory WorshipOccurrence.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorshipOccurrence(
      id: serializer.fromJson<String>(json['id']),
      churchId: serializer.fromJson<String>(json['churchId']),
      campusId: serializer.fromJson<String>(json['campusId']),
      name: serializer.fromJson<String>(json['name']),
      zone: serializer.fromJson<String>(json['zone']),
      localDate: serializer.fromJson<String>(json['localDate']),
      startsAt: serializer.fromJson<DateTime>(json['startsAt']),
      endsAt: serializer.fromJson<DateTime>(json['endsAt']),
      checkInStartsAt: serializer.fromJson<DateTime?>(json['checkInStartsAt']),
      checkInEndsAt: serializer.fromJson<DateTime?>(json['checkInEndsAt']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'churchId': serializer.toJson<String>(churchId),
      'campusId': serializer.toJson<String>(campusId),
      'name': serializer.toJson<String>(name),
      'zone': serializer.toJson<String>(zone),
      'localDate': serializer.toJson<String>(localDate),
      'startsAt': serializer.toJson<DateTime>(startsAt),
      'endsAt': serializer.toJson<DateTime>(endsAt),
      'checkInStartsAt': serializer.toJson<DateTime?>(checkInStartsAt),
      'checkInEndsAt': serializer.toJson<DateTime?>(checkInEndsAt),
      'status': serializer.toJson<String>(status),
    };
  }

  WorshipOccurrence copyWith({
    String? id,
    String? churchId,
    String? campusId,
    String? name,
    String? zone,
    String? localDate,
    DateTime? startsAt,
    DateTime? endsAt,
    Value<DateTime?> checkInStartsAt = const Value.absent(),
    Value<DateTime?> checkInEndsAt = const Value.absent(),
    String? status,
  }) => WorshipOccurrence(
    id: id ?? this.id,
    churchId: churchId ?? this.churchId,
    campusId: campusId ?? this.campusId,
    name: name ?? this.name,
    zone: zone ?? this.zone,
    localDate: localDate ?? this.localDate,
    startsAt: startsAt ?? this.startsAt,
    endsAt: endsAt ?? this.endsAt,
    checkInStartsAt: checkInStartsAt.present
        ? checkInStartsAt.value
        : this.checkInStartsAt,
    checkInEndsAt: checkInEndsAt.present
        ? checkInEndsAt.value
        : this.checkInEndsAt,
    status: status ?? this.status,
  );
  WorshipOccurrence copyWithCompanion(WorshipOccurrencesCompanion data) {
    return WorshipOccurrence(
      id: data.id.present ? data.id.value : this.id,
      churchId: data.churchId.present ? data.churchId.value : this.churchId,
      campusId: data.campusId.present ? data.campusId.value : this.campusId,
      name: data.name.present ? data.name.value : this.name,
      zone: data.zone.present ? data.zone.value : this.zone,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      startsAt: data.startsAt.present ? data.startsAt.value : this.startsAt,
      endsAt: data.endsAt.present ? data.endsAt.value : this.endsAt,
      checkInStartsAt: data.checkInStartsAt.present
          ? data.checkInStartsAt.value
          : this.checkInStartsAt,
      checkInEndsAt: data.checkInEndsAt.present
          ? data.checkInEndsAt.value
          : this.checkInEndsAt,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorshipOccurrence(')
          ..write('id: $id, ')
          ..write('churchId: $churchId, ')
          ..write('campusId: $campusId, ')
          ..write('name: $name, ')
          ..write('zone: $zone, ')
          ..write('localDate: $localDate, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('checkInStartsAt: $checkInStartsAt, ')
          ..write('checkInEndsAt: $checkInEndsAt, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    churchId,
    campusId,
    name,
    zone,
    localDate,
    startsAt,
    endsAt,
    checkInStartsAt,
    checkInEndsAt,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorshipOccurrence &&
          other.id == this.id &&
          other.churchId == this.churchId &&
          other.campusId == this.campusId &&
          other.name == this.name &&
          other.zone == this.zone &&
          other.localDate == this.localDate &&
          other.startsAt == this.startsAt &&
          other.endsAt == this.endsAt &&
          other.checkInStartsAt == this.checkInStartsAt &&
          other.checkInEndsAt == this.checkInEndsAt &&
          other.status == this.status);
}

class WorshipOccurrencesCompanion extends UpdateCompanion<WorshipOccurrence> {
  final Value<String> id;
  final Value<String> churchId;
  final Value<String> campusId;
  final Value<String> name;
  final Value<String> zone;
  final Value<String> localDate;
  final Value<DateTime> startsAt;
  final Value<DateTime> endsAt;
  final Value<DateTime?> checkInStartsAt;
  final Value<DateTime?> checkInEndsAt;
  final Value<String> status;
  final Value<int> rowid;
  const WorshipOccurrencesCompanion({
    this.id = const Value.absent(),
    this.churchId = const Value.absent(),
    this.campusId = const Value.absent(),
    this.name = const Value.absent(),
    this.zone = const Value.absent(),
    this.localDate = const Value.absent(),
    this.startsAt = const Value.absent(),
    this.endsAt = const Value.absent(),
    this.checkInStartsAt = const Value.absent(),
    this.checkInEndsAt = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorshipOccurrencesCompanion.insert({
    required String id,
    required String churchId,
    required String campusId,
    required String name,
    required String zone,
    required String localDate,
    required DateTime startsAt,
    required DateTime endsAt,
    this.checkInStartsAt = const Value.absent(),
    this.checkInEndsAt = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       churchId = Value(churchId),
       campusId = Value(campusId),
       name = Value(name),
       zone = Value(zone),
       localDate = Value(localDate),
       startsAt = Value(startsAt),
       endsAt = Value(endsAt);
  static Insertable<WorshipOccurrence> custom({
    Expression<String>? id,
    Expression<String>? churchId,
    Expression<String>? campusId,
    Expression<String>? name,
    Expression<String>? zone,
    Expression<String>? localDate,
    Expression<DateTime>? startsAt,
    Expression<DateTime>? endsAt,
    Expression<DateTime>? checkInStartsAt,
    Expression<DateTime>? checkInEndsAt,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (churchId != null) 'church_id': churchId,
      if (campusId != null) 'campus_id': campusId,
      if (name != null) 'name': name,
      if (zone != null) 'zone': zone,
      if (localDate != null) 'local_date': localDate,
      if (startsAt != null) 'starts_at': startsAt,
      if (endsAt != null) 'ends_at': endsAt,
      if (checkInStartsAt != null) 'check_in_starts_at': checkInStartsAt,
      if (checkInEndsAt != null) 'check_in_ends_at': checkInEndsAt,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorshipOccurrencesCompanion copyWith({
    Value<String>? id,
    Value<String>? churchId,
    Value<String>? campusId,
    Value<String>? name,
    Value<String>? zone,
    Value<String>? localDate,
    Value<DateTime>? startsAt,
    Value<DateTime>? endsAt,
    Value<DateTime?>? checkInStartsAt,
    Value<DateTime?>? checkInEndsAt,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return WorshipOccurrencesCompanion(
      id: id ?? this.id,
      churchId: churchId ?? this.churchId,
      campusId: campusId ?? this.campusId,
      name: name ?? this.name,
      zone: zone ?? this.zone,
      localDate: localDate ?? this.localDate,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt ?? this.endsAt,
      checkInStartsAt: checkInStartsAt ?? this.checkInStartsAt,
      checkInEndsAt: checkInEndsAt ?? this.checkInEndsAt,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (churchId.present) {
      map['church_id'] = Variable<String>(churchId.value);
    }
    if (campusId.present) {
      map['campus_id'] = Variable<String>(campusId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (zone.present) {
      map['zone'] = Variable<String>(zone.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (startsAt.present) {
      map['starts_at'] = Variable<DateTime>(startsAt.value);
    }
    if (endsAt.present) {
      map['ends_at'] = Variable<DateTime>(endsAt.value);
    }
    if (checkInStartsAt.present) {
      map['check_in_starts_at'] = Variable<DateTime>(checkInStartsAt.value);
    }
    if (checkInEndsAt.present) {
      map['check_in_ends_at'] = Variable<DateTime>(checkInEndsAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorshipOccurrencesCompanion(')
          ..write('id: $id, ')
          ..write('churchId: $churchId, ')
          ..write('campusId: $campusId, ')
          ..write('name: $name, ')
          ..write('zone: $zone, ')
          ..write('localDate: $localDate, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('checkInStartsAt: $checkInStartsAt, ')
          ..write('checkInEndsAt: $checkInEndsAt, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttendanceRecordsTable extends AttendanceRecords
    with TableInfo<$AttendanceRecordsTable, AttendanceRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendanceRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurrenceIdMeta = const VerificationMeta(
    'occurrenceId',
  );
  @override
  late final GeneratedColumn<String> occurrenceId = GeneratedColumn<String>(
    'occurrence_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES worship_occurrences (id)',
    ),
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES people (id)',
    ),
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    occurrenceId,
    personId,
    method,
    recordedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendance_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttendanceRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('occurrence_id')) {
      context.handle(
        _occurrenceIdMeta,
        occurrenceId.isAcceptableOrUnknown(
          data['occurrence_id']!,
          _occurrenceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurrenceIdMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {occurrenceId, personId};
  @override
  AttendanceRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttendanceRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      occurrenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurrence_id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
    );
  }

  @override
  $AttendanceRecordsTable createAlias(String alias) {
    return $AttendanceRecordsTable(attachedDatabase, alias);
  }
}

class AttendanceRecord extends DataClass
    implements Insertable<AttendanceRecord> {
  final String id;
  final String occurrenceId;
  final String personId;
  final String method;
  final DateTime recordedAt;
  const AttendanceRecord({
    required this.id,
    required this.occurrenceId,
    required this.personId,
    required this.method,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['occurrence_id'] = Variable<String>(occurrenceId);
    map['person_id'] = Variable<String>(personId);
    map['method'] = Variable<String>(method);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    return map;
  }

  AttendanceRecordsCompanion toCompanion(bool nullToAbsent) {
    return AttendanceRecordsCompanion(
      id: Value(id),
      occurrenceId: Value(occurrenceId),
      personId: Value(personId),
      method: Value(method),
      recordedAt: Value(recordedAt),
    );
  }

  factory AttendanceRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttendanceRecord(
      id: serializer.fromJson<String>(json['id']),
      occurrenceId: serializer.fromJson<String>(json['occurrenceId']),
      personId: serializer.fromJson<String>(json['personId']),
      method: serializer.fromJson<String>(json['method']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'occurrenceId': serializer.toJson<String>(occurrenceId),
      'personId': serializer.toJson<String>(personId),
      'method': serializer.toJson<String>(method),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
    };
  }

  AttendanceRecord copyWith({
    String? id,
    String? occurrenceId,
    String? personId,
    String? method,
    DateTime? recordedAt,
  }) => AttendanceRecord(
    id: id ?? this.id,
    occurrenceId: occurrenceId ?? this.occurrenceId,
    personId: personId ?? this.personId,
    method: method ?? this.method,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  AttendanceRecord copyWithCompanion(AttendanceRecordsCompanion data) {
    return AttendanceRecord(
      id: data.id.present ? data.id.value : this.id,
      occurrenceId: data.occurrenceId.present
          ? data.occurrenceId.value
          : this.occurrenceId,
      personId: data.personId.present ? data.personId.value : this.personId,
      method: data.method.present ? data.method.value : this.method,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceRecord(')
          ..write('id: $id, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('personId: $personId, ')
          ..write('method: $method, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, occurrenceId, personId, method, recordedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttendanceRecord &&
          other.id == this.id &&
          other.occurrenceId == this.occurrenceId &&
          other.personId == this.personId &&
          other.method == this.method &&
          other.recordedAt == this.recordedAt);
}

class AttendanceRecordsCompanion extends UpdateCompanion<AttendanceRecord> {
  final Value<String> id;
  final Value<String> occurrenceId;
  final Value<String> personId;
  final Value<String> method;
  final Value<DateTime> recordedAt;
  final Value<int> rowid;
  const AttendanceRecordsCompanion({
    this.id = const Value.absent(),
    this.occurrenceId = const Value.absent(),
    this.personId = const Value.absent(),
    this.method = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttendanceRecordsCompanion.insert({
    required String id,
    required String occurrenceId,
    required String personId,
    required String method,
    required DateTime recordedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       occurrenceId = Value(occurrenceId),
       personId = Value(personId),
       method = Value(method),
       recordedAt = Value(recordedAt);
  static Insertable<AttendanceRecord> custom({
    Expression<String>? id,
    Expression<String>? occurrenceId,
    Expression<String>? personId,
    Expression<String>? method,
    Expression<DateTime>? recordedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (occurrenceId != null) 'occurrence_id': occurrenceId,
      if (personId != null) 'person_id': personId,
      if (method != null) 'method': method,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttendanceRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? occurrenceId,
    Value<String>? personId,
    Value<String>? method,
    Value<DateTime>? recordedAt,
    Value<int>? rowid,
  }) {
    return AttendanceRecordsCompanion(
      id: id ?? this.id,
      occurrenceId: occurrenceId ?? this.occurrenceId,
      personId: personId ?? this.personId,
      method: method ?? this.method,
      recordedAt: recordedAt ?? this.recordedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (occurrenceId.present) {
      map['occurrence_id'] = Variable<String>(occurrenceId.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceRecordsCompanion(')
          ..write('id: $id, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('personId: $personId, ')
          ..write('method: $method, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttendanceReversalsTable extends AttendanceReversals
    with TableInfo<$AttendanceReversalsTable, AttendanceReversal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendanceReversalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _occurrenceIdMeta = const VerificationMeta(
    'occurrenceId',
  );
  @override
  late final GeneratedColumn<String> occurrenceId = GeneratedColumn<String>(
    'occurrence_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES worship_occurrences (id)',
    ),
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES people (id)',
    ),
  );
  static const VerificationMeta _actorIdMeta = const VerificationMeta(
    'actorId',
  );
  @override
  late final GeneratedColumn<String> actorId = GeneratedColumn<String>(
    'actor_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES staff_accounts (id)',
    ),
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reversedAtMeta = const VerificationMeta(
    'reversedAt',
  );
  @override
  late final GeneratedColumn<DateTime> reversedAt = GeneratedColumn<DateTime>(
    'reversed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    occurrenceId,
    personId,
    actorId,
    reason,
    reversedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendance_reversals';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttendanceReversal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('occurrence_id')) {
      context.handle(
        _occurrenceIdMeta,
        occurrenceId.isAcceptableOrUnknown(
          data['occurrence_id']!,
          _occurrenceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurrenceIdMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('actor_id')) {
      context.handle(
        _actorIdMeta,
        actorId.isAcceptableOrUnknown(data['actor_id']!, _actorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_actorIdMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('reversed_at')) {
      context.handle(
        _reversedAtMeta,
        reversedAt.isAcceptableOrUnknown(data['reversed_at']!, _reversedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_reversedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {occurrenceId, personId};
  @override
  AttendanceReversal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttendanceReversal(
      occurrenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurrence_id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
      actorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_id'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      reversedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reversed_at'],
      )!,
    );
  }

  @override
  $AttendanceReversalsTable createAlias(String alias) {
    return $AttendanceReversalsTable(attachedDatabase, alias);
  }
}

class AttendanceReversal extends DataClass
    implements Insertable<AttendanceReversal> {
  final String occurrenceId;
  final String personId;
  final String actorId;
  final String reason;
  final DateTime reversedAt;
  const AttendanceReversal({
    required this.occurrenceId,
    required this.personId,
    required this.actorId,
    required this.reason,
    required this.reversedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['occurrence_id'] = Variable<String>(occurrenceId);
    map['person_id'] = Variable<String>(personId);
    map['actor_id'] = Variable<String>(actorId);
    map['reason'] = Variable<String>(reason);
    map['reversed_at'] = Variable<DateTime>(reversedAt);
    return map;
  }

  AttendanceReversalsCompanion toCompanion(bool nullToAbsent) {
    return AttendanceReversalsCompanion(
      occurrenceId: Value(occurrenceId),
      personId: Value(personId),
      actorId: Value(actorId),
      reason: Value(reason),
      reversedAt: Value(reversedAt),
    );
  }

  factory AttendanceReversal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttendanceReversal(
      occurrenceId: serializer.fromJson<String>(json['occurrenceId']),
      personId: serializer.fromJson<String>(json['personId']),
      actorId: serializer.fromJson<String>(json['actorId']),
      reason: serializer.fromJson<String>(json['reason']),
      reversedAt: serializer.fromJson<DateTime>(json['reversedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'occurrenceId': serializer.toJson<String>(occurrenceId),
      'personId': serializer.toJson<String>(personId),
      'actorId': serializer.toJson<String>(actorId),
      'reason': serializer.toJson<String>(reason),
      'reversedAt': serializer.toJson<DateTime>(reversedAt),
    };
  }

  AttendanceReversal copyWith({
    String? occurrenceId,
    String? personId,
    String? actorId,
    String? reason,
    DateTime? reversedAt,
  }) => AttendanceReversal(
    occurrenceId: occurrenceId ?? this.occurrenceId,
    personId: personId ?? this.personId,
    actorId: actorId ?? this.actorId,
    reason: reason ?? this.reason,
    reversedAt: reversedAt ?? this.reversedAt,
  );
  AttendanceReversal copyWithCompanion(AttendanceReversalsCompanion data) {
    return AttendanceReversal(
      occurrenceId: data.occurrenceId.present
          ? data.occurrenceId.value
          : this.occurrenceId,
      personId: data.personId.present ? data.personId.value : this.personId,
      actorId: data.actorId.present ? data.actorId.value : this.actorId,
      reason: data.reason.present ? data.reason.value : this.reason,
      reversedAt: data.reversedAt.present
          ? data.reversedAt.value
          : this.reversedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceReversal(')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('personId: $personId, ')
          ..write('actorId: $actorId, ')
          ..write('reason: $reason, ')
          ..write('reversedAt: $reversedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(occurrenceId, personId, actorId, reason, reversedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttendanceReversal &&
          other.occurrenceId == this.occurrenceId &&
          other.personId == this.personId &&
          other.actorId == this.actorId &&
          other.reason == this.reason &&
          other.reversedAt == this.reversedAt);
}

class AttendanceReversalsCompanion extends UpdateCompanion<AttendanceReversal> {
  final Value<String> occurrenceId;
  final Value<String> personId;
  final Value<String> actorId;
  final Value<String> reason;
  final Value<DateTime> reversedAt;
  final Value<int> rowid;
  const AttendanceReversalsCompanion({
    this.occurrenceId = const Value.absent(),
    this.personId = const Value.absent(),
    this.actorId = const Value.absent(),
    this.reason = const Value.absent(),
    this.reversedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttendanceReversalsCompanion.insert({
    required String occurrenceId,
    required String personId,
    required String actorId,
    required String reason,
    required DateTime reversedAt,
    this.rowid = const Value.absent(),
  }) : occurrenceId = Value(occurrenceId),
       personId = Value(personId),
       actorId = Value(actorId),
       reason = Value(reason),
       reversedAt = Value(reversedAt);
  static Insertable<AttendanceReversal> custom({
    Expression<String>? occurrenceId,
    Expression<String>? personId,
    Expression<String>? actorId,
    Expression<String>? reason,
    Expression<DateTime>? reversedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (occurrenceId != null) 'occurrence_id': occurrenceId,
      if (personId != null) 'person_id': personId,
      if (actorId != null) 'actor_id': actorId,
      if (reason != null) 'reason': reason,
      if (reversedAt != null) 'reversed_at': reversedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttendanceReversalsCompanion copyWith({
    Value<String>? occurrenceId,
    Value<String>? personId,
    Value<String>? actorId,
    Value<String>? reason,
    Value<DateTime>? reversedAt,
    Value<int>? rowid,
  }) {
    return AttendanceReversalsCompanion(
      occurrenceId: occurrenceId ?? this.occurrenceId,
      personId: personId ?? this.personId,
      actorId: actorId ?? this.actorId,
      reason: reason ?? this.reason,
      reversedAt: reversedAt ?? this.reversedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (occurrenceId.present) {
      map['occurrence_id'] = Variable<String>(occurrenceId.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (actorId.present) {
      map['actor_id'] = Variable<String>(actorId.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (reversedAt.present) {
      map['reversed_at'] = Variable<DateTime>(reversedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceReversalsCompanion(')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('personId: $personId, ')
          ..write('actorId: $actorId, ')
          ..write('reason: $reason, ')
          ..write('reversedAt: $reversedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KioskAssignmentsTable extends KioskAssignments
    with TableInfo<$KioskAssignmentsTable, KioskAssignment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KioskAssignmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL CHECK (slot = 1)',
  );
  static const VerificationMeta _occurrenceIdMeta = const VerificationMeta(
    'occurrenceId',
  );
  @override
  late final GeneratedColumn<String> occurrenceId = GeneratedColumn<String>(
    'occurrence_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES worship_occurrences (id)',
    ),
  );
  static const VerificationMeta _actorIdMeta = const VerificationMeta(
    'actorId',
  );
  @override
  late final GeneratedColumn<String> actorId = GeneratedColumn<String>(
    'actor_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES staff_accounts (id)',
    ),
  );
  static const VerificationMeta _actorRevisionMeta = const VerificationMeta(
    'actorRevision',
  );
  @override
  late final GeneratedColumn<int> actorRevision = GeneratedColumn<int>(
    'actor_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    slot,
    occurrenceId,
    actorId,
    actorRevision,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kiosk_assignments';
  @override
  VerificationContext validateIntegrity(
    Insertable<KioskAssignment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    }
    if (data.containsKey('occurrence_id')) {
      context.handle(
        _occurrenceIdMeta,
        occurrenceId.isAcceptableOrUnknown(
          data['occurrence_id']!,
          _occurrenceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurrenceIdMeta);
    }
    if (data.containsKey('actor_id')) {
      context.handle(
        _actorIdMeta,
        actorId.isAcceptableOrUnknown(data['actor_id']!, _actorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_actorIdMeta);
    }
    if (data.containsKey('actor_revision')) {
      context.handle(
        _actorRevisionMeta,
        actorRevision.isAcceptableOrUnknown(
          data['actor_revision']!,
          _actorRevisionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actorRevisionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {slot};
  @override
  KioskAssignment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KioskAssignment(
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
      occurrenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurrence_id'],
      )!,
      actorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_id'],
      )!,
      actorRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actor_revision'],
      )!,
    );
  }

  @override
  $KioskAssignmentsTable createAlias(String alias) {
    return $KioskAssignmentsTable(attachedDatabase, alias);
  }
}

class KioskAssignment extends DataClass implements Insertable<KioskAssignment> {
  final int slot;
  final String occurrenceId;
  final String actorId;
  final int actorRevision;
  const KioskAssignment({
    required this.slot,
    required this.occurrenceId,
    required this.actorId,
    required this.actorRevision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['slot'] = Variable<int>(slot);
    map['occurrence_id'] = Variable<String>(occurrenceId);
    map['actor_id'] = Variable<String>(actorId);
    map['actor_revision'] = Variable<int>(actorRevision);
    return map;
  }

  KioskAssignmentsCompanion toCompanion(bool nullToAbsent) {
    return KioskAssignmentsCompanion(
      slot: Value(slot),
      occurrenceId: Value(occurrenceId),
      actorId: Value(actorId),
      actorRevision: Value(actorRevision),
    );
  }

  factory KioskAssignment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KioskAssignment(
      slot: serializer.fromJson<int>(json['slot']),
      occurrenceId: serializer.fromJson<String>(json['occurrenceId']),
      actorId: serializer.fromJson<String>(json['actorId']),
      actorRevision: serializer.fromJson<int>(json['actorRevision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'slot': serializer.toJson<int>(slot),
      'occurrenceId': serializer.toJson<String>(occurrenceId),
      'actorId': serializer.toJson<String>(actorId),
      'actorRevision': serializer.toJson<int>(actorRevision),
    };
  }

  KioskAssignment copyWith({
    int? slot,
    String? occurrenceId,
    String? actorId,
    int? actorRevision,
  }) => KioskAssignment(
    slot: slot ?? this.slot,
    occurrenceId: occurrenceId ?? this.occurrenceId,
    actorId: actorId ?? this.actorId,
    actorRevision: actorRevision ?? this.actorRevision,
  );
  KioskAssignment copyWithCompanion(KioskAssignmentsCompanion data) {
    return KioskAssignment(
      slot: data.slot.present ? data.slot.value : this.slot,
      occurrenceId: data.occurrenceId.present
          ? data.occurrenceId.value
          : this.occurrenceId,
      actorId: data.actorId.present ? data.actorId.value : this.actorId,
      actorRevision: data.actorRevision.present
          ? data.actorRevision.value
          : this.actorRevision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KioskAssignment(')
          ..write('slot: $slot, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('actorId: $actorId, ')
          ..write('actorRevision: $actorRevision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(slot, occurrenceId, actorId, actorRevision);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KioskAssignment &&
          other.slot == this.slot &&
          other.occurrenceId == this.occurrenceId &&
          other.actorId == this.actorId &&
          other.actorRevision == this.actorRevision);
}

class KioskAssignmentsCompanion extends UpdateCompanion<KioskAssignment> {
  final Value<int> slot;
  final Value<String> occurrenceId;
  final Value<String> actorId;
  final Value<int> actorRevision;
  const KioskAssignmentsCompanion({
    this.slot = const Value.absent(),
    this.occurrenceId = const Value.absent(),
    this.actorId = const Value.absent(),
    this.actorRevision = const Value.absent(),
  });
  KioskAssignmentsCompanion.insert({
    this.slot = const Value.absent(),
    required String occurrenceId,
    required String actorId,
    required int actorRevision,
  }) : occurrenceId = Value(occurrenceId),
       actorId = Value(actorId),
       actorRevision = Value(actorRevision);
  static Insertable<KioskAssignment> custom({
    Expression<int>? slot,
    Expression<String>? occurrenceId,
    Expression<String>? actorId,
    Expression<int>? actorRevision,
  }) {
    return RawValuesInsertable({
      if (slot != null) 'slot': slot,
      if (occurrenceId != null) 'occurrence_id': occurrenceId,
      if (actorId != null) 'actor_id': actorId,
      if (actorRevision != null) 'actor_revision': actorRevision,
    });
  }

  KioskAssignmentsCompanion copyWith({
    Value<int>? slot,
    Value<String>? occurrenceId,
    Value<String>? actorId,
    Value<int>? actorRevision,
  }) {
    return KioskAssignmentsCompanion(
      slot: slot ?? this.slot,
      occurrenceId: occurrenceId ?? this.occurrenceId,
      actorId: actorId ?? this.actorId,
      actorRevision: actorRevision ?? this.actorRevision,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (occurrenceId.present) {
      map['occurrence_id'] = Variable<String>(occurrenceId.value);
    }
    if (actorId.present) {
      map['actor_id'] = Variable<String>(actorId.value);
    }
    if (actorRevision.present) {
      map['actor_revision'] = Variable<int>(actorRevision.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KioskAssignmentsCompanion(')
          ..write('slot: $slot, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('actorId: $actorId, ')
          ..write('actorRevision: $actorRevision')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $AuditEntriesTable auditEntries = $AuditEntriesTable(this);
  late final $OutboxEntriesTable outboxEntries = $OutboxEntriesTable(this);
  late final $LocalInstallationsTable localInstallations =
      $LocalInstallationsTable(this);
  late final $StaffAccountsTable staffAccounts = $StaffAccountsTable(this);
  late final $AccessAttemptsTable accessAttempts = $AccessAttemptsTable(this);
  late final $PeopleTable people = $PeopleTable(this);
  late final $FaceChoicesTable faceChoices = $FaceChoicesTable(this);
  late final $WorshipOccurrencesTable worshipOccurrences =
      $WorshipOccurrencesTable(this);
  late final $AttendanceRecordsTable attendanceRecords =
      $AttendanceRecordsTable(this);
  late final $AttendanceReversalsTable attendanceReversals =
      $AttendanceReversalsTable(this);
  late final $KioskAssignmentsTable kioskAssignments = $KioskAssignmentsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    auditEntries,
    outboxEntries,
    localInstallations,
    staffAccounts,
    accessAttempts,
    people,
    faceChoices,
    worshipOccurrences,
    attendanceRecords,
    attendanceReversals,
    kioskAssignments,
  ];
}

typedef $$AuditEntriesTableCreateCompanionBuilder =
    AuditEntriesCompanion Function({
      required String id,
      required String action,
      required DateTime recordedAt,
      Value<String?> churchId,
      Value<String?> actorId,
      Value<String?> subjectId,
      Value<int> rowid,
    });
typedef $$AuditEntriesTableUpdateCompanionBuilder =
    AuditEntriesCompanion Function({
      Value<String> id,
      Value<String> action,
      Value<DateTime> recordedAt,
      Value<String?> churchId,
      Value<String?> actorId,
      Value<String?> subjectId,
      Value<int> rowid,
    });

class $$AuditEntriesTableFilterComposer
    extends Composer<_$LocalDatabase, $AuditEntriesTable> {
  $$AuditEntriesTableFilterComposer({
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

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get churchId => $composableBuilder(
    column: $table.churchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actorId => $composableBuilder(
    column: $table.actorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AuditEntriesTableOrderingComposer
    extends Composer<_$LocalDatabase, $AuditEntriesTable> {
  $$AuditEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get churchId => $composableBuilder(
    column: $table.churchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actorId => $composableBuilder(
    column: $table.actorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AuditEntriesTableAnnotationComposer
    extends Composer<_$LocalDatabase, $AuditEntriesTable> {
  $$AuditEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get churchId =>
      $composableBuilder(column: $table.churchId, builder: (column) => column);

  GeneratedColumn<String> get actorId =>
      $composableBuilder(column: $table.actorId, builder: (column) => column);

  GeneratedColumn<String> get subjectId =>
      $composableBuilder(column: $table.subjectId, builder: (column) => column);
}

class $$AuditEntriesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $AuditEntriesTable,
          AuditEntry,
          $$AuditEntriesTableFilterComposer,
          $$AuditEntriesTableOrderingComposer,
          $$AuditEntriesTableAnnotationComposer,
          $$AuditEntriesTableCreateCompanionBuilder,
          $$AuditEntriesTableUpdateCompanionBuilder,
          (
            AuditEntry,
            BaseReferences<_$LocalDatabase, $AuditEntriesTable, AuditEntry>,
          ),
          AuditEntry,
          PrefetchHooks Function()
        > {
  $$AuditEntriesTableTableManager(_$LocalDatabase db, $AuditEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuditEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuditEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuditEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<String?> churchId = const Value.absent(),
                Value<String?> actorId = const Value.absent(),
                Value<String?> subjectId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AuditEntriesCompanion(
                id: id,
                action: action,
                recordedAt: recordedAt,
                churchId: churchId,
                actorId: actorId,
                subjectId: subjectId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String action,
                required DateTime recordedAt,
                Value<String?> churchId = const Value.absent(),
                Value<String?> actorId = const Value.absent(),
                Value<String?> subjectId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AuditEntriesCompanion.insert(
                id: id,
                action: action,
                recordedAt: recordedAt,
                churchId: churchId,
                actorId: actorId,
                subjectId: subjectId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AuditEntriesTable, AuditEntry>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $AuditEntriesTable,
                    AuditEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AuditEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $AuditEntriesTable,
      AuditEntry,
      $$AuditEntriesTableFilterComposer,
      $$AuditEntriesTableOrderingComposer,
      $$AuditEntriesTableAnnotationComposer,
      $$AuditEntriesTableCreateCompanionBuilder,
      $$AuditEntriesTableUpdateCompanionBuilder,
      (
        AuditEntry,
        BaseReferences<_$LocalDatabase, $AuditEntriesTable, AuditEntry>,
      ),
      AuditEntry,
      PrefetchHooks Function()
    >;
typedef $$OutboxEntriesTableCreateCompanionBuilder =
    OutboxEntriesCompanion Function({
      required String churchId,
      required String operationId,
      required String operationKind,
      required String payload,
      required DateTime queuedAt,
      Value<int> rowid,
    });
typedef $$OutboxEntriesTableUpdateCompanionBuilder =
    OutboxEntriesCompanion Function({
      Value<String> churchId,
      Value<String> operationId,
      Value<String> operationKind,
      Value<String> payload,
      Value<DateTime> queuedAt,
      Value<int> rowid,
    });

class $$OutboxEntriesTableFilterComposer
    extends Composer<_$LocalDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get churchId => $composableBuilder(
    column: $table.churchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationKind => $composableBuilder(
    column: $table.operationKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxEntriesTableOrderingComposer
    extends Composer<_$LocalDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get churchId => $composableBuilder(
    column: $table.churchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationKind => $composableBuilder(
    column: $table.operationKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxEntriesTableAnnotationComposer
    extends Composer<_$LocalDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get churchId =>
      $composableBuilder(column: $table.churchId, builder: (column) => column);

  GeneratedColumn<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operationKind => $composableBuilder(
    column: $table.operationKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get queuedAt =>
      $composableBuilder(column: $table.queuedAt, builder: (column) => column);
}

class $$OutboxEntriesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $OutboxEntriesTable,
          OutboxEntry,
          $$OutboxEntriesTableFilterComposer,
          $$OutboxEntriesTableOrderingComposer,
          $$OutboxEntriesTableAnnotationComposer,
          $$OutboxEntriesTableCreateCompanionBuilder,
          $$OutboxEntriesTableUpdateCompanionBuilder,
          (
            OutboxEntry,
            BaseReferences<_$LocalDatabase, $OutboxEntriesTable, OutboxEntry>,
          ),
          OutboxEntry,
          PrefetchHooks Function()
        > {
  $$OutboxEntriesTableTableManager(
    _$LocalDatabase db,
    $OutboxEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> churchId = const Value.absent(),
                Value<String> operationId = const Value.absent(),
                Value<String> operationKind = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> queuedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxEntriesCompanion(
                churchId: churchId,
                operationId: operationId,
                operationKind: operationKind,
                payload: payload,
                queuedAt: queuedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String churchId,
                required String operationId,
                required String operationKind,
                required String payload,
                required DateTime queuedAt,
                Value<int> rowid = const Value.absent(),
              }) => OutboxEntriesCompanion.insert(
                churchId: churchId,
                operationId: operationId,
                operationKind: operationKind,
                payload: payload,
                queuedAt: queuedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxEntriesTable, OutboxEntry>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $OutboxEntriesTable,
                    OutboxEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $OutboxEntriesTable,
      OutboxEntry,
      $$OutboxEntriesTableFilterComposer,
      $$OutboxEntriesTableOrderingComposer,
      $$OutboxEntriesTableAnnotationComposer,
      $$OutboxEntriesTableCreateCompanionBuilder,
      $$OutboxEntriesTableUpdateCompanionBuilder,
      (
        OutboxEntry,
        BaseReferences<_$LocalDatabase, $OutboxEntriesTable, OutboxEntry>,
      ),
      OutboxEntry,
      PrefetchHooks Function()
    >;
typedef $$LocalInstallationsTableCreateCompanionBuilder =
    LocalInstallationsCompanion Function({
      Value<int> slot,
      required String churchId,
      required String churchName,
      required String campusId,
      required String campusName,
      required String deviceId,
      required String timeZone,
      required String recoveryDigest,
    });
typedef $$LocalInstallationsTableUpdateCompanionBuilder =
    LocalInstallationsCompanion Function({
      Value<int> slot,
      Value<String> churchId,
      Value<String> churchName,
      Value<String> campusId,
      Value<String> campusName,
      Value<String> deviceId,
      Value<String> timeZone,
      Value<String> recoveryDigest,
    });

class $$LocalInstallationsTableFilterComposer
    extends Composer<_$LocalDatabase, $LocalInstallationsTable> {
  $$LocalInstallationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get churchId => $composableBuilder(
    column: $table.churchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get churchName => $composableBuilder(
    column: $table.churchName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get campusId => $composableBuilder(
    column: $table.campusId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get campusName => $composableBuilder(
    column: $table.campusName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recoveryDigest => $composableBuilder(
    column: $table.recoveryDigest,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalInstallationsTableOrderingComposer
    extends Composer<_$LocalDatabase, $LocalInstallationsTable> {
  $$LocalInstallationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get churchId => $composableBuilder(
    column: $table.churchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get churchName => $composableBuilder(
    column: $table.churchName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get campusId => $composableBuilder(
    column: $table.campusId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get campusName => $composableBuilder(
    column: $table.campusName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recoveryDigest => $composableBuilder(
    column: $table.recoveryDigest,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalInstallationsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $LocalInstallationsTable> {
  $$LocalInstallationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<String> get churchId =>
      $composableBuilder(column: $table.churchId, builder: (column) => column);

  GeneratedColumn<String> get churchName => $composableBuilder(
    column: $table.churchName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get campusId =>
      $composableBuilder(column: $table.campusId, builder: (column) => column);

  GeneratedColumn<String> get campusName => $composableBuilder(
    column: $table.campusName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get timeZone =>
      $composableBuilder(column: $table.timeZone, builder: (column) => column);

  GeneratedColumn<String> get recoveryDigest => $composableBuilder(
    column: $table.recoveryDigest,
    builder: (column) => column,
  );
}

class $$LocalInstallationsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $LocalInstallationsTable,
          LocalInstallation,
          $$LocalInstallationsTableFilterComposer,
          $$LocalInstallationsTableOrderingComposer,
          $$LocalInstallationsTableAnnotationComposer,
          $$LocalInstallationsTableCreateCompanionBuilder,
          $$LocalInstallationsTableUpdateCompanionBuilder,
          (
            LocalInstallation,
            BaseReferences<
              _$LocalDatabase,
              $LocalInstallationsTable,
              LocalInstallation
            >,
          ),
          LocalInstallation,
          PrefetchHooks Function()
        > {
  $$LocalInstallationsTableTableManager(
    _$LocalDatabase db,
    $LocalInstallationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalInstallationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalInstallationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalInstallationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> slot = const Value.absent(),
                Value<String> churchId = const Value.absent(),
                Value<String> churchName = const Value.absent(),
                Value<String> campusId = const Value.absent(),
                Value<String> campusName = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String> timeZone = const Value.absent(),
                Value<String> recoveryDigest = const Value.absent(),
              }) => LocalInstallationsCompanion(
                slot: slot,
                churchId: churchId,
                churchName: churchName,
                campusId: campusId,
                campusName: campusName,
                deviceId: deviceId,
                timeZone: timeZone,
                recoveryDigest: recoveryDigest,
              ),
          createCompanionCallback:
              ({
                Value<int> slot = const Value.absent(),
                required String churchId,
                required String churchName,
                required String campusId,
                required String campusName,
                required String deviceId,
                required String timeZone,
                required String recoveryDigest,
              }) => LocalInstallationsCompanion.insert(
                slot: slot,
                churchId: churchId,
                churchName: churchName,
                campusId: campusId,
                campusName: campusName,
                deviceId: deviceId,
                timeZone: timeZone,
                recoveryDigest: recoveryDigest,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalInstallationsTable, LocalInstallation>(
                    table,
                  ),
                  BaseReferences<
                    _$LocalDatabase,
                    $LocalInstallationsTable,
                    LocalInstallation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalInstallationsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $LocalInstallationsTable,
      LocalInstallation,
      $$LocalInstallationsTableFilterComposer,
      $$LocalInstallationsTableOrderingComposer,
      $$LocalInstallationsTableAnnotationComposer,
      $$LocalInstallationsTableCreateCompanionBuilder,
      $$LocalInstallationsTableUpdateCompanionBuilder,
      (
        LocalInstallation,
        BaseReferences<
          _$LocalDatabase,
          $LocalInstallationsTable,
          LocalInstallation
        >,
      ),
      LocalInstallation,
      PrefetchHooks Function()
    >;
typedef $$StaffAccountsTableCreateCompanionBuilder =
    StaffAccountsCompanion Function({
      required String id,
      required String churchId,
      required String username,
      required String role,
      required String verifier,
      Value<int> revision,
      Value<bool> active,
      Value<int> rowid,
    });
typedef $$StaffAccountsTableUpdateCompanionBuilder =
    StaffAccountsCompanion Function({
      Value<String> id,
      Value<String> churchId,
      Value<String> username,
      Value<String> role,
      Value<String> verifier,
      Value<int> revision,
      Value<bool> active,
      Value<int> rowid,
    });

final class $$StaffAccountsTableReferences
    extends BaseReferences<_$LocalDatabase, $StaffAccountsTable, StaffAccount> {
  $$StaffAccountsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$FaceChoicesTable, List<FaceChoice>>
  _faceChoicesRefsTable(_$LocalDatabase db) => MultiTypedResultKey.fromTable(
    db.faceChoices,
    aliasName: 'staff_accounts__id__face_choices__actor_id',
  );

  $$FaceChoicesTableProcessedTableManager get faceChoicesRefs {
    final manager = $$FaceChoicesTableTableManager(
      $_db,
      $_db.faceChoices,
    ).filter((f) => f.actorId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_faceChoicesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $AttendanceReversalsTable,
    List<AttendanceReversal>
  >
  _attendanceReversalsRefsTable(_$LocalDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.attendanceReversals,
        aliasName: 'staff_accounts__id__attendance_reversals__actor_id',
      );

  $$AttendanceReversalsTableProcessedTableManager get attendanceReversalsRefs {
    final manager = $$AttendanceReversalsTableTableManager(
      $_db,
      $_db.attendanceReversals,
    ).filter((f) => f.actorId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _attendanceReversalsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$KioskAssignmentsTable, List<KioskAssignment>>
  _kioskAssignmentsRefsTable(_$LocalDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.kioskAssignments,
        aliasName: 'staff_accounts__id__kiosk_assignments__actor_id',
      );

  $$KioskAssignmentsTableProcessedTableManager get kioskAssignmentsRefs {
    final manager = $$KioskAssignmentsTableTableManager(
      $_db,
      $_db.kioskAssignments,
    ).filter((f) => f.actorId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _kioskAssignmentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$StaffAccountsTableFilterComposer
    extends Composer<_$LocalDatabase, $StaffAccountsTable> {
  $$StaffAccountsTableFilterComposer({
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

  ColumnFilters<String> get churchId => $composableBuilder(
    column: $table.churchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verifier => $composableBuilder(
    column: $table.verifier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> faceChoicesRefs(
    Expression<bool> Function($$FaceChoicesTableFilterComposer f) f,
  ) {
    final $$FaceChoicesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.faceChoices,
      getReferencedColumn: (t) => t.actorId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FaceChoicesTableFilterComposer(
            $db: $db,
            $table: $db.faceChoices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attendanceReversalsRefs(
    Expression<bool> Function($$AttendanceReversalsTableFilterComposer f) f,
  ) {
    final $$AttendanceReversalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attendanceReversals,
      getReferencedColumn: (t) => t.actorId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttendanceReversalsTableFilterComposer(
            $db: $db,
            $table: $db.attendanceReversals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> kioskAssignmentsRefs(
    Expression<bool> Function($$KioskAssignmentsTableFilterComposer f) f,
  ) {
    final $$KioskAssignmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kioskAssignments,
      getReferencedColumn: (t) => t.actorId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KioskAssignmentsTableFilterComposer(
            $db: $db,
            $table: $db.kioskAssignments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StaffAccountsTableOrderingComposer
    extends Composer<_$LocalDatabase, $StaffAccountsTable> {
  $$StaffAccountsTableOrderingComposer({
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

  ColumnOrderings<String> get churchId => $composableBuilder(
    column: $table.churchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verifier => $composableBuilder(
    column: $table.verifier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StaffAccountsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $StaffAccountsTable> {
  $$StaffAccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get churchId =>
      $composableBuilder(column: $table.churchId, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get verifier =>
      $composableBuilder(column: $table.verifier, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  Expression<T> faceChoicesRefs<T extends Object>(
    Expression<T> Function($$FaceChoicesTableAnnotationComposer a) f,
  ) {
    final $$FaceChoicesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.faceChoices,
      getReferencedColumn: (t) => t.actorId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FaceChoicesTableAnnotationComposer(
            $db: $db,
            $table: $db.faceChoices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attendanceReversalsRefs<T extends Object>(
    Expression<T> Function($$AttendanceReversalsTableAnnotationComposer a) f,
  ) {
    final $$AttendanceReversalsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.attendanceReversals,
          getReferencedColumn: (t) => t.actorId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AttendanceReversalsTableAnnotationComposer(
                $db: $db,
                $table: $db.attendanceReversals,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> kioskAssignmentsRefs<T extends Object>(
    Expression<T> Function($$KioskAssignmentsTableAnnotationComposer a) f,
  ) {
    final $$KioskAssignmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kioskAssignments,
      getReferencedColumn: (t) => t.actorId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KioskAssignmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.kioskAssignments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StaffAccountsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $StaffAccountsTable,
          StaffAccount,
          $$StaffAccountsTableFilterComposer,
          $$StaffAccountsTableOrderingComposer,
          $$StaffAccountsTableAnnotationComposer,
          $$StaffAccountsTableCreateCompanionBuilder,
          $$StaffAccountsTableUpdateCompanionBuilder,
          (StaffAccount, $$StaffAccountsTableReferences),
          StaffAccount,
          PrefetchHooks Function({
            bool faceChoicesRefs,
            bool attendanceReversalsRefs,
            bool kioskAssignmentsRefs,
          })
        > {
  $$StaffAccountsTableTableManager(
    _$LocalDatabase db,
    $StaffAccountsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StaffAccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StaffAccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StaffAccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> churchId = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> verifier = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StaffAccountsCompanion(
                id: id,
                churchId: churchId,
                username: username,
                role: role,
                verifier: verifier,
                revision: revision,
                active: active,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String churchId,
                required String username,
                required String role,
                required String verifier,
                Value<int> revision = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StaffAccountsCompanion.insert(
                id: id,
                churchId: churchId,
                username: username,
                role: role,
                verifier: verifier,
                revision: revision,
                active: active,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StaffAccountsTable, StaffAccount>(table),
                  $$StaffAccountsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                faceChoicesRefs = false,
                attendanceReversalsRefs = false,
                kioskAssignmentsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (faceChoicesRefs) db.faceChoices,
                    if (attendanceReversalsRefs) db.attendanceReversals,
                    if (kioskAssignmentsRefs) db.kioskAssignments,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (faceChoicesRefs)
                        await $_getPrefetchedDataByColumns<
                          StaffAccount,
                          $StaffAccountsTable,
                          FaceChoice,
                          $FaceChoicesTable
                        >(
                          currentTable: table,
                          referencedTable: $$StaffAccountsTableReferences
                              ._faceChoicesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StaffAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).faceChoicesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'actor_id',
                          typedResults: items,
                        ),
                      if (attendanceReversalsRefs)
                        await $_getPrefetchedDataByColumns<
                          StaffAccount,
                          $StaffAccountsTable,
                          AttendanceReversal,
                          $AttendanceReversalsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StaffAccountsTableReferences
                              ._attendanceReversalsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StaffAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).attendanceReversalsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'actor_id',
                          typedResults: items,
                        ),
                      if (kioskAssignmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          StaffAccount,
                          $StaffAccountsTable,
                          KioskAssignment,
                          $KioskAssignmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StaffAccountsTableReferences
                              ._kioskAssignmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StaffAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).kioskAssignmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'actor_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$StaffAccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $StaffAccountsTable,
      StaffAccount,
      $$StaffAccountsTableFilterComposer,
      $$StaffAccountsTableOrderingComposer,
      $$StaffAccountsTableAnnotationComposer,
      $$StaffAccountsTableCreateCompanionBuilder,
      $$StaffAccountsTableUpdateCompanionBuilder,
      (StaffAccount, $$StaffAccountsTableReferences),
      StaffAccount,
      PrefetchHooks Function({
        bool faceChoicesRefs,
        bool attendanceReversalsRefs,
        bool kioskAssignmentsRefs,
      })
    >;
typedef $$AccessAttemptsTableCreateCompanionBuilder =
    AccessAttemptsCompanion Function({
      required String scope,
      required int failures,
      required int blockedUntil,
      Value<int> rowid,
    });
typedef $$AccessAttemptsTableUpdateCompanionBuilder =
    AccessAttemptsCompanion Function({
      Value<String> scope,
      Value<int> failures,
      Value<int> blockedUntil,
      Value<int> rowid,
    });

class $$AccessAttemptsTableFilterComposer
    extends Composer<_$LocalDatabase, $AccessAttemptsTable> {
  $$AccessAttemptsTableFilterComposer({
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

  ColumnFilters<int> get failures => $composableBuilder(
    column: $table.failures,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get blockedUntil => $composableBuilder(
    column: $table.blockedUntil,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AccessAttemptsTableOrderingComposer
    extends Composer<_$LocalDatabase, $AccessAttemptsTable> {
  $$AccessAttemptsTableOrderingComposer({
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

  ColumnOrderings<int> get failures => $composableBuilder(
    column: $table.failures,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get blockedUntil => $composableBuilder(
    column: $table.blockedUntil,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccessAttemptsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $AccessAttemptsTable> {
  $$AccessAttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get scope =>
      $composableBuilder(column: $table.scope, builder: (column) => column);

  GeneratedColumn<int> get failures =>
      $composableBuilder(column: $table.failures, builder: (column) => column);

  GeneratedColumn<int> get blockedUntil => $composableBuilder(
    column: $table.blockedUntil,
    builder: (column) => column,
  );
}

class $$AccessAttemptsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $AccessAttemptsTable,
          AccessAttempt,
          $$AccessAttemptsTableFilterComposer,
          $$AccessAttemptsTableOrderingComposer,
          $$AccessAttemptsTableAnnotationComposer,
          $$AccessAttemptsTableCreateCompanionBuilder,
          $$AccessAttemptsTableUpdateCompanionBuilder,
          (
            AccessAttempt,
            BaseReferences<
              _$LocalDatabase,
              $AccessAttemptsTable,
              AccessAttempt
            >,
          ),
          AccessAttempt,
          PrefetchHooks Function()
        > {
  $$AccessAttemptsTableTableManager(
    _$LocalDatabase db,
    $AccessAttemptsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccessAttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccessAttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccessAttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> scope = const Value.absent(),
                Value<int> failures = const Value.absent(),
                Value<int> blockedUntil = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccessAttemptsCompanion(
                scope: scope,
                failures: failures,
                blockedUntil: blockedUntil,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String scope,
                required int failures,
                required int blockedUntil,
                Value<int> rowid = const Value.absent(),
              }) => AccessAttemptsCompanion.insert(
                scope: scope,
                failures: failures,
                blockedUntil: blockedUntil,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccessAttemptsTable, AccessAttempt>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $AccessAttemptsTable,
                    AccessAttempt
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AccessAttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $AccessAttemptsTable,
      AccessAttempt,
      $$AccessAttemptsTableFilterComposer,
      $$AccessAttemptsTableOrderingComposer,
      $$AccessAttemptsTableAnnotationComposer,
      $$AccessAttemptsTableCreateCompanionBuilder,
      $$AccessAttemptsTableUpdateCompanionBuilder,
      (
        AccessAttempt,
        BaseReferences<_$LocalDatabase, $AccessAttemptsTable, AccessAttempt>,
      ),
      AccessAttempt,
      PrefetchHooks Function()
    >;
typedef $$PeopleTableCreateCompanionBuilder = PeopleCompanion Function({
  required String id,
  required String churchId,
  required String campusId,
  required String code,
  required String name,
  required String nameKey,
  required String kind,
  Value<bool> active,
  Value<String?> contact,
  required String registrationNotice,
  required DateTime registeredAt,
  Value<int> revision,
  Value<String?> qrDigest,
  Value<int> rowid,
});
typedef $$PeopleTableUpdateCompanionBuilder = PeopleCompanion Function({
  Value<String> id,
  Value<String> churchId,
  Value<String> campusId,
  Value<String> code,
  Value<String> name,
  Value<String> nameKey,
  Value<String> kind,
  Value<bool> active,
  Value<String?> contact,
  Value<String> registrationNotice,
  Value<DateTime> registeredAt,
  Value<int> revision,
  Value<String?> qrDigest,
  Value<int> rowid,
});

final class $$PeopleTableReferences
    extends BaseReferences<_$LocalDatabase, $PeopleTable, PeopleData> {
  $$PeopleTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$FaceChoicesTable, List<FaceChoice>>
  _faceChoicesRefsTable(_$LocalDatabase db) => MultiTypedResultKey.fromTable(
    db.faceChoices,
    aliasName: 'people__id__face_choices__person_id',
  );

  $$FaceChoicesTableProcessedTableManager get faceChoicesRefs {
    final manager = $$FaceChoicesTableTableManager(
      $_db,
      $_db.faceChoices,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_faceChoicesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AttendanceRecordsTable, List<AttendanceRecord>>
  _attendanceRecordsRefsTable(_$LocalDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.attendanceRecords,
        aliasName: 'people__id__attendance_records__person_id',
      );

  $$AttendanceRecordsTableProcessedTableManager get attendanceRecordsRefs {
    final manager = $$AttendanceRecordsTableTableManager(
      $_db,
      $_db.attendanceRecords,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _attendanceRecordsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $AttendanceReversalsTable,
    List<AttendanceReversal>
  >
  _attendanceReversalsRefsTable(_$LocalDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.attendanceReversals,
        aliasName: 'people__id__attendance_reversals__person_id',
      );

  $$AttendanceReversalsTableProcessedTableManager get attendanceReversalsRefs {
    final manager = $$AttendanceReversalsTableTableManager(
      $_db,
      $_db.attendanceReversals,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _attendanceReversalsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PeopleTableFilterComposer
    extends Composer<_$LocalDatabase, $PeopleTable> {
  $$PeopleTableFilterComposer({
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

  ColumnFilters<String> get churchId => $composableBuilder(
    column: $table.churchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get campusId => $composableBuilder(
    column: $table.campusId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameKey => $composableBuilder(
    column: $table.nameKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contact => $composableBuilder(
    column: $table.contact,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get registrationNotice => $composableBuilder(
    column: $table.registrationNotice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get registeredAt => $composableBuilder(
    column: $table.registeredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get qrDigest => $composableBuilder(
    column: $table.qrDigest,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> faceChoicesRefs(
    Expression<bool> Function($$FaceChoicesTableFilterComposer f) f,
  ) {
    final $$FaceChoicesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.faceChoices,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FaceChoicesTableFilterComposer(
            $db: $db,
            $table: $db.faceChoices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attendanceRecordsRefs(
    Expression<bool> Function($$AttendanceRecordsTableFilterComposer f) f,
  ) {
    final $$AttendanceRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attendanceRecords,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttendanceRecordsTableFilterComposer(
            $db: $db,
            $table: $db.attendanceRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attendanceReversalsRefs(
    Expression<bool> Function($$AttendanceReversalsTableFilterComposer f) f,
  ) {
    final $$AttendanceReversalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attendanceReversals,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttendanceReversalsTableFilterComposer(
            $db: $db,
            $table: $db.attendanceReversals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PeopleTableOrderingComposer
    extends Composer<_$LocalDatabase, $PeopleTable> {
  $$PeopleTableOrderingComposer({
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

  ColumnOrderings<String> get churchId => $composableBuilder(
    column: $table.churchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get campusId => $composableBuilder(
    column: $table.campusId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameKey => $composableBuilder(
    column: $table.nameKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contact => $composableBuilder(
    column: $table.contact,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get registrationNotice => $composableBuilder(
    column: $table.registrationNotice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get registeredAt => $composableBuilder(
    column: $table.registeredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get qrDigest => $composableBuilder(
    column: $table.qrDigest,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PeopleTableAnnotationComposer
    extends Composer<_$LocalDatabase, $PeopleTable> {
  $$PeopleTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get churchId =>
      $composableBuilder(column: $table.churchId, builder: (column) => column);

  GeneratedColumn<String> get campusId =>
      $composableBuilder(column: $table.campusId, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get nameKey =>
      $composableBuilder(column: $table.nameKey, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<String> get contact =>
      $composableBuilder(column: $table.contact, builder: (column) => column);

  GeneratedColumn<String> get registrationNotice => $composableBuilder(
    column: $table.registrationNotice,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get registeredAt => $composableBuilder(
    column: $table.registeredAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get qrDigest =>
      $composableBuilder(column: $table.qrDigest, builder: (column) => column);

  Expression<T> faceChoicesRefs<T extends Object>(
    Expression<T> Function($$FaceChoicesTableAnnotationComposer a) f,
  ) {
    final $$FaceChoicesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.faceChoices,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FaceChoicesTableAnnotationComposer(
            $db: $db,
            $table: $db.faceChoices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attendanceRecordsRefs<T extends Object>(
    Expression<T> Function($$AttendanceRecordsTableAnnotationComposer a) f,
  ) {
    final $$AttendanceRecordsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.attendanceRecords,
          getReferencedColumn: (t) => t.personId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AttendanceRecordsTableAnnotationComposer(
                $db: $db,
                $table: $db.attendanceRecords,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> attendanceReversalsRefs<T extends Object>(
    Expression<T> Function($$AttendanceReversalsTableAnnotationComposer a) f,
  ) {
    final $$AttendanceReversalsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.attendanceReversals,
          getReferencedColumn: (t) => t.personId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AttendanceReversalsTableAnnotationComposer(
                $db: $db,
                $table: $db.attendanceReversals,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PeopleTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $PeopleTable,
          PeopleData,
          $$PeopleTableFilterComposer,
          $$PeopleTableOrderingComposer,
          $$PeopleTableAnnotationComposer,
          $$PeopleTableCreateCompanionBuilder,
          $$PeopleTableUpdateCompanionBuilder,
          (PeopleData, $$PeopleTableReferences),
          PeopleData,
          PrefetchHooks Function({
            bool faceChoicesRefs,
            bool attendanceRecordsRefs,
            bool attendanceReversalsRefs,
          })
        > {
  $$PeopleTableTableManager(_$LocalDatabase db, $PeopleTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PeopleTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PeopleTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PeopleTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> churchId = const Value.absent(),
                Value<String> campusId = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> nameKey = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<String?> contact = const Value.absent(),
                Value<String> registrationNotice = const Value.absent(),
                Value<DateTime> registeredAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String?> qrDigest = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PeopleCompanion(
                id: id,
                churchId: churchId,
                campusId: campusId,
                code: code,
                name: name,
                nameKey: nameKey,
                kind: kind,
                active: active,
                contact: contact,
                registrationNotice: registrationNotice,
                registeredAt: registeredAt,
                revision: revision,
                qrDigest: qrDigest,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String churchId,
                required String campusId,
                required String code,
                required String name,
                required String nameKey,
                required String kind,
                Value<bool> active = const Value.absent(),
                Value<String?> contact = const Value.absent(),
                required String registrationNotice,
                required DateTime registeredAt,
                Value<int> revision = const Value.absent(),
                Value<String?> qrDigest = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PeopleCompanion.insert(
                id: id,
                churchId: churchId,
                campusId: campusId,
                code: code,
                name: name,
                nameKey: nameKey,
                kind: kind,
                active: active,
                contact: contact,
                registrationNotice: registrationNotice,
                registeredAt: registeredAt,
                revision: revision,
                qrDigest: qrDigest,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PeopleTable, PeopleData>(table),
                  $$PeopleTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                faceChoicesRefs = false,
                attendanceRecordsRefs = false,
                attendanceReversalsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (faceChoicesRefs) db.faceChoices,
                    if (attendanceRecordsRefs) db.attendanceRecords,
                    if (attendanceReversalsRefs) db.attendanceReversals,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (faceChoicesRefs)
                        await $_getPrefetchedDataByColumns<
                          PeopleData,
                          $PeopleTable,
                          FaceChoice,
                          $FaceChoicesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PeopleTableReferences
                              ._faceChoicesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PeopleTableReferences(
                                db,
                                table,
                                p0,
                              ).faceChoicesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'person_id',
                          typedResults: items,
                        ),
                      if (attendanceRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          PeopleData,
                          $PeopleTable,
                          AttendanceRecord,
                          $AttendanceRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PeopleTableReferences
                              ._attendanceRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PeopleTableReferences(
                                db,
                                table,
                                p0,
                              ).attendanceRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'person_id',
                          typedResults: items,
                        ),
                      if (attendanceReversalsRefs)
                        await $_getPrefetchedDataByColumns<
                          PeopleData,
                          $PeopleTable,
                          AttendanceReversal,
                          $AttendanceReversalsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PeopleTableReferences
                              ._attendanceReversalsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PeopleTableReferences(
                                db,
                                table,
                                p0,
                              ).attendanceReversalsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'person_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PeopleTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $PeopleTable,
      PeopleData,
      $$PeopleTableFilterComposer,
      $$PeopleTableOrderingComposer,
      $$PeopleTableAnnotationComposer,
      $$PeopleTableCreateCompanionBuilder,
      $$PeopleTableUpdateCompanionBuilder,
      (PeopleData, $$PeopleTableReferences),
      PeopleData,
      PrefetchHooks Function({
        bool faceChoicesRefs,
        bool attendanceRecordsRefs,
        bool attendanceReversalsRefs,
      })
    >;
typedef $$FaceChoicesTableCreateCompanionBuilder =
    FaceChoicesCompanion Function({
      required String id,
      required String personId,
      required String actorId,
      required String policyVersion,
      required String decision,
      required DateTime recordedAt,
      Value<int> rowid,
    });
typedef $$FaceChoicesTableUpdateCompanionBuilder =
    FaceChoicesCompanion Function({
      Value<String> id,
      Value<String> personId,
      Value<String> actorId,
      Value<String> policyVersion,
      Value<String> decision,
      Value<DateTime> recordedAt,
      Value<int> rowid,
    });

final class $$FaceChoicesTableReferences
    extends BaseReferences<_$LocalDatabase, $FaceChoicesTable, FaceChoice> {
  $$FaceChoicesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PeopleTable _personIdTable(_$LocalDatabase db) =>
      db.people.createAlias('face_choices__person_id__people__id');

  $$PeopleTableProcessedTableManager get personId {
    final $_column = $_itemColumn<String>('person_id')!;

    final manager = $$PeopleTableTableManager(
      $_db,
      $_db.people,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StaffAccountsTable _actorIdTable(_$LocalDatabase db) => db
      .staffAccounts
      .createAlias('face_choices__actor_id__staff_accounts__id');

  $$StaffAccountsTableProcessedTableManager get actorId {
    final $_column = $_itemColumn<String>('actor_id')!;

    final manager = $$StaffAccountsTableTableManager(
      $_db,
      $_db.staffAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_actorIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FaceChoicesTableFilterComposer
    extends Composer<_$LocalDatabase, $FaceChoicesTable> {
  $$FaceChoicesTableFilterComposer({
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

  ColumnFilters<String> get policyVersion => $composableBuilder(
    column: $table.policyVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get decision => $composableBuilder(
    column: $table.decision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PeopleTableFilterComposer get personId {
    final $$PeopleTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableFilterComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StaffAccountsTableFilterComposer get actorId {
    final $$StaffAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.actorId,
      referencedTable: $db.staffAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StaffAccountsTableFilterComposer(
            $db: $db,
            $table: $db.staffAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FaceChoicesTableOrderingComposer
    extends Composer<_$LocalDatabase, $FaceChoicesTable> {
  $$FaceChoicesTableOrderingComposer({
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

  ColumnOrderings<String> get policyVersion => $composableBuilder(
    column: $table.policyVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get decision => $composableBuilder(
    column: $table.decision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PeopleTableOrderingComposer get personId {
    final $$PeopleTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableOrderingComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StaffAccountsTableOrderingComposer get actorId {
    final $$StaffAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.actorId,
      referencedTable: $db.staffAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StaffAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.staffAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FaceChoicesTableAnnotationComposer
    extends Composer<_$LocalDatabase, $FaceChoicesTable> {
  $$FaceChoicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get policyVersion => $composableBuilder(
    column: $table.policyVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get decision =>
      $composableBuilder(column: $table.decision, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  $$PeopleTableAnnotationComposer get personId {
    final $$PeopleTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableAnnotationComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StaffAccountsTableAnnotationComposer get actorId {
    final $$StaffAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.actorId,
      referencedTable: $db.staffAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StaffAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.staffAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FaceChoicesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $FaceChoicesTable,
          FaceChoice,
          $$FaceChoicesTableFilterComposer,
          $$FaceChoicesTableOrderingComposer,
          $$FaceChoicesTableAnnotationComposer,
          $$FaceChoicesTableCreateCompanionBuilder,
          $$FaceChoicesTableUpdateCompanionBuilder,
          (FaceChoice, $$FaceChoicesTableReferences),
          FaceChoice,
          PrefetchHooks Function({bool personId, bool actorId})
        > {
  $$FaceChoicesTableTableManager(_$LocalDatabase db, $FaceChoicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FaceChoicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FaceChoicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FaceChoicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> personId = const Value.absent(),
                Value<String> actorId = const Value.absent(),
                Value<String> policyVersion = const Value.absent(),
                Value<String> decision = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FaceChoicesCompanion(
                id: id,
                personId: personId,
                actorId: actorId,
                policyVersion: policyVersion,
                decision: decision,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String personId,
                required String actorId,
                required String policyVersion,
                required String decision,
                required DateTime recordedAt,
                Value<int> rowid = const Value.absent(),
              }) => FaceChoicesCompanion.insert(
                id: id,
                personId: personId,
                actorId: actorId,
                policyVersion: policyVersion,
                decision: decision,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FaceChoicesTable, FaceChoice>(table),
                  $$FaceChoicesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({personId = false, actorId = false}) {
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
                    if (personId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.personId,
                        referencedTable: $$FaceChoicesTableReferences
                            ._personIdTable(db),
                        referencedColumn: $$FaceChoicesTableReferences
                            ._personIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (actorId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.actorId,
                        referencedTable: $$FaceChoicesTableReferences
                            ._actorIdTable(db),
                        referencedColumn: $$FaceChoicesTableReferences
                            ._actorIdTable(db)
                            .id,
                      ) as T;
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

typedef $$FaceChoicesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $FaceChoicesTable,
      FaceChoice,
      $$FaceChoicesTableFilterComposer,
      $$FaceChoicesTableOrderingComposer,
      $$FaceChoicesTableAnnotationComposer,
      $$FaceChoicesTableCreateCompanionBuilder,
      $$FaceChoicesTableUpdateCompanionBuilder,
      (FaceChoice, $$FaceChoicesTableReferences),
      FaceChoice,
      PrefetchHooks Function({bool personId, bool actorId})
    >;
typedef $$WorshipOccurrencesTableCreateCompanionBuilder =
    WorshipOccurrencesCompanion Function({
      required String id,
      required String churchId,
      required String campusId,
      required String name,
      required String zone,
      required String localDate,
      required DateTime startsAt,
      required DateTime endsAt,
      Value<DateTime?> checkInStartsAt,
      Value<DateTime?> checkInEndsAt,
      Value<String> status,
      Value<int> rowid,
    });
typedef $$WorshipOccurrencesTableUpdateCompanionBuilder =
    WorshipOccurrencesCompanion Function({
      Value<String> id,
      Value<String> churchId,
      Value<String> campusId,
      Value<String> name,
      Value<String> zone,
      Value<String> localDate,
      Value<DateTime> startsAt,
      Value<DateTime> endsAt,
      Value<DateTime?> checkInStartsAt,
      Value<DateTime?> checkInEndsAt,
      Value<String> status,
      Value<int> rowid,
    });

final class $$WorshipOccurrencesTableReferences
    extends
        BaseReferences<
          _$LocalDatabase,
          $WorshipOccurrencesTable,
          WorshipOccurrence
        > {
  $$WorshipOccurrencesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$AttendanceRecordsTable, List<AttendanceRecord>>
  _attendanceRecordsRefsTable(_$LocalDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.attendanceRecords,
        aliasName: 'worship_occurrences__id__attendance_records__occurrence_id',
      );

  $$AttendanceRecordsTableProcessedTableManager get attendanceRecordsRefs {
    final manager = $$AttendanceRecordsTableTableManager(
      $_db,
      $_db.attendanceRecords,
    ).filter((f) => f.occurrenceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _attendanceRecordsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $AttendanceReversalsTable,
    List<AttendanceReversal>
  >
  _attendanceReversalsRefsTable(_$LocalDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.attendanceReversals,
        aliasName:
            'worship_occurrences__id__attendance_reversals__occurrence_id',
      );

  $$AttendanceReversalsTableProcessedTableManager get attendanceReversalsRefs {
    final manager = $$AttendanceReversalsTableTableManager(
      $_db,
      $_db.attendanceReversals,
    ).filter((f) => f.occurrenceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _attendanceReversalsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$KioskAssignmentsTable, List<KioskAssignment>>
  _kioskAssignmentsRefsTable(_$LocalDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.kioskAssignments,
        aliasName: 'worship_occurrences__id__kiosk_assignments__occurrence_id',
      );

  $$KioskAssignmentsTableProcessedTableManager get kioskAssignmentsRefs {
    final manager = $$KioskAssignmentsTableTableManager(
      $_db,
      $_db.kioskAssignments,
    ).filter((f) => f.occurrenceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _kioskAssignmentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorshipOccurrencesTableFilterComposer
    extends Composer<_$LocalDatabase, $WorshipOccurrencesTable> {
  $$WorshipOccurrencesTableFilterComposer({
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

  ColumnFilters<String> get churchId => $composableBuilder(
    column: $table.churchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get campusId => $composableBuilder(
    column: $table.campusId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zone => $composableBuilder(
    column: $table.zone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkInStartsAt => $composableBuilder(
    column: $table.checkInStartsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkInEndsAt => $composableBuilder(
    column: $table.checkInEndsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> attendanceRecordsRefs(
    Expression<bool> Function($$AttendanceRecordsTableFilterComposer f) f,
  ) {
    final $$AttendanceRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attendanceRecords,
      getReferencedColumn: (t) => t.occurrenceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttendanceRecordsTableFilterComposer(
            $db: $db,
            $table: $db.attendanceRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attendanceReversalsRefs(
    Expression<bool> Function($$AttendanceReversalsTableFilterComposer f) f,
  ) {
    final $$AttendanceReversalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attendanceReversals,
      getReferencedColumn: (t) => t.occurrenceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttendanceReversalsTableFilterComposer(
            $db: $db,
            $table: $db.attendanceReversals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> kioskAssignmentsRefs(
    Expression<bool> Function($$KioskAssignmentsTableFilterComposer f) f,
  ) {
    final $$KioskAssignmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kioskAssignments,
      getReferencedColumn: (t) => t.occurrenceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KioskAssignmentsTableFilterComposer(
            $db: $db,
            $table: $db.kioskAssignments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorshipOccurrencesTableOrderingComposer
    extends Composer<_$LocalDatabase, $WorshipOccurrencesTable> {
  $$WorshipOccurrencesTableOrderingComposer({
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

  ColumnOrderings<String> get churchId => $composableBuilder(
    column: $table.churchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get campusId => $composableBuilder(
    column: $table.campusId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zone => $composableBuilder(
    column: $table.zone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkInStartsAt => $composableBuilder(
    column: $table.checkInStartsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkInEndsAt => $composableBuilder(
    column: $table.checkInEndsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorshipOccurrencesTableAnnotationComposer
    extends Composer<_$LocalDatabase, $WorshipOccurrencesTable> {
  $$WorshipOccurrencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get churchId =>
      $composableBuilder(column: $table.churchId, builder: (column) => column);

  GeneratedColumn<String> get campusId =>
      $composableBuilder(column: $table.campusId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get zone =>
      $composableBuilder(column: $table.zone, builder: (column) => column);

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<DateTime> get startsAt =>
      $composableBuilder(column: $table.startsAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endsAt =>
      $composableBuilder(column: $table.endsAt, builder: (column) => column);

  GeneratedColumn<DateTime> get checkInStartsAt => $composableBuilder(
    column: $table.checkInStartsAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get checkInEndsAt => $composableBuilder(
    column: $table.checkInEndsAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  Expression<T> attendanceRecordsRefs<T extends Object>(
    Expression<T> Function($$AttendanceRecordsTableAnnotationComposer a) f,
  ) {
    final $$AttendanceRecordsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.attendanceRecords,
          getReferencedColumn: (t) => t.occurrenceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AttendanceRecordsTableAnnotationComposer(
                $db: $db,
                $table: $db.attendanceRecords,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> attendanceReversalsRefs<T extends Object>(
    Expression<T> Function($$AttendanceReversalsTableAnnotationComposer a) f,
  ) {
    final $$AttendanceReversalsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.attendanceReversals,
          getReferencedColumn: (t) => t.occurrenceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AttendanceReversalsTableAnnotationComposer(
                $db: $db,
                $table: $db.attendanceReversals,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> kioskAssignmentsRefs<T extends Object>(
    Expression<T> Function($$KioskAssignmentsTableAnnotationComposer a) f,
  ) {
    final $$KioskAssignmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kioskAssignments,
      getReferencedColumn: (t) => t.occurrenceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KioskAssignmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.kioskAssignments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorshipOccurrencesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $WorshipOccurrencesTable,
          WorshipOccurrence,
          $$WorshipOccurrencesTableFilterComposer,
          $$WorshipOccurrencesTableOrderingComposer,
          $$WorshipOccurrencesTableAnnotationComposer,
          $$WorshipOccurrencesTableCreateCompanionBuilder,
          $$WorshipOccurrencesTableUpdateCompanionBuilder,
          (WorshipOccurrence, $$WorshipOccurrencesTableReferences),
          WorshipOccurrence,
          PrefetchHooks Function({
            bool attendanceRecordsRefs,
            bool attendanceReversalsRefs,
            bool kioskAssignmentsRefs,
          })
        > {
  $$WorshipOccurrencesTableTableManager(
    _$LocalDatabase db,
    $WorshipOccurrencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorshipOccurrencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorshipOccurrencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorshipOccurrencesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> churchId = const Value.absent(),
                Value<String> campusId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> zone = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<DateTime> startsAt = const Value.absent(),
                Value<DateTime> endsAt = const Value.absent(),
                Value<DateTime?> checkInStartsAt = const Value.absent(),
                Value<DateTime?> checkInEndsAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorshipOccurrencesCompanion(
                id: id,
                churchId: churchId,
                campusId: campusId,
                name: name,
                zone: zone,
                localDate: localDate,
                startsAt: startsAt,
                endsAt: endsAt,
                checkInStartsAt: checkInStartsAt,
                checkInEndsAt: checkInEndsAt,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String churchId,
                required String campusId,
                required String name,
                required String zone,
                required String localDate,
                required DateTime startsAt,
                required DateTime endsAt,
                Value<DateTime?> checkInStartsAt = const Value.absent(),
                Value<DateTime?> checkInEndsAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorshipOccurrencesCompanion.insert(
                id: id,
                churchId: churchId,
                campusId: campusId,
                name: name,
                zone: zone,
                localDate: localDate,
                startsAt: startsAt,
                endsAt: endsAt,
                checkInStartsAt: checkInStartsAt,
                checkInEndsAt: checkInEndsAt,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorshipOccurrencesTable, WorshipOccurrence>(
                    table,
                  ),
                  $$WorshipOccurrencesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                attendanceRecordsRefs = false,
                attendanceReversalsRefs = false,
                kioskAssignmentsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (attendanceRecordsRefs) db.attendanceRecords,
                    if (attendanceReversalsRefs) db.attendanceReversals,
                    if (kioskAssignmentsRefs) db.kioskAssignments,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (attendanceRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          WorshipOccurrence,
                          $WorshipOccurrencesTable,
                          AttendanceRecord,
                          $AttendanceRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorshipOccurrencesTableReferences
                              ._attendanceRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorshipOccurrencesTableReferences(
                                db,
                                table,
                                p0,
                              ).attendanceRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'occurrence_id',
                          typedResults: items,
                        ),
                      if (attendanceReversalsRefs)
                        await $_getPrefetchedDataByColumns<
                          WorshipOccurrence,
                          $WorshipOccurrencesTable,
                          AttendanceReversal,
                          $AttendanceReversalsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorshipOccurrencesTableReferences
                              ._attendanceReversalsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorshipOccurrencesTableReferences(
                                db,
                                table,
                                p0,
                              ).attendanceReversalsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'occurrence_id',
                          typedResults: items,
                        ),
                      if (kioskAssignmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          WorshipOccurrence,
                          $WorshipOccurrencesTable,
                          KioskAssignment,
                          $KioskAssignmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorshipOccurrencesTableReferences
                              ._kioskAssignmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorshipOccurrencesTableReferences(
                                db,
                                table,
                                p0,
                              ).kioskAssignmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'occurrence_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WorshipOccurrencesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $WorshipOccurrencesTable,
      WorshipOccurrence,
      $$WorshipOccurrencesTableFilterComposer,
      $$WorshipOccurrencesTableOrderingComposer,
      $$WorshipOccurrencesTableAnnotationComposer,
      $$WorshipOccurrencesTableCreateCompanionBuilder,
      $$WorshipOccurrencesTableUpdateCompanionBuilder,
      (WorshipOccurrence, $$WorshipOccurrencesTableReferences),
      WorshipOccurrence,
      PrefetchHooks Function({
        bool attendanceRecordsRefs,
        bool attendanceReversalsRefs,
        bool kioskAssignmentsRefs,
      })
    >;
typedef $$AttendanceRecordsTableCreateCompanionBuilder =
    AttendanceRecordsCompanion Function({
      required String id,
      required String occurrenceId,
      required String personId,
      required String method,
      required DateTime recordedAt,
      Value<int> rowid,
    });
typedef $$AttendanceRecordsTableUpdateCompanionBuilder =
    AttendanceRecordsCompanion Function({
      Value<String> id,
      Value<String> occurrenceId,
      Value<String> personId,
      Value<String> method,
      Value<DateTime> recordedAt,
      Value<int> rowid,
    });

final class $$AttendanceRecordsTableReferences
    extends
        BaseReferences<
          _$LocalDatabase,
          $AttendanceRecordsTable,
          AttendanceRecord
        > {
  $$AttendanceRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorshipOccurrencesTable _occurrenceIdTable(_$LocalDatabase db) =>
      db.worshipOccurrences.createAlias(
        'attendance_records__occurrence_id__worship_occurrences__id',
      );

  $$WorshipOccurrencesTableProcessedTableManager get occurrenceId {
    final $_column = $_itemColumn<String>('occurrence_id')!;

    final manager = $$WorshipOccurrencesTableTableManager(
      $_db,
      $_db.worshipOccurrences,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_occurrenceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PeopleTable _personIdTable(_$LocalDatabase db) =>
      db.people.createAlias('attendance_records__person_id__people__id');

  $$PeopleTableProcessedTableManager get personId {
    final $_column = $_itemColumn<String>('person_id')!;

    final manager = $$PeopleTableTableManager(
      $_db,
      $_db.people,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AttendanceRecordsTableFilterComposer
    extends Composer<_$LocalDatabase, $AttendanceRecordsTable> {
  $$AttendanceRecordsTableFilterComposer({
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

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WorshipOccurrencesTableFilterComposer get occurrenceId {
    final $$WorshipOccurrencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occurrenceId,
      referencedTable: $db.worshipOccurrences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorshipOccurrencesTableFilterComposer(
            $db: $db,
            $table: $db.worshipOccurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PeopleTableFilterComposer get personId {
    final $$PeopleTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableFilterComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttendanceRecordsTableOrderingComposer
    extends Composer<_$LocalDatabase, $AttendanceRecordsTable> {
  $$AttendanceRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorshipOccurrencesTableOrderingComposer get occurrenceId {
    final $$WorshipOccurrencesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occurrenceId,
      referencedTable: $db.worshipOccurrences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorshipOccurrencesTableOrderingComposer(
            $db: $db,
            $table: $db.worshipOccurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PeopleTableOrderingComposer get personId {
    final $$PeopleTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableOrderingComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttendanceRecordsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $AttendanceRecordsTable> {
  $$AttendanceRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  $$WorshipOccurrencesTableAnnotationComposer get occurrenceId {
    final $$WorshipOccurrencesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.occurrenceId,
          referencedTable: $db.worshipOccurrences,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorshipOccurrencesTableAnnotationComposer(
                $db: $db,
                $table: $db.worshipOccurrences,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$PeopleTableAnnotationComposer get personId {
    final $$PeopleTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableAnnotationComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttendanceRecordsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $AttendanceRecordsTable,
          AttendanceRecord,
          $$AttendanceRecordsTableFilterComposer,
          $$AttendanceRecordsTableOrderingComposer,
          $$AttendanceRecordsTableAnnotationComposer,
          $$AttendanceRecordsTableCreateCompanionBuilder,
          $$AttendanceRecordsTableUpdateCompanionBuilder,
          (AttendanceRecord, $$AttendanceRecordsTableReferences),
          AttendanceRecord,
          PrefetchHooks Function({bool occurrenceId, bool personId})
        > {
  $$AttendanceRecordsTableTableManager(
    _$LocalDatabase db,
    $AttendanceRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttendanceRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttendanceRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttendanceRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> occurrenceId = const Value.absent(),
                Value<String> personId = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttendanceRecordsCompanion(
                id: id,
                occurrenceId: occurrenceId,
                personId: personId,
                method: method,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String occurrenceId,
                required String personId,
                required String method,
                required DateTime recordedAt,
                Value<int> rowid = const Value.absent(),
              }) => AttendanceRecordsCompanion.insert(
                id: id,
                occurrenceId: occurrenceId,
                personId: personId,
                method: method,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttendanceRecordsTable, AttendanceRecord>(table),
                  $$AttendanceRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({occurrenceId = false, personId = false}) {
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
                    if (occurrenceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.occurrenceId,
                        referencedTable: $$AttendanceRecordsTableReferences
                            ._occurrenceIdTable(db),
                        referencedColumn: $$AttendanceRecordsTableReferences
                            ._occurrenceIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (personId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.personId,
                        referencedTable: $$AttendanceRecordsTableReferences
                            ._personIdTable(db),
                        referencedColumn: $$AttendanceRecordsTableReferences
                            ._personIdTable(db)
                            .id,
                      ) as T;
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

typedef $$AttendanceRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $AttendanceRecordsTable,
      AttendanceRecord,
      $$AttendanceRecordsTableFilterComposer,
      $$AttendanceRecordsTableOrderingComposer,
      $$AttendanceRecordsTableAnnotationComposer,
      $$AttendanceRecordsTableCreateCompanionBuilder,
      $$AttendanceRecordsTableUpdateCompanionBuilder,
      (AttendanceRecord, $$AttendanceRecordsTableReferences),
      AttendanceRecord,
      PrefetchHooks Function({bool occurrenceId, bool personId})
    >;
typedef $$AttendanceReversalsTableCreateCompanionBuilder =
    AttendanceReversalsCompanion Function({
      required String occurrenceId,
      required String personId,
      required String actorId,
      required String reason,
      required DateTime reversedAt,
      Value<int> rowid,
    });
typedef $$AttendanceReversalsTableUpdateCompanionBuilder =
    AttendanceReversalsCompanion Function({
      Value<String> occurrenceId,
      Value<String> personId,
      Value<String> actorId,
      Value<String> reason,
      Value<DateTime> reversedAt,
      Value<int> rowid,
    });

final class $$AttendanceReversalsTableReferences
    extends
        BaseReferences<
          _$LocalDatabase,
          $AttendanceReversalsTable,
          AttendanceReversal
        > {
  $$AttendanceReversalsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorshipOccurrencesTable _occurrenceIdTable(_$LocalDatabase db) =>
      db.worshipOccurrences.createAlias(
        'attendance_reversals__occurrence_id__worship_occurrences__id',
      );

  $$WorshipOccurrencesTableProcessedTableManager get occurrenceId {
    final $_column = $_itemColumn<String>('occurrence_id')!;

    final manager = $$WorshipOccurrencesTableTableManager(
      $_db,
      $_db.worshipOccurrences,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_occurrenceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PeopleTable _personIdTable(_$LocalDatabase db) =>
      db.people.createAlias('attendance_reversals__person_id__people__id');

  $$PeopleTableProcessedTableManager get personId {
    final $_column = $_itemColumn<String>('person_id')!;

    final manager = $$PeopleTableTableManager(
      $_db,
      $_db.people,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StaffAccountsTable _actorIdTable(_$LocalDatabase db) => db
      .staffAccounts
      .createAlias('attendance_reversals__actor_id__staff_accounts__id');

  $$StaffAccountsTableProcessedTableManager get actorId {
    final $_column = $_itemColumn<String>('actor_id')!;

    final manager = $$StaffAccountsTableTableManager(
      $_db,
      $_db.staffAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_actorIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AttendanceReversalsTableFilterComposer
    extends Composer<_$LocalDatabase, $AttendanceReversalsTable> {
  $$AttendanceReversalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reversedAt => $composableBuilder(
    column: $table.reversedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WorshipOccurrencesTableFilterComposer get occurrenceId {
    final $$WorshipOccurrencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occurrenceId,
      referencedTable: $db.worshipOccurrences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorshipOccurrencesTableFilterComposer(
            $db: $db,
            $table: $db.worshipOccurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PeopleTableFilterComposer get personId {
    final $$PeopleTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableFilterComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StaffAccountsTableFilterComposer get actorId {
    final $$StaffAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.actorId,
      referencedTable: $db.staffAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StaffAccountsTableFilterComposer(
            $db: $db,
            $table: $db.staffAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttendanceReversalsTableOrderingComposer
    extends Composer<_$LocalDatabase, $AttendanceReversalsTable> {
  $$AttendanceReversalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reversedAt => $composableBuilder(
    column: $table.reversedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorshipOccurrencesTableOrderingComposer get occurrenceId {
    final $$WorshipOccurrencesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occurrenceId,
      referencedTable: $db.worshipOccurrences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorshipOccurrencesTableOrderingComposer(
            $db: $db,
            $table: $db.worshipOccurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PeopleTableOrderingComposer get personId {
    final $$PeopleTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableOrderingComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StaffAccountsTableOrderingComposer get actorId {
    final $$StaffAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.actorId,
      referencedTable: $db.staffAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StaffAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.staffAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttendanceReversalsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $AttendanceReversalsTable> {
  $$AttendanceReversalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<DateTime> get reversedAt => $composableBuilder(
    column: $table.reversedAt,
    builder: (column) => column,
  );

  $$WorshipOccurrencesTableAnnotationComposer get occurrenceId {
    final $$WorshipOccurrencesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.occurrenceId,
          referencedTable: $db.worshipOccurrences,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorshipOccurrencesTableAnnotationComposer(
                $db: $db,
                $table: $db.worshipOccurrences,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$PeopleTableAnnotationComposer get personId {
    final $$PeopleTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableAnnotationComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StaffAccountsTableAnnotationComposer get actorId {
    final $$StaffAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.actorId,
      referencedTable: $db.staffAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StaffAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.staffAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttendanceReversalsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $AttendanceReversalsTable,
          AttendanceReversal,
          $$AttendanceReversalsTableFilterComposer,
          $$AttendanceReversalsTableOrderingComposer,
          $$AttendanceReversalsTableAnnotationComposer,
          $$AttendanceReversalsTableCreateCompanionBuilder,
          $$AttendanceReversalsTableUpdateCompanionBuilder,
          (AttendanceReversal, $$AttendanceReversalsTableReferences),
          AttendanceReversal,
          PrefetchHooks Function({
            bool occurrenceId,
            bool personId,
            bool actorId,
          })
        > {
  $$AttendanceReversalsTableTableManager(
    _$LocalDatabase db,
    $AttendanceReversalsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttendanceReversalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttendanceReversalsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AttendanceReversalsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> occurrenceId = const Value.absent(),
                Value<String> personId = const Value.absent(),
                Value<String> actorId = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<DateTime> reversedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttendanceReversalsCompanion(
                occurrenceId: occurrenceId,
                personId: personId,
                actorId: actorId,
                reason: reason,
                reversedAt: reversedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String occurrenceId,
                required String personId,
                required String actorId,
                required String reason,
                required DateTime reversedAt,
                Value<int> rowid = const Value.absent(),
              }) => AttendanceReversalsCompanion.insert(
                occurrenceId: occurrenceId,
                personId: personId,
                actorId: actorId,
                reason: reason,
                reversedAt: reversedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttendanceReversalsTable, AttendanceReversal>(
                    table,
                  ),
                  $$AttendanceReversalsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({occurrenceId = false, personId = false, actorId = false}) {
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
                        if (occurrenceId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.occurrenceId,
                            referencedTable:
                                $$AttendanceReversalsTableReferences
                                    ._occurrenceIdTable(db),
                            referencedColumn:
                                $$AttendanceReversalsTableReferences
                                    ._occurrenceIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (personId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.personId,
                            referencedTable:
                                $$AttendanceReversalsTableReferences
                                    ._personIdTable(db),
                            referencedColumn:
                                $$AttendanceReversalsTableReferences
                                    ._personIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (actorId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.actorId,
                            referencedTable:
                                $$AttendanceReversalsTableReferences
                                    ._actorIdTable(db),
                            referencedColumn:
                                $$AttendanceReversalsTableReferences
                                    ._actorIdTable(db)
                                    .id,
                          ) as T;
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

typedef $$AttendanceReversalsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $AttendanceReversalsTable,
      AttendanceReversal,
      $$AttendanceReversalsTableFilterComposer,
      $$AttendanceReversalsTableOrderingComposer,
      $$AttendanceReversalsTableAnnotationComposer,
      $$AttendanceReversalsTableCreateCompanionBuilder,
      $$AttendanceReversalsTableUpdateCompanionBuilder,
      (AttendanceReversal, $$AttendanceReversalsTableReferences),
      AttendanceReversal,
      PrefetchHooks Function({bool occurrenceId, bool personId, bool actorId})
    >;
typedef $$KioskAssignmentsTableCreateCompanionBuilder =
    KioskAssignmentsCompanion Function({
      Value<int> slot,
      required String occurrenceId,
      required String actorId,
      required int actorRevision,
    });
typedef $$KioskAssignmentsTableUpdateCompanionBuilder =
    KioskAssignmentsCompanion Function({
      Value<int> slot,
      Value<String> occurrenceId,
      Value<String> actorId,
      Value<int> actorRevision,
    });

final class $$KioskAssignmentsTableReferences
    extends
        BaseReferences<
          _$LocalDatabase,
          $KioskAssignmentsTable,
          KioskAssignment
        > {
  $$KioskAssignmentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorshipOccurrencesTable _occurrenceIdTable(_$LocalDatabase db) => db
      .worshipOccurrences
      .createAlias('kiosk_assignments__occurrence_id__worship_occurrences__id');

  $$WorshipOccurrencesTableProcessedTableManager get occurrenceId {
    final $_column = $_itemColumn<String>('occurrence_id')!;

    final manager = $$WorshipOccurrencesTableTableManager(
      $_db,
      $_db.worshipOccurrences,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_occurrenceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StaffAccountsTable _actorIdTable(_$LocalDatabase db) => db
      .staffAccounts
      .createAlias('kiosk_assignments__actor_id__staff_accounts__id');

  $$StaffAccountsTableProcessedTableManager get actorId {
    final $_column = $_itemColumn<String>('actor_id')!;

    final manager = $$StaffAccountsTableTableManager(
      $_db,
      $_db.staffAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_actorIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$KioskAssignmentsTableFilterComposer
    extends Composer<_$LocalDatabase, $KioskAssignmentsTable> {
  $$KioskAssignmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actorRevision => $composableBuilder(
    column: $table.actorRevision,
    builder: (column) => ColumnFilters(column),
  );

  $$WorshipOccurrencesTableFilterComposer get occurrenceId {
    final $$WorshipOccurrencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occurrenceId,
      referencedTable: $db.worshipOccurrences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorshipOccurrencesTableFilterComposer(
            $db: $db,
            $table: $db.worshipOccurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StaffAccountsTableFilterComposer get actorId {
    final $$StaffAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.actorId,
      referencedTable: $db.staffAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StaffAccountsTableFilterComposer(
            $db: $db,
            $table: $db.staffAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KioskAssignmentsTableOrderingComposer
    extends Composer<_$LocalDatabase, $KioskAssignmentsTable> {
  $$KioskAssignmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actorRevision => $composableBuilder(
    column: $table.actorRevision,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorshipOccurrencesTableOrderingComposer get occurrenceId {
    final $$WorshipOccurrencesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occurrenceId,
      referencedTable: $db.worshipOccurrences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorshipOccurrencesTableOrderingComposer(
            $db: $db,
            $table: $db.worshipOccurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StaffAccountsTableOrderingComposer get actorId {
    final $$StaffAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.actorId,
      referencedTable: $db.staffAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StaffAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.staffAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KioskAssignmentsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $KioskAssignmentsTable> {
  $$KioskAssignmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<int> get actorRevision => $composableBuilder(
    column: $table.actorRevision,
    builder: (column) => column,
  );

  $$WorshipOccurrencesTableAnnotationComposer get occurrenceId {
    final $$WorshipOccurrencesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.occurrenceId,
          referencedTable: $db.worshipOccurrences,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorshipOccurrencesTableAnnotationComposer(
                $db: $db,
                $table: $db.worshipOccurrences,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$StaffAccountsTableAnnotationComposer get actorId {
    final $$StaffAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.actorId,
      referencedTable: $db.staffAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StaffAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.staffAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KioskAssignmentsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $KioskAssignmentsTable,
          KioskAssignment,
          $$KioskAssignmentsTableFilterComposer,
          $$KioskAssignmentsTableOrderingComposer,
          $$KioskAssignmentsTableAnnotationComposer,
          $$KioskAssignmentsTableCreateCompanionBuilder,
          $$KioskAssignmentsTableUpdateCompanionBuilder,
          (KioskAssignment, $$KioskAssignmentsTableReferences),
          KioskAssignment,
          PrefetchHooks Function({bool occurrenceId, bool actorId})
        > {
  $$KioskAssignmentsTableTableManager(
    _$LocalDatabase db,
    $KioskAssignmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KioskAssignmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KioskAssignmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KioskAssignmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> slot = const Value.absent(),
                Value<String> occurrenceId = const Value.absent(),
                Value<String> actorId = const Value.absent(),
                Value<int> actorRevision = const Value.absent(),
              }) => KioskAssignmentsCompanion(
                slot: slot,
                occurrenceId: occurrenceId,
                actorId: actorId,
                actorRevision: actorRevision,
              ),
          createCompanionCallback:
              ({
                Value<int> slot = const Value.absent(),
                required String occurrenceId,
                required String actorId,
                required int actorRevision,
              }) => KioskAssignmentsCompanion.insert(
                slot: slot,
                occurrenceId: occurrenceId,
                actorId: actorId,
                actorRevision: actorRevision,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KioskAssignmentsTable, KioskAssignment>(table),
                  $$KioskAssignmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({occurrenceId = false, actorId = false}) {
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
                    if (occurrenceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.occurrenceId,
                        referencedTable: $$KioskAssignmentsTableReferences
                            ._occurrenceIdTable(db),
                        referencedColumn: $$KioskAssignmentsTableReferences
                            ._occurrenceIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (actorId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.actorId,
                        referencedTable: $$KioskAssignmentsTableReferences
                            ._actorIdTable(db),
                        referencedColumn: $$KioskAssignmentsTableReferences
                            ._actorIdTable(db)
                            .id,
                      ) as T;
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

typedef $$KioskAssignmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $KioskAssignmentsTable,
      KioskAssignment,
      $$KioskAssignmentsTableFilterComposer,
      $$KioskAssignmentsTableOrderingComposer,
      $$KioskAssignmentsTableAnnotationComposer,
      $$KioskAssignmentsTableCreateCompanionBuilder,
      $$KioskAssignmentsTableUpdateCompanionBuilder,
      (KioskAssignment, $$KioskAssignmentsTableReferences),
      KioskAssignment,
      PrefetchHooks Function({bool occurrenceId, bool actorId})
    >;

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$AuditEntriesTableTableManager get auditEntries =>
      $$AuditEntriesTableTableManager(_db, _db.auditEntries);
  $$OutboxEntriesTableTableManager get outboxEntries =>
      $$OutboxEntriesTableTableManager(_db, _db.outboxEntries);
  $$LocalInstallationsTableTableManager get localInstallations =>
      $$LocalInstallationsTableTableManager(_db, _db.localInstallations);
  $$StaffAccountsTableTableManager get staffAccounts =>
      $$StaffAccountsTableTableManager(_db, _db.staffAccounts);
  $$AccessAttemptsTableTableManager get accessAttempts =>
      $$AccessAttemptsTableTableManager(_db, _db.accessAttempts);
  $$PeopleTableTableManager get people =>
      $$PeopleTableTableManager(_db, _db.people);
  $$FaceChoicesTableTableManager get faceChoices =>
      $$FaceChoicesTableTableManager(_db, _db.faceChoices);
  $$WorshipOccurrencesTableTableManager get worshipOccurrences =>
      $$WorshipOccurrencesTableTableManager(_db, _db.worshipOccurrences);
  $$AttendanceRecordsTableTableManager get attendanceRecords =>
      $$AttendanceRecordsTableTableManager(_db, _db.attendanceRecords);
  $$AttendanceReversalsTableTableManager get attendanceReversals =>
      $$AttendanceReversalsTableTableManager(_db, _db.attendanceReversals);
  $$KioskAssignmentsTableTableManager get kioskAssignments =>
      $$KioskAssignmentsTableTableManager(_db, _db.kioskAssignments);
}
