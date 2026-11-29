import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../services/reminder_notifications.dart';
import '../../services/android_notification_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _initialized = false;
  late int _wakeMinutes;
  late int _sleepMinutes;
  late int _intervalMinutes;
  late int _dailyGoal;
  late int _postThirdSnoozeBehavior;

  Future<void> _initialize(ScheduleSettings value) async {
    if (_initialized) return;
    _wakeMinutes = value.wakeMinutes;
    _sleepMinutes = value.sleepMinutes;
    _intervalMinutes = value.intervalMinutes;
    _dailyGoal = value.dailyGoal;
    _postThirdSnoozeBehavior = value.postThirdSnoozeBehavior.index;
    _initialized = true;
  }

  Future<void> _pickTime(bool wake) async {
    final initial = TimeOfDay(
      hour: (wake ? _wakeMinutes : _sleepMinutes) ~/ 60,
      minute: (wake ? _wakeMinutes : _sleepMinutes) % 60,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      setState(() {
        if (wake) {
          _wakeMinutes = picked.hour * 60 + picked.minute;
        } else {
          _sleepMinutes = picked.hour * 60 + picked.minute;
        }
      });
    }
  }

  Future<void> _save() async {
    if (_wakeMinutes == _sleepMinutes ||
        _intervalMinutes < 30 ||
        _intervalMinutes > 240 ||
        _intervalMinutes % 30 != 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Check your schedule and reminder interval.'),
        ),
      );
      return;
    }
    await ref
        .read(databaseProvider)
        .saveSettings(
          wakeMinutes: _wakeMinutes,
          sleepMinutes: _sleepMinutes,
          intervalMinutes: _intervalMinutes,
          dailyGoal: _dailyGoal,
          postThirdSnoozeBehavior: _postThirdSnoozeBehavior,
          timezoneId: DateTime.now().timeZoneName,
        );
    ref.invalidate(scheduleSettingsProvider);
    ref.invalidate(hydrationEventsProvider);
    final settings = await ref.read(scheduleSettingsProvider.future);
    final state = await ref
        .read(schedulingCoordinatorProvider)
        .schedule(settings: settings);
    await ref.read(reminderNotificationSyncProvider)(state);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Settings saved')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(scheduleSettingsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: settings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('$error')),
        data: (value) {
          _initialize(value);
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Wake time'),
                subtitle: Text(_formatMinutes(_wakeMinutes)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _pickTime(true),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Sleep time'),
                subtitle: Text(_formatMinutes(_sleepMinutes)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _pickTime(false),
              ),
              DropdownButtonFormField<int>(
                initialValue: _intervalMinutes,
                decoration: const InputDecoration(
                  labelText: 'Reminder interval',
                ),
                items: const [
                  DropdownMenuItem(value: 30, child: Text('Every 30 minutes')),
                  DropdownMenuItem(value: 60, child: Text('Every 1 hour')),
                  DropdownMenuItem(value: 90, child: Text('Every 90 minutes')),
                  DropdownMenuItem(value: 120, child: Text('Every 2 hours')),
                  DropdownMenuItem(value: 180, child: Text('Every 3 hours')),
                  DropdownMenuItem(value: 240, child: Text('Every 4 hours')),
                ],
                onChanged: (next) =>
                    setState(() => _intervalMinutes = next ?? 120),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: _dailyGoal,
                decoration: const InputDecoration(
                  labelText: 'Daily event goal',
                ),
                items: List.generate(
                  17,
                  (index) => DropdownMenuItem(
                    value: index + 4,
                    child: Text('${index + 4} hydration events'),
                  ),
                ),
                onChanged: (next) => setState(() => _dailyGoal = next ?? 8),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: _postThirdSnoozeBehavior,
                decoration: const InputDecoration(
                  labelText: 'Post-third-snooze behavior',
                ),
                items: const [
                  DropdownMenuItem(
                    value: 0,
                    child: Text('Continue every 5 minutes'),
                  ),
                  DropdownMenuItem(
                    value: 1,
                    child: Text('Stop until next interval'),
                  ),
                ],
                onChanged: (next) =>
                    setState(() => _postThirdSnoozeBehavior = next ?? 0),
              ),
              const SizedBox(height: 24),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'If reminders are not appearing, enable notifications in system settings and allow exact alarms on Android.',
                  ),
                ),
              ),
              if (defaultTargetPlatform == TargetPlatform.android)
                TextButton(
                  onPressed: () async {
                    final granted = await AndroidNotificationService.instance
                        .requestFullScreenIntentPermission();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            granted ? 'Full-screen reminders are enabled.' : 'Allow full-screen reminders in system settings.',
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('Enable full-screen reminders'),
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _save,
                child: const Text('Save settings'),
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatMinutes(int minutes) {
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    final suffix = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '$displayHour:${minute.toString().padLeft(2, '0')} $suffix';
  }
}
