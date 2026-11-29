import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';
import 'theme.dart';
import '../data/providers.dart';
import '../domain/models.dart';
import '../services/android_notification_service.dart';
import '../services/ios_notification_service.dart';
import '../services/reminder_notifications.dart';

class WaterApp extends ConsumerStatefulWidget {
  const WaterApp({super.key, this.initialNotificationAction});

  final Map<String, dynamic>? initialNotificationAction;

  @override
  ConsumerState<WaterApp> createState() => _WaterAppState();
}

class _WaterAppState extends ConsumerState<WaterApp> {
  @override
  void initState() {
    super.initState();
    final initial = widget.initialNotificationAction;
    if (initial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _handleAction(initial);
        }
      });
    }
  }

  Future<void> _handleAction(Map<String, dynamic> action) async {
    final payload = action['payload'];
    if (payload is! String || payload.isEmpty) {
      throw StateError('Notification is missing its reminder ID.');
    }
    final decoded = jsonDecode(payload);
    if (decoded is! Map<String, dynamic> || decoded['reminderId'] is! String) {
      throw StateError('Notification has an invalid reminder ID.');
    }
    final reminderId = decoded['reminderId'] as String;
    final settings = await ref.read(scheduleSettingsProvider.future);
    final coordinator = ref.read(schedulingCoordinatorProvider);
    final router = ref.read(appRouterProvider);
    if (action['action'] == 'complete') {
      final completed = await coordinator.complete(
        settings: settings,
        eventId: reminderId,
      );
      if (completed) {
        final state = await ref.read(databaseProvider).getReminderState();
        if (state == null) {
          throw StateError('Reminder state was not saved.');
        }
        await ref.read(reminderNotificationSyncProvider)(state);
        ref.invalidate(hydrationEventsProvider);
      }
      await clearReminderLockScreen();
      router.go('/dashboard');
    } else {
      final delivered = await coordinator.deliver(
        settings: settings,
        reminderId: reminderId,
      );
      if (action['action'] == 'snooze') {
        if (delivered.status != ReminderStatus.snoozed &&
            delivered.status != ReminderStatus.repeatedSnooze) {
          final state = await coordinator.snooze(settings: settings);
          await ref.read(reminderNotificationSyncProvider)(state);
        }
        await clearReminderLockScreen();
        router.go('/dashboard');
      } else {
        router.go('/reminder');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    ref.listen<AsyncValue<Map<String, dynamic>>>(
      androidNotificationActionsProvider,
      (previous, next) {
        next.whenData(_handleAction);
      },
    );
    ref.listen<AsyncValue<Map<String, dynamic>>>(
      iosNotificationActionsProvider,
      (previous, next) {
        next.whenData(_handleAction);
      },
    );
    return MaterialApp.router(
      title: 'Water',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      routerConfig: router,
    );
  }
}
