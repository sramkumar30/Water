import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as timezone;
import 'package:timezone/timezone.dart' as tz;
import 'package:water_app/domain/models.dart';
import 'package:water_app/domain/schedule_engine.dart';

void main() {
  const engine = ScheduleEngine();
  const settings = ScheduleSettings.defaults;

  setUpAll(timezone.initializeTimeZones);

  test('does not schedule reminders during sleep', () {
    expect(engine.isAwakeMinutes(23 * 60, settings), isFalse);
  });

  test('returns wake time after sleep', () {
    final next = engine.nextScheduledReminder(
      now: DateTime(2026, 1, 15, 22, 30),
      settings: settings,
    );
    expect(next, DateTime(2026, 1, 16, 7, 0));
  });

  test('snoozes exactly five minutes', () {
    final now = DateTime(2026, 1, 15, 10, 15);
    expect(
      engine.addSnooze(now: now, settings: settings),
      DateTime(2026, 1, 15, 10, 20),
    );
  });

  test('schedules using a 90-minute interval', () {
    const ninetyMinuteSettings = ScheduleSettings(
      wakeMinutes: 7 * 60,
      sleepMinutes: 23 * 60,
      intervalMinutes: 90,
      dailyGoal: 8,
      postThirdSnoozeBehavior: PostThirdSnoozeBehavior.continueEveryFiveMinutes,
      timezoneId: 'UTC',
    );
    expect(engine.validateSettings(ninetyMinuteSettings), isEmpty);
    expect(
      engine.nextScheduledReminder(
        now: DateTime(2026, 1, 15, 7, 1),
        settings: ninetyMinuteSettings,
      ),
      DateTime(2026, 1, 15, 8, 30),
    );
  });

  test('cross-sleep completion moves to wake time', () {
    final next = engine.completionNextReminder(
      now: DateTime(2026, 1, 15, 22, 30),
      settings: settings,
    );
    expect(next, DateTime(2026, 1, 16, 7, 0));
  });

  test('snooze is clamped at sleep time', () {
    final next = engine.addSnooze(
      now: DateTime(2026, 1, 15, 22, 58),
      settings: settings,
    );
    expect(next, DateTime(2026, 1, 16, 7, 0));
  });

  test('validates custom interval bounds and increments', () {
    expect(
      engine.validateSettings(
        const ScheduleSettings(
          wakeMinutes: 420,
          sleepMinutes: 1380,
          intervalMinutes: 45,
          dailyGoal: 8,
          postThirdSnoozeBehavior:
              PostThirdSnoozeBehavior.continueEveryFiveMinutes,
          timezoneId: 'UTC',
        ),
      ),
      contains('30-minute'),
    );
  });

  test('New York spring DST fixture remains a valid local schedule', () {
    final location = tz.getLocation('America/New_York');
    final now = tz.TZDateTime(location, 2026, 3, 8, 3, 30);
    final next = engine.nextScheduledReminder(now: now, settings: settings);
    expect(next.hour, 7);
  });
}
