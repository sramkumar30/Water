// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $HydrationEventsTable extends HydrationEvents
    with TableInfo<$HydrationEventsTable, HydrationLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HydrationEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtUtcMeta = const VerificationMeta(
    'occurredAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAtUtc =
      GeneratedColumn<DateTime>(
        'occurred_at_utc',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _timezoneIdMeta = const VerificationMeta(
    'timezoneId',
  );
  @override
  late final GeneratedColumn<String> timezoneId = GeneratedColumn<String>(
    'timezone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  @override
  List<GeneratedColumn> get $columns => [id, occurredAtUtc, timezoneId, source];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hydration_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<HydrationLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('occurred_at_utc')) {
      context.handle(
        _occurredAtUtcMeta,
        occurredAtUtc.isAcceptableOrUnknown(
          data['occurred_at_utc']!,
          _occurredAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurredAtUtcMeta);
    }
    if (data.containsKey('timezone_id')) {
      context.handle(
        _timezoneIdMeta,
        timezoneId.isAcceptableOrUnknown(data['timezone_id']!, _timezoneIdMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneIdMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HydrationLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HydrationLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      occurredAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at_utc'],
      )!,
      timezoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone_id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $HydrationEventsTable createAlias(String alias) {
    return $HydrationEventsTable(attachedDatabase, alias);
  }
}

class HydrationLogRow extends DataClass implements Insertable<HydrationLogRow> {
  final String id;
  final DateTime occurredAtUtc;
  final String timezoneId;
  final String source;
  const HydrationLogRow({
    required this.id,
    required this.occurredAtUtc,
    required this.timezoneId,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['occurred_at_utc'] = Variable<DateTime>(occurredAtUtc);
    map['timezone_id'] = Variable<String>(timezoneId);
    map['source'] = Variable<String>(source);
    return map;
  }

  HydrationEventsCompanion toCompanion(bool nullToAbsent) {
    return HydrationEventsCompanion(
      id: Value(id),
      occurredAtUtc: Value(occurredAtUtc),
      timezoneId: Value(timezoneId),
      source: Value(source),
    );
  }

  factory HydrationLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HydrationLogRow(
      id: serializer.fromJson<String>(json['id']),
      occurredAtUtc: serializer.fromJson<DateTime>(json['occurredAtUtc']),
      timezoneId: serializer.fromJson<String>(json['timezoneId']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'occurredAtUtc': serializer.toJson<DateTime>(occurredAtUtc),
      'timezoneId': serializer.toJson<String>(timezoneId),
      'source': serializer.toJson<String>(source),
    };
  }

  HydrationLogRow copyWith({
    String? id,
    DateTime? occurredAtUtc,
    String? timezoneId,
    String? source,
  }) => HydrationLogRow(
    id: id ?? this.id,
    occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
    timezoneId: timezoneId ?? this.timezoneId,
    source: source ?? this.source,
  );
  HydrationLogRow copyWithCompanion(HydrationEventsCompanion data) {
    return HydrationLogRow(
      id: data.id.present ? data.id.value : this.id,
      occurredAtUtc: data.occurredAtUtc.present
          ? data.occurredAtUtc.value
          : this.occurredAtUtc,
      timezoneId: data.timezoneId.present
          ? data.timezoneId.value
          : this.timezoneId,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HydrationLogRow(')
          ..write('id: $id, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('timezoneId: $timezoneId, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, occurredAtUtc, timezoneId, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HydrationLogRow &&
          other.id == this.id &&
          other.occurredAtUtc == this.occurredAtUtc &&
          other.timezoneId == this.timezoneId &&
          other.source == this.source);
}

class HydrationEventsCompanion extends UpdateCompanion<HydrationLogRow> {
  final Value<String> id;
  final Value<DateTime> occurredAtUtc;
  final Value<String> timezoneId;
  final Value<String> source;
  final Value<int> rowid;
  const HydrationEventsCompanion({
    this.id = const Value.absent(),
    this.occurredAtUtc = const Value.absent(),
    this.timezoneId = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HydrationEventsCompanion.insert({
    required String id,
    required DateTime occurredAtUtc,
    required String timezoneId,
    required String source,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       occurredAtUtc = Value(occurredAtUtc),
       timezoneId = Value(timezoneId),
       source = Value(source);
  static Insertable<HydrationLogRow> custom({
    Expression<String>? id,
    Expression<DateTime>? occurredAtUtc,
    Expression<String>? timezoneId,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (occurredAtUtc != null) 'occurred_at_utc': occurredAtUtc,
      if (timezoneId != null) 'timezone_id': timezoneId,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HydrationEventsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? occurredAtUtc,
    Value<String>? timezoneId,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return HydrationEventsCompanion(
      id: id ?? this.id,
      occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
      timezoneId: timezoneId ?? this.timezoneId,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (occurredAtUtc.present) {
      map['occurred_at_utc'] = Variable<DateTime>(occurredAtUtc.value);
    }
    if (timezoneId.present) {
      map['timezone_id'] = Variable<String>(timezoneId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HydrationEventsCompanion(')
          ..write('id: $id, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('timezoneId: $timezoneId, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScheduleSettingsTableTable extends ScheduleSettingsTable
    with TableInfo<$ScheduleSettingsTableTable, ScheduleSettingsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScheduleSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _wakeMinutesMeta = const VerificationMeta(
    'wakeMinutes',
  );
  @override
  late final GeneratedColumn<int> wakeMinutes = GeneratedColumn<int>(
    'wake_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sleepMinutesMeta = const VerificationMeta(
    'sleepMinutes',
  );
  @override
  late final GeneratedColumn<int> sleepMinutes = GeneratedColumn<int>(
    'sleep_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intervalMinutesMeta = const VerificationMeta(
    'intervalMinutes',
  );
  @override
  late final GeneratedColumn<int> intervalMinutes = GeneratedColumn<int>(
    'interval_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyGoalMeta = const VerificationMeta(
    'dailyGoal',
  );
  @override
  late final GeneratedColumn<int> dailyGoal = GeneratedColumn<int>(
    'daily_goal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _postThirdSnoozeBehaviorMeta =
      const VerificationMeta('postThirdSnoozeBehavior');
  @override
  late final GeneratedColumn<int> postThirdSnoozeBehavior =
      GeneratedColumn<int>(
        'post_third_snooze_behavior',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _timezoneIdMeta = const VerificationMeta(
    'timezoneId',
  );
  @override
  late final GeneratedColumn<String> timezoneId = GeneratedColumn<String>(
    'timezone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAtUtc = GeneratedColumn<DateTime>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    wakeMinutes,
    sleepMinutes,
    intervalMinutes,
    dailyGoal,
    postThirdSnoozeBehavior,
    timezoneId,
    updatedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'schedule_settings_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScheduleSettingsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('wake_minutes')) {
      context.handle(
        _wakeMinutesMeta,
        wakeMinutes.isAcceptableOrUnknown(
          data['wake_minutes']!,
          _wakeMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_wakeMinutesMeta);
    }
    if (data.containsKey('sleep_minutes')) {
      context.handle(
        _sleepMinutesMeta,
        sleepMinutes.isAcceptableOrUnknown(
          data['sleep_minutes']!,
          _sleepMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sleepMinutesMeta);
    }
    if (data.containsKey('interval_minutes')) {
      context.handle(
        _intervalMinutesMeta,
        intervalMinutes.isAcceptableOrUnknown(
          data['interval_minutes']!,
          _intervalMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_intervalMinutesMeta);
    }
    if (data.containsKey('daily_goal')) {
      context.handle(
        _dailyGoalMeta,
        dailyGoal.isAcceptableOrUnknown(data['daily_goal']!, _dailyGoalMeta),
      );
    } else if (isInserting) {
      context.missing(_dailyGoalMeta);
    }
    if (data.containsKey('post_third_snooze_behavior')) {
      context.handle(
        _postThirdSnoozeBehaviorMeta,
        postThirdSnoozeBehavior.isAcceptableOrUnknown(
          data['post_third_snooze_behavior']!,
          _postThirdSnoozeBehaviorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_postThirdSnoozeBehaviorMeta);
    }
    if (data.containsKey('timezone_id')) {
      context.handle(
        _timezoneIdMeta,
        timezoneId.isAcceptableOrUnknown(data['timezone_id']!, _timezoneIdMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneIdMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScheduleSettingsTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScheduleSettingsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      wakeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wake_minutes'],
      )!,
      sleepMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sleep_minutes'],
      )!,
      intervalMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_minutes'],
      )!,
      dailyGoal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_goal'],
      )!,
      postThirdSnoozeBehavior: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}post_third_snooze_behavior'],
      )!,
      timezoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone_id'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at_utc'],
      )!,
    );
  }

  @override
  $ScheduleSettingsTableTable createAlias(String alias) {
    return $ScheduleSettingsTableTable(attachedDatabase, alias);
  }
}

class ScheduleSettingsTableData extends DataClass
    implements Insertable<ScheduleSettingsTableData> {
  final int id;
  final int wakeMinutes;
  final int sleepMinutes;
  final int intervalMinutes;
  final int dailyGoal;
  final int postThirdSnoozeBehavior;
  final String timezoneId;
  final DateTime updatedAtUtc;
  const ScheduleSettingsTableData({
    required this.id,
    required this.wakeMinutes,
    required this.sleepMinutes,
    required this.intervalMinutes,
    required this.dailyGoal,
    required this.postThirdSnoozeBehavior,
    required this.timezoneId,
    required this.updatedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['wake_minutes'] = Variable<int>(wakeMinutes);
    map['sleep_minutes'] = Variable<int>(sleepMinutes);
    map['interval_minutes'] = Variable<int>(intervalMinutes);
    map['daily_goal'] = Variable<int>(dailyGoal);
    map['post_third_snooze_behavior'] = Variable<int>(postThirdSnoozeBehavior);
    map['timezone_id'] = Variable<String>(timezoneId);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    return map;
  }

  ScheduleSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return ScheduleSettingsTableCompanion(
      id: Value(id),
      wakeMinutes: Value(wakeMinutes),
      sleepMinutes: Value(sleepMinutes),
      intervalMinutes: Value(intervalMinutes),
      dailyGoal: Value(dailyGoal),
      postThirdSnoozeBehavior: Value(postThirdSnoozeBehavior),
      timezoneId: Value(timezoneId),
      updatedAtUtc: Value(updatedAtUtc),
    );
  }

  factory ScheduleSettingsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScheduleSettingsTableData(
      id: serializer.fromJson<int>(json['id']),
      wakeMinutes: serializer.fromJson<int>(json['wakeMinutes']),
      sleepMinutes: serializer.fromJson<int>(json['sleepMinutes']),
      intervalMinutes: serializer.fromJson<int>(json['intervalMinutes']),
      dailyGoal: serializer.fromJson<int>(json['dailyGoal']),
      postThirdSnoozeBehavior: serializer.fromJson<int>(
        json['postThirdSnoozeBehavior'],
      ),
      timezoneId: serializer.fromJson<String>(json['timezoneId']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'wakeMinutes': serializer.toJson<int>(wakeMinutes),
      'sleepMinutes': serializer.toJson<int>(sleepMinutes),
      'intervalMinutes': serializer.toJson<int>(intervalMinutes),
      'dailyGoal': serializer.toJson<int>(dailyGoal),
      'postThirdSnoozeBehavior': serializer.toJson<int>(
        postThirdSnoozeBehavior,
      ),
      'timezoneId': serializer.toJson<String>(timezoneId),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
    };
  }

  ScheduleSettingsTableData copyWith({
    int? id,
    int? wakeMinutes,
    int? sleepMinutes,
    int? intervalMinutes,
    int? dailyGoal,
    int? postThirdSnoozeBehavior,
    String? timezoneId,
    DateTime? updatedAtUtc,
  }) => ScheduleSettingsTableData(
    id: id ?? this.id,
    wakeMinutes: wakeMinutes ?? this.wakeMinutes,
    sleepMinutes: sleepMinutes ?? this.sleepMinutes,
    intervalMinutes: intervalMinutes ?? this.intervalMinutes,
    dailyGoal: dailyGoal ?? this.dailyGoal,
    postThirdSnoozeBehavior:
        postThirdSnoozeBehavior ?? this.postThirdSnoozeBehavior,
    timezoneId: timezoneId ?? this.timezoneId,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
  );
  ScheduleSettingsTableData copyWithCompanion(
    ScheduleSettingsTableCompanion data,
  ) {
    return ScheduleSettingsTableData(
      id: data.id.present ? data.id.value : this.id,
      wakeMinutes: data.wakeMinutes.present
          ? data.wakeMinutes.value
          : this.wakeMinutes,
      sleepMinutes: data.sleepMinutes.present
          ? data.sleepMinutes.value
          : this.sleepMinutes,
      intervalMinutes: data.intervalMinutes.present
          ? data.intervalMinutes.value
          : this.intervalMinutes,
      dailyGoal: data.dailyGoal.present ? data.dailyGoal.value : this.dailyGoal,
      postThirdSnoozeBehavior: data.postThirdSnoozeBehavior.present
          ? data.postThirdSnoozeBehavior.value
          : this.postThirdSnoozeBehavior,
      timezoneId: data.timezoneId.present
          ? data.timezoneId.value
          : this.timezoneId,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleSettingsTableData(')
          ..write('id: $id, ')
          ..write('wakeMinutes: $wakeMinutes, ')
          ..write('sleepMinutes: $sleepMinutes, ')
          ..write('intervalMinutes: $intervalMinutes, ')
          ..write('dailyGoal: $dailyGoal, ')
          ..write('postThirdSnoozeBehavior: $postThirdSnoozeBehavior, ')
          ..write('timezoneId: $timezoneId, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    wakeMinutes,
    sleepMinutes,
    intervalMinutes,
    dailyGoal,
    postThirdSnoozeBehavior,
    timezoneId,
    updatedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScheduleSettingsTableData &&
          other.id == this.id &&
          other.wakeMinutes == this.wakeMinutes &&
          other.sleepMinutes == this.sleepMinutes &&
          other.intervalMinutes == this.intervalMinutes &&
          other.dailyGoal == this.dailyGoal &&
          other.postThirdSnoozeBehavior == this.postThirdSnoozeBehavior &&
          other.timezoneId == this.timezoneId &&
          other.updatedAtUtc == this.updatedAtUtc);
}

class ScheduleSettingsTableCompanion
    extends UpdateCompanion<ScheduleSettingsTableData> {
  final Value<int> id;
  final Value<int> wakeMinutes;
  final Value<int> sleepMinutes;
  final Value<int> intervalMinutes;
  final Value<int> dailyGoal;
  final Value<int> postThirdSnoozeBehavior;
  final Value<String> timezoneId;
  final Value<DateTime> updatedAtUtc;
  const ScheduleSettingsTableCompanion({
    this.id = const Value.absent(),
    this.wakeMinutes = const Value.absent(),
    this.sleepMinutes = const Value.absent(),
    this.intervalMinutes = const Value.absent(),
    this.dailyGoal = const Value.absent(),
    this.postThirdSnoozeBehavior = const Value.absent(),
    this.timezoneId = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
  });
  ScheduleSettingsTableCompanion.insert({
    this.id = const Value.absent(),
    required int wakeMinutes,
    required int sleepMinutes,
    required int intervalMinutes,
    required int dailyGoal,
    required int postThirdSnoozeBehavior,
    required String timezoneId,
    required DateTime updatedAtUtc,
  }) : wakeMinutes = Value(wakeMinutes),
       sleepMinutes = Value(sleepMinutes),
       intervalMinutes = Value(intervalMinutes),
       dailyGoal = Value(dailyGoal),
       postThirdSnoozeBehavior = Value(postThirdSnoozeBehavior),
       timezoneId = Value(timezoneId),
       updatedAtUtc = Value(updatedAtUtc);
  static Insertable<ScheduleSettingsTableData> custom({
    Expression<int>? id,
    Expression<int>? wakeMinutes,
    Expression<int>? sleepMinutes,
    Expression<int>? intervalMinutes,
    Expression<int>? dailyGoal,
    Expression<int>? postThirdSnoozeBehavior,
    Expression<String>? timezoneId,
    Expression<DateTime>? updatedAtUtc,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (wakeMinutes != null) 'wake_minutes': wakeMinutes,
      if (sleepMinutes != null) 'sleep_minutes': sleepMinutes,
      if (intervalMinutes != null) 'interval_minutes': intervalMinutes,
      if (dailyGoal != null) 'daily_goal': dailyGoal,
      if (postThirdSnoozeBehavior != null)
        'post_third_snooze_behavior': postThirdSnoozeBehavior,
      if (timezoneId != null) 'timezone_id': timezoneId,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
    });
  }

  ScheduleSettingsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? wakeMinutes,
    Value<int>? sleepMinutes,
    Value<int>? intervalMinutes,
    Value<int>? dailyGoal,
    Value<int>? postThirdSnoozeBehavior,
    Value<String>? timezoneId,
    Value<DateTime>? updatedAtUtc,
  }) {
    return ScheduleSettingsTableCompanion(
      id: id ?? this.id,
      wakeMinutes: wakeMinutes ?? this.wakeMinutes,
      sleepMinutes: sleepMinutes ?? this.sleepMinutes,
      intervalMinutes: intervalMinutes ?? this.intervalMinutes,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      postThirdSnoozeBehavior:
          postThirdSnoozeBehavior ?? this.postThirdSnoozeBehavior,
      timezoneId: timezoneId ?? this.timezoneId,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (wakeMinutes.present) {
      map['wake_minutes'] = Variable<int>(wakeMinutes.value);
    }
    if (sleepMinutes.present) {
      map['sleep_minutes'] = Variable<int>(sleepMinutes.value);
    }
    if (intervalMinutes.present) {
      map['interval_minutes'] = Variable<int>(intervalMinutes.value);
    }
    if (dailyGoal.present) {
      map['daily_goal'] = Variable<int>(dailyGoal.value);
    }
    if (postThirdSnoozeBehavior.present) {
      map['post_third_snooze_behavior'] = Variable<int>(
        postThirdSnoozeBehavior.value,
      );
    }
    if (timezoneId.present) {
      map['timezone_id'] = Variable<String>(timezoneId.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleSettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('wakeMinutes: $wakeMinutes, ')
          ..write('sleepMinutes: $sleepMinutes, ')
          ..write('intervalMinutes: $intervalMinutes, ')
          ..write('dailyGoal: $dailyGoal, ')
          ..write('postThirdSnoozeBehavior: $postThirdSnoozeBehavior, ')
          ..write('timezoneId: $timezoneId, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }
}

class $ReminderStatesTable extends ReminderStates
    with TableInfo<$ReminderStatesTable, ReminderStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReminderStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _nextScheduledAtUtcMeta =
      const VerificationMeta('nextScheduledAtUtc');
  @override
  late final GeneratedColumn<DateTime> nextScheduledAtUtc =
      GeneratedColumn<DateTime>(
        'next_scheduled_at_utc',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _escalationLevelMeta = const VerificationMeta(
    'escalationLevel',
  );
  @override
  late final GeneratedColumn<int> escalationLevel = GeneratedColumn<int>(
    'escalation_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _snoozedUntilUtcMeta = const VerificationMeta(
    'snoozedUntilUtc',
  );
  @override
  late final GeneratedColumn<DateTime> snoozedUntilUtc =
      GeneratedColumn<DateTime>(
        'snoozed_until_utc',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _activeReminderIdMeta = const VerificationMeta(
    'activeReminderId',
  );
  @override
  late final GeneratedColumn<String> activeReminderId = GeneratedColumn<String>(
    'active_reminder_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
    nextScheduledAtUtc,
    escalationLevel,
    snoozedUntilUtc,
    activeReminderId,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminder_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('next_scheduled_at_utc')) {
      context.handle(
        _nextScheduledAtUtcMeta,
        nextScheduledAtUtc.isAcceptableOrUnknown(
          data['next_scheduled_at_utc']!,
          _nextScheduledAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('escalation_level')) {
      context.handle(
        _escalationLevelMeta,
        escalationLevel.isAcceptableOrUnknown(
          data['escalation_level']!,
          _escalationLevelMeta,
        ),
      );
    }
    if (data.containsKey('snoozed_until_utc')) {
      context.handle(
        _snoozedUntilUtcMeta,
        snoozedUntilUtc.isAcceptableOrUnknown(
          data['snoozed_until_utc']!,
          _snoozedUntilUtcMeta,
        ),
      );
    }
    if (data.containsKey('active_reminder_id')) {
      context.handle(
        _activeReminderIdMeta,
        activeReminderId.isAcceptableOrUnknown(
          data['active_reminder_id']!,
          _activeReminderIdMeta,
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
  ReminderStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderStateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nextScheduledAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_scheduled_at_utc'],
      ),
      escalationLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}escalation_level'],
      )!,
      snoozedUntilUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}snoozed_until_utc'],
      ),
      activeReminderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_reminder_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $ReminderStatesTable createAlias(String alias) {
    return $ReminderStatesTable(attachedDatabase, alias);
  }
}

class ReminderStateRow extends DataClass
    implements Insertable<ReminderStateRow> {
  final int id;
  final DateTime? nextScheduledAtUtc;
  final int escalationLevel;
  final DateTime? snoozedUntilUtc;
  final String? activeReminderId;
  final String status;
  const ReminderStateRow({
    required this.id,
    this.nextScheduledAtUtc,
    required this.escalationLevel,
    this.snoozedUntilUtc,
    this.activeReminderId,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || nextScheduledAtUtc != null) {
      map['next_scheduled_at_utc'] = Variable<DateTime>(nextScheduledAtUtc);
    }
    map['escalation_level'] = Variable<int>(escalationLevel);
    if (!nullToAbsent || snoozedUntilUtc != null) {
      map['snoozed_until_utc'] = Variable<DateTime>(snoozedUntilUtc);
    }
    if (!nullToAbsent || activeReminderId != null) {
      map['active_reminder_id'] = Variable<String>(activeReminderId);
    }
    map['status'] = Variable<String>(status);
    return map;
  }

  ReminderStatesCompanion toCompanion(bool nullToAbsent) {
    return ReminderStatesCompanion(
      id: Value(id),
      nextScheduledAtUtc: nextScheduledAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(nextScheduledAtUtc),
      escalationLevel: Value(escalationLevel),
      snoozedUntilUtc: snoozedUntilUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(snoozedUntilUtc),
      activeReminderId: activeReminderId == null && nullToAbsent
          ? const Value.absent()
          : Value(activeReminderId),
      status: Value(status),
    );
  }

  factory ReminderStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderStateRow(
      id: serializer.fromJson<int>(json['id']),
      nextScheduledAtUtc: serializer.fromJson<DateTime?>(
        json['nextScheduledAtUtc'],
      ),
      escalationLevel: serializer.fromJson<int>(json['escalationLevel']),
      snoozedUntilUtc: serializer.fromJson<DateTime?>(json['snoozedUntilUtc']),
      activeReminderId: serializer.fromJson<String?>(json['activeReminderId']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nextScheduledAtUtc': serializer.toJson<DateTime?>(nextScheduledAtUtc),
      'escalationLevel': serializer.toJson<int>(escalationLevel),
      'snoozedUntilUtc': serializer.toJson<DateTime?>(snoozedUntilUtc),
      'activeReminderId': serializer.toJson<String?>(activeReminderId),
      'status': serializer.toJson<String>(status),
    };
  }

  ReminderStateRow copyWith({
    int? id,
    Value<DateTime?> nextScheduledAtUtc = const Value.absent(),
    int? escalationLevel,
    Value<DateTime?> snoozedUntilUtc = const Value.absent(),
    Value<String?> activeReminderId = const Value.absent(),
    String? status,
  }) => ReminderStateRow(
    id: id ?? this.id,
    nextScheduledAtUtc: nextScheduledAtUtc.present
        ? nextScheduledAtUtc.value
        : this.nextScheduledAtUtc,
    escalationLevel: escalationLevel ?? this.escalationLevel,
    snoozedUntilUtc: snoozedUntilUtc.present
        ? snoozedUntilUtc.value
        : this.snoozedUntilUtc,
    activeReminderId: activeReminderId.present
        ? activeReminderId.value
        : this.activeReminderId,
    status: status ?? this.status,
  );
  ReminderStateRow copyWithCompanion(ReminderStatesCompanion data) {
    return ReminderStateRow(
      id: data.id.present ? data.id.value : this.id,
      nextScheduledAtUtc: data.nextScheduledAtUtc.present
          ? data.nextScheduledAtUtc.value
          : this.nextScheduledAtUtc,
      escalationLevel: data.escalationLevel.present
          ? data.escalationLevel.value
          : this.escalationLevel,
      snoozedUntilUtc: data.snoozedUntilUtc.present
          ? data.snoozedUntilUtc.value
          : this.snoozedUntilUtc,
      activeReminderId: data.activeReminderId.present
          ? data.activeReminderId.value
          : this.activeReminderId,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderStateRow(')
          ..write('id: $id, ')
          ..write('nextScheduledAtUtc: $nextScheduledAtUtc, ')
          ..write('escalationLevel: $escalationLevel, ')
          ..write('snoozedUntilUtc: $snoozedUntilUtc, ')
          ..write('activeReminderId: $activeReminderId, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nextScheduledAtUtc,
    escalationLevel,
    snoozedUntilUtc,
    activeReminderId,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderStateRow &&
          other.id == this.id &&
          other.nextScheduledAtUtc == this.nextScheduledAtUtc &&
          other.escalationLevel == this.escalationLevel &&
          other.snoozedUntilUtc == this.snoozedUntilUtc &&
          other.activeReminderId == this.activeReminderId &&
          other.status == this.status);
}

class ReminderStatesCompanion extends UpdateCompanion<ReminderStateRow> {
  final Value<int> id;
  final Value<DateTime?> nextScheduledAtUtc;
  final Value<int> escalationLevel;
  final Value<DateTime?> snoozedUntilUtc;
  final Value<String?> activeReminderId;
  final Value<String> status;
  const ReminderStatesCompanion({
    this.id = const Value.absent(),
    this.nextScheduledAtUtc = const Value.absent(),
    this.escalationLevel = const Value.absent(),
    this.snoozedUntilUtc = const Value.absent(),
    this.activeReminderId = const Value.absent(),
    this.status = const Value.absent(),
  });
  ReminderStatesCompanion.insert({
    this.id = const Value.absent(),
    this.nextScheduledAtUtc = const Value.absent(),
    this.escalationLevel = const Value.absent(),
    this.snoozedUntilUtc = const Value.absent(),
    this.activeReminderId = const Value.absent(),
    this.status = const Value.absent(),
  });
  static Insertable<ReminderStateRow> custom({
    Expression<int>? id,
    Expression<DateTime>? nextScheduledAtUtc,
    Expression<int>? escalationLevel,
    Expression<DateTime>? snoozedUntilUtc,
    Expression<String>? activeReminderId,
    Expression<String>? status,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nextScheduledAtUtc != null)
        'next_scheduled_at_utc': nextScheduledAtUtc,
      if (escalationLevel != null) 'escalation_level': escalationLevel,
      if (snoozedUntilUtc != null) 'snoozed_until_utc': snoozedUntilUtc,
      if (activeReminderId != null) 'active_reminder_id': activeReminderId,
      if (status != null) 'status': status,
    });
  }

  ReminderStatesCompanion copyWith({
    Value<int>? id,
    Value<DateTime?>? nextScheduledAtUtc,
    Value<int>? escalationLevel,
    Value<DateTime?>? snoozedUntilUtc,
    Value<String?>? activeReminderId,
    Value<String>? status,
  }) {
    return ReminderStatesCompanion(
      id: id ?? this.id,
      nextScheduledAtUtc: nextScheduledAtUtc ?? this.nextScheduledAtUtc,
      escalationLevel: escalationLevel ?? this.escalationLevel,
      snoozedUntilUtc: snoozedUntilUtc ?? this.snoozedUntilUtc,
      activeReminderId: activeReminderId ?? this.activeReminderId,
      status: status ?? this.status,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nextScheduledAtUtc.present) {
      map['next_scheduled_at_utc'] = Variable<DateTime>(
        nextScheduledAtUtc.value,
      );
    }
    if (escalationLevel.present) {
      map['escalation_level'] = Variable<int>(escalationLevel.value);
    }
    if (snoozedUntilUtc.present) {
      map['snoozed_until_utc'] = Variable<DateTime>(snoozedUntilUtc.value);
    }
    if (activeReminderId.present) {
      map['active_reminder_id'] = Variable<String>(activeReminderId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReminderStatesCompanion(')
          ..write('id: $id, ')
          ..write('nextScheduledAtUtc: $nextScheduledAtUtc, ')
          ..write('escalationLevel: $escalationLevel, ')
          ..write('snoozedUntilUtc: $snoozedUntilUtc, ')
          ..write('activeReminderId: $activeReminderId, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }
}

class $MetaEntriesTable extends MetaEntries
    with TableInfo<$MetaEntriesTable, MetaEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MetaEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meta_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<MetaEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  MetaEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MetaEntry(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $MetaEntriesTable createAlias(String alias) {
    return $MetaEntriesTable(attachedDatabase, alias);
  }
}

class MetaEntry extends DataClass implements Insertable<MetaEntry> {
  final String key;
  final String value;
  const MetaEntry({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  MetaEntriesCompanion toCompanion(bool nullToAbsent) {
    return MetaEntriesCompanion(key: Value(key), value: Value(value));
  }

  factory MetaEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MetaEntry(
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

  MetaEntry copyWith({String? key, String? value}) =>
      MetaEntry(key: key ?? this.key, value: value ?? this.value);
  MetaEntry copyWithCompanion(MetaEntriesCompanion data) {
    return MetaEntry(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MetaEntry(')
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
      (other is MetaEntry &&
          other.key == this.key &&
          other.value == this.value);
}

class MetaEntriesCompanion extends UpdateCompanion<MetaEntry> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const MetaEntriesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MetaEntriesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<MetaEntry> custom({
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

  MetaEntriesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return MetaEntriesCompanion(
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
    return (StringBuffer('MetaEntriesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $HydrationEventsTable hydrationEvents = $HydrationEventsTable(
    this,
  );
  late final $ScheduleSettingsTableTable scheduleSettingsTable =
      $ScheduleSettingsTableTable(this);
  late final $ReminderStatesTable reminderStates = $ReminderStatesTable(this);
  late final $MetaEntriesTable metaEntries = $MetaEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    hydrationEvents,
    scheduleSettingsTable,
    reminderStates,
    metaEntries,
  ];
}

typedef $$HydrationEventsTableCreateCompanionBuilder =
    HydrationEventsCompanion Function({
      required String id,
      required DateTime occurredAtUtc,
      required String timezoneId,
      required String source,
      Value<int> rowid,
    });
typedef $$HydrationEventsTableUpdateCompanionBuilder =
    HydrationEventsCompanion Function({
      Value<String> id,
      Value<DateTime> occurredAtUtc,
      Value<String> timezoneId,
      Value<String> source,
      Value<int> rowid,
    });

class $$HydrationEventsTableFilterComposer
    extends Composer<_$AppDatabase, $HydrationEventsTable> {
  $$HydrationEventsTableFilterComposer({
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

  ColumnFilters<DateTime> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HydrationEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $HydrationEventsTable> {
  $$HydrationEventsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HydrationEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HydrationEventsTable> {
  $$HydrationEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$HydrationEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HydrationEventsTable,
          HydrationLogRow,
          $$HydrationEventsTableFilterComposer,
          $$HydrationEventsTableOrderingComposer,
          $$HydrationEventsTableAnnotationComposer,
          $$HydrationEventsTableCreateCompanionBuilder,
          $$HydrationEventsTableUpdateCompanionBuilder,
          (
            HydrationLogRow,
            BaseReferences<
              _$AppDatabase,
              $HydrationEventsTable,
              HydrationLogRow
            >,
          ),
          HydrationLogRow,
          PrefetchHooks Function()
        > {
  $$HydrationEventsTableTableManager(
    _$AppDatabase db,
    $HydrationEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HydrationEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HydrationEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HydrationEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> occurredAtUtc = const Value.absent(),
                Value<String> timezoneId = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HydrationEventsCompanion(
                id: id,
                occurredAtUtc: occurredAtUtc,
                timezoneId: timezoneId,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime occurredAtUtc,
                required String timezoneId,
                required String source,
                Value<int> rowid = const Value.absent(),
              }) => HydrationEventsCompanion.insert(
                id: id,
                occurredAtUtc: occurredAtUtc,
                timezoneId: timezoneId,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HydrationEventsTable, HydrationLogRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HydrationEventsTable,
                    HydrationLogRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HydrationEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HydrationEventsTable,
      HydrationLogRow,
      $$HydrationEventsTableFilterComposer,
      $$HydrationEventsTableOrderingComposer,
      $$HydrationEventsTableAnnotationComposer,
      $$HydrationEventsTableCreateCompanionBuilder,
      $$HydrationEventsTableUpdateCompanionBuilder,
      (
        HydrationLogRow,
        BaseReferences<_$AppDatabase, $HydrationEventsTable, HydrationLogRow>,
      ),
      HydrationLogRow,
      PrefetchHooks Function()
    >;
typedef $$ScheduleSettingsTableTableCreateCompanionBuilder =
    ScheduleSettingsTableCompanion Function({
      Value<int> id,
      required int wakeMinutes,
      required int sleepMinutes,
      required int intervalMinutes,
      required int dailyGoal,
      required int postThirdSnoozeBehavior,
      required String timezoneId,
      required DateTime updatedAtUtc,
    });
typedef $$ScheduleSettingsTableTableUpdateCompanionBuilder =
    ScheduleSettingsTableCompanion Function({
      Value<int> id,
      Value<int> wakeMinutes,
      Value<int> sleepMinutes,
      Value<int> intervalMinutes,
      Value<int> dailyGoal,
      Value<int> postThirdSnoozeBehavior,
      Value<String> timezoneId,
      Value<DateTime> updatedAtUtc,
    });

class $$ScheduleSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ScheduleSettingsTableTable> {
  $$ScheduleSettingsTableTableFilterComposer({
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

  ColumnFilters<int> get wakeMinutes => $composableBuilder(
    column: $table.wakeMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sleepMinutes => $composableBuilder(
    column: $table.sleepMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalMinutes => $composableBuilder(
    column: $table.intervalMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyGoal => $composableBuilder(
    column: $table.dailyGoal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get postThirdSnoozeBehavior => $composableBuilder(
    column: $table.postThirdSnoozeBehavior,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ScheduleSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ScheduleSettingsTableTable> {
  $$ScheduleSettingsTableTableOrderingComposer({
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

  ColumnOrderings<int> get wakeMinutes => $composableBuilder(
    column: $table.wakeMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sleepMinutes => $composableBuilder(
    column: $table.sleepMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalMinutes => $composableBuilder(
    column: $table.intervalMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyGoal => $composableBuilder(
    column: $table.dailyGoal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get postThirdSnoozeBehavior => $composableBuilder(
    column: $table.postThirdSnoozeBehavior,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ScheduleSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScheduleSettingsTableTable> {
  $$ScheduleSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get wakeMinutes => $composableBuilder(
    column: $table.wakeMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sleepMinutes => $composableBuilder(
    column: $table.sleepMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intervalMinutes => $composableBuilder(
    column: $table.intervalMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyGoal =>
      $composableBuilder(column: $table.dailyGoal, builder: (column) => column);

  GeneratedColumn<int> get postThirdSnoozeBehavior => $composableBuilder(
    column: $table.postThirdSnoozeBehavior,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );
}

class $$ScheduleSettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScheduleSettingsTableTable,
          ScheduleSettingsTableData,
          $$ScheduleSettingsTableTableFilterComposer,
          $$ScheduleSettingsTableTableOrderingComposer,
          $$ScheduleSettingsTableTableAnnotationComposer,
          $$ScheduleSettingsTableTableCreateCompanionBuilder,
          $$ScheduleSettingsTableTableUpdateCompanionBuilder,
          (
            ScheduleSettingsTableData,
            BaseReferences<
              _$AppDatabase,
              $ScheduleSettingsTableTable,
              ScheduleSettingsTableData
            >,
          ),
          ScheduleSettingsTableData,
          PrefetchHooks Function()
        > {
  $$ScheduleSettingsTableTableTableManager(
    _$AppDatabase db,
    $ScheduleSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScheduleSettingsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ScheduleSettingsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ScheduleSettingsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> wakeMinutes = const Value.absent(),
                Value<int> sleepMinutes = const Value.absent(),
                Value<int> intervalMinutes = const Value.absent(),
                Value<int> dailyGoal = const Value.absent(),
                Value<int> postThirdSnoozeBehavior = const Value.absent(),
                Value<String> timezoneId = const Value.absent(),
                Value<DateTime> updatedAtUtc = const Value.absent(),
              }) => ScheduleSettingsTableCompanion(
                id: id,
                wakeMinutes: wakeMinutes,
                sleepMinutes: sleepMinutes,
                intervalMinutes: intervalMinutes,
                dailyGoal: dailyGoal,
                postThirdSnoozeBehavior: postThirdSnoozeBehavior,
                timezoneId: timezoneId,
                updatedAtUtc: updatedAtUtc,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int wakeMinutes,
                required int sleepMinutes,
                required int intervalMinutes,
                required int dailyGoal,
                required int postThirdSnoozeBehavior,
                required String timezoneId,
                required DateTime updatedAtUtc,
              }) => ScheduleSettingsTableCompanion.insert(
                id: id,
                wakeMinutes: wakeMinutes,
                sleepMinutes: sleepMinutes,
                intervalMinutes: intervalMinutes,
                dailyGoal: dailyGoal,
                postThirdSnoozeBehavior: postThirdSnoozeBehavior,
                timezoneId: timezoneId,
                updatedAtUtc: updatedAtUtc,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ScheduleSettingsTableTable,
                    ScheduleSettingsTableData
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ScheduleSettingsTableTable,
                    ScheduleSettingsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ScheduleSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScheduleSettingsTableTable,
      ScheduleSettingsTableData,
      $$ScheduleSettingsTableTableFilterComposer,
      $$ScheduleSettingsTableTableOrderingComposer,
      $$ScheduleSettingsTableTableAnnotationComposer,
      $$ScheduleSettingsTableTableCreateCompanionBuilder,
      $$ScheduleSettingsTableTableUpdateCompanionBuilder,
      (
        ScheduleSettingsTableData,
        BaseReferences<
          _$AppDatabase,
          $ScheduleSettingsTableTable,
          ScheduleSettingsTableData
        >,
      ),
      ScheduleSettingsTableData,
      PrefetchHooks Function()
    >;
typedef $$ReminderStatesTableCreateCompanionBuilder =
    ReminderStatesCompanion Function({
      Value<int> id,
      Value<DateTime?> nextScheduledAtUtc,
      Value<int> escalationLevel,
      Value<DateTime?> snoozedUntilUtc,
      Value<String?> activeReminderId,
      Value<String> status,
    });
typedef $$ReminderStatesTableUpdateCompanionBuilder =
    ReminderStatesCompanion Function({
      Value<int> id,
      Value<DateTime?> nextScheduledAtUtc,
      Value<int> escalationLevel,
      Value<DateTime?> snoozedUntilUtc,
      Value<String?> activeReminderId,
      Value<String> status,
    });

class $$ReminderStatesTableFilterComposer
    extends Composer<_$AppDatabase, $ReminderStatesTable> {
  $$ReminderStatesTableFilterComposer({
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

  ColumnFilters<DateTime> get nextScheduledAtUtc => $composableBuilder(
    column: $table.nextScheduledAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get escalationLevel => $composableBuilder(
    column: $table.escalationLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get snoozedUntilUtc => $composableBuilder(
    column: $table.snoozedUntilUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeReminderId => $composableBuilder(
    column: $table.activeReminderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReminderStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $ReminderStatesTable> {
  $$ReminderStatesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get nextScheduledAtUtc => $composableBuilder(
    column: $table.nextScheduledAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get escalationLevel => $composableBuilder(
    column: $table.escalationLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get snoozedUntilUtc => $composableBuilder(
    column: $table.snoozedUntilUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeReminderId => $composableBuilder(
    column: $table.activeReminderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReminderStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReminderStatesTable> {
  $$ReminderStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get nextScheduledAtUtc => $composableBuilder(
    column: $table.nextScheduledAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get escalationLevel => $composableBuilder(
    column: $table.escalationLevel,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get snoozedUntilUtc => $composableBuilder(
    column: $table.snoozedUntilUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activeReminderId => $composableBuilder(
    column: $table.activeReminderId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$ReminderStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReminderStatesTable,
          ReminderStateRow,
          $$ReminderStatesTableFilterComposer,
          $$ReminderStatesTableOrderingComposer,
          $$ReminderStatesTableAnnotationComposer,
          $$ReminderStatesTableCreateCompanionBuilder,
          $$ReminderStatesTableUpdateCompanionBuilder,
          (
            ReminderStateRow,
            BaseReferences<
              _$AppDatabase,
              $ReminderStatesTable,
              ReminderStateRow
            >,
          ),
          ReminderStateRow,
          PrefetchHooks Function()
        > {
  $$ReminderStatesTableTableManager(
    _$AppDatabase db,
    $ReminderStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReminderStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReminderStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReminderStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime?> nextScheduledAtUtc = const Value.absent(),
                Value<int> escalationLevel = const Value.absent(),
                Value<DateTime?> snoozedUntilUtc = const Value.absent(),
                Value<String?> activeReminderId = const Value.absent(),
                Value<String> status = const Value.absent(),
              }) => ReminderStatesCompanion(
                id: id,
                nextScheduledAtUtc: nextScheduledAtUtc,
                escalationLevel: escalationLevel,
                snoozedUntilUtc: snoozedUntilUtc,
                activeReminderId: activeReminderId,
                status: status,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime?> nextScheduledAtUtc = const Value.absent(),
                Value<int> escalationLevel = const Value.absent(),
                Value<DateTime?> snoozedUntilUtc = const Value.absent(),
                Value<String?> activeReminderId = const Value.absent(),
                Value<String> status = const Value.absent(),
              }) => ReminderStatesCompanion.insert(
                id: id,
                nextScheduledAtUtc: nextScheduledAtUtc,
                escalationLevel: escalationLevel,
                snoozedUntilUtc: snoozedUntilUtc,
                activeReminderId: activeReminderId,
                status: status,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReminderStatesTable, ReminderStateRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ReminderStatesTable,
                    ReminderStateRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReminderStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReminderStatesTable,
      ReminderStateRow,
      $$ReminderStatesTableFilterComposer,
      $$ReminderStatesTableOrderingComposer,
      $$ReminderStatesTableAnnotationComposer,
      $$ReminderStatesTableCreateCompanionBuilder,
      $$ReminderStatesTableUpdateCompanionBuilder,
      (
        ReminderStateRow,
        BaseReferences<_$AppDatabase, $ReminderStatesTable, ReminderStateRow>,
      ),
      ReminderStateRow,
      PrefetchHooks Function()
    >;
typedef $$MetaEntriesTableCreateCompanionBuilder =
    MetaEntriesCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$MetaEntriesTableUpdateCompanionBuilder =
    MetaEntriesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$MetaEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $MetaEntriesTable> {
  $$MetaEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MetaEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $MetaEntriesTable> {
  $$MetaEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MetaEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MetaEntriesTable> {
  $$MetaEntriesTableAnnotationComposer({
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

class $$MetaEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MetaEntriesTable,
          MetaEntry,
          $$MetaEntriesTableFilterComposer,
          $$MetaEntriesTableOrderingComposer,
          $$MetaEntriesTableAnnotationComposer,
          $$MetaEntriesTableCreateCompanionBuilder,
          $$MetaEntriesTableUpdateCompanionBuilder,
          (
            MetaEntry,
            BaseReferences<_$AppDatabase, $MetaEntriesTable, MetaEntry>,
          ),
          MetaEntry,
          PrefetchHooks Function()
        > {
  $$MetaEntriesTableTableManager(_$AppDatabase db, $MetaEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MetaEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MetaEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MetaEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => MetaEntriesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => MetaEntriesCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MetaEntriesTable, MetaEntry>(table),
                  BaseReferences<_$AppDatabase, $MetaEntriesTable, MetaEntry>(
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

typedef $$MetaEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MetaEntriesTable,
      MetaEntry,
      $$MetaEntriesTableFilterComposer,
      $$MetaEntriesTableOrderingComposer,
      $$MetaEntriesTableAnnotationComposer,
      $$MetaEntriesTableCreateCompanionBuilder,
      $$MetaEntriesTableUpdateCompanionBuilder,
      (MetaEntry, BaseReferences<_$AppDatabase, $MetaEntriesTable, MetaEntry>),
      MetaEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$HydrationEventsTableTableManager get hydrationEvents =>
      $$HydrationEventsTableTableManager(_db, _db.hydrationEvents);
  $$ScheduleSettingsTableTableTableManager get scheduleSettingsTable =>
      $$ScheduleSettingsTableTableTableManager(_db, _db.scheduleSettingsTable);
  $$ReminderStatesTableTableManager get reminderStates =>
      $$ReminderStatesTableTableManager(_db, _db.reminderStates);
  $$MetaEntriesTableTableManager get metaEntries =>
      $$MetaEntriesTableTableManager(_db, _db.metaEntries);
}
