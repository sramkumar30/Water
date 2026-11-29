import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers.dart';
import '../../services/reminder_notifications.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(scheduleSettingsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: [
          IconButton(
            tooltip: 'Statistics',
            onPressed: () => context.push('/statistics'),
            icon: const Icon(Icons.bar_chart_outlined),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            Center(child: Text('Could not load settings: $error')),
        data: (settings) {
          final progress = ref.watch(progressProvider(settings));
          final reminder = ref.watch(reminderStateProvider);
          return progress.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) =>
                Center(child: Text('Could not load progress: $error')),
            data: (value) => Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Semantics(
                          label: 'Daily hydration progress',
                          child: SizedBox(
                            width: 220,
                            height: 220,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CircularProgressIndicator(
                                  value: (value.completed / value.goal).clamp(
                                    0.0,
                                    1.0,
                                  ),
                                  strokeWidth: 14,
                                  semanticsValue:
                                      '${value.completed} of ${value.goal}',
                                ),
                                Text(
                                  '${value.completed}/${value.goal}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          '${value.currentStreak} day streak',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text('Longest streak: ${value.longestStreak} days'),
                        const SizedBox(height: 16),
                        reminder.when(
                          loading: () => const Text('Loading next reminder'),
                          error: (error, stack) =>
                              Text('Could not load next reminder: $error'),
                          data: (state) {
                            final next = state?.nextScheduledAtUtc;
                            if (next == null) {
                              return const Text('No reminder scheduled');
                            }
                            final time = TimeOfDay.fromDateTime(next.toLocal())
                                .format(context);
                            return Text('Next reminder at $time');
                          },
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: () async {
                            final coordinator = ref.read(
                              schedulingCoordinatorProvider,
                            );
                            await coordinator.complete(
                              settings: settings,
                              eventId:
                                  'manual-${DateTime.now().microsecondsSinceEpoch}',
                            );
                            final state = await ref
                                .read(databaseProvider)
                                .getReminderState();
                            if (state == null) {
                              throw StateError('Reminder state was not saved.');
                            }
                            await ref.read(reminderNotificationSyncProvider)(
                              state,
                            );
                            ref.invalidate(hydrationEventsProvider);
                          },
                          icon: const Icon(Icons.water_drop_outlined),
                          label: const Text('Drank Water'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
