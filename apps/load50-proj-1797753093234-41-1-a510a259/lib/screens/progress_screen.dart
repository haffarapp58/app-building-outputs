import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/progress_ring.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
    required this.onReviewHabits,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;
  final VoidCallback onReviewHabits;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;

    if (habits.isEmpty) {
      return ListView(
        key: const PageStorageKey<String>('progress-list'),
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
        children: [
          EmptyState(
            icon: Icons.insights_rounded,
            title: 'Nothing to chart yet',
            message:
                'Add a habit and check it off to start seeing your weekly progress here.',
            actionLabel: 'Add a habit',
            onAction: onAddHabit,
          ),
        ],
      );
    }

    final days = store.recentDays(7);
    final rate = store.weeklyRate;
    final weekCompleted = days.fold(0, (sum, day) => sum + day.completed);
    final weekTotal = days.fold(0, (sum, day) => sum + day.total);
    final percent = (rate * 100).round();
    final best = store.bestStreak;

    return ListView(
      key: const PageStorageKey<String>('progress-list'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        _WeeklyHero(
          rate: rate,
          percent: percent,
          completed: weekCompleted,
          total: weekTotal,
        ),
        const SizedBox(height: 24),
        Text(
          'Last 7 days',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Each bar shows the share of habits completed that day.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        _WeeklyChart(days: days),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.local_fire_department_rounded,
                value: '$best ${best == 1 ? 'day' : 'days'}',
                label: 'Best current streak',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.task_alt_rounded,
                value: '${store.totalCheckIns}',
                label: 'Check-ins logged',
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onReviewHabits,
          icon: const Icon(Icons.tune_rounded),
          label: const Text('Review habits'),
        ),
      ],
    );
  }
}

class _WeeklyHero extends StatelessWidget {
  const _WeeklyHero({
    required this.rate,
    required this.percent,
    required this.completed,
    required this.total,
  });

  final double rate;
  final int percent;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final message = rate >= 1
        ? 'Every check-in is done. Wonderful consistency.'
        : rate >= 0.7
            ? 'You are on a strong run this week.'
            : rate >= 0.4
                ? 'A steady rhythm is taking shape.'
                : 'A few small wins will build momentum.';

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
                  'This week',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$percent% complete',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$completed of $total daily check-ins done. $message',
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
            progress: rate,
            size: 88,
            strokeWidth: 9,
            label: 'Weekly progress',
          ),
        ],
      ),
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.days});

  final List<DayProgress> days;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: SizedBox(
        height: 188,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var index = 0; index < days.length; index += 1)
              Expanded(
                child: _DayBar(
                  day: days[index],
                  isToday: index == days.length - 1,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.day, required this.isToday});

  final DayProgress day;
  final bool isToday;

  static const List<String> _weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ratio = day.ratio.clamp(0.0, 1.0);
    final weekday = _weekdays[day.day.weekday - 1];
    final barColor = ratio <= 0
        ? scheme.outlineVariant
        : isToday
            ? scheme.primary
            : scheme.primary.withValues(alpha: 0.42);

    return Semantics(
      label: '$weekday${isToday ? ', today' : ''}: '
          '${day.completed} of ${day.total} habits complete',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final height = (constraints.maxHeight * ratio).clamp(
                      7.0,
                      constraints.maxHeight,
                    );
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 450),
                        curve: Curves.easeOutCubic,
                        width: 24,
                        height: height,
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Text(
                weekday,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                  fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: isToday ? scheme.primary : Colors.transparent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 22, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
