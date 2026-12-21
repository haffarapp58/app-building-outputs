import 'package:flutter/material.dart';

import '../date_labels.dart';
import '../habit_store.dart';
import '../theme.dart';
import '../widgets/add_habit_sheet.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final days = store.recentDays();
    final habits = store.habits;
    final weekRate = store.weeklyCompletionRate;
    final totalCheckIns = store.completedThisWeek;
    final possibleCheckIns = habits.length * 7;
    final bestHabit = store.mostConsistentHabit;
    final bestStreak = store.bestStreak;

    return SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          Text(
            'A week at a glance',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Small steps add up. Here is how the last seven days look.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          _WeekChartCard(
            days: days,
            weekRate: weekRate,
            totalCheckIns: totalCheckIns,
            possibleCheckIns: possibleCheckIns,
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = (constraints.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: <Widget>[
                  SizedBox(
                    width: cardWidth,
                    child: _StatCard(
                      icon: Icons.wb_sunny_rounded,
                      iconBackground: colorScheme.tertiaryContainer,
                      iconColor: colorScheme.onTertiaryContainer,
                      value: '${store.perfectDaysThisWeek}',
                      label: 'Perfect days',
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _StatCard(
                      icon: Icons.task_alt_rounded,
                      iconBackground: colorScheme.primaryContainer,
                      iconColor: colorScheme.onPrimaryContainer,
                      value: '$totalCheckIns',
                      label: 'Check-ins',
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          _ConsistencyCard(
            habit: bestHabit,
            streak: bestStreak,
          ),
          const SizedBox(height: 24),
          if (habits.isEmpty)
            _EmptyInsightsCard(
              onAdd: () => showAddHabitSheet(context, store),
            )
          else
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => showAddHabitSheet(context, store),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add a habit'),
              ),
            ),
        ],
      ),
    );
  }
}

class _WeekChartCard extends StatelessWidget {
  const _WeekChartCard({
    required this.days,
    required this.weekRate,
    required this.totalCheckIns,
    required this.possibleCheckIns,
  });

  final List<DaySummary> days;
  final double weekRate;
  final int totalCheckIns;
  final int possibleCheckIns;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final today = HabitStore.dateOnly(DateTime.now());

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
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
                    Text('Last 7 days', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 3),
                    Text(
                      possibleCheckIns == 0
                          ? 'No habits yet'
                          : '$totalCheckIns of $possibleCheckIns check-ins',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${(weekRate * 100).round()}%',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              for (final day in days)
                Expanded(
                  child: _DayBar(
                    day: day,
                    isToday: day.date == today,
                  ),
                ),
            ],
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
    final colorScheme = theme.colorScheme;
    final percent = (day.rate * 100).round();
    final barHeight = 10 + (day.rate * 76);
    final label =
        '${weekdayName(day.date)}: ${day.completed} of ${day.total} habits, $percent percent';

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            SizedBox(
              width: double.infinity,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$percent%',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isToday
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 88,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  width: 24,
                  height: barHeight,
                  decoration: BoxDecoration(
                    color: day.rate == 0
                        ? colorScheme.surfaceContainerHighest
                        : isToday
                            ? colorScheme.primary
                            : colorScheme.primary.withValues(alpha: 0.38),
                    borderRadius: BorderRadius.circular(8),
                    border: day.isPerfect
                        ? Border.all(
                            color: AppSemanticColors.of(context).success,
                            width: 2,
                          )
                        : null,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isToday ? colorScheme.primary : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Text(
                weekdayInitial(day.date),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isToday
                      ? colorScheme.onPrimary
                      : colorScheme.onSurfaceVariant,
                  fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                ),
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
    required this.iconBackground,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, size: 21, color: iconColor),
          ),
          const SizedBox(height: 14),
          Text(value, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ConsistencyCard extends StatelessWidget {
  const _ConsistencyCard({required this.habit, required this.streak});

  final Habit? habit;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final current = habit;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: current == null
                  ? colorScheme.surfaceContainerHighest
                  : habitTint(colorScheme, current.tint),
              borderRadius: BorderRadius.circular(15),
            ),
            child: current == null
                ? Icon(
                    Icons.local_fire_department_rounded,
                    color: semantic.warning,
                  )
                : Text(
                    current.emoji,
                    style: const TextStyle(fontSize: 23),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  current == null
                      ? 'Your streak starts here'
                      : 'Most consistent',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  current == null
                      ? 'Check off a habit to start a streak.'
                      : current.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (current != null) ...<Widget>[
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  '$streak',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: semantic.warning,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  streak == 1 ? 'day' : 'days',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyInsightsCard extends StatelessWidget {
  const _EmptyInsightsCard({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.insights_rounded,
            size: 38,
            color: colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            'Nothing to measure yet',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Add a habit and your weekly picture will grow from there.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add a habit'),
            ),
          ),
        ],
      ),
    );
  }
}
