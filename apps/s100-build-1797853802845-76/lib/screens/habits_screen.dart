import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state_card.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  void _deleteHabit(BuildContext context, Habit habit) {
    final index = store.habits.indexWhere((item) => item.id == habit.id);
    if (index < 0) {
      return;
    }
    HapticFeedback.mediumImpact();
    final removed = store.removeHabit(habit.id);
    if (removed == null) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} removed.'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(removed, index),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final habits = store.habits;
        return CustomScrollView(
          slivers: [
            const SliverAppBar.medium(title: Text('Your habits')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              sliver: SliverToBoxAdapter(
                child: Text(
                  'Manage the habits that make up your day.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            if (habits.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                sliver: SliverToBoxAdapter(
                  child: EmptyStateCard(
                    icon: Icons.rule_rounded,
                    title: 'No habits yet',
                    message:
                        'Your daily checklist is empty. Add the first habit you want to build.',
                    actionLabel: 'Create a habit',
                    onAction: onAddHabit,
                  ),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.builder(
                  itemCount: habits.length,
                  itemBuilder: (context, index) {
                    final habit = habits[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _HabitManageCard(
                        habit: habit,
                        today: store.today,
                        weeklyRate: store.weeklyRateFor(habit),
                        onDelete: () => _deleteHabit(context, habit),
                      ),
                    );
                  },
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                sliver: SliverToBoxAdapter(
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onAddHabit,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add habit'),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({
    required this.habit,
    required this.today,
    required this.weeklyRate,
    required this.onDelete,
  });

  final Habit habit;
  final DateTime today;
  final double weeklyRate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = habitColor(habit.colorSeed);
    final done = habit.isDone(today);
    final weekly = habit.completionsInLast(today, 7);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: accent.withValues(
                  alpha: theme.brightness == Brightness.dark ? 0.3 : 0.14,
                ),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: FittedBox(
                  child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  done ? 'Done today' : 'Not done yet today',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: done
                        ? theme.extension<AppSemanticColors>()?.success
                        : scheme.onSurfaceVariant,
                    fontWeight: done ? FontWeight.w600 : null,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: weeklyRate,
                    minHeight: 6,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$weekly of 7 days this week · ${habit.completedDates.length} total check-ins',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            tooltip: 'Delete ${habit.name}',
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
    );
  }
}
