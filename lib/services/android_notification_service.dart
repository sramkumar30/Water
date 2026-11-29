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
import 'reminder_notifications.dart';

class AndroidNotificationService {
  AndroidNotificationService._();

  static final AndroidNotificationService instance =
      AndroidNotificationService._();

  static const soundChannelId = 'hydration_sound_v2';
  static const vibrationChannelId = 'hydration_sound_vibration_v2';
  static const soundChannelName = 'Hydration reminders';
  static const vibrationChannelName = 'Escalated hydration reminders';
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

  Future<bool> requestFullScreenIntentPermission() async {
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestFullScreenIntentPermission() ?? true;
  }

  Future<void> createChannel() async {
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        soundChannelId,
        soundChannelName,
        description: 'Hydration reminders with sound',
        importance: Importance.max,
        playSound: true,
        enableVibration: false,
      ),
    );
    await android?.createNotificationChannel(
      AndroidNotificationChannel(
        vibrationChannelId,
        vibrationChannelName,
        description: 'Hydration reminders with sound and vibration',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        vibrationPattern: Int64List.fromList(const [0, 350, 200, 350]),
      ),
    );
  }

  static AndroidNotificationDetails detailsForLevel(int level) {
    if (level < 1 || level > 3) {
      throw RangeError.range(level, 1, 3, 'level');
    }
    final vibrate = level >= 2;
    return AndroidNotificationDetails(
      vibrate ? vibrationChannelId : soundChannelId,
      vibrate ? vibrationChannelName : soundChannelName,
      category: AndroidNotificationCategory.alarm,
      importance: Importance.max,
      priority: Priority.max,
      fullScreenIntent: true,
      playSound: true,
      enableVibration: vibrate,
      vibrationPattern: vibrate
          ? Int64List.fromList(const [0, 350, 200, 350])
          : null,
      actions: const [
        AndroidNotificationAction(
          drankActionId,
          'Drank Water',
          showsUserInterface: false,
          cancelNotification: true,
        ),
        AndroidNotificationAction(
          snoozeActionId,
          'Snooze',
          showsUserInterface: true,
          cancelNotification: true,
        ),
      ],
    );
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
        android: detailsForLevel(escalationLevel),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: jsonEncode({
        'reminderId': 'hydration-$id-${at.toUtc().microsecondsSinceEpoch}',
      }),
    );
  }

  Future<void> cancel(int id) => _notifications.cancel(id: id);

  Future<void> cancelAll() => _notifications.cancelAll();

  Map<String, dynamic> _actionForResponse(NotificationResponse response) {
    final action = switch (response.actionId) {
      drankActionId => 'complete',
      snoozeActionId => 'snooze',
      _ => 'open',
    };
    return {'action': action, 'payload': response.payload};
  }

  Future<Map<String, dynamic>?> launchAction() async {
    final details = await _notifications.getNotificationAppLaunchDetails();
    final response = details?.notificationResponse;
    if (details?.didNotificationLaunchApp != true || response == null) {
      return null;
    }
    return _actionForResponse(response);
  }

  void _handleResponse(NotificationResponse response) {
    _actionStreamController.add(_actionForResponse(response));
  }

  static final StreamController<Map<String, dynamic>> _actionStreamController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get actions => _actionStreamController.stream;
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
    } else if (response.actionId == AndroidNotificationService.snoozeActionId) {
      final state = await coordinator.snooze(settings: settings);
      await syncReminderNotification(state);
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
