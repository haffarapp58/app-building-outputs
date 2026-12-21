import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/common.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
    required this.onEditHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;
  final ValueChanged<Habit> onEditHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final habits = store.habits;
        final total = habits.length;

        return CustomScrollView(
          key: const PageStorageKey<String>('habits-scroll'),
          slivers: [
            const SliverAppBar.large(title: Text('Habits')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              sliver: SliverList.list(
                children: [
                  Text(
                    'Small actions, repeated daily. Tap a habit to make changes.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (total == 0)
                    EmptyState(
                      icon: Icons.checklist_rounded,
                      title: 'Start with one small habit',
                      message:
                          'Pick something you can do in a minute or two. You can always add more later.',
                      actionLabel: 'Add a habit',
                      onAction: onAddHabit,
                    )
                  else ...[
                    SectionHeader(
                      title: 'Daily habits',
                      trailing: _CountBadge(
                        label: total == 1 ? '1 habit' : '$total habits',
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (var index = 0; index < habits.length; index++) ...[
                      _HabitManageCard(
                        habit: habits[index],
                        streak: store.currentStreak(habits[index]),
                        best: store.longestStreak(habits[index]),
                        weekCount: store.completionsInLastDays(
                          habits[index],
                          7,
                        ),
                        onEdit: () => onEditHabit(habits[index]),
                      ),
                      if (index < habits.length - 1) const SizedBox(height: 8),
                    ],
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: 'New habit',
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

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: scheme.onSecondaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({
    required this.habit,
    required this.streak,
    required this.best,
    required this.weekCount,
    required this.onEdit,
  });

  final Habit habit;
  final int streak;
  final int best;
  final int weekCount;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final weekLabel = '$weekCount of 7 days';
    final streakText = streak == 0
        ? 'No active streak'
        : streak == 1
            ? '1-day streak'
            : '$streak-day streak';
    final bestText = best == 0
        ? 'Best: none yet'
        : best == 1
            ? 'Best: 1 day'
            : 'Best: $best days';

    return SurfaceCard(
      onTap: onEdit,
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      borderRadius: 16,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              habit.icon.icon,
              size: 24,
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(habit.title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    '${habit.minutes} min daily · $weekLabel',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$streakText · $bestText',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: streak > 0
                          ? semantic.success
                          : scheme.onSurfaceVariant,
                      fontWeight:
                          streak > 0 ? FontWeight.w700 : FontWeight.w500,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit ${habit.title}',
            color: scheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
