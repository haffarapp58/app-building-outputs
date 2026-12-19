import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/date_helpers.dart';
import '../widgets/app_empty_state.dart';
import '../widgets/emoji_badge.dart';
import '../widgets/progress_ring.dart';
import '../widgets/section_header.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.onOpenHabits,
    required this.onCreateHabit,
  });

  final VoidCallback onOpenHabits;
  final VoidCallback onCreateHabit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final store = HabitScope.of(context);
    final today = store.today;
    final habits = store.habitsForDay(today);
    final total = habits.length;
    final completed =
        habits.where((habit) => store.isCompleted(habit.id, today)).length;
    final hasAnyHabits = store.allHabits.isNotEmpty;
    final hasActiveHabits = store.activeHabits.isNotEmpty;

    return CustomScrollView(
      primary: false,
      slivers: [
        const SliverAppBar.large(
          pinned: true,
          automaticallyImplyLeading: false,
          title: Text('Today'),
        ),
        if (habits.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: hasActiveHabits
                  ? AppEmptyState(
                      icon: Icons.weekend_outlined,
                      title: 'A lighter day',
                      message:
                          'No habits are scheduled for today. Enjoy the pause, or add something for today.',
                      action: FilledButton.icon(
                        onPressed: onOpenHabits,
                        icon: const Icon(Icons.checklist_rounded),
                        label: const Text('Review habits'),
                      ),
                    )
                  : AppEmptyState(
                      icon: hasAnyHabits
                          ? Icons.pause_circle_outline_rounded
                          : Icons.checklist_rounded,
                      title: hasAnyHabits
                          ? 'No active habits'
                          : 'Start with one small habit',
                      message: hasAnyHabits
                          ? 'Everything is paused right now. Open Habits to pick up where you left off.'
                          : 'Your daily checklist will live here. Add a habit you can repeat today.',
                      action: FilledButton.icon(
                        onPressed: hasAnyHabits ? onOpenHabits : onCreateHabit,
                        icon: Icon(
                          hasAnyHabits ? Icons.tune_rounded : Icons.add_rounded,
                        ),
                        label: Text(
                          hasAnyHabits ? 'Review habits' : 'Create a habit',
                        ),
                      ),
                    ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            sliver: SliverList.list(
              children: [
                Text(
                  formatLongDate(today).toUpperCase(),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.primary,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                _TodayProgressCard(
                  completed: completed,
                  total: total,
                  bestStreak: store.bestCurrentStreak,
                ),
                const SizedBox(height: 24),
                ..._buildSections(store, today, habits),
                const SizedBox(height: 104),
              ],
            ),
          ),
      ],
    );
  }

  List<Widget> _buildSections(
    HabitStore store,
    DateTime today,
    List<Habit> habits,
  ) {
    final widgets = <Widget>[];
    for (final part in DayPart.values) {
      final partHabits = habits
          .where((habit) => habit.dayPart == part)
          .toList(growable: false);
      if (partHabits.isEmpty) continue;

      final doneCount = partHabits
          .where((habit) => store.isCompleted(habit.id, today))
          .length;

      widgets.add(
        SectionHeader(
          title: part.label,
          icon: part.icon,
          countLabel: '$doneCount/${partHabits.length}',
          padding: EdgeInsets.only(top: widgets.isEmpty ? 0 : 24, bottom: 8),
        ),
      );
      for (final habit in partHabits) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _HabitCheckCard(habit: habit, store: store, date: today),
          ),
        );
      }
    }
    return widgets;
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({
    required this.completed,
    required this.total,
    required this.bestStreak,
  });

  final int completed;
  final int total;
  final int bestStreak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final textTheme = theme.textTheme;
    final ratio = total == 0 ? 0.0 : completed / total;
    final remaining = total - completed;
    final percent = (ratio * 100).round();

    final headline =
        remaining == 0 ? 'All done for today' : '$completed of $total done';
    final message = switch (remaining) {
      0 =>
        'Everything on your list is checked off. Enjoy the rest of your day.',
      1 when completed == 0 => 'Pick one small win to get started.',
      1 => 'Just one habit left. You have got this.',
      _ => '$remaining habits to go. Keep the momentum going.',
    };

    final ring = ProgressRing(
      value: ratio,
      centerLabel: '$percent%',
      semanticsLabel: '$completed of $total habits completed today',
    );

    final textColumn = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          headline,
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          message,
          style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        ),
        if (bestStreak > 0) ...[
          const SizedBox(height: 12),
          Container(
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
                Flexible(
                  child: Text(
                    'Top streak: $bestStreak ${bestStreak == 1 ? 'day' : 'days'}',
                    style: textTheme.labelMedium?.copyWith(
                      color: context.onSuccessContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final stack = constraints.maxWidth < 280 ||
                MediaQuery.textScalerOf(context).scale(16) > 22;
            if (stack) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ring,
                  const SizedBox(height: 16),
                  textColumn,
                ],
              );
            }
            return Row(
              children: [
                ring,
                const SizedBox(width: 16),
                Expanded(child: textColumn),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HabitCheckCard extends StatelessWidget {
  const _HabitCheckCard({
    required this.habit,
    required this.store,
    required this.date,
  });

  final Habit habit;
  final HabitStore store;
  final DateTime date;

  void _toggle(BuildContext context) {
    final wasDone = store.isCompleted(habit.id, date);
    store.setCompleted(habit.id, date, !wasDone);
    if (wasDone) {
      HapticFeedback.selectionClick();
    } else {
      HapticFeedback.mediumImpact();
    }

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 3),
        persist: false,
        content: Text(
          wasDone
              ? '${habit.name} marked as not done.'
              : 'Nice work. ${habit.name} is done.',
        ),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.setCompleted(habit.id, date, wasDone),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final completed = store.isCompleted(habit.id, date);
    final streak = store.currentStreak(habit.id);
    final streakLabel = '$streak day streak';

    final meta = completed
        ? (streak > 0 ? 'Done today · $streak day streak' : 'Done today')
        : (streak > 0 ? streakLabel : habit.scheduleLabel);
    final metaIcon = completed
        ? Icons.check_circle_rounded
        : (streak > 0
            ? Icons.local_fire_department_rounded
            : Icons.event_repeat_rounded);
    final metaColor =
        completed || streak > 0 ? context.success : colors.onSurfaceVariant;
    final background = completed
        ? Color.alphaBlend(
            colors.primaryContainer.withValues(alpha: 0.42),
            colors.surfaceContainerLow,
          )
        : colors.surfaceContainerLow;
    final borderColor = completed
        ? colors.primary.withValues(alpha: 0.45)
        : colors.outlineVariant.withValues(alpha: 0.5);
    final semanticsLabel = completed
        ? '${habit.name}, done today${streak > 0 ? ', $streak day streak' : ''}'
        : '${habit.name}, not done${streak > 0 ? ', $streak day streak' : ''}';

    return Semantics(
      button: true,
      toggled: completed,
      label: semanticsLabel,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => _toggle(context),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              child: Row(
                children: [
                  EmojiBadge(
                    emoji: habit.emoji,
                    size: 44,
                    backgroundColor: completed
                        ? colors.surface.withValues(alpha: 0.78)
                        : colors.secondaryContainer,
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
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(metaIcon, size: 15, color: metaColor),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                meta,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: metaColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutBack,
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: completed ? colors.primary : Colors.transparent,
                      border: Border.all(
                        color: completed ? colors.primary : colors.outline,
                        width: 2,
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      transitionBuilder: (child, animation) => ScaleTransition(
                        scale: animation,
                        child: FadeTransition(opacity: animation, child: child),
                      ),
                      child: completed
                          ? Icon(
                              Icons.check_rounded,
                              key: const ValueKey('done'),
                              size: 24,
                              color: colors.onPrimary,
                            )
                          : const SizedBox.shrink(key: ValueKey('open')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
