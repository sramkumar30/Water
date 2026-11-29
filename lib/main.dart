import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workmanager/workmanager.dart';

import 'app/app.dart';
import 'data/database.dart';
import 'domain/models.dart';
import 'domain/scheduling_coordinator.dart';
import 'services/android_notification_service.dart';
import 'services/ios_notification_service.dart';
import 'services/reminder_notifications.dart';

const _restoreTask = 'restore_hydration_schedule';

@pragma('vm:entry-point')
void _scheduleRestoreDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    if (taskName != _restoreTask) {
      return false;
    }
    final database = AppDatabase();
    try {
      if (!await database.hasCompletedSetup()) {
        return true;
      }
      final existing = await database.getReminderState();
      final next = existing?.nextScheduledAtUtc;
      if (next != null && !next.isAfter(DateTime.now())) {
        return true;
      }
      final row = await database.getSettings();
      final settings = row == null
          ? ScheduleSettings.defaults
          : ScheduleSettings(
              wakeMinutes: row.wakeMinutes,
              sleepMinutes: row.sleepMinutes,
              intervalMinutes: row.intervalMinutes,
              dailyGoal: row.dailyGoal,
              postThirdSnoozeBehavior:
                  PostThirdSnoozeBehavior.values[row.postThirdSnoozeBehavior],
              timezoneId: row.timezoneId,
            );
      final coordinator = SchedulingCoordinator(database: database);
      final state = await coordinator.restore(settings: settings);
      if (defaultTargetPlatform == TargetPlatform.android) {
        await AndroidNotificationService.instance.initialize();
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        await IOSNotificationService.instance.initialize();
      }
      await syncReminderNotification(state);
      return true;
    } finally {
      await database.close();
    }
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Map<String, dynamic>? initialNotificationAction;
  if (defaultTargetPlatform == TargetPlatform.android) {
    final notifications = AndroidNotificationService.instance;
    await notifications.initialize();
    await notifications.requestPermission();
    await notifications.requestExactAlarmPermission();
    final fullScreenGranted = await notifications
        .requestFullScreenIntentPermission();
    if (!fullScreenGranted) {
      debugPrint('Full-screen reminder permission was not granted.');
    }
    await notifications.createChannel();
    initialNotificationAction = await notifications.launchAction();
  } else if (defaultTargetPlatform == TargetPlatform.iOS) {
    final notifications = IOSNotificationService.instance;
    await notifications.initialize();
    await notifications.requestPermission();
  }
  final database = AppDatabase();
  try {
    if (initialNotificationAction == null &&
        await database.hasCompletedSetup()) {
      final row = await database.getSettings();
      if (row == null) {
        throw StateError('Setup was completed without schedule settings.');
      }
      final settings = ScheduleSettings(
        wakeMinutes: row.wakeMinutes,
        sleepMinutes: row.sleepMinutes,
        intervalMinutes: row.intervalMinutes,
        dailyGoal: row.dailyGoal,
        postThirdSnoozeBehavior:
            PostThirdSnoozeBehavior.values[row.postThirdSnoozeBehavior],
        timezoneId: row.timezoneId,
      );
      final state = await SchedulingCoordinator(database: database)
          .restore(settings: settings);
      await syncReminderNotification(state);
    }
  } finally {
    await database.close();
  }
  await Workmanager().initialize(_scheduleRestoreDispatcher);
  await Workmanager().registerPeriodicTask(
    'restore-hydration-schedule',
    _restoreTask,
    frequency: const Duration(minutes: 15),
  );
  runApp(
    ProviderScope(
      child: WaterApp(initialNotificationAction: initialNotificationAction),
    ),
  );
}
