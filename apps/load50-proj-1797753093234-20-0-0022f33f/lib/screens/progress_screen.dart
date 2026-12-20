import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_labels.dart';
import '../widgets/common.dart';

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
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final hasHabits = store.hasHabits;
        final days = store.weekDays;

        return CustomScrollView(
          key: const PageStorageKey<String>('progress-scroll'),
          slivers: [
            const SliverAppBar.large(title: Text('Progress')),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                child: !hasHabits
                    ? EmptyState(
                        icon: Icons.insights_rounded,
                        title: 'No trend yet',
                        message:
                            'Add a habit on Today and your weekly progress will grow here.',
                        action: OutlinedButton.icon(
                          onPressed: onGoToToday,
                          icon: const Icon(Icons.checklist_rounded),
                          label: const Text('Go to Today'),
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Consistency, not perfection.',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _WeeklySummaryCard(store: store),
                          const SizedBox(height: 16),
                          _WeeklyChartCard(days: days),
                          const SizedBox(height: 16),
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _MetricCard(
                                    icon: Icons.local_fire_department_rounded,
                                    value: '${store.currentStreak}',
                                    label: 'day streak',
                                    caption: 'Days in a row',
                                    iconBackground: scheme.tertiaryContainer,
                                    iconColor: scheme.onTertiaryContainer,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _MetricCard(
                                    icon: Icons.emoji_events_rounded,
                                    value: '${store.bestStreak}',
                                    label: 'best streak',
                                    caption: 'High for the week',
                                    iconBackground: scheme.secondaryContainer,
                                    iconColor: scheme.onSecondaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),
                          Semantics(
                            header: true,
                            child: Text(
                              'By habit',
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Check-ins over the last 7 days.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 14),
                          for (final habit in store.habits) ...[
                            _HabitConsistencyCard(habit: habit, store: store),
                            const SizedBox(height: 10),
                          ],
                        ],
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _WeeklySummaryCard extends StatelessWidget {
  const _WeeklySummaryCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final rate = store.weeklyRate;
    final percent = (rate * 100).round();

    return SurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'Last 7 days',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$percent%',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: rate,
              minHeight: 10,
              backgroundColor: scheme.surfaceContainerHighest,
              color: scheme.primary,
              semanticsLabel: 'Weekly completion',
              semanticsValue: '$percent percent',
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${store.weeklyCompleteDays} of 7 days complete',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyChartCard extends StatelessWidget {
  const _WeeklyChartCard({required this.days});

  final List<DaySummary> days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Daily rhythm',
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 166,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final day in days)
                  Expanded(
                    child: _DayBar(
                      day: day,
                      trackColor: day.isToday
                          ? scheme.primaryContainer.withValues(alpha: 0.7)
                          : scheme.surfaceContainerHighest,
                      fillColor: day.isToday
                          ? scheme.primary
                          : scheme.primary.withValues(alpha: 0.45),
                      labelBackground: day.isToday
                          ? scheme.primaryContainer
                          : Colors.transparent,
                      labelColor: day.isToday
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                      dotColor: day.isToday
                          ? scheme.primary
                          : Colors.transparent,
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
    required this.day,
    required this.trackColor,
    required this.fillColor,
    required this.labelBackground,
    required this.labelColor,
    required this.dotColor,
  });

  final DaySummary day;
  final Color trackColor;
  final Color fillColor;
  final Color labelBackground;
  final Color labelColor;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rate = day.rate;
    final dayName = weekdayName(day.date);
    final detail = day.total == 0
        ? 'no habits scheduled'
        : '${day.completed} of ${day.total} habits complete';

    return Tooltip(
      message: '$dayName: $detail',
      excludeFromSemantics: true,
      child: Semantics(
        label: '$dayName: $detail',
        excludeSemantics: true,
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final barWidth = math.min(
                    26.0,
                    constraints.maxWidth * 0.58,
                  );
                  return Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      Container(
                        width: barWidth,
                        height: constraints.maxHeight,
                        decoration: BoxDecoration(
                          color: trackColor,
                          borderRadius: BorderRadius.circular(barWidth / 2),
                        ),
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: rate),
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) {
                          return Container(
                            width: barWidth,
                            height: constraints.maxHeight * value,
                            decoration: BoxDecoration(
                              color: rate > 0 ? fillColor : Colors.transparent,
                              borderRadius: BorderRadius.circular(barWidth / 2),
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: labelBackground,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                weekdayLetter(day.date),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: labelColor,
                  fontWeight: day.isToday ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.caption,
    required this.iconBackground,
    required this.iconColor,
  });

  final IconData icon;
  final String value;
  final String label;
  final String caption;
  final Color iconBackground;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: scheme.onSurface,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.titleSmall?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitConsistencyCard extends StatelessWidget {
  const _HabitConsistencyCard({required this.habit, required this.store});

  final Habit habit;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = habitAccentFor(habit.color, theme.brightness);
    final days = store.weekDays;
    final count = store.habitWeekCount(habit);

    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              HabitGlyph(icon: habit.icon, accent: habit.color, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  habit.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$count of 7',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Semantics(
            label: '${habit.name}: $count of the last 7 days complete',
            excludeSemantics: true,
            child: Row(
              children: [
                for (var index = 0; index < days.length; index++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: index == days.length - 1 ? 0 : 5,
                      ),
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: store.habitDoneOn(habit, days[index].date)
                              ? accent
                              : scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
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
