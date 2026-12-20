import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/emoji_badge.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final TextTheme texts = context.texts;
    final List<Habit> habits = store.habits;
    final List<DaySummary> week = store.recentDays(days: 7);
    final int weekDone = week.fold<int>(0, (int sum, DaySummary day) => sum + day.done);
    final int weekScheduled =
        week.fold<int>(0, (int sum, DaySummary day) => sum + day.scheduled);
    final int weekPercent = weekScheduled == 0
        ? 0
        : ((weekDone / weekScheduled) * 100).round();

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          const SliverAppBar.large(title: Text('Progress')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.list(
              children: <Widget>[
                if (habits.isEmpty)
                  EmptyState(
                    icon: Icons.insights,
                    title: 'Nothing to measure yet',
                    message: 'Add your first habit and your weekly check-ins, streaks and perfect days will show up here.',
                    action: FilledButton.icon(
                      onPressed: () => openHabitEditor(context, store),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add a habit'),
                    ),
                  )
                else ...<Widget>[
                  _WeekCard(
                    week: week,
                    done: weekDone,
                    scheduled: weekScheduled,
                    percent: weekPercent,
                    today: store.today,
                  ),
                  const SizedBox(height: 12),
                  _HighlightsRow(store: store),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text('Habit by habit', style: texts.titleMedium),
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      'Check-ins over the last 7 days.',
                      style: texts.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (int i = 0; i < habits.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: i == habits.length - 1 ? 0 : 10,
                      ),
                      child: _HabitBreakdownCard(
                        habit: habits[i],
                        summary: store.habitSummary(habits[i]),
                        streak: store.currentStreak(habits[i]),
                      ),
                    ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () => openHabitEditor(context, store),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add habit'),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Text(
                      'Load 39-1 · Small steps, every day',
                      textAlign: TextAlign.center,
                      style: texts.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.week,
    required this.done,
    required this.scheduled,
    required this.percent,
    required this.today,
  });

  final List<DaySummary> week;
  final int done;
  final int scheduled;
  final int percent;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final TextTheme texts = context.texts;
    final DateTime first = week.first.date;
    final DateTime last = week.last.date;
    final String range = first.month == last.month
        ? '${monthShortNames[first.month - 1]} ${first.day} to ${last.day}'
        : '${formatShortDate(first)} to ${formatShortDate(last)}';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.45)),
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
                    Text('Last 7 days', style: texts.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      range,
                      style: texts.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      scheduled == 0
                          ? 'No check-ins scheduled yet.'
                          : '$done of $scheduled check-ins',
                      style: texts.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '$percent%',
                  style: texts.titleLarge?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 132,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int i = 0; i < week.length; i++)
                  Expanded(
                    child: _DayBar(
                      summary: week[i],
                      isToday: week[i].date.isAtSameMomentAs(today),
                      isLast: i == week.length - 1,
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
    required this.summary,
    required this.isToday,
    required this.isLast,
  });

  final DaySummary summary;
  final bool isToday;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final TextTheme texts = context.texts;
    final AppSemanticColors semantic = context.semantic;
    final bool dark = context.isDark;
    final bool hasScheduled = summary.scheduled > 0;
    final double heightFactor = hasScheduled ? summary.ratio.clamp(0.0, 1.0) : 0.0;
    final Color fillColor = summary.isComplete
        ? semantic.success
        : colors.primary.withValues(alpha: 0.62);
    final Color trackColor = isToday
        ? colors.primary.withValues(alpha: dark ? 0.3 : 0.2)
        : colors.surfaceContainerHighest;
    final String description = hasScheduled
        ? '${summary.done} of ${summary.scheduled} habits done'
        : 'no habits scheduled';

    return Semantics(
      label: '${weekdayLong(summary.date.weekday)}: $description',
      excludeSemantics: true,
      child: Padding(
        padding: EdgeInsets.only(left: isLast ? 3 : 0, right: isLast ? 0 : 3),
        child: Column(
          children: <Widget>[
            Expanded(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double trackHeight = constraints.maxHeight;
                  final double barHeight = summary.done == 0
                      ? 0
                      : (trackHeight * heightFactor).clamp(10.0, trackHeight).toDouble();
                  return Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: 20,
                      height: trackHeight,
                      alignment: Alignment.bottomCenter,
                      decoration: BoxDecoration(
                        color: trackColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: barHeight > 0
                          ? TweenAnimationBuilder<double>(
                              tween: Tween<double>(end: barHeight),
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeOutCubic,
                              builder: (BuildContext context, double value, Widget? _) {
                                return Container(
                                  height: value,
                                  decoration: BoxDecoration(
                                    color: fillColor,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                );
                              },
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              weekdayNarrow(summary.date.weekday),
              style: texts.labelMedium?.copyWith(
                color: isToday ? colors.primary : colors.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isToday ? colors.primary : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HighlightsRow extends StatelessWidget {
  const _HighlightsRow({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final AppSemanticColors semantic = context.semantic;
    final Habit? best = store.habitWithBestStreak();
    final int bestValue = best == null ? 0 : store.bestStreak(best);
    final int perfect = store.perfectDays();

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: _StatCard(
              icon: Icons.local_fire_department_rounded,
              iconBackground: semantic.streakContainer,
              iconColor: semantic.streak,
              value: '$bestValue',
              unit: bestValue == 1 ? 'day' : 'days',
              title: 'Best streak',
              caption: best == null || bestValue == 0
                  ? 'No streak yet. Check in today to start one.'
                  : best.name,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              icon: Icons.task_alt_rounded,
              iconBackground: semantic.successContainer,
              iconColor: semantic.onSuccessContainer,
              value: '$perfect',
              unit: perfect == 1 ? 'day' : 'days',
              title: 'Perfect days',
              caption: perfect == 0
                  ? 'Finish every habit in a day to earn one.'
                  : 'All habits done, in the last 30 days.',
            ),
          ),
        ],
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
    required this.unit,
    required this.title,
    required this.caption,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String value;
  final String unit;
  final String title;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final TextTheme texts = context.texts;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: iconBackground, shape: BoxShape.circle),
            child: Icon(icon, size: 22, color: iconColor),
          ),
          const SizedBox(height: 14),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 5,
            children: <Widget>[
              Text(
                value,
                style: texts.headlineMedium?.copyWith(height: 1.0),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  unit,
                  style: texts.labelLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(title, style: texts.titleSmall),
          const SizedBox(height: 2),
          Text(
            caption,
            style: texts.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitBreakdownCard extends StatelessWidget {
  const _HabitBreakdownCard({
    required this.habit,
    required this.summary,
    required this.streak,
  });

  final Habit habit;
  final HabitSummary summary;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final TextTheme texts = context.texts;
    final AppSemanticColors semantic = context.semantic;
    final bool dark = context.isDark;
    final Color accent = habitAccent(habit.colorValue, Theme.of(context).brightness);
    final String progressText =
        summary.scheduled == 0 ? 'Not scheduled' : '${summary.done} of ${summary.scheduled}';
    final String status = streak > 0 ? streakLabel(streak) : 'No active streak';
    final double ratio = summary.scheduled == 0 ? 0 : summary.ratio.clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              EmojiBadge(emoji: habit.emoji, colorValue: habit.colorValue, size: 40, radius: 12),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  habit.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: texts.titleSmall,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                progressText,
                style: texts.labelLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: accent.withValues(alpha: dark ? 0.24 : 0.16),
              valueColor: AlwaysStoppedAnimation<Color>(accent),
              semanticsLabel: '${habit.name} progress, $progressText',
              semanticsValue: '${(ratio * 100).round()}%',
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Icon(
                Icons.local_fire_department_rounded,
                size: 16,
                color: streak > 0
                    ? semantic.streak
                    : colors.onSurfaceVariant.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  status,
                  style: texts.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
