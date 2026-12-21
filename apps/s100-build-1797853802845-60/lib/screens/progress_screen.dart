import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../date_format.dart';
import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
    required this.onOpenToday,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;
  final VoidCallback onOpenToday;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final habits = store.habits;
        final total = habits.length;

        if (total == 0) {
          return CustomScrollView(
            key: const PageStorageKey<String>('progress-scroll'),
            slivers: [
              const SliverAppBar.large(title: Text('Progress')),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                sliver: SliverList.list(
                  children: [
                    Text(
                      'A calm look at your last seven days.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 24),
                    EmptyState(
                      icon: Icons.insights_rounded,
                      title: 'Your progress will grow here',
                      message:
                          'Add a habit and check it off to see your weekly rhythm and streaks.',
                      actionLabel: 'Add your first habit',
                      onAction: onAddHabit,
                    ),
                  ],
                ),
              ),
            ],
          );
        }

        final today = store.today;
        final days = store.lastDays(7);
        final weeklyDone = days.fold<int>(
          0,
          (sum, day) => sum + day.completed,
        );
        final possible = total * days.length;
        final rate = possible == 0 ? 0.0 : weeklyDone / possible;
        final percent = (rate * 100).round();

        return CustomScrollView(
          key: const PageStorageKey<String>('progress-scroll'),
          slivers: [
            const SliverAppBar.large(title: Text('Progress')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              sliver: SliverList.list(
                children: [
                  Text(
                    'A calm look at your last seven days.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _WeeklySummaryCard(
                    percent: percent,
                    rate: rate,
                    completed: weeklyDone,
                    possible: possible,
                  ),
                  if (weeklyDone == 0) ...[
                    const SizedBox(height: 16),
                    const _StartCallout(),
                  ],
                  const SizedBox(height: 16),
                  _WeekChartCard(days: days, today: today),
                  const SizedBox(height: 16),
                  _StreaksCard(store: store, habits: habits),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Open today',
                    icon: Icons.checklist_rounded,
                    onPressed: onOpenToday,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _WeeklySummaryCard extends StatelessWidget {
  const _WeeklySummaryCard({
    required this.percent,
    required this.rate,
    required this.completed,
    required this.possible,
  });

  final int percent;
  final double rate;
  final int completed;
  final int possible;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'LAST 7 DAYS',
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$percent%',
            style: theme.textTheme.displaySmall?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'of check-ins complete',
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          _ProgressBar(
            value: rate,
            semanticLabel:
                '$percent percent of check-ins complete in the last seven days',
          ),
          const SizedBox(height: 12),
          Text(
            '$completed of $possible check-ins',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value, required this.semanticLabel});

  final double value;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final clamped = value.clamp(0.0, 1.0).toDouble();
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 10,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: scheme.surfaceContainerHighest),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: clamped,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StartCallout extends StatelessWidget {
  const _StartCallout();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.auto_awesome_outlined, color: scheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'No check-ins yet. One habit today is a good place to start.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekChartCard extends StatelessWidget {
  const _WeekChartCard({required this.days, required this.today});

  final List<DaySummary> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Day by day', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Check-ins completed each day',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 184,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final day in days)
                  Expanded(
                    child: _DayBar(
                      day: day,
                      isToday: day.date.year == today.year &&
                          day.date.month == today.month &&
                          day.date.day == today.day,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.day, required this.isToday});

  final DaySummary day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final unit = day.total == 1 ? 'habit' : 'habits';
    final semanticLabel =
        '${weekdayName(day.date)}: ${day.completed} of ${day.total} $unit completed${isToday ? ', today' : ''}';

    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final maxHeight = constraints.maxHeight;
                    final hasProgress = day.completed > 0;
                    final minBar = math.min(10.0, maxHeight);
                    final rawHeight = maxHeight * day.fraction;
                    final barHeight = hasProgress
                        ? rawHeight.clamp(minBar, maxHeight).toDouble()
                        : math.min(4.0, maxHeight);
                    final barColor = hasProgress
                        ? (isToday ? scheme.primary : scheme.secondary)
                        : scheme.outlineVariant;
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeOutCubic,
                        width: double.infinity,
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: BorderRadius.circular(100),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color:
                      isToday ? scheme.secondaryContainer : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  weekdayInitial(day.date),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isToday
                        ? scheme.onSecondaryContainer
                        : scheme.onSurfaceVariant,
                    fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${day.completed}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StreaksCard extends StatelessWidget {
  const _StreaksCard({required this.store, required this.habits});

  final HabitStore store;
  final List<Habit> habits;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Habit streaks', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Current and best runs for each habit',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          for (var index = 0; index < habits.length; index++) ...[
            if (index > 0) ...[
              Divider(
                height: 28,
                thickness: 1,
                color: scheme.outlineVariant.withValues(alpha: 0.6),
              ),
            ],
            _HabitStreakRow(
              habit: habits[index],
              streak: store.currentStreak(habits[index]),
              best: store.longestStreak(habits[index]),
              weekCount: store.completionsInLastDays(habits[index], 7),
            ),
          ],
        ],
      ),
    );
  }
}

class _HabitStreakRow extends StatelessWidget {
  const _HabitStreakRow({
    required this.habit,
    required this.streak,
    required this.best,
    required this.weekCount,
  });

  final Habit habit;
  final int streak;
  final int best;
  final int weekCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final streakText = streak == 0
        ? 'No active streak yet'
        : streak == 1
            ? '1-day streak'
            : '$streak-day streak';
    final bestText = best == 0
        ? 'Best: none yet'
        : best == 1
            ? 'Best: 1 day'
            : 'Best: $best days';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                habit.icon.icon,
                size: 20,
                color: scheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  habit.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 52),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                streakText,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color:
                      streak > 0 ? semantic.success : scheme.onSurfaceVariant,
                  fontWeight: streak > 0 ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$bestText · $weekCount of 7 days this week',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
