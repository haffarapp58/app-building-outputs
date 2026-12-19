import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/progress_ring.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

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
                icon: Icons.insights_rounded,
                title: 'Your progress will appear here',
                message:
                    'Add a habit and check it off each day to see your weekly rhythm.',
                action: FilledButton.icon(
                  onPressed: () => addHabitFlow(context, store),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add a habit'),
                ),
              ),
            ],
          );
        }

        final double weeklyRate = store.weeklyCompletionRate(today);
        final int weeklyDone = store.completedInLastDays(today, 7);
        final int weeklyPossible = habits.length * 7;
        final List<DateTime> days = <DateTime>[
          for (int offset = 6; offset >= 0; offset--) addDays(today, -offset),
        ];

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: <Widget>[
            _WeeklyCard(
              today: today,
              days: days,
              weeklyRate: weeklyRate,
              weeklyDone: weeklyDone,
              weeklyPossible: weeklyPossible,
              totalHabits: habits.length,
              store: store,
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'Habit streaks',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(height: 12),
            for (int index = 0; index < habits.length; index++) ...<Widget>[
              if (index > 0) const SizedBox(height: 8),
              _StreakCard(habit: habits[index], today: today),
            ],
          ],
        );
      },
    );
  }
}

class _WeeklyCard extends StatelessWidget {
  const _WeeklyCard({
    required this.today,
    required this.days,
    required this.weeklyRate,
    required this.weeklyDone,
    required this.weeklyPossible,
    required this.totalHabits,
    required this.store,
  });

  final DateTime today;
  final List<DateTime> days;
  final double weeklyRate;
  final int weeklyDone;
  final int weeklyPossible;
  final int totalHabits;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int percent = (weeklyRate * 100).round();
    final Color ringColor =
        weeklyRate >= 1 ? successColor(scheme) : scheme.primary;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'LAST 7 DAYS',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$percent% average',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$weeklyDone of $weeklyPossible check-ins',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ProgressRing(
                progress: weeklyRate,
                size: 76,
                strokeWidth: 9,
                color: ringColor,
                semanticLabel: 'Weekly average: $percent percent',
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (final DateTime day in days)
                Expanded(
                  child: _DayColumn(
                    day: day,
                    today: today,
                    doneCount: store.completedOn(day),
                    totalHabits: totalHabits,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayColumn extends StatelessWidget {
  const _DayColumn({
    required this.day,
    required this.today,
    required this.doneCount,
    required this.totalHabits,
  });

  final DateTime day;
  final DateTime today;
  final int doneCount;
  final int totalHabits;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isToday = dayKey(day) == dayKey(today);
    final double rate = totalHabits == 0 ? 0 : doneCount / totalHabits;
    final bool perfect = totalHabits > 0 && doneCount == totalHabits;
    final Color activeColor = perfect ? successColor(scheme) : scheme.primary;
    final String weekdayName = weekdayShort[day.weekday - 1];
    final String statusWord = isToday ? ' (today)' : '';

    return Semantics(
      label:
          '$weekdayName ${day.day}$statusWord: $doneCount of $totalHabits habits done',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              weekdayName.substring(0, 1),
              style: theme.textTheme.labelSmall?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: ProgressRing(
              progress: rate,
              size: 34,
              strokeWidth: 3.5,
              color: activeColor,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(7),
                  child: Text(
                    '${day.day}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10.5,
                      fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                      color: isToday ? scheme.primary : scheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$doneCount/$totalHabits',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int streak = habit.currentStreak(today);
    final int weekCount = habit.completionsInLastDays(today, 7);
    final Color success = successColor(scheme);
    final String streakLabel;
    if (streak == 0) {
      streakLabel = 'No streak yet';
    } else if (streak == 1) {
      streakLabel = '1 day streak';
    } else {
      streakLabel = '$streak day streak';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(habit.emoji, style: const TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  habit.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: streak > 0
                            ? success.withValues(alpha: 0.14)
                            : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Wrap(
                        spacing: 4,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Icon(
                            Icons.local_fire_department_rounded,
                            size: 16,
                            color: streak > 0
                                ? success
                                : scheme.onSurfaceVariant,
                          ),
                          Text(
                            streakLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: streak > 0
                                  ? success
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '$weekCount of 7 days',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ExcludeSemantics(
                  child: Row(
                    children: <Widget>[
                      for (int offset = 6; offset >= 0; offset--)
                        Padding(
                          padding: const EdgeInsets.only(right: 5),
                          child: _WeekDot(
                            done: habit.isCompletedOn(addDays(today, -offset)),
                            isToday: offset == 0,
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
    );
  }
}

class _WeekDot extends StatelessWidget {
  const _WeekDot({required this.done, required this.isToday});

  final bool done;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      width: 15,
      height: 15,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: isToday
            ? Border.all(color: scheme.onSurfaceVariant, width: 1.5)
            : null,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? scheme.primary : scheme.surfaceContainerHighest,
          border: done
              ? null
              : Border.all(color: scheme.outlineVariant, width: 1),
        ),
      ),
    );
  }
}
