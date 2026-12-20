import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.store});

  final HabitStore store;

  void _deleteHabit(BuildContext context, Habit habit) {
    final int index = store.indexOf(habit);
    if (index < 0) {
      return;
    }
    store.removeHabit(habit);
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${habit.name} removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.restoreHabit(habit, index),
        ),
      ),
    );
  }

  Future<void> _resetToday(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Reset today?'),
          content: const Text(
            'This clears every check mark for today. Your streaks from earlier days stay intact.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      store.resetToday();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Today\u2019s checklist reset')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = store.habits;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: <Widget>[
        Text(
          'Your habits',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Manage what appears on your daily checklist.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          clipBehavior: Clip.antiAlias,
          child: habits.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'No habits yet. Add one from the Today tab.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                )
              : Column(
                  children: <Widget>[
                    for (var i = 0; i < habits.length; i++) ...<Widget>[
                      if (i > 0)
                        const Divider(height: 1, indent: 20, endIndent: 20),
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              habits[i].color.withValues(alpha: 0.16),
                          foregroundColor: habits[i].color,
                          child: Icon(habits[i].icon, size: 22),
                        ),
                        title: Text(
                          habits[i].name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          '${habits[i].currentStreak(store.today)} day streak',
                        ),
                        trailing: IconButton(
                          tooltip: 'Remove ${habits[i].name}',
                          onPressed: () => _deleteHabit(context, habits[i]),
                          icon: Icon(
                            Icons.delete_outline,
                            color: scheme.error,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
        ),
        const SizedBox(height: 28),
        Text(
          'Daily reset',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Start the day over without losing your history.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _resetToday(context),
            icon: const Icon(Icons.restart_alt),
            label: const Text('Reset today\u2019s checklist'),
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'About',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: <Widget>[
              ListTile(
                leading: Icon(Icons.check_circle, color: scheme.primary),
                title: const Text('Load 31-1'),
                subtitle: const Text(
                  'A simple daily habit tracker built around a checklist.',
                ),
              ),
              const Divider(height: 1, indent: 20, endIndent: 20),
              ListTile(
                leading: Icon(Icons.contrast, color: scheme.primary),
                title: const Text('Appearance'),
                subtitle: const Text(
                  'Follows your system light or dark theme.',
                ),
              ),
              const Divider(height: 1, indent: 20, endIndent: 20),
              ListTile(
                leading: Icon(Icons.memory, color: scheme.primary),
                title: const Text('This session'),
                subtitle: const Text(
                  'Habits and check marks stay in memory while the app is open.',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
