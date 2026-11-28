enum PostThirdSnoozeBehavior { continueEveryFiveMinutes, stopUntilNextInterval }

class ScheduleSettings {
  const ScheduleSettings({
    required this.wakeMinutes,
    required this.sleepMinutes,
    required this.intervalMinutes,
    required this.dailyGoal,
    required this.postThirdSnoozeBehavior,
    required this.timezoneId,
  });

  final int wakeMinutes;
  final int sleepMinutes;
  final int intervalMinutes;
  final int dailyGoal;
  final PostThirdSnoozeBehavior postThirdSnoozeBehavior;
  final String timezoneId;

  static const defaults = ScheduleSettings(
    wakeMinutes: 7 * 60,
    sleepMinutes: 23 * 60,
    intervalMinutes: 120,
    dailyGoal: 8,
    postThirdSnoozeBehavior: PostThirdSnoozeBehavior.continueEveryFiveMinutes,
    timezoneId: 'UTC',
  );
}

class HydrationEvent {
  const HydrationEvent({
    required this.id,
    required this.occurredAtUtc,
    required this.timezoneId,
    required this.source,
  });

  final String id;
  final DateTime occurredAtUtc;
  final String timezoneId;
  final String source;
}

class ProgressSnapshot {
  const ProgressSnapshot({
    required this.completed,
    required this.goal,
    required this.currentStreak,
    required this.longestStreak,
  });

  final int completed;
  final int goal;
  final int currentStreak;
  final int longestStreak;
}

enum ReminderStatus {
  scheduled,
  deliveredLevel1,
  snoozed,
  deliveredLevel2,
  deliveredLevel3,
  repeatedSnooze,
  completed,
}

class ReminderState {
  const ReminderState({
    required this.nextScheduledAtUtc,
    required this.escalationLevel,
    required this.snoozedUntilUtc,
    required this.activeReminderId,
    required this.status,
  });

  final DateTime? nextScheduledAtUtc;
  final int escalationLevel;
  final DateTime? snoozedUntilUtc;
  final String? activeReminderId;
  final ReminderStatus status;
}
