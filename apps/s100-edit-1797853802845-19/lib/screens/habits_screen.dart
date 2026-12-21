import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/habit_color.dart';
import '../widgets/empty_state.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  Future<void> _confirmRemove(BuildContext context, Habit habit) async {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: Text('Remove ${habit.name}?'),
          content: const Text(
            'This clears the habit from your checklist and progress.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    store.removeHabit(habit.id);
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text('${habit.name} removed')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar.large(
          title: const Text('Habits'),
          backgroundColor: scheme.surface,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate(
              <Widget>[
                if (habits.isEmpty)
                  EmptyState(
                    icon: Icons.tune_rounded,
                    title: 'No habits yet',
                    message:
                        'Add a small daily action and it will appear on your checklist.',
                    actionLabel: 'Add your first habit',
                    onAction: onAddHabit,
                  )
                else ...<Widget>[
                  Text(
                    'Small, repeatable actions shape your day. Make this list yours.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Your habits',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      Text(
                        '${habits.length} daily',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (final habit in habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _HabitManageTile(
                        habit: habit,
                        onRemove: () => _confirmRemove(context, habit),
                      ),
                    ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onAddHabit,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add a habit'),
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

class _HabitManageTile extends StatelessWidget {
  const _HabitManageTile({required this.habit, required this.onRemove});

  final Habit habit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = habitAccent(context, habit.colorValue);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(habit.icon, color: accent, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(habit.name, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'Daily habit',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove ${habit.name}',
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline_rounded),
            color: scheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
