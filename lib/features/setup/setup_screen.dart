import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers.dart';
import '../../services/reminder_notifications.dart';

class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  TimeOfDay wakeTime = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay sleepTime = const TimeOfDay(hour: 23, minute: 0);
  int intervalMinutes = 120;
  int dailyGoal = 8;

  Future<void> _pickTime(bool wake) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: wake ? wakeTime : sleepTime,
    );
    if (picked != null) {
      setState(() {
        if (wake) {
          wakeTime = picked;
        } else {
          sleepTime = picked;
        }
      });
    }
  }

  Future<void> _save() async {
    final validation =
        intervalMinutes < 30 ||
        intervalMinutes > 240 ||
        intervalMinutes % 30 != 0;
    if (validation || wakeTime == sleepTime) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Choose different wake and sleep times and a valid interval.',
          ),
        ),
      );
      return;
    }
    final database = ref.read(databaseProvider);
    await database.saveSettings(
      wakeMinutes: wakeTime.hour * 60 + wakeTime.minute,
      sleepMinutes: sleepTime.hour * 60 + sleepTime.minute,
      intervalMinutes: intervalMinutes,
      dailyGoal: dailyGoal,
      postThirdSnoozeBehavior: 0,
      timezoneId: DateTime.now().timeZoneName,
    );
    await database.completeSetup();
    ref.invalidate(scheduleSettingsProvider);
    final settings = await ref.read(scheduleSettingsProvider.future);
    final coordinator = ref.read(schedulingCoordinatorProvider);
    final state = await coordinator.schedule(settings: settings);
    await ref.read(reminderNotificationSyncProvider)(state);
    ref.invalidate(scheduleSettingsProvider);
    ref.invalidate(setupCompletedProvider);
    if (mounted) {
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Set up Water')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Text(
                  'Build a hydration rhythm',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 24),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Wake time'),
                  trailing: Text(wakeTime.format(context)),
                  onTap: () => _pickTime(true),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Sleep time'),
                  trailing: Text(sleepTime.format(context)),
                  onTap: () => _pickTime(false),
                ),
                DropdownButtonFormField<int>(
                  initialValue: intervalMinutes,
                  decoration: const InputDecoration(
                    labelText: 'Reminder interval',
                  ),
                  items: const [
                    DropdownMenuItem(value: 60, child: Text('Every 1 hour')),
                    DropdownMenuItem(
                      value: 90,
                      child: Text('Every 90 minutes'),
                    ),
                    DropdownMenuItem(value: 120, child: Text('Every 2 hours')),
                    DropdownMenuItem(value: 180, child: Text('Every 3 hours')),
                  ],
                  onChanged: (value) => setState(() {
                    intervalMinutes = value ?? 120;
                  }),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  initialValue: dailyGoal,
                  decoration: const InputDecoration(
                    labelText: 'Daily event goal',
                  ),
                  items: List.generate(
                    13,
                    (index) => DropdownMenuItem(
                      value: index + 4,
                      child: Text('${index + 4} hydration events'),
                    ),
                  ),
                  onChanged: (value) => setState(() {
                    dailyGoal = value ?? 8;
                  }),
                ),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: _save,
                  child: const Text('Save and start'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
