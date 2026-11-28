import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';

import 'package:water_app/app/app.dart';
import 'package:water_app/data/database.dart';
import 'package:water_app/data/providers.dart';
import 'package:water_app/domain/models.dart';
import 'package:water_app/features/dashboard/dashboard_screen.dart';
import 'package:water_app/features/settings/settings_screen.dart';
import 'package:water_app/features/setup/setup_screen.dart';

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
    addTearDown(database.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Every 2 hours'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Every 90 minutes').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save settings'));
    await tester.tap(find.text('Save settings'));
    await tester.pumpAndSettle();
    expect((await database.getSettings())?.intervalMinutes, 90);
  });
}
