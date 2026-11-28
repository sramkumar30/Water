import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;

import '../data/database.dart';
import '../domain/models.dart';
import '../domain/scheduling_coordinator.dart';

class AndroidNotificationService {
  AndroidNotificationService._();

  static final AndroidNotificationService instance =
      AndroidNotificationService._();

  static const channelId = 'hydration_reminders';
  static const channelName = 'Hydration reminders';
  static const drankActionId = 'drank_water';
  static const snoozeActionId = 'snooze';

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tzdata.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initialization = InitializationSettings(android: android);
    await _notifications.initialize(
      settings: initialization,
      onDidReceiveNotificationResponse: _handleResponse,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
  }

  Future<bool> requestPermission() async {
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? true;
  }

  Future<bool> requestExactAlarmPermission() async {
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestExactAlarmsPermission() ?? true;
  }

  Future<void> createChannel() async {
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        channelId,
        channelName,
        description: 'Escalating hydration reminder alerts',
        importance: Importance.max,
      ),
    );
  }

  Future<void> schedule({
    required int id,
    required DateTime at,
    required int escalationLevel,
  }) async {
    final actions = <AndroidNotificationAction>[
      const AndroidNotificationAction(
        drankActionId,
        'Drank Water',
        showsUserInterface: false,
        cancelNotification: true,
      ),
      const AndroidNotificationAction(
        snoozeActionId,
        'Snooze',
        showsUserInterface: true,
        cancelNotification: true,
      ),
    ];
    final vibrationPattern = escalationLevel >= 2
        ? Int64List.fromList(const [0, 350, 200, 350])
        : null;
    await _notifications.zonedSchedule(
      id: id,
      title: 'Time to Hydrate!',
      body: 'A hydration reminder is ready.',
      scheduledDate: tz.TZDateTime.from(at, tz.local),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          category: AndroidNotificationCategory.alarm,
          importance: Importance.max,
          priority: Priority.max,
          fullScreenIntent: escalationLevel >= 3,
          enableVibration: escalationLevel >= 2,
          vibrationPattern: vibrationPattern,
          actions: actions,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: '{"reminderId":"hydration-$id"}',
    );
  }

  Future<void> cancel(int id) => _notifications.cancel(id: id);

  Future<void> cancelAll() => _notifications.cancelAll();

  void _handleResponse(NotificationResponse response) {
    if (response.actionId == drankActionId) {
      _actionStreamController.add({
        'action': 'complete',
        'payload': response.payload,
      });
    } else if (response.actionId == snoozeActionId) {
      _actionStreamController.add({
        'action': 'snooze',
        'payload': response.payload,
      });
    }
  }

  static final StreamController<Map<String, dynamic>> _actionStreamController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get actions => _actionStreamController.stream;

  static NotificationDetails detailsForTest(int level) => NotificationDetails(
    android: AndroidNotificationDetails(
      channelId,
      channelName,
      category: AndroidNotificationCategory.alarm,
      importance: Importance.max,
      priority: Priority.max,
      enableVibration: level >= 2,
    ),
  );
}

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {
  unawaited(_processBackgroundAction(response));
}

Future<void> _processBackgroundAction(NotificationResponse response) async {
  final service = AndroidNotificationService.instance;
  await service.initialize();

  final database = AppDatabase();
  try {
    final settingsRow = await database.getSettings();
    final settings = settingsRow == null
        ? ScheduleSettings.defaults
        : ScheduleSettings(
            wakeMinutes: settingsRow.wakeMinutes,
            sleepMinutes: settingsRow.sleepMinutes,
            intervalMinutes: settingsRow.intervalMinutes,
            dailyGoal: settingsRow.dailyGoal,
            postThirdSnoozeBehavior: PostThirdSnoozeBehavior
                .values[settingsRow.postThirdSnoozeBehavior],
            timezoneId: settingsRow.timezoneId,
          );
    final coordinator = SchedulingCoordinator(database: database);
    final payload = response.payload;
    final decoded = payload == null || payload.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(payload) as Map<String, dynamic>;
    final eventId =
        (decoded['reminderId'] as String?) ?? 'notification-${response.id}';
    if (response.actionId == AndroidNotificationService.drankActionId) {
      await coordinator.complete(settings: settings, eventId: eventId);
      await service.cancelAll();
    } else if (response.actionId == AndroidNotificationService.snoozeActionId) {
      final state = await coordinator.snooze(settings: settings);
      if (state.nextScheduledAtUtc != null) {
        await service.schedule(
          id: response.id ?? 1001,
          at: state.nextScheduledAtUtc!,
          escalationLevel: state.escalationLevel,
        );
      }
    }
  } finally {
    await database.close();
  }
}

final androidNotificationServiceProvider = Provider<AndroidNotificationService>(
  (ref) => AndroidNotificationService.instance,
);

final androidNotificationActionsProvider = StreamProvider<Map<String, dynamic>>(
  (ref) {
    final service = ref.watch(androidNotificationServiceProvider);
    return service.actions;
  },
);
