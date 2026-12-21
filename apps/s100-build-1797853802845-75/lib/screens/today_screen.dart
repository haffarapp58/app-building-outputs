import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../util/formats.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final habits = store.habits;
    final done = store.completedTodayCount;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: <Widget>[
        _ChallengeCard(store: store),
        const SizedBox(height: 24),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                "Today's checklist",
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (habits.isNotEmpty)
              Text(
                '$done of ${habits.length}',
                style: textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (habits.isEmpty)
          EmptyState(
            icon: Icons.spa_rounded,
            title: 'Your checklist is empty',
            message:
                'Add the first habit you want to repeat through your 75-day reset.',
            actionLabel: 'Create your first habit',
            onAction: () => showAddHabitSheet(context),
          )
        else ...<Widget>[
          for (final habit in habits) ...<Widget>[
            HabitTile(
              habit: habit,
              done: store.isCompleted(habit),
              onToggle: () => _toggle(context, store, habit),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () => showAddHabitSheet(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add habit'),
          ),
        ],
      ],
    );
  }

  void _toggle(BuildContext context, HabitStore store, Habit habit) {
    final wasDone = store.isCompleted(habit);
    store.toggleHabit(habit);
    if (!store.hapticsEnabled) return;
    if (wasDone) {
      HapticFeedback.selectionClick();
    } else {
      HapticFeedback.lightImpact();
    }
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final progress = store.todayProgress;

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.self_improvement_rounded,
                    color: scheme.onPrimaryContainer,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Day ${store.dayNumber} of ${HabitStore.challengeLength}',
                        style: textTheme.titleMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        shortDate(store.today),
                        style: textTheme.bodySmall?.copyWith(
                          color:
                              scheme.onPrimaryContainer.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: textTheme.titleLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double value, Widget? child) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 10,
                    backgroundColor:
                        scheme.onPrimaryContainer.withValues(alpha: 0.15),
                    color: scheme.primary,
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Text(
              _message(store, progress),
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onPrimaryContainer.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _message(HabitStore store, double progress) {
    if (store.habits.isEmpty) return 'Add a habit to begin your reset.';
    if (progress == 0) return 'A calm start. Pick one habit to begin.';
    if (progress < 0.5) return 'Nice momentum. Keep it gentle.';
    if (progress < 1) return 'You are close. One step at a time.';
    return 'All done for today. Rest well.';
  }
}
