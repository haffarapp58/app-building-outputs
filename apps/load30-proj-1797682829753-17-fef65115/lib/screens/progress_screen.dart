import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/date_helpers.dart';
import '../widgets/app_empty_state.dart';
import '../widgets/emoji_badge.dart';
import '../widgets/section_header.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({
    super.key,
    required this.onCreateHabit,
    required this.onOpenHabits,
  });

  final VoidCallback onCreateHabit;
  final VoidCallback onOpenHabits;

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int _weekOffset = 0;

  void _shiftWeek(int delta) {
    final next = _weekOffset + delta;
    if (next > 0) return;
    HapticFeedback.selectionClick();
    setState(() => _weekOffset = next);
  }

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final allHabits = store.allHabits;
    final activeHabits = store.activeHabits;
    final today = store.today;
    final weekStart = addDays(startOfWeek(today), _weekOffset * 7);
    final summary = store.weekSummary(weekStart);
    final isCurrentWeek = _weekOffset == 0;

    return CustomScrollView(
      primary: false,
      slivers: [
        const SliverAppBar.large(
          pinned: true,
          automaticallyImplyLeading: false,
          title: Text('Progress'),
        ),
        if (allHabits.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: AppEmptyState(
                icon: Icons.insights_rounded,
                title: 'Your progress starts here',
                message:
                    'Create a habit and check in each day. Your weekly rhythm and streaks will show up here.',
                action: FilledButton.icon(
                  onPressed: widget.onCreateHabit,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Create a habit'),
                ),
              ),
            ),
          )
        else if (activeHabits.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: AppEmptyState(
                icon: Icons.pause_circle_outline_rounded,
                title: 'No active habits',
                message:
                    'Resume a habit from the Habits tab to start building progress again.',
                action: FilledButton.icon(
                  onPressed: widget.onOpenHabits,
                  icon: const Icon(Icons.tune_rounded),
                  label: const Text('Go to Habits'),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            sliver: SliverList.list(
              children: [
                _WeekNavigator(
                  weekOffset: _weekOffset,
                  weekStart: weekStart,
                  onPrevious: () => _shiftWeek(-1),
                  onNext: _weekOffset < 0 ? () => _shiftWeek(1) : null,
                ),
                const SizedBox(height: 16),
                _WeeklySummaryCard(
                  summary: summary,
                  bestStreak: isCurrentWeek ? store.bestCurrentStreak : null,
                ),
                const SizedBox(height: 16),
                _WeeklyBarsCard(summary: summary, today: today),
                const SizedBox(height: 24),
                SectionHeader(
                  title: isCurrentWeek ? 'Habit streaks' : 'Habits that week',
                  icon: Icons.local_fire_department_rounded,
                ),
                const SizedBox(height: 8),
                for (final habit in activeHabits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _HabitStreakCard(
                      habit: habit,
                      store: store,
                      summary: summary,
                      today: today,
                      showStreak: isCurrentWeek,
                    ),
                  ),
                const SizedBox(height: 24),
              ],
            ),
          ),
      ],
    );
  }
}

class _WeekNavigator extends StatelessWidget {
  const _WeekNavigator({
    required this.weekOffset,
    required this.weekStart,
    required this.onPrevious,
    required this.onNext,
  });

