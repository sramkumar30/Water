import 'models.dart';

class ScheduleEngine {
  const ScheduleEngine();

  static const snoozeMinutes = 5;

  String validateSettings(ScheduleSettings settings) {
    if (settings.wakeMinutes == settings.sleepMinutes) {
      return 'Wake and sleep times must be different.';
    }
    if (settings.intervalMinutes < 30 ||
        settings.intervalMinutes > 240 ||
        settings.intervalMinutes % 30 != 0) {
      return 'Custom intervals must be from 30 to 240 minutes in 30-minute increments.';
    }
    if (settings.dailyGoal < 1) {
      return 'The daily goal must be at least 1.';
    }
    return '';
  }

  bool isAwakeMinutes(int minutes, ScheduleSettings settings) {
    final wake = settings.wakeMinutes;
    final sleep = settings.sleepMinutes;
    if (wake < sleep) {
      return minutes >= wake && minutes < sleep;
    }
    return minutes >= wake || minutes < sleep;
  }

  DateTime nextScheduledReminder({
    required DateTime now,
    required ScheduleSettings settings,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    for (var offset = -1; offset <= 2; offset++) {
      final day = today.add(Duration(days: offset));
      final segment = _awakeSegment(day, settings);
      var candidate = segment.start;
      while (candidate.isBefore(segment.end)) {
        if (!candidate.isBefore(now)) {
          return candidate;
        }
        candidate = candidate.add(Duration(minutes: settings.intervalMinutes));
      }
    }
    throw StateError('Unable to calculate the next wake-time reminder.');
  }

  DateTime addSnooze({
    required DateTime now,
    required ScheduleSettings settings,
  }) {
    final snoozed = now.add(const Duration(minutes: snoozeMinutes));
    if (isAwakeMinutes(snoozed.hour * 60 + snoozed.minute, settings)) {
      return snoozed;
    }
    return nextScheduledReminder(now: snoozed, settings: settings);
  }

  DateTime completionNextReminder({
    required DateTime now,
    required ScheduleSettings settings,
  }) {
    final next = now.add(Duration(minutes: settings.intervalMinutes));
    if (isAwakeMinutes(next.hour * 60 + next.minute, settings)) {
      return next;
    }
    return nextScheduledReminder(now: next, settings: settings);
  }

  ({DateTime start, DateTime end}) _awakeSegment(
    DateTime day,
    ScheduleSettings settings,
  ) {
    final start = _dayWithMinutes(day, settings.wakeMinutes);
    final end = settings.sleepMinutes > settings.wakeMinutes
        ? _dayWithMinutes(day, settings.sleepMinutes)
        : _dayWithMinutes(
            day.add(const Duration(days: 1)),
            settings.sleepMinutes,
          );
    return (start: start, end: end);
  }

  DateTime _dayWithMinutes(DateTime day, int minutes) {
    return DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);
  }
}
