import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(scheduleSettingsProvider);
    final eventsAsync = ref.watch(hydrationEventsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('$error')),
        data: (settings) => eventsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('$error')),
          data: (events) {
            final now = DateTime.now();
            final today = DateTime(now.year, now.month, now.day);
            final weekStart = today.subtract(Duration(days: today.weekday - 1));
            final monthStart = DateTime(now.year, now.month);

            int countSince(DateTime start) => events.where((event) {
              final local = event.occurredAtUtc.toLocal();
              final day = DateTime(local.year, local.month, local.day);
              return !day.isBefore(start) && !day.isAfter(today);
            }).length;

            final daily = countSince(today);
            final weekly = countSince(weekStart);
            final monthly = countSince(monthStart);

            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                _StatCard(
                  title: 'Today',
                  value: '$daily',
                  detail: 'of ${settings.dailyGoal} hydration events',
                  progress: (daily / settings.dailyGoal).clamp(0.0, 1.0),
                ),
                _StatCard(
                  title: 'This week',
                  value: '$weekly',
                  detail: 'hydration events',
                  progress: (weekly / (settings.dailyGoal * (today.weekday)))
                      .clamp(0.0, 1.0),
                ),
                _StatCard(
                  title: 'This month',
                  value: '$monthly',
                  detail: 'hydration events',
                  progress: (monthly / (settings.dailyGoal * today.day)).clamp(
                    0.0,
                    1.0,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.detail,
    required this.progress,
  });

  final String title;
  final String value;
  final String detail;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.displaySmall),
            Text(detail),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progress,
              semanticsLabel: '$title hydration progress',
            ),
          ],
        ),
      ),
    );
  }
}
