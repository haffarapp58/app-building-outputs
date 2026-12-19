import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_sheet.dart';
import '../widgets/habit_tile.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  Future<void> _deleteHabit(BuildContext context, Habit habit) async {
    final store = AppScope.of(context);
    final index = store.habits.indexWhere((item) => item.id == habit.id);
    final removed = store.deleteHabit(habit.id);
    if (removed == null) return;

    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${removed.name} deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.restoreHabit(removed, index),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = dateOnly(DateTime.now());
    final habits = store.habits;

    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          title: const Text('Habits'),
          actions: [
            IconButton(
              tooltip: 'New habit',
              onPressed: () => showHabitSheet(context),
              icon: const Icon(Icons.add_rounded),
            ),
            const SizedBox(width: 4),
          ],
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Your routines, all in one place. Edit or remove a habit '
                  'at any time.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                if (habits.isEmpty)
                  EmptyState(
                    icon: Icons.spa_rounded,
                    title: 'No habits yet',
                    message:
                        'Add a small daily routine and it will appear on '
                        'your Today checklist.',
                    actionLabel: 'Add a habit',
                    onAction: () => showHabitSheet(context),
                  )
                else ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _InfoPill(
                        icon: Icons.repeat_rounded,
                        label:
                            '${habits.length} ${habits.length == 1 ? 'habit' : 'habits'}',
                      ),
                      _InfoPill(
                        icon: Icons.check_circle_outline_rounded,
                        label: '${store.doneToday} done today',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  for (final habit in habits)
                    HabitManageTile(
                      habit: habit,
                      today: today,
                      onEdit: () =>
                          showHabitSheet(context, habit: habit),
                      onDelete: () => _deleteHabit(context, habit),
                    ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => showHabitSheet(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New habit'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
