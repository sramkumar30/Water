import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';

import 'package:water_app/app/app.dart';
import 'package:water_app/data/database.dart';
import 'package:water_app/data/providers.dart';
import 'package:water_app/domain/models.dart';
import 'package:water_app/domain/scheduling_coordinator.dart';
import 'package:water_app/features/dashboard/dashboard_screen.dart';
import 'package:water_app/features/settings/settings_screen.dart';
import 'package:water_app/features/setup/setup_screen.dart';
import 'package:water_app/services/reminder_notifications.dart';
import 'package:water_app/services/android_notification_service.dart';

void main() {
  testWidgets('Shows first-run setup', (WidgetTester tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: const WaterApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Set up Water'), findsOneWidget);
  });

  testWidgets('Next reminder follows phone time format', (tester) async {
    const settings = ScheduleSettings(
      wakeMinutes: 23 * 60,
      sleepMinutes: 23 * 60 + 1,
      intervalMinutes: 120,
      dailyGoal: 8,
      postThirdSnoozeBehavior: PostThirdSnoozeBehavior.continueEveryFiveMinutes,
      timezoneId: 'UTC',
    );

    Future<void> showDashboard(bool use24Hours) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            scheduleSettingsProvider.overrideWith((ref) async => settings),
            hydrationEventsProvider.overrideWith((ref) async => []),
            reminderStateProvider.overrideWith(
              (ref) => Stream.value(
                ReminderState(
                  nextScheduledAtUtc: DateTime(2026, 1, 15, 23).toUtc(),
                  escalationLevel: 0,
                  snoozedUntilUtc: null,
                  activeReminderId: null,
                  status: ReminderStatus.scheduled,
                ),
              ),
            ),
          ],
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(alwaysUse24HourFormat: use24Hours),
              child: child!,
            ),
            home: const DashboardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await showDashboard(false);
    expect(find.text('Next reminder at 11:00 PM'), findsOneWidget);
    await showDashboard(true);
    expect(find.text('Next reminder at 23:00'), findsOneWidget);
  }, semanticsEnabled: false);

  testWidgets('Setup offers a 90-minute interval', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: SetupScreen())),
    );
    await tester.tap(find.text('Every 2 hours'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Every 90 minutes').last);
    await tester.pumpAndSettle();
    expect(find.text('Every 90 minutes'), findsOneWidget);
  });

  testWidgets('Settings saves a 90-minute interval', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    ReminderState? scheduled;
    addTearDown(database.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          reminderNotificationSyncProvider.overrideWithValue((state) async {
            scheduled = state;
          }),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Every 2 hours'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Every 90 minutes').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Save settings'), 200);
    await tester.tap(find.text('Save settings'));
    await tester.pumpAndSettle();
    expect((await database.getSettings())?.intervalMinutes, 90);
    expect(scheduled?.nextScheduledAtUtc, isNotNull);
    expect(
      scheduled?.nextScheduledAtUtc,
      (await database.getReminderState())?.nextScheduledAtUtc,
    );
  });

  testWidgets('Notification opens reminder, snoozes, and completes', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final database = AppDatabase(NativeDatabase.memory());
    final actions = StreamController<Map<String, dynamic>>.broadcast();
    addTearDown(database.close);
    addTearDown(actions.close);
    const channel = MethodChannel('water_app/lock_screen');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async => null,
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      );
    });
    await database.completeSetup();
    await database.saveSettings(
      wakeMinutes: 0,
      sleepMinutes: 23 * 60 + 59,
      intervalMinutes: 120,
      dailyGoal: 8,
      postThirdSnoozeBehavior: 0,
      timezoneId: 'UTC',
    );
    final coordinator = SchedulingCoordinator(database: database);
    await coordinator.schedule(
      settings: ScheduleSettings.defaults,
      now: DateTime(2026, 1, 15, 9),
    );
    final scheduled = <ReminderState>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          reminderStateProvider.overrideWith((ref) => Stream.value(null)),
          androidNotificationActionsProvider.overrideWith(
            (ref) => actions.stream,
          ),
          reminderNotificationSyncProvider.overrideWithValue((state) async {
            scheduled.add(state);
          }),
        ],
        child: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: WaterApp(
            initialNotificationAction: {
              'action': 'open',
              'payload': jsonEncode({'reminderId': 'first'}),
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Time to Hydrate'), findsOneWidget);
    expect(find.text('Drank Water'), findsOneWidget);
    expect(find.text('Snooze'), findsOneWidget);
    expect((await database.getReminderState())?.escalationLevel, 1);

    await tester.tap(find.text('Snooze'));
    await tester.pumpAndSettle();
    expect(scheduled.last.status, ReminderStatus.snoozed);
    expect(scheduled.last.escalationLevel, 1);

    actions.add({
      'action': 'open',
      'payload': jsonEncode({'reminderId': 'second'}),
    });
    await tester.pumpAndSettle();
    expect(find.text('Time to Hydrate'), findsOneWidget);
    expect((await database.getReminderState())?.escalationLevel, 2);
    await tester.tap(find.text('Drank Water'));
    await tester.pumpAndSettle();
    expect(scheduled.last.status, ReminderStatus.scheduled);
    expect(scheduled.last.escalationLevel, 0);
    await tester.pumpWidget(const SizedBox.shrink());
  }, semanticsEnabled: false);
}
