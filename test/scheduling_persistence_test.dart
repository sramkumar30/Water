import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:water_app/data/database.dart';
import 'package:water_app/domain/models.dart';
import 'package:water_app/domain/scheduling_coordinator.dart';

void main() {
  test('hydration completion is idempotent', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    const settings = ScheduleSettings.defaults;
    final coordinator = SchedulingCoordinator(database: database);

    final first = await coordinator.complete(
      settings: settings,
      eventId: 'same-action',
      now: DateTime(2026, 1, 15, 10),
    );
    final second = await coordinator.complete(
      settings: settings,
      eventId: 'same-action',
      now: DateTime(2026, 1, 15, 10),
    );

    expect(first, isTrue);
    expect(second, isFalse);
    expect(await database.allEvents(), hasLength(1));
  });

  test('restores and reschedules pending state after restart', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    const settings = ScheduleSettings.defaults;
    final coordinator = SchedulingCoordinator(database: database);

    await coordinator.schedule(
      settings: settings,
      now: DateTime(2026, 1, 15, 10),
    );
    final restored = await coordinator.restore(
      settings: settings,
      now: DateTime(2026, 1, 16, 10),
    );

    expect(restored.status, ReminderStatus.scheduled);
    expect(restored.nextScheduledAtUtc, isNotNull);
  });

  test('escalates through all three reminder levels', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    const settings = ScheduleSettings.defaults;
    final coordinator = SchedulingCoordinator(database: database);
    await coordinator.schedule(
      settings: settings,
      now: DateTime(2026, 1, 15, 10),
    );

    final level1 = await coordinator.deliver(
      settings: settings,
      reminderId: 'reminder-1',
      now: DateTime(2026, 1, 15, 10),
    );
    final level2 = await coordinator.deliver(
      settings: settings,
      reminderId: 'reminder-1',
      now: DateTime(2026, 1, 15, 10),
    );
    final level3 = await coordinator.deliver(
      settings: settings,
      reminderId: 'reminder-1',
      now: DateTime(2026, 1, 15, 10),
    );

    expect(level1.status, ReminderStatus.deliveredLevel1);
    expect(level2.status, ReminderStatus.deliveredLevel2);
    expect(level3.status, ReminderStatus.deliveredLevel3);
  });

  test('third-snooze behavior is preserved', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final coordinator = SchedulingCoordinator(database: database);
    const continueSettings = ScheduleSettings.defaults;
    const stopSettings = ScheduleSettings(
      wakeMinutes: 420,
      sleepMinutes: 1380,
      intervalMinutes: 120,
      dailyGoal: 8,
      postThirdSnoozeBehavior: PostThirdSnoozeBehavior.stopUntilNextInterval,
      timezoneId: 'UTC',
    );

    await coordinator.schedule(
      settings: continueSettings,
      now: DateTime(2026, 1, 15, 10),
    );
    await coordinator.deliver(
      settings: continueSettings,
      reminderId: 'reminder-1',
      now: DateTime(2026, 1, 15, 10),
    );
    await coordinator.deliver(
      settings: continueSettings,
      reminderId: 'reminder-1',
      now: DateTime(2026, 1, 15, 10),
    );
    await coordinator.deliver(
      settings: continueSettings,
      reminderId: 'reminder-1',
      now: DateTime(2026, 1, 15, 10),
    );
    final continued = await coordinator.snooze(
      settings: continueSettings,
      now: DateTime(2026, 1, 15, 10),
    );
    expect(continued.status, ReminderStatus.snoozed);
    expect(continued.nextScheduledAtUtc, DateTime(2026, 1, 15, 10, 5));

    await coordinator.deliver(
      settings: stopSettings,
      reminderId: 'reminder-2',
      now: DateTime(2026, 1, 15, 10),
    );
    await coordinator.deliver(
      settings: stopSettings,
      reminderId: 'reminder-2',
      now: DateTime(2026, 1, 15, 10),
    );
    await coordinator.deliver(
      settings: stopSettings,
      reminderId: 'reminder-2',
      now: DateTime(2026, 1, 15, 10),
    );
    final stopped = await coordinator.snooze(
      settings: stopSettings,
      now: DateTime(2026, 1, 15, 10),
    );
    expect(stopped.status, ReminderStatus.repeatedSnooze);
  });
}
