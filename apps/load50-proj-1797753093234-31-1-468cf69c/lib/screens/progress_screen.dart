import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onGoToToday,
  });

  final HabitStore store;
  final VoidCallback onGoToToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = store.habits;
    final List<double> week = store.weekProgress();
    final DateTime today = store.today;

    final int weekDone = <int>[
      for (var i = 0; i < 7; i++)
        habits
            .where((Habit habit) =>
                habit.isDoneOn(today.subtract(Duration(days: i))))
            .length,
    ].fold(0, (int sum, int value) => sum + value);
    final int weekPossible = habits.length * 7;
    final int perfectDays = <int>[
      for (var i = 0; i < 7; i++)
        habits
            .where((Habit habit) =>
                habit.isDoneOn(today.subtract(Duration(days: i))))
            .length,
    ].where((int value) => habits.isNotEmpty && value == habits.length).length;
    final int bestStreak = habits.isEmpty
        ? 0
        : habits
            .map((Habit habit) => habit.currentStreak(today))
            .reduce((int a, int b) => a > b ? a : b);

    if (habits.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: <Widget>[
          Card(
            margin: EdgeInsets.zero,
            elevation: 0,
            color: scheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Column(
                children: <Widget>[
                  Icon(Icons.insights, size: 48, color: scheme.primary),
                  const SizedBox(height: 16),
                  Text(
                    'No progress to show yet',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Once you add habits and check them off, your weekly rhythm appears here.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: onGoToToday,
                    icon: const Icon(Icons.checklist),
                    label: const Text('Go to today'),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: <Widget>[
        Text(
          'Your weekly rhythm',
          style: theme.textTheme.titleMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Last 7 days',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$weekDone of $weekPossible checks complete',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 168,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      for (var i = 0; i < 7; i++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: <Widget>[
                                SizedBox(
                                  height: 112,
                                  child: Align(
                                    alignment: Alignment.bottomCenter,
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 260),
                                      height: 8 + (week[i] * 104),
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: i == 6
                                            ? scheme.primary
                                            : scheme.primary.withValues(
                                                alpha: 0.32,
                                              ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  formatWeekdayShort(
                                    today.subtract(Duration(days: 6 - i)),
                                  ),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: i == 6
                                        ? scheme.onSurface
                                        : scheme.onSurfaceVariant,
                                    fontWeight: i == 6
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: <Widget>[
              _StatRow(
                icon: Icons.task_alt,
                label: 'Checks this week',
                value: '$weekDone',
              ),
              const Divider(height: 1, indent: 20, endIndent: 20),
              _StatRow(
                icon: Icons.local_fire_department,
                label: 'Best current streak',
                value: bestStreak == 1 ? '1 day' : '$bestStreak days',
              ),
              const Divider(height: 1, indent: 20, endIndent: 20),
              _StatRow(
                icon: Icons.star_outline,
                label: 'Perfect days',
                value: '$perfectDays',
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'Streaks by habit',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        for (final Habit habit in _sortedByStreak(habits, today))
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              margin: EdgeInsets.zero,
              elevation: 0,
              color: scheme.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                leading: CircleAvatar(
                  backgroundColor: habit.color.withValues(alpha: 0.16),
                  foregroundColor: habit.color,
                  child: Icon(habit.icon, size: 22),
                ),
                title: Text(
                  habit.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  '${habit.completionsThisWeek(today)} of 7 days this week',
                ),
                trailing: Text(
                  habit.currentStreak(today) == 1
                      ? '1 day'
                      : '${habit.currentStreak(today)} days',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.tertiary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  List<Habit> _sortedByStreak(List<Habit> habits, DateTime today) {
    final List<Habit> sorted = List<Habit>.of(habits);
    sorted.sort(
      (Habit a, Habit b) =>
          b.currentStreak(today).compareTo(a.currentStreak(today)),
    );
    return sorted;
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 22, color: scheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: theme.textTheme.bodyLarge),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
