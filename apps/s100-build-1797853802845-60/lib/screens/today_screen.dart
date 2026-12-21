import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../date_format.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/habit_checklist_tile.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final today = store.today;
        final habits = store.habits;
        final total = habits.length;
        final done = store.completedCountOn(today);

        return CustomScrollView(
          key: const PageStorageKey<String>('today-scroll'),
          slivers: [
            const SliverAppBar.large(title: Text('Today')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              sliver: SliverList.list(
                children: [
                  _DateLine(date: today),
                  const SizedBox(height: 16),
                  if (total == 0)
                    EmptyState(
                      icon: Icons.checklist_rounded,
                      title: 'A calmer day starts small',
                      message:
                          'Add a habit and it will appear on your daily checklist.',
                      actionLabel: 'Add your first habit',
                      onAction: onAddHabit,
                    )
                  else ...[
                    _TodayHero(done: done, total: total),
                    const SizedBox(height: 24),
                    SectionHeader(
                      title: 'Daily checklist',
                      subtitle: done == total
                          ? 'Everything is checked off. Enjoy the pause.'
                          : 'Check off each habit as you go.',
                    ),
                    const SizedBox(height: 12),
                    for (var index = 0; index < habits.length; index++) ...[
                      HabitChecklistTile(
                        habit: habits[index],
                        isDone: habits[index].isCompletedOn(today),
                        streak: store.currentStreak(habits[index]),
                        onToggle: () {
                          final nowDone = store.toggleHabit(habits[index].id);
                          if (nowDone) {
                            HapticFeedback.mediumImpact();
                          } else {
                            HapticFeedback.selectionClick();
                          }
                        },
                      ),
                      if (index < habits.length - 1) const SizedBox(height: 8),
                    ],
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: 'Add another habit',
                      icon: Icons.add_rounded,
                      onPressed: onAddHabit,
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DateLine extends StatelessWidget {
  const _DateLine({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        Icon(Icons.calendar_today_outlined, size: 18, color: scheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            formatFullDate(date),
            style: theme.textTheme.titleSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _TodayHero extends StatelessWidget {
  const _TodayHero({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final isComplete = total > 0 && done == total;
    final remaining = total - done;
    final badgeText = isComplete
        ? 'ALL DONE'
        : done == 0
            ? 'TODAY'
            : 'IN PROGRESS';
    final title = isComplete
        ? 'All done for today.'
        : done == 0
            ? 'Ready when you are.'
            : 'Keep your rhythm.';
    final message = isComplete
        ? 'Nicely paced. Let the calm settle in.'
        : done == 0
            ? 'Pick one small habit and begin.'
            : '$remaining left. One check at a time.';
    final badgeForeground =
        isComplete ? semantic.onSuccessContainer : scheme.onPrimaryContainer;
    final badgeBackground =
        isComplete ? semantic.successContainer : scheme.primaryContainer;
    final percent = total == 0 ? 0 : (done / total * 100).round();

    final ring = ProgressRing(
      progress: total == 0 ? 0 : done / total,
      semanticLabel: '$done of $total habits done today, $percent percent',
      size: 112,
      strokeWidth: 10,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$done/$total',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'done',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: badgeBackground,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isComplete) ...[
                  Icon(
                    Icons.check_rounded,
                    size: 14,
                    color: badgeForeground,
                  ),
                  const SizedBox(width: 4),
                ],
                Text(
                  badgeText,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: badgeForeground,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(height: 1.15),
        ),
        const SizedBox(height: 6),
        Text(
          message,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ],
    );

    return SurfaceCard(
      padding: const EdgeInsets.all(20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 260) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Center(child: ring), const SizedBox(height: 16), copy],
            );
          }
          return Row(
            children: [ring, const SizedBox(width: 20), Expanded(child: copy)],
          );
        },
      ),
    );
  }
}
