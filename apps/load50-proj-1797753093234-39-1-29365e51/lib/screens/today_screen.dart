import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  void _toggle(Habit habit) {
    final DateTime today = store.today;
    final int total = store.scheduledCount(today);
    final int doneBefore = store.doneCount(today);
    final bool nowDone = store.toggle(habit.id, today);
    if (nowDone && doneBefore + 1 == total) {
      HapticFeedback.mediumImpact();
    } else if (nowDone) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  Future<void> _showAbout(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        final ColorScheme colors = dialogContext.colors;
        return AlertDialog(
          icon: Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.checklist_rounded,
              size: 28,
              color: colors.onPrimaryContainer,
            ),
          ),
          title: const Text('Load 39-1', textAlign: TextAlign.center),
          content: const Text(
            'A calm habit tracker with a daily checklist. Check off a little every day and watch your streaks build.\n\n'
            'This version keeps your habits for the current session, so they start fresh when you reopen the app.',
            textAlign: TextAlign.center,
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final TextTheme texts = context.texts;
    final DateTime today = store.today;
    final List<Habit> habits = store.scheduledFor(today);
    final int total = habits.length;
    final int done = habits.where((Habit habit) => store.isDone(habit.id, today)).length;
    final bool allDone = total > 0 && done == total;
    final double progress = total == 0 ? 0 : done / total;

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar.large(
            title: const Text('Today'),
            actions: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: IconButton(
                  tooltip: 'About Load 39-1',
                  onPressed: () => _showAbout(context),
                  icon: const Icon(Icons.info_outline),
                ),
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.list(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    formatLongDate(today),
                    style: texts.titleSmall?.copyWith(
                      color: colors.primary,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (total == 0)
                  _buildEmpty(context)
                else ...<Widget>[
                  _TodayHero(
                    done: done,
                    total: total,
                    progress: progress,
                    allDone: allDone,
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text('Daily checklist', style: texts.titleMedium),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$done of $total done',
                          style: texts.labelLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (int i = 0; i < habits.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: i == habits.length - 1 ? 0 : 10,
                      ),
                      child: TodayHabitTile(
                        habit: habits[i],
                        done: store.isDone(habits[i].id, today),
                        streak: store.currentStreak(habits[i]),
                        onToggle: () => _toggle(habits[i]),
                      ),
                    ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () => openHabitEditor(context, store),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add habit'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    final bool hasAny = store.hasHabits;
    return EmptyState(
      icon: hasAny ? Icons.self_improvement : Icons.checklist_rounded,
      title: hasAny ? 'A rest day' : 'Start with one small habit',
      message: hasAny
          ? 'Nothing is scheduled for today. Enjoy the pause, or add a habit for today.'
          : 'Pick something easy to repeat. It will show up here on every day you schedule it.',
      action: FilledButton.icon(
        onPressed: () => openHabitEditor(context, store),
        icon: const Icon(Icons.add_rounded),
        label: Text(hasAny ? 'Add habit for today' : 'Add your first habit'),
      ),
    );
  }
}

class _TodayHero extends StatelessWidget {
  const _TodayHero({
    required this.done,
    required this.total,
    required this.progress,
    required this.allDone,
  });

  final int done;
  final int total;
  final double progress;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final TextTheme texts = context.texts;
    final int remaining = total - done;

    final String title;
    final String message;
    if (allDone) {
      title = 'All done for today';
      message = 'Every habit checked. Come back tomorrow to keep your streaks alive.';
    } else if (done == 0) {
      title = 'Ready when you are';
      message = 'Check off your habits as you go today.';
    } else if (remaining == 1) {
      title = 'Almost there';
      message = 'Just one habit left today.';
    } else if (progress < 0.5) {
      title = 'Nice start';
      message = '$remaining to go. One check at a time.';
    } else {
      title = 'Halfway there';
      message = '$remaining habits left today. Keep going.';
    }

    final Color cardColor = allDone ? colors.tertiaryContainer : colors.primaryContainer;
    final Color onCard = allDone ? colors.onTertiaryContainer : colors.onPrimaryContainer;

    return Semantics(
      container: true,
      label: allDone
          ? 'All $total habits done for today.'
          : '$done of $total habits done today. $title. $message',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: <Widget>[
            ProgressRing(
              value: progress,
              size: 92,
              strokeWidth: 9,
              color: onCard,
              trackColor: onCard.withValues(alpha: 0.16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    '$done',
                    style: texts.headlineMedium?.copyWith(
                      color: onCard,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'of $total',
                    style: texts.labelMedium?.copyWith(
                      color: onCard.withValues(alpha: 0.82),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (allDone)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Icon(Icons.check_circle_rounded, color: onCard, size: 24),
                    ),
                  Text(
                    title,
                    style: texts.titleLarge?.copyWith(
                      color: onCard,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    style: texts.bodyMedium?.copyWith(
                      color: onCard.withValues(alpha: 0.88),
                      height: 1.35,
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
