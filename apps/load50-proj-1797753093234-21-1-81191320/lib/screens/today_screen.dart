import 'package:flutter/material.dart';

import '../state/habit_tracker.dart';
import '../theme/app_theme.dart';
import '../utils/date_labels.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_checklist_tile.dart';
import '../widgets/habit_form_sheet.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.tracker});

  final HabitTracker tracker;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: tracker,
      builder: (context, _) => _TodayView(tracker: tracker),
    );
  }
}

class _TodayView extends StatelessWidget {
  const _TodayView({required this.tracker});

  final HabitTracker tracker;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = tracker.habits;
    final done = tracker.completedTodayCount;
    final total = tracker.totalHabits;

    return CustomScrollView(
      slivers: [
        const SliverAppBar.large(title: Text('Today')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Row(
                children: [
                  Icon(Icons.today_rounded, size: 18, color: scheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      formatFullDate(tracker.today),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _TodayProgressCard(
                done: done,
                total: total,
                progress: tracker.todayProgress,
                bestStreak: tracker.bestActiveStreak,
              ),
              if (habits.isNotEmpty) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => showHabitFormSheet(context, tracker),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add a habit'),
                  ),
                ),
                const SizedBox(height: 24),
                _ChecklistHeader(done: done, total: total),
                const SizedBox(height: 12),
                for (final habit in habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: HabitChecklistTile(
                      habit: habit,
                      completed: habit.isCompletedOn(
                        HabitTracker.dateKey(tracker.today),
                      ),
                      streak: tracker.currentStreak(habit),
                      onToggle: () => tracker.toggleToday(habit.id),
                    ),
                  ),
              ] else ...[
                const SizedBox(height: 8),
                EmptyState(
                  icon: Icons.playlist_add_check_circle_rounded,
                  title: 'Your checklist is empty',
                  message:
                      'Create your first habit and start checking off small '
                      'wins each day.',
                  action: FilledButton.icon(
                    onPressed: () => showHabitFormSheet(context, tracker),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Create a habit'),
                  ),
                ),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

class _ChecklistHeader extends StatelessWidget {
  const _ChecklistHeader({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtitle = done == total
        ? 'All $total checked off for today'
        : '$done of $total checked off today';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Daily checklist', style: theme.textTheme.titleLarge),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({
    required this.done,
    required this.total,
    required this.progress,
    required this.bestStreak,
  });

  final int done;
  final int total;
  final double progress;
  final int bestStreak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;
    final allDone = total > 0 && done == total;
    final cardColor = allDone
        ? AppColors.successContainer(brightness)
        : scheme.surfaceContainer;
    final titleColor =
        allDone ? AppColors.onSuccessContainer(brightness) : scheme.onSurface;
    final bodyColor = allDone
        ? AppColors.onSuccessContainer(brightness)
        : scheme.onSurfaceVariant;
    final accent = allDone ? AppColors.success(brightness) : scheme.primary;
    final copy = _progressCopy(done: done, total: total, allDone: allDone);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          ProgressRing(
            progress: progress,
            size: 96,
            strokeWidth: 10,
            trackColor:
                allDone ? scheme.surface : scheme.surfaceContainerHighest,
            color: allDone ? AppColors.success(brightness) : scheme.primary,
            center: Text(
              '${(progress * 100).round()}%',
              style: theme.textTheme.titleLarge?.copyWith(
                color: titleColor,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      allDone
                          ? Icons.verified_rounded
                          : Icons.auto_awesome_rounded,
                      size: 16,
                      color: accent,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'TODAY AT A GLANCE',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  copy.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: titleColor,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  copy.body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: bodyColor,
                  ),
                ),
                if (total > 0) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: allDone
                          ? scheme.surface
                          : scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.local_fire_department_rounded,
                          size: 16,
                          color: AppColors.streak(brightness),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            bestStreak == 0
                                ? 'No streak yet'
                                : '$bestStreak-day streak',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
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

({String title, String body}) _progressCopy({
  required int done,
  required int total,
  required bool allDone,
}) {
  if (total == 0) {
    return (
      title: 'A fresh page',
      body: 'Add a habit and your daily checklist will appear here.',
    );
  }
  if (allDone) {
    return (
      title: 'All done for today',
      body: 'Every habit checked. Take a moment to enjoy the win.',
    );
  }
  if (done == 0) {
    return (
      title: 'Ready when you are',
      body: 'Nothing checked yet. Start with the easiest one.',
    );
  }
  if (done * 2 == total) {
    return (
      title: 'Halfway there',
      body: '$done of $total checked. Keep the momentum going.',
    );
  }
  if (done * 2 < total) {
    return (
      title: 'Nice start',
      body: '$done of $total checked. One small win at a time.',
    );
  }
  return (
    title: 'Almost there',
    body: '$done of $total checked. Just ${total - done} to go.',
  );
}
