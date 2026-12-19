import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_check_tile.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());

    if (store.isEmpty) {
      return EmptyState(
        icon: Icons.checklist_rounded,
        title: 'Start your first habit',
        message: 'Pick one small thing to do today and build from there.',
        actionLabel: 'Create a habit',
        onAction: onAddHabit,
      );
    }

    final done = store.doneCount(today);
    final total = store.total;
    final progress = store.progress(today);
    final bestStreak = store.bestStreak(today);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            children: [
              _SummaryCard(
                done: done,
                total: total,
                progress: progress,
                bestStreak: bestStreak,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      "Today's checklist",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  Text(
                    '$done of $total',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              for (final habit in store.habits)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: HabitCheckTile(
                    habit: habit,
                    day: today,
                    onToggle: () => store.toggleDone(habit, today),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: FilledButton.icon(
            onPressed: onAddHabit,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add habit'),
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.done,
    required this.total,
    required this.progress,
    required this.bestStreak,
  });

  final int done;
  final int total;
  final double progress;
  final int bestStreak;

  String get _message {
    if (progress >= 1) return 'All done. Lovely work today.';
    if (progress >= 0.5) return 'Good pace. Keep the momentum going.';
    if (progress > 0) return 'A little progress still counts.';
    return 'A fresh start. Pick one habit to begin.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final appColors = theme.extension<AppColors>();
    final complete = progress >= 1;

    return Card(
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            ProgressRing(progress: progress),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$done of $total habits complete',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: complete
                          ? (appColors?.successContainer ??
                              scheme.secondaryContainer)
                          : scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.local_fire_department_rounded,
                          size: 18,
                          color: complete
                              ? (appColors?.onSuccessContainer ??
                                  scheme.onSecondaryContainer)
                              : scheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            bestStreak == 1
                                ? '1 day best streak'
                                : '$bestStreak day best streak',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: complete
                                  ? (appColors?.onSuccessContainer ??
                                      scheme.onSecondaryContainer)
                                  : scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
