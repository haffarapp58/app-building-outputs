import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store, required this.onAddHabit});

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = DateTime.now();
    final dateLabel = MaterialLocalizations.of(context).formatMediumDate(now);
    final habits = store.habits;
    final total = habits.length;
    final completed = store.completedToday;
    final progress = total == 0 ? 0.0 : completed / total;

    return ListView(
      key: const PageStorageKey<String>('today-list'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Text(
          dateLabel,
          style: theme.textTheme.labelLarge?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        _DaySummary(completed: completed, total: total, progress: progress),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(
                'Daily checklist',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (total > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$completed of $total',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (habits.isEmpty)
          EmptyState(
            icon: Icons.playlist_add_check_circle_outlined,
            title: 'A fresh checklist',
            message:
                'Add your first habit and start checking off small wins today.',
            actionLabel: 'Add a habit',
            onAction: onAddHabit,
          )
        else ...[
          for (final habit in habits)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: HabitTile(
                key: ValueKey<String>(habit.id),
                habit: habit,
                done: store.isCompleted(habit, now),
                streak: store.currentStreak(habit),
                onToggle: () => store.toggleToday(habit),
              ),
            ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onAddHabit,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add a habit'),
          ),
        ],
      ],
    );
  }
}

class _DaySummary extends StatelessWidget {
  const _DaySummary({
    required this.completed,
    required this.total,
    required this.progress,
  });

  final int completed;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final allDone = total > 0 && completed == total;
    final headline = total == 0
        ? 'Build your daily rhythm'
        : allDone
            ? 'All done for today'
            : '$completed of $total habits complete';
    final message = total == 0
        ? 'Your checklist is ready for its first habit.'
        : allDone
            ? 'A full checklist. Enjoy the momentum.'
            : completed == 0
                ? 'Check off one small win to get started.'
                : 'One check at a time. Keep going.';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Today',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Text(
                    headline,
                    key: ValueKey<String>(headline),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ProgressRing(
            progress: progress,
            size: 80,
            strokeWidth: 8,
            label: 'Today progress',
          ),
        ],
      ),
    );
  }
}
