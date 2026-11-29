import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:water_app/data/database.dart';
import 'package:water_app/domain/models.dart';
import 'package:water_app/domain/scheduling_coordinator.dart';
import 'package:water_app/services/android_notification_service.dart';

void main() {
  test('Android alert levels request sound, vibration and full screen', () {
    final first = AndroidNotificationService.detailsForLevel(1);
    final second = AndroidNotificationService.detailsForLevel(2);
    final third = AndroidNotificationService.detailsForLevel(3);

    for (final details in [first, second, third]) {
      expect(details.fullScreenIntent, isTrue);
      expect(details.playSound, isTrue);
      expect(
        details.actions?.map((action) => action.id),
        containsAll(['drank_water', 'snooze']),
      );
    }
    expect(first.enableVibration, isFalse);
    expect(second.enableVibration, isTrue);
    expect(third.enableVibration, isTrue);
    expect(first.channelId, isNot(second.channelId));
    expect(second.channelId, third.channelId);
  });

  test('snoozes advance alert levels without duplicate deliveries', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    const settings = ScheduleSettings.defaults;
    final coordinator = SchedulingCoordinator(database: database);
    await coordinator.schedule(
      settings: settings,
      now: DateTime(2026, 1, 15, 9),
    );

    for (var level = 1; level <= 3; level++) {
      final now = DateTime(2026, 1, 15, 9, (level - 1) * 5);
      final id = 'reminder-$level';
      final delivered = await coordinator.deliver(
        settings: settings,
        reminderId: id,
        now: now,
      );
      expect(delivered.escalationLevel, level);
      final duplicate = await coordinator.deliver(
        settings: settings,
        reminderId: id,
        now: now,
      );
      expect(duplicate.escalationLevel, level);
      final snoozed = await coordinator.snooze(settings: settings, now: now);
      expect(snoozed.nextScheduledAtUtc, now.add(const Duration(minutes: 5)));
    }
  });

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
      reminderId: 'reminder-2',
      now: DateTime(2026, 1, 15, 10),
    );
    final level3 = await coordinator.deliver(
      settings: settings,
      reminderId: 'reminder-3',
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
      reminderId: 'reminder-2',
      now: DateTime(2026, 1, 15, 10),
    );
    await coordinator.deliver(
      settings: continueSettings,
      reminderId: 'reminder-3',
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
      reminderId: 'reminder-4',
      now: DateTime(2026, 1, 15, 10),
    );
    await coordinator.deliver(
      settings: stopSettings,
      reminderId: 'reminder-5',
      now: DateTime(2026, 1, 15, 10),
    );
    await coordinator.deliver(
      settings: stopSettings,
      reminderId: 'reminder-6',
      now: DateTime(2026, 1, 15, 10),
    );
    final stopped = await coordinator.snooze(
      settings: stopSettings,
      now: DateTime(2026, 1, 15, 10),
    );
    expect(stopped.status, ReminderStatus.repeatedSnooze);
  });
}
