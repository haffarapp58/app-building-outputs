import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../util/formats.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          _Section(
            title: 'Challenge',
            child: Column(
              children: <Widget>[
                _InfoTile(
                  icon: Icons.flag_rounded,
                  title: 'Length',
                  value: '${HabitStore.challengeLength} days',
                ),
                const Divider(height: 1),
                _InfoTile(
                  icon: Icons.calendar_today_rounded,
                  title: 'Started',
                  value: shortDate(store.startDate),
                ),
                const Divider(height: 1),
                _InfoTile(
                  icon: Icons.timelapse_rounded,
                  title: 'Current day',
                  value: 'Day ${store.dayNumber}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _Section(
            title: 'Preferences',
            child: SwitchListTile(
              value: store.hapticsEnabled,
              onChanged: (bool value) {
                store.setHapticsEnabled(value);
                if (value) HapticFeedback.selectionClick();
              },
              secondary: const Icon(Icons.vibration_rounded),
              title: const Text('Haptic feedback'),
              subtitle: const Text(
                'A gentle tap when you check off a habit.',
              ),
            ),
          ),
          const SizedBox(height: 20),
          _Section(
            title: 'Your data',
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.cleaning_services_rounded),
                  title: const Text("Clear today's checklist"),
                  subtitle: const Text('Unchecks everything for today only.'),
                  onTap: () => _confirmClearToday(context, store),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restart_alt_rounded),
                  title: const Text('Restart the 75 days'),
                  subtitle: const Text(
                    'Clears all progress and starts again at day 1.',
                  ),
                  onTap: () => _confirmRestart(context, store),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Card(
            color: scheme.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.self_improvement_rounded,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Stress 75',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'A calm daily checklist for a 75-day reset. Habits and check-ins reset when the app restarts.',
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClearToday(
    BuildContext context,
    HabitStore store,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text("Clear today's checklist?"),
          content: const Text(
            'Every habit will be unchecked for today. Your earlier days stay as they are.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Clear'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;
    store.clearToday();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Today's checklist cleared")),
    );
  }

  Future<void> _confirmRestart(
    BuildContext context,
    HabitStore store,
  ) async {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Restart the 75 days?'),
          content: const Text(
            'This clears every check-in and starts the challenge again at day 1. Your habits stay in the list.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Restart'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;
    store.restartChallenge();
    if (store.hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Challenge restarted at day 1')),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: textTheme.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Card(
          color: scheme.surfaceContainerLow,
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: Text(
        value,
        style: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
