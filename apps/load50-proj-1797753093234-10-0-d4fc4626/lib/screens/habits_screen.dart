import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/add_habit_sheet.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  void _openAddSheet(BuildContext context) {
    showHabitSheet(
      context,
      onSubmit: (String name, String emoji) {
        store.addHabit(name: name, emoji: emoji);
      },
    );
  }

  void _openEditSheet(BuildContext context, Habit habit) {
    showHabitSheet(
      context,
      habit: habit,
      onSubmit: (String name, String emoji) {
        store.updateHabit(habit.id, name: name, emoji: emoji);
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        final ColorScheme scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            '"${habit.name}" and its check history will be removed.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }
    final String removedName = habit.name;
    HapticFeedback.mediumImpact();
    store.removeHabit(habit.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('$removedName deleted')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your habits')),
      body: ListenableBuilder(
        listenable: store,
        builder: (BuildContext context, Widget? _) {
          final ThemeData theme = Theme.of(context);
          final List<Habit> habits = store.habits;

          if (habits.isEmpty) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: <Widget>[
                _HabitsEmpty(onAdd: () => _openAddSheet(context)),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: <Widget>[
              Text(
                '${habits.length} ${habits.length == 1 ? 'habit' : 'habits'} in your routine',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap a habit to edit it, or remove one you no longer need.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _openAddSheet(context),
                  icon: const Icon(Icons.add),
                  label: const Text('New habit'),
                ),
              ),
              const SizedBox(height: 24),
              for (final Habit habit in habits)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _HabitManageCard(
                    habit: habit,
                    onEdit: () => _openEditSheet(context, habit),
                    onDelete: () => _confirmDelete(context, habit),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({
    required this.habit,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int streak = habit.currentStreak();
    final int total = habit.totalCompletions;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onEdit,
        child: Semantics(
          button: true,
          label: 'Edit ${habit.name}',
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            child: Row(
              children: <Widget>[
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    habit.emoji,
                    style: const TextStyle(fontSize: 26),
                    textScaler: TextScaler.noScaling,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${streakLabel(streak)}, $total total',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: onDelete,
                  tooltip: 'Delete ${habit.name}',
                  icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HabitsEmpty extends StatelessWidget {
  const _HabitsEmpty({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          children: <Widget>[
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.playlist_add_check_circle_outlined,
                size: 40,
                color: scheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No habits yet',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add one small thing you want to repeat each day. You can change it any time.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Create a habit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
