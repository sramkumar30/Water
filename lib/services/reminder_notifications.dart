import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models.dart';
import 'android_notification_service.dart';
import 'ios_notification_service.dart';

const reminderNotificationId = 1001;
const _lockScreenChannel = MethodChannel('water_app/lock_screen');

typedef ReminderNotificationSync = Future<void> Function(ReminderState state);

final reminderNotificationSyncProvider = Provider<ReminderNotificationSync>(
  (ref) => syncReminderNotification,
);

Future<void> syncReminderNotification(ReminderState state) async {
  final next = state.nextScheduledAtUtc;
  if (next == null) {
    throw StateError('Cannot schedule a reminder without a scheduled time.');
  }
  final level = state.status == ReminderStatus.snoozed
      ? (state.escalationLevel + 1).clamp(1, 3)
      : 1;
  if (defaultTargetPlatform == TargetPlatform.android) {
    final service = AndroidNotificationService.instance;
    await service.cancelAll();
    await service.schedule(
      id: reminderNotificationId,
      at: next,
      escalationLevel: level,
    );
  } else if (defaultTargetPlatform == TargetPlatform.iOS) {
    final service = IOSNotificationService.instance;
    await service.cancelAll();
    await service.schedule(
      id: reminderNotificationId,
      at: next,
      escalationLevel: level,
    );
  } else {
    throw UnsupportedError('Reminder notifications require Android or iOS.');
  }
}

Future<void> clearReminderLockScreen() async {
  if (defaultTargetPlatform == TargetPlatform.android) {
    await _lockScreenChannel.invokeMethod<void>('clear');
  }
}
