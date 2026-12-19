import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  void _toggle(BuildContext context, Habit habit, DateTime today) {
    HapticFeedback.selectionClick();
    store.toggleHabit(habit.id, today);
  }

  void _dismiss(BuildContext context, Habit habit) {
    final Habit? removed = store.removeHabit(habit.id);
    if (removed == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed ${removed.name}'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(removed),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, Widget? child) {
        final DateTime today = DateTime.now();
        final List<Habit> habits = store.habits;

        if (habits.isEmpty) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 48, 16, 24),
            children: <Widget>[
              EmptyState(
                icon: Icons.checklist_rounded,
                title: 'A clear day ahead',
                message:
                    'Add your first habit and start a simple daily checklist.',
                action: FilledButton.icon(
                  onPressed: () => addHabitFlow(context, store),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add your first habit'),
                ),
              ),
            ],
          );
        }

        final int doneToday = store.completedOn(today);
        final int total = habits.length;
        final double progress = total == 0 ? 0 : doneToday / total;
        final String message;
        if (doneToday == total) {
          message = 'All habits checked off. Lovely work.';
        } else if (doneToday == 0) {
          message = 'A fresh day. Check off your first habit.';
        } else {
          message = '$doneToday of $total done. Keep the rhythm going.';
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: <Widget>[
            _TodaySummaryCard(
              today: today,
              progress: progress,
              message: message,
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      "Today's checklist",
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$doneToday of $total done',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            for (int index = 0; index < habits.length; index++) ...<Widget>[
              if (index > 0) const SizedBox(height: 8),
              HabitTile(
                habit: habits[index],
                isCompleted: habits[index].isCompletedOn(today),
                streak: habits[index].currentStreak(today),
                onToggle: () => _toggle(context, habits[index], today),
                onDismissed: () => _dismiss(context, habits[index]),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => addHabitFlow(context, store),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add habit'),
            ),
          ],
        );
      },
    );
  }
}

class _TodaySummaryCard extends StatelessWidget {
  const _TodaySummaryCard({
    required this.today,
    required this.progress,
    required this.message,
  });

  final DateTime today;
  final double progress;
  final String message;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool allDone = progress >= 1;
    final Color ringColor = allDone ? successColor(scheme) : scheme.primary;
    final int percent = (progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'DAILY CHECK-IN',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  prettyDate(today),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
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
              ],
            ),
          ),
          const SizedBox(width: 16),
          ProgressRing(
            progress: progress,
            size: 84,
            strokeWidth: 9,
            color: ringColor,
            semanticLabel: 'Today: $percent percent of habits complete',
          ),
        ],
      ),
    );
  }
}
