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

const _restoreTask = 'restore_hydration_schedule';

@pragma('vm:entry-point')
void _scheduleRestoreDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    if (taskName != _restoreTask) {
      return false;
    }
    final database = AppDatabase();
    try {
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
      if (state.nextScheduledAtUtc != null) {
        final notifications = AndroidNotificationService.instance;
        await notifications.initialize();
        await notifications.cancelAll();
        await notifications.schedule(
          id: state.activeReminderId?.hashCode ?? 1001,
          at: state.nextScheduledAtUtc!,
          escalationLevel: state.escalationLevel,
        );
      }
      return true;
    } finally {
      await database.close();
    }
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (defaultTargetPlatform == TargetPlatform.android) {
    final notifications = AndroidNotificationService.instance;
    await notifications.initialize();
    await notifications.requestPermission();
    await notifications.requestExactAlarmPermission();
    await notifications.createChannel();
  } else if (defaultTargetPlatform == TargetPlatform.iOS) {
    final notifications = IOSNotificationService.instance;
    await notifications.initialize();
    await notifications.requestPermission();
  }
  await Workmanager().initialize(_scheduleRestoreDispatcher);
  await Workmanager().registerPeriodicTask(
    'restore-hydration-schedule',
    _restoreTask,
    frequency: const Duration(minutes: 15),
  );
  runApp(const ProviderScope(child: WaterApp()));
}
