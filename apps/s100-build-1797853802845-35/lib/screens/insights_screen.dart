import 'package:flutter/material.dart';

import '../date_helpers.dart';
import '../habit_scope.dart';
import '../habit_store.dart';
import '../models.dart';
import '../widgets/common.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key, required this.onAddHabit});

  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    if (!store.hasHabits) {
      return CustomScrollView(
        key: const PageStorageKey<String>('insights-scroll'),
        slivers: <Widget>[
          const SliverAppBar.large(
            pinned: true,
            title: Text('Insights'),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.insights_rounded,
              title: 'Your rhythm will show up here',
              message:
                  'Add a habit and check it off each day to see your weekly and 35-day patterns.',
              actionLabel: 'Add a habit',
              onAction: onAddHabit,
            ),
          ),
        ],
      );
    }

    final List<DaySummary> week = store.lastSevenDays;
    final int possible = week.fold<int>(0, (int sum, DaySummary day) => sum + day.total);
    final int completed = week.fold<int>(0, (int sum, DaySummary day) => sum + day.completed);
    final int percent = possible == 0 ? 0 : ((completed / possible) * 100).round();
    final List<Habit> ranked = store.habitsByStreak();

    return CustomScrollView(
      key: const PageStorageKey<String>('insights-scroll'),
      slivers: <Widget>[
        const SliverAppBar.large(
          pinned: true,
          title: Text('Insights'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          sliver: SliverList.list(
            children: <Widget>[
              Text(
                'Your week and your 35-day rhythm at a glance.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              _WeeklyRhythmCard(
                week: week,
                today: store.today,
                percent: percent,
                completed: completed,
                possible: possible,
              ),
              const SizedBox(height: 16),
              _Rhythm35Card(days: store.fiveWeekSummaries, today: store.today),
              const SizedBox(height: 16),
              _StreaksCard(habits: ranked, store: store),
            ],
          ),
        ),
      ],
    );
  }
}

class _WeeklyRhythmCard extends StatelessWidget {
  const _WeeklyRhythmCard({
    required this.week,
    required this.today,
    required this.percent,
    required this.completed,
    required this.possible,
  });

