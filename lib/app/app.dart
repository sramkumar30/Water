import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';
import 'theme.dart';
import '../data/providers.dart';
import '../services/android_notification_service.dart';
import '../services/ios_notification_service.dart';

class WaterApp extends ConsumerWidget {
  const WaterApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    ref.listen<AsyncValue<Map<String, dynamic>>>(
      androidNotificationActionsProvider,
      (previous, next) {
        next.whenData((action) async {
          final settings = await ref.read(scheduleSettingsProvider.future);
          final coordinator = ref.read(schedulingCoordinatorProvider);
          if (action['action'] == 'complete') {
            await coordinator.complete(
              settings: settings,
              eventId: 'foreground-${DateTime.now().microsecondsSinceEpoch}',
            );
            router.go('/dashboard');
          } else if (action['action'] == 'snooze') {
            await coordinator.snooze(settings: settings);
            router.go('/reminder');
          } else {
            router.go('/reminder');
          }
        });
      },
    );
    ref.listen<AsyncValue<Map<String, dynamic>>>(
      iosNotificationActionsProvider,
      (previous, next) {
        next.whenData((action) async {
          final settings = await ref.read(scheduleSettingsProvider.future);
          final coordinator = ref.read(schedulingCoordinatorProvider);
          if (action['action'] == 'complete') {
            await coordinator.complete(
              settings: settings,
              eventId:
                  'foreground-ios-${DateTime.now().microsecondsSinceEpoch}',
            );
            router.go('/dashboard');
          } else if (action['action'] == 'snooze') {
            await coordinator.snooze(settings: settings);
            router.go('/reminder');
          } else {
            router.go('/reminder');
          }
        });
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
