import 'dart:async';
import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../data/database.dart';
import '../domain/models.dart';
import '../domain/scheduling_coordinator.dart';
import 'reminder_notifications.dart';

class IOSNotificationService {
  IOSNotificationService._();

  static final IOSNotificationService instance = IOSNotificationService._();

  static const categoryId = 'hydration_reminder';
  static const drankActionId = 'drank_water';
  static const snoozeActionId = 'snooze';

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  final StreamController<Map<String, dynamic>> _actionController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get actions => _actionController.stream;

  Future<void> initialize() async {
    tzdata.initializeTimeZones();
    final categories = <DarwinNotificationCategory>[
      DarwinNotificationCategory(
        categoryId,
        actions: <DarwinNotificationAction>[
          DarwinNotificationAction.plain(
            drankActionId,
            'Drank Water',
            options: const <DarwinNotificationActionOption>{},
          ),
          DarwinNotificationAction.plain(
            snoozeActionId,
            'Snooze',
            options: const <DarwinNotificationActionOption>{
              DarwinNotificationActionOption.foreground,
            },
          ),
        ],
        options: const <DarwinNotificationCategoryOption>{
          DarwinNotificationCategoryOption.customDismissAction,
        },
      ),
    ];
    final darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
      notificationCategories: categories,
    );
    await _notifications.initialize(
      settings: InitializationSettings(iOS: darwin),
      onDidReceiveNotificationResponse: _handleResponse,
      onDidReceiveBackgroundNotificationResponse: iosNotificationTapBackground,
    );
  }

  Future<bool> requestPermission() async {
    final ios = _notifications
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    final granted = await ios?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
    return granted ?? true;
  }

  Future<void> schedule({
    required int id,
    required DateTime at,
    required int escalationLevel,
  }) async {
    await _notifications.zonedSchedule(
      id: id,
      title: 'Time to Hydrate!',
      body: 'A hydration reminder is ready.',
      scheduledDate: tz.TZDateTime.from(at, tz.local),
      notificationDetails: NotificationDetails(
        iOS: DarwinNotificationDetails(
          categoryIdentifier: categoryId,
          presentAlert: true,
          presentBadge: true,
          presentSound: escalationLevel >= 3,
          subtitle: escalationLevel >= 2
              ? 'Reminder ${escalationLevel + 1}'
              : null,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexact,
      payload: jsonEncode({
        'reminderId': 'hydration-$id-${at.toUtc().microsecondsSinceEpoch}',
      }),
    );
  }

  Future<void> cancel(int id) => _notifications.cancel(id: id);

  Future<void> cancelAll() => _notifications.cancelAll();

  void _handleResponse(NotificationResponse response) {
    if (response.actionId == drankActionId) {
      _actionController.add({
        'action': 'complete',
        'payload': response.payload,
      });
    } else if (response.actionId == snoozeActionId) {
      _actionController.add({'action': 'snooze', 'payload': response.payload});
    } else {
      _actionController.add({'action': 'open', 'payload': response.payload});
    }
  }
}

@pragma('vm:entry-point')
void iosNotificationTapBackground(NotificationResponse response) {
  unawaited(_processIOSBackgroundAction(response));
}

Future<void> _processIOSBackgroundAction(NotificationResponse response) async {
  final service = IOSNotificationService.instance;
  await service.initialize();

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

    if (response.actionId == IOSNotificationService.drankActionId) {
      final payload = response.payload;
      final decoded = payload == null || payload.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(payload) as Map<String, dynamic>;
      final eventId =
          (decoded['reminderId'] as String?) ?? 'notification-${response.id}';
      final completed = await coordinator.complete(
        settings: settings,
        eventId: eventId,
      );
      if (completed) {
        final state = await database.getReminderState();
        if (state == null) {
          throw StateError('Reminder state was not saved.');
        }
        await syncReminderNotification(state);
      }
    } else if (response.actionId == IOSNotificationService.snoozeActionId) {
      final state = await coordinator.snooze(settings: settings);
      await syncReminderNotification(state);
    }
  } finally {
    await database.close();
  }
}

final iosNotificationServiceProvider = Provider<IOSNotificationService>(
  (ref) => IOSNotificationService.instance,
);

final iosNotificationActionsProvider = StreamProvider<Map<String, dynamic>>((
  ref,
) {
  final service = ref.watch(iosNotificationServiceProvider);
  return service.actions;
});
