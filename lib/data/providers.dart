import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models.dart';
import '../domain/scheduling_coordinator.dart';
import 'database.dart';
import '../domain/streak_calculator.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final scheduleSettingsProvider = FutureProvider<ScheduleSettings>((ref) async {
  final database = ref.watch(databaseProvider);
  final row = await database.getSettings();
  if (row == null) {
    return ScheduleSettings.defaults;
  }
  return ScheduleSettings(
    wakeMinutes: row.wakeMinutes,
    sleepMinutes: row.sleepMinutes,
    intervalMinutes: row.intervalMinutes,
    dailyGoal: row.dailyGoal,
    postThirdSnoozeBehavior:
        PostThirdSnoozeBehavior.values[row.postThirdSnoozeBehavior],
    timezoneId: row.timezoneId,
  );
});

final setupCompletedProvider = FutureProvider<bool>((ref) async {
  final database = ref.watch(databaseProvider);
  return database.hasCompletedSetup();
});

final schedulingCoordinatorProvider = Provider<SchedulingCoordinator>((ref) {
  final database = ref.watch(databaseProvider);
  return SchedulingCoordinator(database: database);
});

final reminderStateProvider = StreamProvider<ReminderState?>((ref) {
  return ref.watch(databaseProvider).watchReminderState();
});

final hydrationEventsProvider = FutureProvider<List<HydrationEvent>>((
  ref,
) async {
  final database = ref.watch(databaseProvider);
  return database.allEvents();
});

final progressProvider =
    FutureProvider.family<ProgressSnapshot, ScheduleSettings>((
      ref,
      settings,
    ) async {
      final events = await ref.watch(hydrationEventsProvider.future);
      const streakCalculator = StreakCalculator();
      final counts = streakCalculator.countEventsByDay(
        events.map((event) => event.occurredAtUtc),
      );
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final todayCount = counts[today] ?? 0;
      return ProgressSnapshot(
        completed: todayCount,
        goal: settings.dailyGoal,
        currentStreak: streakCalculator.currentStreak(
          today: today,
          dailyGoal: settings.dailyGoal,
          countsByDay: counts,
        ),
        longestStreak: streakCalculator.longestStreak(
          dailyGoal: settings.dailyGoal,
          countsByDay: counts,
        ),
      );
    });
