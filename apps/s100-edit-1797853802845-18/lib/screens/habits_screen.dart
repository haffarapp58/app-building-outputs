import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';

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

  void _delete(BuildContext context, Habit habit) {
    HapticFeedback.mediumImpact();
    final ({Habit habit, int index, List<String> keys})? removal =
        store.removeHabit(habit);
    if (removal == null) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(
              removal.habit,
              removal.index,
              removal.keys,
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final TextTheme text = theme.textTheme;
        final List<Habit> habits = store.habits;
        final String countLabel = habits.length == 1
            ? '1 habit in your routine'
            : '${habits.length} habits in your routine';

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: <Widget>[
            Text(
              'Build routines that stick.',
              style: text.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              habits.isEmpty
                  ? 'Add a habit to start your daily checklist.'
                  : '$countLabel. Tap a habit to edit it.',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            if (habits.isEmpty)
              EmptyState(
                icon: Icons.auto_awesome_rounded,
                title: 'No habits yet',
                message:
                    'Habits you add show up on your daily checklist so you can check them off.',
                actionLabel: 'Create a habit',
                onAction: onAddHabit,
              )
            else ...<Widget>[
              for (final Habit habit in habits)
                _HabitRow(
                  habit: habit,
                  streak: store.currentStreak(habit),
                  weekRate: store.weekRate(habit),
                  onEdit: () {
                    HapticFeedback.selectionClick();
                    onEditHabit(habit);
                  },
                  onDelete: () => _delete(context, habit),
                ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  onAddHabit();
                },
                icon: const Icon(Icons.add_rounded),
                label: const Text('New habit'),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({
    required this.habit,
    required this.streak,
    required this.weekRate,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final double weekRate;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final Color accent = Color(habit.colorValue);
    final String streakLabel =
        streak == 1 ? '1-day streak' : '$streak-day streak';
    final int percent = (weekRate * 100).round();
    final String subtitle = streak > 0
        ? '$streakLabel · $percent% this week'
        : 'No streak yet · $percent% this week';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text(
                  habit.emoji,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Habit options',
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (String value) {
                  if (value == 'edit') {
                    onEdit();
                  } else if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (BuildContext context) =>
                    const <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'edit',
                    child: Text('Edit habit'),
                  ),
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Text('Delete habit'),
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
