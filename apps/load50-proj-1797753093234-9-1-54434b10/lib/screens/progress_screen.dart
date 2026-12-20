import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../habit_store.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        if (store.isLoading) {
          return const LoadingSkeleton(title: 'Progress');
        }
        if (store.error != null) {
          return MessagePage(
            title: 'Progress',
            child: ErrorState(
              message: store.error!,
              onRetry: store.retryHydration,
            ),
          );
        }

        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<Habit> habits = store.habits;
        final List<DayProgress> week = store.lastSevenDays;
        final int weeklyCheckIns = week.fold<int>(
          0,
          (int sum, DayProgress day) => sum + day.completed,
        );
        final int weeklyGoal = habits.length * 7;

        return CustomScrollView(
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Progress')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList.list(
                children: <Widget>[
                  Text(
                    'A calm look at your consistency over the last seven days.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.insights_rounded,
                      title: 'Progress starts with one habit',
                      message:
                          'Add a daily habit and your weekly rhythm will appear here.',
                      actionLabel: 'Add a habit',
                      onAction: onAddHabit,
                    )
                  else ...<Widget>[
                    _WeeklyOverviewCard(
                      rate: store.weeklyRate,
                      checkIns: weeklyCheckIns,
                      goal: weeklyGoal,
                      doneToday: store.completedToday,
                      totalToday: habits.length,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _StatCard(
                            icon: Icons.task_alt_rounded,
                            value: '${store.totalCheckIns}',
                            label: 'total check-ins',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.local_fire_department_rounded,
                            value: '${store.bestStreak} days',
                            label: 'best streak',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    const SectionHeader(title: 'Last 7 days'),
                    const SizedBox(height: 12),
                    _WeekChart(days: week, today: store.today),
                    const SizedBox(height: 28),
                    const SectionHeader(title: 'Habit streaks'),
                    const SizedBox(height: 12),
                    for (final Habit habit in habits) ...<Widget>[
                      _HabitStreakRow(
                        habit: habit,
                        streak: store.streakFor(habit),
                        weekly: store.weeklyCountFor(habit),
                      ),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 4),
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
          ],
        );
      },
    );
  }
}

class _WeeklyOverviewCard extends StatelessWidget {
  const _WeeklyOverviewCard({
    required this.rate,
    required this.checkIns,
    required this.goal,
    required this.doneToday,
    required this.totalToday,
  });

  final double rate;
  final int checkIns;
  final int goal;
  final int doneToday;
  final int totalToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int percent = (rate * 100).round();
    final String rateLabel = rate <= 0
        ? 'Start with one check-in today.'
        : (rate >= 1
            ? 'A full week of check-ins. Wonderful work.'
            : '$checkIns of $goal check-ins completed.');

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'This week',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$percent%',
                        style: theme.textTheme.headlineLarge?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w800,
                          height: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surface.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Today $doneToday/$totalToday',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: rate.clamp(0.0, 1.0).toDouble(),
                minHeight: 10,
                color: scheme.primary,
                backgroundColor:
                    scheme.onPrimaryContainer.withValues(alpha: 0.12),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              rateLabel,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onPrimaryContainer.withValues(alpha: 0.86),
              ),
            ),
          ],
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
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 19,
                color: scheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.days, required this.today});

  final List<DayProgress> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
        child: SizedBox(
          height: 190,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final DayProgress day in days)
                Expanded(
                  child: _DayBar(
                    day: day,
                    isToday: day.date == today,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.day, required this.isToday});

  final DayProgress day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppPalette palette = AppPalette.of(context);
    final int percent = (day.rate * 100).round();
    final bool isComplete = day.total > 0 && day.completed == day.total;
    final bool hasSome = day.completed > 0;
    final Color barColor = isComplete
        ? palette.success
        : (hasSome ? scheme.primary : scheme.surfaceContainerHighest);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$percent%',
              style: theme.textTheme.labelSmall?.copyWith(
                color: hasSome ? scheme.onSurface : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double barHeight = math.max(
                  6.0,
                  constraints.maxHeight * day.rate,
                );
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutCubic,
                    width: 24,
                    height: barHeight,
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(12),
                      border: isToday
                          ? Border.all(
                              color: scheme.primary.withValues(alpha: 0.5),
                              width: 1.5,
                            )
                          : null,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              isToday ? 'Today' : weekdayShort(day.date),
              style: theme.textTheme.labelSmall?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitStreakRow extends StatelessWidget {
  const _HabitStreakRow({
    required this.habit,
    required this.streak,
    required this.weekly,
  });

  final Habit habit;
  final int streak;
  final int weekly;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppPalette palette = AppPalette.of(context);
    final Color accent = habitAccent(context, habit.color);
    final bool perfectWeek = weekly == 7;

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            HabitIconBadge(icon: habit.icon, color: habit.color, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(habit.name, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    '$streak day streak · $weekly of 7 days',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 48,
              height: 48,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: weekly / 7,
                      strokeWidth: 6,
                      strokeCap: StrokeCap.round,
                      color: perfectWeek ? palette.success : accent,
                      backgroundColor: scheme.surfaceContainerHighest,
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$weekly/7',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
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
