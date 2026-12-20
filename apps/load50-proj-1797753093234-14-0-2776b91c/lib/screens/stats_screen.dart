import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final List<Habit> habits = store.habits;

        if (habits.isEmpty) {
          return CustomScrollView(
            primary: false,
            key: const PageStorageKey<String>('stats'),
            slivers: <Widget>[
              const SliverAppBar.large(title: Text('Progress')),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    EmptyState(
                      emoji: '📊',
                      title: 'Progress grows from small steps',
                      message:
                          'Add a habit and this page will show your weekly rhythm and streaks.',
                      actionLabel: 'Add habit',
                      onAction: () => showAddHabitSheet(context, store),
                    ),
                  ]),
                ),
              ),
            ],
          );
        }

        final DateTime today = store.today;
        final int bestStreak = store.bestStreak;

        return CustomScrollView(
          primary: false,
          key: const PageStorageKey<String>('stats-filled'),
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Progress')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  Text(
                    'A calm look at your last seven days.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _WeekCard(store: store),
                  const SizedBox(height: 16),
                  _SummarySection(store: store),
                  const SizedBox(height: 24),
                  Text(
                    'Habit streaks',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final Habit habit in habits) ...<Widget>[
                    _HabitStreakCard(habit: habit, today: today),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    bestStreak > 0
                        ? 'Your best current streak is ${pluralDays(bestStreak)}. Keep showing up.'
                        : 'Check off a habit today to begin your first streak.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => showAddHabitSheet(context, store),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add habit'),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color success = AppColors.successOf(context);
    final List<DateTime> days = store.lastSevenDays;
    final DateTime today = store.today;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Last 7 days',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${store.completionsThisWeek} check-ins across all habits',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 128,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  for (final DateTime day in days)
                    Expanded(
                      child: _DayBar(
                        day: day,
                        ratio: store.ratioOn(day),
                        isToday: Habit.dayOf(day) == today,
                        barColor: Habit.dayOf(day) == today
                            ? success
                            : scheme.primary,
                        trackColor: scheme.surfaceContainerHighest,
                        labelColor: scheme.onSurfaceVariant,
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

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.ratio,
    required this.isToday,
    required this.barColor,
    required this.trackColor,
    required this.labelColor,
  });

  final DateTime day;
  final double ratio;
  final bool isToday;
  final Color barColor;
  final Color trackColor;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    const double trackHeight = 84;
    final double fillHeight = ratio <= 0 ? 6 : trackHeight * ratio;

    return Semantics(
      label:
          '${longDate(day)}, ${(ratio * 100).round()} percent of habits done',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          Container(
            width: 18,
            height: trackHeight,
            alignment: Alignment.bottomCenter,
            decoration: BoxDecoration(
              color: trackColor,
              borderRadius: BorderRadius.circular(100),
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              width: 18,
              height: fillHeight,
              decoration: BoxDecoration(
                color: isToday ? barColor : barColor.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            shortWeekday(day),
            style: theme.textTheme.labelSmall?.copyWith(
              color: labelColor,
              fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummarySection extends StatelessWidget {
  const _SummarySection({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double itemWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            SizedBox(
              width: itemWidth,
              child: _StatCard(
                label: 'Total check-ins',
                value: '${store.totalCompletions}',
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: _StatCard(
                label: 'Best streak',
                value: pluralDays(store.bestStreak),
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: _StatCard(
                label: 'Done today',
                value: '${store.doneToday}/${store.totalHabits}',
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: _StatCard(
                label: 'Habits tracked',
                value: '${store.totalHabits}',
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitStreakCard extends StatelessWidget {
  const _HabitStreakCard({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int streak = habit.streak(today);
    final int weekly = habit.completionsInLastDays(today, 7);
    final Color success = AppColors.successOf(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: habit.color.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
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
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$weekly of 7 days this week',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      '$streak',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: streak > 0 ? success : scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'day streak',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: LinearProgressIndicator(
                value: weekly / 7,
                minHeight: 8,
                color: habit.color,
                backgroundColor: scheme.surfaceContainerHighest,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
