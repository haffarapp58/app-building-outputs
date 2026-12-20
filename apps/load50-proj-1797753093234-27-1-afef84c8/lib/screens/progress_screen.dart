import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_labels.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final colors = theme.extension<AppColors>()!;
        final habits = store.habits;
        final today = store.today;
        final days = lastNDays(today, 7);

        return CustomScrollView(
          slivers: [
            SliverAppBar.large(title: const Text('Progress')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text(
                    'Your last 7 days at a glance.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.insights_outlined,
                      title: 'Nothing to chart yet',
                      message:
                          'Add a habit and start checking in. Your weekly bars and streaks will appear here.',
                      actionLabel: 'Add a habit',
                      onAction: () {
                        HapticFeedback.selectionClick();
                        showHabitSheet(context, store);
                      },
                    )
                  else ...[
                    _SummaryCard(
                      completions: store.weeklyCompletions,
                      possible: store.weeklyPossible,
                      bestStreak: store.bestStreak,
                    ),
                    const SizedBox(height: 16),
                    _SectionCard(
                      title: 'This week',
                      subtitle: 'Habits completed each day',
                      icon: Icons.bar_chart_rounded,
                      child: Column(
                        children: [
                          for (final day in days)
                            Padding(
                              padding: EdgeInsets.only(
                                bottom: day == days.last ? 0 : 12,
                              ),
                              child: _DayBar(
                                day: day,
                                isToday: dayKey(day) == dayKey(today),
                                done: habits
                                    .where((h) => h.isCompletedOn(day))
                                    .length,
                                total: habits.length,
                                activeColor: colors.success,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Habit streaks',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          '7 day view',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _HabitStreakCard(
                          habit: habit,
                          days: days,
                          today: today,
                        ),
                      ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        showHabitSheet(context, store);
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Add habit'),
                    ),
                  ],
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.completions,
    required this.possible,
    required this.bestStreak,
  });

  final int completions;
  final int possible;
  final int bestStreak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = theme.extension<AppColors>()!;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _Stat(
              icon: Icons.task_alt_rounded,
              iconBackground: colors.successContainer,
              iconColor: colors.onSuccessContainer,
              value: '$completions',
              label: 'check-ins out of $possible',
            ),
          ),
          Container(
            width: 1,
            height: 76,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            color: scheme.outlineVariant,
          ),
          Expanded(
            child: _Stat(
              icon: Icons.local_fire_department_rounded,
              iconBackground: colors.streakContainer,
              iconColor: colors.onStreakContainer,
              value: bestStreak == 1 ? '1 day' : '$bestStreak days',
              label: 'best current streak',
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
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
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration:
              BoxDecoration(color: iconBackground, shape: BoxShape.circle),
          child: Icon(icon, size: 22, color: iconColor),
        ),
        const SizedBox(height: 12),
        Text(
          value,
          style: theme.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.child,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 22, color: scheme.onSecondaryContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.isToday,
    required this.done,
    required this.total,
    required this.activeColor,
  });

  final DateTime day;
  final bool isToday;
  final int done;
  final int total;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fraction = total == 0 ? 0.0 : done / total;
    final complete = total > 0 && done == total;

    return Semantics(
      label:
          '${isToday ? 'Today' : shortWeekday(day)}: $done of $total habits completed',
      child: ExcludeSemantics(
        child: Row(
          children: [
            SizedBox(
              width: 44,
              child: Text(
                isToday ? 'Today' : shortWeekday(day),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isToday ? scheme.onSurface : scheme.onSurfaceVariant,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SizedBox(
                height: 14,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final barWidth = (constraints.maxWidth * fraction)
                        .clamp(0.0, constraints.maxWidth);
                    return Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(7),
                          ),
                        ),
                        Container(
                          width: barWidth,
                          decoration: BoxDecoration(
                            color: complete ? activeColor : scheme.primary,
                            borderRadius: BorderRadius.circular(7),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 36,
              child: Text(
                '$done/$total',
                textAlign: TextAlign.right,
                maxLines: 1,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitStreakCard extends StatelessWidget {
  const _HabitStreakCard({
    required this.habit,
    required this.days,
    required this.today,
  });

  final Habit habit;
  final List<DateTime> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = theme.extension<AppColors>()!;
    final habitColor = Color(habit.colorValue);
    final streak = habit.currentStreak(today);
    final weekCount = habit.completionsInLast(today, 7);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: habitColor.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: ExcludeSemantics(
                  child: Text(
                    habit.emoji,
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(fontSize: 22, height: 1),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$weekCount of 7 days done',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: streak > 0
                      ? colors.streakContainer
                      : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      streak > 0
                          ? Icons.local_fire_department
                          : Icons.local_fire_department_outlined,
                      size: 16,
                      color: streak > 0
                          ? colors.onStreakContainer
                          : scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$streak',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: streak > 0
                            ? colors.onStreakContainer
                            : scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final day in days)
                Expanded(
                  child: Column(
                    children: [
                      Semantics(
                        label:
                            '${shortWeekday(day)}: ${habit.isCompletedOn(day) ? 'completed' : 'not completed'}',
                        child: ExcludeSemantics(
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: habit.isCompletedOn(day)
                                  ? colors.success
                                  : scheme.surfaceContainerHighest,
                              shape: BoxShape.circle,
                              border: habit.isCompletedOn(day)
                                  ? null
                                  : Border.all(color: scheme.outlineVariant),
                            ),
                            child: habit.isCompletedOn(day)
                                ? Icon(Icons.check,
                                    size: 14, color: scheme.surface)
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        shortWeekday(day).substring(0, 1),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: dayKey(day) == dayKey(today)
                              ? scheme.onSurface
                              : scheme.onSurfaceVariant,
                          fontWeight: dayKey(day) == dayKey(today)
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
