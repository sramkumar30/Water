import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers.dart';

class RippleReminderScreen extends ConsumerStatefulWidget {
  const RippleReminderScreen({super.key});

  @override
  ConsumerState<RippleReminderScreen> createState() =>
      _RippleReminderScreenState();
}

class _RippleReminderScreenState extends ConsumerState<RippleReminderScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hydration reminder'),
        leading: IconButton(
          tooltip: 'Close',
          onPressed: () => context.go('/dashboard'),
          icon: const Icon(Icons.close),
        ),
      ),
      body: Center(
        child: Semantics(
          label: 'Time to drink water',
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 220,
                  height: 220,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      final scale = reduceMotion
                          ? 1.0
                          : 0.82 + (_controller.value * 0.18);
                      return Transform.scale(
                        scale: scale,
                        child: DecoratedBox(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF64B5F6),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.water_drop,
                              size: 72,
                              color: Theme.of(context).colorScheme.onPrimary,
                              semanticLabel: 'Water drop',
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Time to Hydrate',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () async {
                    final settings = await ref.read(
                      scheduleSettingsProvider.future,
                    );
                    await ref
                        .read(schedulingCoordinatorProvider)
                        .complete(
                          settings: settings,
                          eventId:
                              'ripple-${DateTime.now().microsecondsSinceEpoch}',
                        );
                    if (context.mounted) {
                      context.go('/dashboard');
                    }
                  },
                  icon: const Icon(Icons.check),
                  label: const Text('Drank Water'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