  final List<DaySummary> week;
  final DateTime today;
  final int percent;
  final int completed;
  final int possible;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return SurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeader(title: 'Last 7 days', trailing: '$percent%'),
          const SizedBox(height: 4),
          Text(
            '$completed of $possible check-ins completed',
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              for (final DaySummary day in week)
                Expanded(child: _DayBar(day: day, today: today)),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.day, required this.today});

  final DaySummary day;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isToday = dateKey(day.date) == dateKey(today);
    final double ratio = day.ratio.clamp(0.0, 1.0).toDouble();
    final Color barColor = day.completed == 0
        ? scheme.outlineVariant.withValues(alpha: 0.65)
        : isToday
            ? scheme.primary
            : scheme.primary.withValues(alpha: 0.52);
    final String weekday = weekdayShort(day.date);

    return Semantics(
      label:
          '${isToday ? 'Today, ' : ''}$weekday: ${day.completed} of ${day.total} habits completed',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              height: 108,
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double barWidth =
                      (constraints.maxWidth * 0.54).clamp(8.0, 28.0).toDouble();
                  final double barHeight =
                      day.completed == 0 ? 5.0 : constraints.maxHeight * ratio;
                  return Align(
                    alignment: Alignment.bottomCenter,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: barHeight),
                      duration: const Duration(milliseconds: 420),
                      curve: Curves.easeOutCubic,
                      builder: (BuildContext context, double height, Widget? child) {
                        return Container(
                          width: barWidth,
                          height: height,
                          decoration: BoxDecoration(
                            color: barColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                weekday,
                maxLines: 1,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                  fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${day.completed}/${day.total}',
                maxLines: 1,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isToday ? scheme.onSurface : scheme.onSurfaceVariant,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Rhythm35Card extends StatelessWidget {
  const _Rhythm35Card({required this.days, required this.today});

  final List<DaySummary> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String todayKey = dateKey(today);
    final Iterable<DaySummary> elapsed =
        days.where((DaySummary day) => !day.date.isAfter(today));
    final int elapsedDays = elapsed.length;
    final int activeDays = elapsed.where((DaySummary day) => day.hasCheckIn).length;

    Widget swatch(Color color, {Color? border}) {
      return Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
          border: border == null ? null : Border.all(color: border),
        ),
      );
    }

    final TextStyle? legendStyle = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
      fontWeight: FontWeight.w600,
    );

    return SurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(title: '35-day rhythm'),
          const SizedBox(height: 4),
          Text(
            'Five weeks, one square per day. Darker squares mean more habits checked off. '
            '$activeDays of $elapsedDays days so far had a check-in.',
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: days.length,
            itemBuilder: (BuildContext context, int index) {
              final DaySummary day = days[index];
              final bool isFuture = day.date.isAfter(today);
              final bool isToday = dateKey(day.date) == todayKey;

              final Color fill;
              if (isFuture) {
                fill = Colors.transparent;
              } else if (day.completed == 0) {
                fill = scheme.surfaceContainerHighest;
              } else {
                final double ratio = day.ratio.clamp(0.0, 1.0).toDouble();
                final double alpha = ratio <= 0.25
                    ? 0.28
                    : ratio <= 0.5
                        ? 0.48
                        : ratio <= 0.75
                            ? 0.72
                            : 1.0;
                fill = scheme.primary.withValues(alpha: alpha);
              }

              final Color borderColor = isToday
                  ? scheme.onSurface
                  : (isFuture || day.completed == 0)
                      ? scheme.outlineVariant.withValues(alpha: 0.6)
                      : Colors.transparent;

              final Widget cell = DecoratedBox(
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: borderColor, width: isToday ? 2 : 1),
                ),
              );

              if (isFuture) {
                return ExcludeSemantics(child: cell);
              }

              final String summary = day.total == 0
                  ? 'no habits yet'
                  : '${day.completed} of ${day.total} habits done';
              return Semantics(
                label: '${isToday ? 'Today, ' : ''}${formatFullDate(day.date)}: $summary',
                child: ExcludeSemantics(child: cell),
              );
            },
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text('Less', style: legendStyle),
                  const SizedBox(width: 6),
                  swatch(scheme.primary.withValues(alpha: 0.28)),
                  const SizedBox(width: 4),
                  swatch(scheme.primary.withValues(alpha: 0.48)),
                  const SizedBox(width: 4),
                  swatch(scheme.primary.withValues(alpha: 0.72)),
                  const SizedBox(width: 4),
                  swatch(scheme.primary),
                  const SizedBox(width: 6),
                  Text('More', style: legendStyle),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  swatch(scheme.surfaceContainerHighest, border: scheme.outlineVariant),
                  const SizedBox(width: 6),
                  Text('No check-ins', style: legendStyle),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StreaksCard extends StatelessWidget {
  const _StreaksCard({required this.habits, required this.store});

  final List<Habit> habits;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(title: 'Habit streaks', trailing: 'Current'),
          const SizedBox(height: 4),
          Text(
            'Consecutive days with a check-in.',
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          for (int index = 0; index < habits.length; index++) ...<Widget>[
            if (index > 0)
              Divider(
                height: 1,
                color: scheme.outlineVariant.withValues(alpha: 0.5),
              ),
            _StreakRow(
              habit: habits[index],
              streak: store.currentStreak(habits[index]),
              rate: store.habitRate(habits[index]),
            ),
          ],
        ],
      ),
    );
  }
}

class _StreakRow extends StatelessWidget {
  const _StreakRow({
    required this.habit,
    required this.streak,
    required this.rate,
  });

  final Habit habit;
  final int streak;
  final int rate;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color accent = accentColor(habit.color, theme.brightness);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: <Widget>[
          HabitGlyph(habit: habit, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  habit.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$rate% this week',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Semantics(
            label: streak == 0
                ? 'No current streak'
                : '$streak ${pluralize(streak, 'day')} in a row',
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        streak > 0
                            ? Icons.local_fire_department_rounded
                            : Icons.local_fire_department_outlined,
                        size: 20,
                        color: streak > 0 ? accent : scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$streak',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.0,
                          color: streak > 0 ? scheme.onSurface : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    streak == 1 ? 'day' : 'days',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
