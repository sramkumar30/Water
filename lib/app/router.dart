import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/providers.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/setup/setup_screen.dart';
import '../features/reminder/ripple_reminder_screen.dart';
import '../features/statistics/statistics_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/setup',
    redirect: (context, state) async {
      final setupCompleted = await ref.read(setupCompletedProvider.future);
      if (!setupCompleted && state.matchedLocation != '/setup') {
        return '/setup';
      }
      if (setupCompleted && state.matchedLocation == '/setup') {
        return '/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/setup', builder: (context, state) => const SetupScreen()),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/reminder',
        builder: (context, state) => const RippleReminderScreen(),
      ),
      GoRoute(
        path: '/statistics',
        builder: (context, state) => const StatisticsScreen(),
      ),
    ],
  );
});
