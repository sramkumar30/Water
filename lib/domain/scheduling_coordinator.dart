import '../data/database.dart';
import 'models.dart';
import 'schedule_engine.dart';

class SchedulingCoordinator {
  SchedulingCoordinator({
    required this.database,
    this.engine = const ScheduleEngine(),
  });

  final AppDatabase database;
  final ScheduleEngine engine;

  Future<ReminderState> initialize({
    required ScheduleSettings settings,
    DateTime? now,
  }) async {
    final currentTime = now ?? DateTime.now();
    final restored = await restore(settings: settings, now: currentTime);
    if (restored.activeReminderId != null ||
        restored.status != ReminderStatus.completed) {
      return restored;
    }
    return schedule(settings: settings, now: currentTime);
  }

  Future<ReminderState> restore({
    required ScheduleSettings settings,
    DateTime? now,
  }) async {
    final currentTime = now ?? DateTime.now();
    final existing = await database.getReminderState();
    if (existing == null) {
      return schedule(settings: settings, now: currentTime);
    }

    final next = existing.nextScheduledAtUtc;
    final snooze = existing.snoozedUntilUtc;
    if (existing.status == ReminderStatus.snoozed ||
        existing.status == ReminderStatus.repeatedSnooze) {
      final restoredSnooze = snooze == null
          ? engine.addSnooze(now: currentTime, settings: settings)
          : (snooze.isAfter(currentTime)
                ? snooze
                : engine.nextScheduledReminder(
                    now: currentTime,
                    settings: settings,
                  ));
      final minutes = restoredSnooze.hour * 60 + restoredSnooze.minute;
      if (!engine.isAwakeMinutes(minutes, settings)) {
        final wakeNext = engine.nextScheduledReminder(
          now: currentTime,
          settings: settings,
        );
        await database.saveReminderState(
          nextScheduledAtUtc: wakeNext,
          escalationLevel: existing.escalationLevel,
          snoozedUntilUtc: null,
          activeReminderId: existing.activeReminderId,
          status: ReminderStatus.snoozed,
        );
        return database.getReminderState().then((state) => state ?? existing);
      }
      await database.saveReminderState(
        nextScheduledAtUtc: restoredSnooze,
        escalationLevel: existing.escalationLevel,
        snoozedUntilUtc: restoredSnooze,
        activeReminderId: existing.activeReminderId,
        status: existing.status,
      );
      return database.getReminderState().then((state) => state ?? existing);
    }

    if (next == null || next.isBefore(currentTime)) {
      final replacement = engine.nextScheduledReminder(
        now: currentTime,
        settings: settings,
      );
      await database.saveReminderState(
        nextScheduledAtUtc: replacement,
        escalationLevel: 0,
        snoozedUntilUtc: null,
        activeReminderId: null,
        status: ReminderStatus.scheduled,
      );
      return database.getReminderState().then((state) => state ?? existing);
    }
    return existing;
  }

  Future<ReminderState> schedule({
    required ScheduleSettings settings,
    DateTime? now,
  }) async {
    final next = engine.nextScheduledReminder(
      now: now ?? DateTime.now(),
      settings: settings,
    );
    await database.saveReminderState(
      nextScheduledAtUtc: next,
      escalationLevel: 0,
      snoozedUntilUtc: null,
      activeReminderId: null,
      status: ReminderStatus.scheduled,
    );
    return (await database.getReminderState())!;
  }

  Future<ReminderState> deliver({
    required ScheduleSettings settings,
    required String reminderId,
    DateTime? now,
  }) async {
    final existing = await database.getReminderState();
    if (existing?.activeReminderId == reminderId) {
      return existing!;
    }
    final level = (existing?.escalationLevel ?? 0) + 1;
    final escalatedLevel = level.clamp(1, 3).toInt();
    final status = switch (escalatedLevel) {
      1 => ReminderStatus.deliveredLevel1,
      2 => ReminderStatus.deliveredLevel2,
      _ => ReminderStatus.deliveredLevel3,
    };
    final next = now == null
        ? existing?.nextScheduledAtUtc
        : existing?.nextScheduledAtUtc ?? now;
    await database.saveReminderState(
      nextScheduledAtUtc:
          next ??
          engine.nextScheduledReminder(
            now: now ?? DateTime.now(),
            settings: settings,
          ),
      escalationLevel: escalatedLevel,
      snoozedUntilUtc: null,
      activeReminderId: reminderId,
      status: status,
    );
    return (await database.getReminderState())!;
  }

  Future<ReminderState> snooze({
    required ScheduleSettings settings,
    DateTime? now,
  }) async {
    final currentTime = now ?? DateTime.now();
    final existing = await database.getReminderState();
    final deliveredLevel = existing?.escalationLevel ?? 0;

    if (deliveredLevel >= 3 &&
        settings.postThirdSnoozeBehavior ==
            PostThirdSnoozeBehavior.stopUntilNextInterval) {
      final next = engine.completionNextReminder(
        now: currentTime,
        settings: settings,
      );
      await database.saveReminderState(
        nextScheduledAtUtc: next,
        escalationLevel: 3,
        snoozedUntilUtc: null,
        activeReminderId: existing?.activeReminderId,
        status: ReminderStatus.repeatedSnooze,
      );
      return (await database.getReminderState())!;
    }

    final snoozedUntil = engine.addSnooze(now: currentTime, settings: settings);
    await database.saveReminderState(
      nextScheduledAtUtc: snoozedUntil,
      escalationLevel: deliveredLevel,
      snoozedUntilUtc: snoozedUntil,
      activeReminderId: existing?.activeReminderId,
      status: ReminderStatus.snoozed,
    );
    return (await database.getReminderState())!;
  }

  Future<bool> complete({
    required ScheduleSettings settings,
    required String eventId,
    DateTime? now,
  }) async {
    final currentTime = now ?? DateTime.now();
    final next = engine.completionNextReminder(
      now: currentTime,
      settings: settings,
    );
    return database.completeHydrationAction(
      eventId: eventId,
      occurredAtUtc: currentTime.toUtc(),
      timezoneId: settings.timezoneId,
      nextScheduledAtUtc: next,
    );
  }
}
