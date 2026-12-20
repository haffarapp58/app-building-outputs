import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
    required this.onEditHabit,
    required this.onDeleteHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;
  final ValueChanged<Habit> onEditHabit;
  final ValueChanged<Habit> onDeleteHabit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;

    return ListView(
      key: const PageStorageKey<String>('habits-list'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Text(
          'Shape the routines that matter. Tap a habit to edit it, or open its menu to remove it.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 16),
        if (habits.isEmpty)
          EmptyState(
            icon: Icons.track_changes_rounded,
            title: 'No habits yet',
            message:
                'Create a habit you can repeat each day. It will appear on your daily checklist right away.',
            actionLabel: 'Create a habit',
            onAction: onAddHabit,
          )
        else ...[
          for (final habit in habits)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _HabitRow(
                key: ValueKey<String>(habit.id),
                habit: habit,
                streak: store.currentStreak(habit),
                onEdit: () => onEditHabit(habit),
                onDelete: () => onDeleteHabit(habit),
              ),
            ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onAddHabit,
            icon: const Icon(Icons.add_rounded),
            label: const Text('New habit'),
          ),
        ],
      ],
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({
    super.key,
    required this.habit,
    required this.streak,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final iconColor = theme.brightness == Brightness.dark
        ? Color.lerp(habit.color, Colors.white, 0.35)!
        : habit.color;

    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 6, 14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(habit.icon, color: iconColor, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        _Detail(
                          icon: Icons.event_repeat_rounded,
                          label: 'Every day',
                        ),
                        _Detail(
                          icon: Icons.local_fire_department_rounded,
                          label: streak == 0
                              ? 'Start today'
                              : '$streak day${streak == 1 ? '' : 's'} streak',
                          color: streak == 0 ? null : scheme.tertiary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Habit options',
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: scheme.onSurfaceVariant,
                ),
                onSelected: (value) {
                  if (value == 'edit') {
                    onEdit();
                  } else if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem<String>(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_rounded, size: 20),
                        SizedBox(width: 12),
                        Text('Edit habit'),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: scheme.error,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Delete habit',
                          style: TextStyle(color: scheme.error),
                        ),
                      ],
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

class _Detail extends StatelessWidget {
  const _Detail({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tone = color ?? scheme.onSurfaceVariant;
    return Text.rich(
      TextSpan(
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Icon(icon, size: 15, color: tone),
          ),
          TextSpan(text: ' $label'),
        ],
      ),
      style: Theme.of(context)
          .textTheme
          .labelMedium
          ?.copyWith(color: tone, fontWeight: FontWeight.w600),
    );
  }
}
