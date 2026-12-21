import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

const List<String> _weekdayLetters = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final habits = store.habits;
        final elapsed = store.elapsedWeekDays;

        if (habits.isEmpty) {
          return EmptyState(
            icon: Icons.insights_outlined,
            title: 'Progress starts with one habit',
            message:
                'Add a habit and your weekly check-ins will appear here.',
            actionLabel: 'Add habit',
            onAction: () => showHabitEditor(context, store),
          );
        }

        final possible = habits.length * elapsed.length;
        final checks = habits.fold<int>(
          0,
          (int sum, Habit habit) =>
              sum + elapsed.where(habit.isCompletedOn).length,
        );
        final rate = possible == 0 ? 0.0 : checks / possible;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: <Widget>[
            Card(
              margin: EdgeInsets.zero,
              elevation: 0,
              color: scheme.surfaceContainerHigh,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'This week',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$checks of $possible check-ins complete',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: rate,
                        minHeight: 10,
                        backgroundColor: scheme.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${(rate * 100).round()}% complete',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Habit by habit',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ...habits.map((Habit habit) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _HabitProgressCard(
                  habit: habit,
                  week: store.currentWeek,
                  today: store.today,
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class _HabitProgressCard extends StatelessWidget {
  const _HabitProgressCard({
    required this.habit,
    required this.week,
    required this.today,
  });

  final Habit habit;
  final List<DateTime> week;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final elapsed = week.where((DateTime day) => !day.isAfter(today)).toList();
    final rate = habit.completionRate(elapsed);
    final streak = habit.currentStreak(today);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 20,
                  backgroundColor: scheme.surfaceContainerHighest,
                  child: Text(habit.emoji, style: const TextStyle(fontSize: 20)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${(rate * 100).round()}% this week',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  streak == 1 ? '1 day' : '$streak days',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: List<Widget>.generate(week.length, (int index) {
                final day = week[index];
                return Expanded(
                  child: _DayDot(
                    habit: habit,
                    day: day,
                    today: today,
                    letter: _weekdayLetters[index],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.habit,
    required this.day,
    required this.today,
    required this.letter,
  });

  final Habit habit;
  final DateTime day;
  final DateTime today;
  final String letter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = habit.isCompletedOn(day);
    final isFuture = day.isAfter(today);
    final isToday = dateKey(day) == dateKey(today);

    Color background;
    if (done) {
      background = scheme.primary;
    } else if (isFuture) {
      background = scheme.surfaceContainerHighest.withValues(alpha: 0.5);
    } else {
      background = scheme.surfaceContainerHighest;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          letter,
          style: theme.textTheme.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: background,
            shape: BoxShape.circle,
            border: isToday && !done
                ? Border.all(color: scheme.primary, width: 2)
                : null,
          ),
          child: done
              ? Icon(Icons.check, size: 18, color: scheme.onPrimary)
              : null,
        ),
      ],
    );
  }
}
