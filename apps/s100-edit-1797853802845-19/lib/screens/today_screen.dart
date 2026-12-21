import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
    required this.onOpenProgress,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;
  final VoidCallback onOpenProgress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final done = store.completedTodayCount;
    final total = habits.length;
    final allDone = store.isTodayComplete;

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar.large(
          title: const Text('Stress 19'),
          backgroundColor: scheme.surface,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate(
              <Widget>[
                if (habits.isEmpty)
                  EmptyState(
                    icon: Icons.spa_outlined,
                    title: 'Start with one small habit',
                    message:
                        'A short daily checklist can help you feel more grounded.',
                    actionLabel: 'Add your first habit',
                    onAction: onAddHabit,
                  )
                else ...<Widget>[
                  _TodaySummary(
                    date: store.today,
                    done: done,
                    total: total,
                    allDone: allDone,
                    onOpenProgress: onOpenProgress,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Daily checklist',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      Text(
                        '$done of $total',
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
                      child: HabitTile(
                        key: ValueKey<String>(habit.id),
                        habit: habit,
                        completed: store.isCompleted(habit),
                        streak: store.currentStreak(habit),
                        onToggle: () {
                          HapticFeedback.selectionClick();
                          store.toggle(habit);
                        },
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

class _TodaySummary extends StatelessWidget {
  const _TodaySummary({
    required this.date,
    required this.done,
    required this.total,
    required this.allDone,
    required this.onOpenProgress,
  });

  final DateTime date;
  final int done;
  final int total;
  final bool allDone;
  final VoidCallback onOpenProgress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final success = context.semanticColors;
    final ratio = total == 0 ? 0.0 : done / total;
    final message = allDone
        ? 'Everything is checked off. Take a breath.'
        : done == 0
            ? 'One small check is enough to begin.'
            : '${total - done} left for a calm, complete day.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          Semantics(
            label: '$done of $total habits complete today',
            child: ExcludeSemantics(
              child: SizedBox(
                width: 92,
                height: 92,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: ratio,
                        strokeWidth: 9,
                        strokeCap: StrokeCap.round,
                        backgroundColor: scheme.surfaceContainerHighest,
                        color: allDone ? success.success : scheme.primary,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text('$done/$total', style: theme.textTheme.titleLarge),
                        Text(
                          'today',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  longDate(date),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  allDone ? 'All done for today' : '$done of $total checked in',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                TextButton(
                  onPressed: onOpenProgress,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                  ),
                  child: const Text('View progress'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
