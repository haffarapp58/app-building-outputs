import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/streak_pill.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({
    super.key,
    required this.store,
    required this.onManageHabits,
  });

  final HabitStore store;
  final VoidCallback onManageHabits;

  static const List<String> _weekdayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (store.isEmpty) {
      return _EmptyInsights(onManageHabits: onManageHabits);
    }

    final today = DateTime.now();
    final days = store.recentDays(7, today);
    final weekly = store.weeklyCompletion(today);
    final perfectDays = store.perfectDays(today);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Card(
          color: scheme.surfaceContainerHigh,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Last 7 days',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${(weekly * 100).round()}%',
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          'of habits completed',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: weekly,
                    minHeight: 8,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: weekly >= 1 ? context.semantics.success : scheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _StatBlock(
                        icon: Icons.verified_rounded,
                        value: '$perfectDays',
                        label: perfectDays == 1 ? 'Perfect day' : 'Perfect days',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatBlock(
                        icon: Icons.task_alt_rounded,
                        value: '${store.totalCompletions}',
                        label: 'Total check-ins',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'This week',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
            child: Row(
              children: [
                for (final day in days)
                  Expanded(
                    child: _DayColumn(
                      day: day,
                      initial: _weekdayInitials[day.weekday - 1],
                      ratio: store.progressFor(day),
                      done: store.completedCount(day),
                      total: store.habits.length,
                      isToday: DateUtils.isSameDay(day, today),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Habit streaks',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        for (final habit in store.habits)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _HabitWeekCard(
              habit: habit,
              days: days,
              store: store,
              weekdayInitials: _weekdayInitials,
            ),
          ),
        const SizedBox(height: 4),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onManageHabits,
            icon: const Icon(Icons.tune_rounded),
            label: const Text('Manage habits'),
          ),
        ),
      ],
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: scheme.primary),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _DayColumn extends StatelessWidget {
  const _DayColumn({
    required this.day,
    required this.initial,
    required this.ratio,
    required this.done,
    required this.total,
    required this.isToday,
  });

  final DateTime day;
  final String initial;
  final double ratio;
  final int done;
  final int total;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = context.semantics;
    final complete = ratio >= 1;
    final percent = (ratio * 100).round();

    return Semantics(
      label: '$initial ${day.day}: $done of $total habits done${isToday ? ', today' : ''}',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            initial,
            style: theme.textTheme.labelMedium?.copyWith(
              color: isToday ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 36,
            height: 36,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(
                    value: ratio,
                    strokeWidth: 4,
                    strokeCap: StrokeCap.round,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: complete ? semantics.success : scheme.primary,
                  ),
                ),
                if (complete)
                  Icon(Icons.check_rounded, size: 16, color: semantics.success)
                else
                  Text(
                    '${percent > 0 ? percent : day.day}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: percent > 0 ? scheme.onSurface : scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isToday ? scheme.primary : Colors.transparent,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitWeekCard extends StatelessWidget {
  const _HabitWeekCard({
    required this.habit,
    required this.days,
    required this.store,
    required this.weekdayInitials,
  });

  final Habit habit;
  final List<DateTime> days;
  final HabitStore store;
  final List<String> weekdayInitials;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = context.semantics;
    final streak = store.currentStreak(habit);
    final completed = days.where((day) => store.isDone(habit, day)).length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(habit.icon, size: 20, color: scheme.onSurfaceVariant),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    habit.title,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 8),
                StreakPill(days: streak, compact: true),
              ],
            ),
            const SizedBox(height: 14),
            Semantics(
              label: '${habit.title}: $completed of 7 days done',
              excludeSemantics: true,
              child: Row(
                children: [
                  for (final day in days)
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            weekdayInitials[day.weekday - 1],
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: store.isDone(habit, day) ? semantics.success : Colors.transparent,
                              border: Border.all(
                                color: store.isDone(habit, day) ? semantics.success : scheme.outline,
                                width: 1.5,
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

class _EmptyInsights extends StatelessWidget {
  const _EmptyInsights({required this.onManageHabits});

  final VoidCallback onManageHabits;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.insights_rounded, size: 36, color: scheme.onSecondaryContainer),
                ),
                const SizedBox(height: 20),
                Text(
                  'Insights appear here',
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Once you add habits and check them off, you will see your weekly rhythm and streaks.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: onManageHabits,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add your first habit'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
