import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/models.dart' as domain;

part 'database.g.dart';

@DataClassName('HydrationLogRow')
class HydrationEvents extends Table {
  TextColumn get id => text()();
  DateTimeColumn get occurredAtUtc => dateTime()();
  TextColumn get timezoneId => text()();
  TextColumn get source => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ScheduleSettingsTable extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get wakeMinutes => integer()();
  IntColumn get sleepMinutes => integer()();
  IntColumn get intervalMinutes => integer()();
  IntColumn get dailyGoal => integer()();
  IntColumn get postThirdSnoozeBehavior => integer()();
  TextColumn get timezoneId => text()();
  DateTimeColumn get updatedAtUtc => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ReminderStateRow')
class ReminderStates extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  DateTimeColumn get nextScheduledAtUtc => dateTime().nullable()();
  IntColumn get escalationLevel => integer().withDefault(const Constant(0))();
  DateTimeColumn get snoozedUntilUtc => dateTime().nullable()();
  TextColumn get activeReminderId => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('scheduled'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class MetaEntries extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(
  tables: [HydrationEvents, ScheduleSettingsTable, ReminderStates, MetaEntries],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await into(metaEntries).insert(
        MetaEntriesCompanion.insert(key: 'app_schema_version', value: '2'),
      );
      await into(metaEntries).insert(
        MetaEntriesCompanion.insert(key: 'database_schema_version', value: '2'),
      );
    },
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(reminderStates);
      }
    },
  );

  Future<ScheduleSettingsTableData?> getSettings() => (select(
    scheduleSettingsTable,
  )..where((row) => row.id.equals(1))).getSingleOrNull();

  Future<void> saveSettings({
    required int wakeMinutes,
    required int sleepMinutes,
    required int intervalMinutes,
    required int dailyGoal,
    required int postThirdSnoozeBehavior,
    required String timezoneId,
  }) {
    return into(scheduleSettingsTable).insertOnConflictUpdate(
      ScheduleSettingsTableCompanion.insert(
        id: const Value(1),
        wakeMinutes: wakeMinutes,
        sleepMinutes: sleepMinutes,
        intervalMinutes: intervalMinutes,
        dailyGoal: dailyGoal,
        postThirdSnoozeBehavior: postThirdSnoozeBehavior,
        timezoneId: timezoneId,
        updatedAtUtc: DateTime.now().toUtc(),
      ),
    );
  }

  Future<bool> hasCompletedSetup() async {
    final entry = await (select(
      metaEntries,
    )..where((row) => row.key.equals('setup_completed'))).getSingleOrNull();
    return entry?.value == 'true';
  }

  Future<void> completeSetup() {
    return into(metaEntries).insertOnConflictUpdate(
      MetaEntriesCompanion.insert(key: 'setup_completed', value: 'true'),
    );
  }

  Future<void> addHydrationEvent({
    required String id,
    required DateTime occurredAtUtc,
    required String timezoneId,
    required String source,
  }) async {
    await transaction(() async {
      final existing = await (select(
        hydrationEvents,
      )..where((row) => row.id.equals(id))).getSingleOrNull();
      if (existing == null) {
        await into(hydrationEvents).insert(
          HydrationEventsCompanion.insert(
            id: id,
            occurredAtUtc: occurredAtUtc.toUtc(),
            timezoneId: timezoneId,
            source: source,
          ),
        );
      }
    });
  }

  Future<domain.ReminderState?> getReminderState() async {
    final row = await (select(
      reminderStates,
    )..where((table) => table.id.equals(1))).getSingleOrNull();
    return _reminderStateFromRow(row);
  }

  Stream<domain.ReminderState?> watchReminderState() {
    return (select(reminderStates)..where((table) => table.id.equals(1)))
        .watchSingleOrNull()
        .map(_reminderStateFromRow);
  }

  domain.ReminderState? _reminderStateFromRow(ReminderStateRow? row) {
    if (row == null) {
      return null;
    }
    return domain.ReminderState(
      nextScheduledAtUtc: row.nextScheduledAtUtc,
      escalationLevel: row.escalationLevel,
      snoozedUntilUtc: row.snoozedUntilUtc,
      activeReminderId: row.activeReminderId,
      status: domain.ReminderStatus.values.firstWhere(
        (status) => status.name == row.status,
        orElse: () => domain.ReminderStatus.scheduled,
      ),
    );
  }

  Future<void> saveReminderState({
    required DateTime nextScheduledAtUtc,
    required int escalationLevel,
    required DateTime? snoozedUntilUtc,
    required String? activeReminderId,
    required domain.ReminderStatus status,
  }) {
    return into(reminderStates).insertOnConflictUpdate(
      ReminderStatesCompanion(
        id: const Value(1),
        nextScheduledAtUtc: Value(nextScheduledAtUtc.toUtc()),
        escalationLevel: Value(escalationLevel),
        snoozedUntilUtc: Value(snoozedUntilUtc?.toUtc()),
        activeReminderId: Value(activeReminderId),
        status: Value(status.name),
      ),
    );
  }

  Future<bool> completeHydrationAction({
    required String eventId,
    required DateTime occurredAtUtc,
    required String timezoneId,
    required DateTime nextScheduledAtUtc,
  }) {
    return transaction(() async {
      final existing = await (select(
        hydrationEvents,
      )..where((row) => row.id.equals(eventId))).getSingleOrNull();
      if (existing != null) {
        return false;
      }
      await into(hydrationEvents).insert(
        HydrationEventsCompanion.insert(
          id: eventId,
          occurredAtUtc: occurredAtUtc.toUtc(),
          timezoneId: timezoneId,
          source: 'notification_action',
        ),
      );
      await into(reminderStates).insertOnConflictUpdate(
        ReminderStatesCompanion(
          id: const Value(1),
          nextScheduledAtUtc: Value(nextScheduledAtUtc.toUtc()),
          escalationLevel: const Value(0),
          snoozedUntilUtc: const Value(null),
          activeReminderId: const Value(null),
          status: const Value('scheduled'),
        ),
      );
      return true;
    });
  }

  Future<List<domain.HydrationEvent>> allEvents() async {
    final rows = await select(hydrationEvents).get();
    return rows
        .map(
          (row) => domain.HydrationEvent(
            id: row.id,
            occurredAtUtc: row.occurredAtUtc,
            timezoneId: row.timezoneId,
            source: row.source,
          ),
        )
        .toList();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/water_app.sqlite');
    return NativeDatabase.createInBackground(file);
  });
}
