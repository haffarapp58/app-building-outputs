import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/habit_sheet.dart';
import '../widgets/habit_tile.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            'This removes "${habit.name}" and its check history.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(dialogContext).colorScheme.error,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && context.mounted) {
      HapticFeedback.mediumImpact();
      store.removeHabit(habit);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final habits = store.habits;
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;

        return CustomScrollView(
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Habits')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  Text(
                    'Shape the list that shapes your day.',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (habits.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: <Widget>[
                            const Text('🗒️', style: TextStyle(fontSize: 44)),
                            const SizedBox(height: 12),
                            Text(
                              'No habits to manage',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Create your first habit and it will show up on today\'s checklist.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 20),
                            FilledButton.icon(
                              onPressed: () => showHabitSheet(context, store),
                              icon: const Icon(Icons.add_rounded),
                              label: const Text('Create a habit'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...<Widget>[
                    for (final habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ManageHabitTile(
                          habit: habit,
                          streak: store.currentStreak(habit),
                          weekly: store.completedInLastDays(habit, 7),
                          onEdit: () => showHabitSheet(context, store, habit: habit),
                          onDelete: () => _confirmDelete(context, habit),
                        ),
                      ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: () => showHabitSheet(context, store),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New habit'),
                    ),
                  ],
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ManageHabitTile extends StatelessWidget {
  const _ManageHabitTile({
    required this.habit,
    required this.streak,
    required this.weekly,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final int weekly;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final streakText = streak == 0
        ? 'No streak yet'
        : '$streak day${streak == 1 ? '' : 's'} in a row';

    return Card(
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              HabitEmojiBadge(habit: habit),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$streakText · $weekly of 7 this week',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onEdit,
                tooltip: 'Edit ${habit.name}',
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                onPressed: onDelete,
                tooltip: 'Delete ${habit.name}',
                color: scheme.error,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