  final int weekOffset;
  final DateTime weekStart;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        IconButton.filledTonal(
          onPressed: onPrevious,
          tooltip: 'Previous week',
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              children: [
                Text(
                  weekOffsetLabel(weekOffset),
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formatWeekRange(weekStart),
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        IconButton.filledTonal(
          onPressed: onNext,
          tooltip: 'Next week',
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}

class _WeeklySummaryCard extends StatelessWidget {
  const _WeeklySummaryCard({required this.summary, this.bestStreak});

  final WeekSummary summary;
  final int? bestStreak;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final percent = (summary.ratio * 100).round();
    final noSchedule = summary.scheduled == 0;
    final streak = bestStreak ?? 0;
    final hasChips = summary.perfectDays > 0 || streak > 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Weekly completion',
                        style: textTheme.titleSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$percent%',
                        style: textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        noSchedule
                            ? 'No habits scheduled this week'
                            : '${summary.completed} of ${summary.scheduled} check-ins completed',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    Icons.insights_rounded,
                    size: 28,
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _ProgressBar(value: summary.ratio, percent: percent),
            if (hasChips) ...[
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (summary.perfectDays > 0)
                    _StatChip(
                      icon: Icons.auto_awesome_rounded,
                      label:
                          '${summary.perfectDays} perfect ${summary.perfectDays == 1 ? 'day' : 'days'}',
                    ),
                  if (streak > 0)
                    _StatChip(
                      icon: Icons.local_fire_department_rounded,
                      label:
                          'Top streak: $streak ${streak == 1 ? 'day' : 'days'}',
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value, required this.percent});

  final double value;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: 'Weekly completion',
      value: '$percent%',
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: SizedBox(
          height: 10,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: colors.surfaceContainerHighest),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  begin: 0,
                  end: value.clamp(0.0, 1.0).toDouble(),
                ),
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
                builder: (context, animated, child) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: animated,
                      heightFactor: 1,
                      child: child,
                    ),
                  );
                },
                child: ColoredBox(color: colors.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: context.successContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: context.onSuccessContainer),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: textTheme.labelMedium?.copyWith(
                color: context.onSuccessContainer,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyBarsCard extends StatelessWidget {
  const _WeeklyBarsCard({required this.summary, required this.today});

  final WeekSummary summary;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Daily rhythm',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Completed habits out of those scheduled each day.',
              style: textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final day in summary.days)
                  Expanded(
                    child: _DayBar(
                      day: day,
                      isToday: isSameDate(day.date, today),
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

class _DayBar extends StatelessWidget {
  const _DayBar({required this.day, required this.isToday});

  final DayProgress day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final hasScheduled = day.scheduled > 0;
    final label = day.isFuture || !hasScheduled
        ? '–'
        : formatDayProgress(day.completed, day.scheduled);
    final weekdayName = weekdayNames[day.date.weekday - 1];
    final initial = weekdayInitials[day.date.weekday - 1];

    final String semantics;
    if (day.isFuture) {
      semantics = hasScheduled
          ? '$weekdayName: ${day.scheduled} habits scheduled, upcoming'
          : '$weekdayName: no habits scheduled';
    } else if (!hasScheduled) {
      semantics = '$weekdayName: no habits scheduled';
    } else {
      semantics =
          '$weekdayName: ${day.completed} of ${day.scheduled} habits completed';
    }

    final trackColor = isToday
        ? colors.primaryContainer.withValues(alpha: 0.6)
        : colors.surfaceContainerHighest
            .withValues(alpha: day.isFuture ? 0.45 : 0.9);

    return Semantics(
      label: semantics,
      excludeSemantics: true,
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            style: textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: isToday ? colors.primary : colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 20,
            height: 76,
            clipBehavior: Clip.antiAlias,
            alignment: Alignment.bottomCenter,
            decoration: BoxDecoration(
              color: trackColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: day.ratio),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
              builder: (context, animated, child) {
                return SizedBox(height: 76 * animated, child: child);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isToday ? colors.primaryContainer : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Text(
              initial,
              style: textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: isToday
                    ? colors.onPrimaryContainer
                    : colors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isToday ? colors.primary : Colors.transparent,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitStreakCard extends StatelessWidget {
  const _HabitStreakCard({
    required this.habit,
    required this.store,
    required this.summary,
    required this.today,
    required this.showStreak,
  });

  final Habit habit;
  final HabitStore store;
  final WeekSummary summary;
  final DateTime today;
  final bool showStreak;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final streak = showStreak ? store.currentStreak(habit.id) : 0;

    final scheduledSoFar = summary.days
        .where(
          (day) => !day.isFuture && store.isHabitScheduledOn(habit, day.date),
        )
        .toList(growable: false);
    final hasAnyScheduled =
        summary.days.any((day) => store.isHabitScheduledOn(habit, day.date));
    final doneCount = scheduledSoFar
        .where((day) => store.isCompleted(habit.id, day.date))
        .length;

    final countLabel = scheduledSoFar.isNotEmpty
        ? '$doneCount of ${scheduledSoFar.length} check-ins'
        : (hasAnyScheduled
            ? 'No check-ins due yet'
            : 'Not scheduled this week');

    final dayDescriptions = summary.days.map((day) {
      final scheduled = store.isHabitScheduledOn(habit, day.date);
      final done =
          scheduled && !day.isFuture && store.isCompleted(habit.id, day.date);
      final status = done
          ? 'completed'
          : (scheduled
              ? (day.isFuture ? 'upcoming' : 'not completed')
              : 'not scheduled');
      return '${weekdayNames[day.date.weekday - 1]} $status';
    }).join(', ');

    final semanticsLabel =
        '${habit.name}, $countLabel${streak > 0 ? ', $streak day streak' : ''}. $dayDescriptions';

    return Semantics(
      container: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  EmojiBadge(emoji: habit.emoji, size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          countLabel,
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (streak > 0) ...[
                    const SizedBox(width: 8),
                    _StreakChip(streak: streak),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  for (final day in summary.days)
                    Expanded(
                      child: _HabitDayDot(
                        habit: habit,
                        day: day,
                        store: store,
                        isToday: isSameDate(day.date, today),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StreakChip extends StatelessWidget {
  const _StreakChip({required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: context.successContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            size: 16,
            color: context.onSuccessContainer,
          ),
          const SizedBox(width: 4),
          Text(
            '$streak ${streak == 1 ? 'day' : 'days'}',
            style: textTheme.labelMedium?.copyWith(
              color: context.onSuccessContainer,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitDayDot extends StatelessWidget {
  const _HabitDayDot({
    required this.habit,
    required this.day,
    required this.store,
    required this.isToday,
  });

  final Habit habit;
  final DayProgress day;
  final HabitStore store;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final scheduled = store.isHabitScheduledOn(habit, day.date);
    final done =
        scheduled && !day.isFuture && store.isCompleted(habit.id, day.date);
    final initial = weekdayInitials[day.date.weekday - 1];

    final Widget mark;
    if (done) {
      mark = Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.primary,
        ),
        child: Icon(Icons.check_rounded, size: 18, color: colors.onPrimary),
      );
    } else if (scheduled) {
      mark = Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: day.isFuture
              ? colors.surfaceContainerHigh.withValues(alpha: 0.55)
              : colors.surfaceContainerHigh,
        ),
        child: Icon(
          Icons.radio_button_unchecked_rounded,
          size: 18,
          color: colors.onSurfaceVariant,
        ),
      );
    } else {
      mark = SizedBox(
        width: 30,
        height: 30,
        child: Icon(Icons.remove_rounded, size: 18, color: colors.outline),
      );
    }

    return Column(
      children: [
        Text(
          initial,
          textAlign: TextAlign.center,
          style: textTheme.labelSmall?.copyWith(
            fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
            color: isToday ? colors.primary : colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(width: 30, height: 30, child: Center(child: mark)),
        const SizedBox(height: 2),
        Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isToday ? colors.primary : Colors.transparent,
          ),
        ),
      ],
    );
  }
}
