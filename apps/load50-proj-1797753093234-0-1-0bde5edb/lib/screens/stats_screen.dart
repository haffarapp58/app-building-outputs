import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/empty_state.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({
    super.key,
    required this.store,
    required this.onOpenHabits,
  });

  final HabitStore store;
  final VoidCallback onOpenHabits;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: store,
        builder: (BuildContext context, Widget? child) {
          final DateTime today = dateOnly(DateTime.now());
          final List<DateTime> days = List<DateTime>.generate(
            7,
            (int index) => addDays(today, index - 6),
          );

          return CustomScrollView(
            slivers: <Widget>[
              const SliverAppBar.large(title: Text('Progress')),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    if (!store.hasHabits) ...<Widget>[
                      const EmptyState(
                        icon: Icons.insights_outlined,
                        title: 'Progress starts with one check',
                        message:
                            'Add a habit and check it off on Today. Your '
                            'weekly rhythm will show up here.',
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: onOpenHabits,
                        icon: const Icon(Icons.add),
                        label: const Text('Add a habit'),
                      ),
                    ] else ...<Widget>[
                      _WeekSummaryCard(store: store, days: days, today: today),
                      const SizedBox(height: 24),
                      Text(
                        'Habits this week',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      for (final Habit habit in store.habits) ...<Widget>[
                        _HabitWeekCard(habit: habit, days: days, today: today),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WeekSummaryCard extends StatelessWidget {
  const _WeekSummaryCard({
    required this.store,
    required this.days,
    required this.today,
  });

  final HabitStore store;
  final List<DateTime> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;

    int checkIns = 0;
    for (final DateTime day in days) {
      checkIns += store.completedOn(day);
    }
    final int possible = store.habitCount * days.length;
    final int percent = possible == 0
        ? 0
        : ((checkIns / possible) * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Last 7 days',
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                '$percent%',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '$checkIns of $possible check-ins',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 104,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (final DateTime day in days)
                  Expanded(
                    child: _DayBar(
                      progress: store.progressOn(day),
                      label: weekdayShort(day),
                      isToday: isSameDay(day, today),
                      doneCount: store.completedOn(day),
                      totalCount: store.habitCount,
                      trackColor: scheme.surfaceContainerHighest,
                      barColor: scheme.primary,
                      doneColor: isDark
                          ? scheme.primaryFixedDim
                          : scheme.primary,
                      labelColor: scheme.onSurfaceVariant,
                      todayColor: scheme.primary,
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
  const _DayBar({
    required this.progress,
    required this.label,
    required this.isToday,
    required this.doneCount,
    required this.totalCount,
    required this.trackColor,
    required this.barColor,
    required this.doneColor,
    required this.labelColor,
    required this.todayColor,
  });

  final double progress;
  final String label;
  final bool isToday;
  final int doneCount;
  final int totalCount;
  final Color trackColor;
  final Color barColor;
  final Color doneColor;
  final Color labelColor;
  final Color todayColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color fill = progress >= 1 ? doneColor : barColor;
    final double factor = progress <= 0 ? 0.06 : progress;

    return Semantics(
      label: '$label, $doneCount of $totalCount habits done',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: factor.clamp(0.06, 1.0),
                  widthFactor: 0.64,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: progress <= 0
                          ? trackColor
                          : fill.withValues(alpha: progress >= 1 ? 1 : 0.62),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.clip,
              style: theme.textTheme.labelSmall?.copyWith(
                color: isToday ? todayColor : labelColor,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitWeekCard extends StatelessWidget {
  const _HabitWeekCard({
    required this.habit,
    required this.days,
    required this.today,
  });

  final Habit habit;
  final List<DateTime> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int weekCount = habit.completionsBetween(days.first, days.last);
    final int streak = habit.streakOn(today);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: habit.color.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    habit.emoji,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        streakLabel(streak),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$weekCount of 7',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                for (final DateTime day in days)
                  Expanded(
                    child: _DayDot(
                      done: habit.isDone(day),
                      isToday: isSameDay(day, today),
                      label: weekdayShort(day),
                      color: habit.color,
                      onColor: Colors.white,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.done,
    required this.isToday,
    required this.label,
    required this.color,
    required this.onColor,
  });

  final bool done;
  final bool isToday;
  final String label;
  final Color color;
  final Color onColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Semantics(
      label: '$label, ${done ? 'done' : 'not done'}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: done ? color : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: done
                    ? color
                    : isToday
                    ? scheme.primary
                    : scheme.outlineVariant,
                width: isToday && !done ? 2 : 1.5,
              ),
            ),
            child: done ? Icon(Icons.check, size: 16, color: onColor) : null,
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.clip,
            style: theme.textTheme.labelSmall?.copyWith(
              color: isToday ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
