import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/common.dart';
import '../widgets/habit_editor_sheet.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _openEditor(BuildContext context, {Habit? habit}) {
    return showHabitEditor(context, store, habit: habit);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final habits = store.habits;
        final hasHabits = habits.isNotEmpty;

        return CustomScrollView(
          key: const PageStorageKey<String>('habits-scroll'),
          slivers: [
            SliverAppBar.large(
              title: const Text('Habits'),
              actions: hasHabits
                  ? [
                      Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: FilledButton.icon(
                          onPressed: () => _openEditor(context),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('New habit'),
                        ),
                      ),
                    ]
                  : null,
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                child: !hasHabits
                    ? EmptyState(
                        icon: Icons.spa_rounded,
                        title: 'Build your routine',
                        message:
                            'Create a habit you can finish in two minutes. You can add more anytime.',
                        action: FilledButton.icon(
                          onPressed: () => _openEditor(context),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Create a habit'),
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Shape a routine that fits your day.',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 20),
                          for (final habit in habits) ...[
                            _HabitCard(
                              habit: habit,
                              consistencyCount: store.habitWeekCount(habit),
                              onEdit: () => _openEditor(context, habit: habit),
                            ),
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

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.habit,
    required this.consistencyCount,
    required this.onEdit,
  });

  final Habit habit;
  final int consistencyCount;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Semantics(
      button: true,
      label: 'Edit ${habit.name}',
      hint: '${habit.period.label}, $consistencyCount of 7 days complete',
      onTap: onEdit,
      excludeSemantics: true,
      child: SurfaceCard(
        onTap: onEdit,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            HabitGlyph(icon: habit.icon, accent: habit.color, size: 48),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurface,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          habit.period.label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '$consistencyCount of 7 days',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.edit_rounded,
              size: 20,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
