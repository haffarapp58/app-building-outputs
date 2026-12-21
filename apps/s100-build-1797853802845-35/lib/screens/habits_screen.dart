import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../habit_scope.dart';
import '../habit_store.dart';
import '../models.dart';
import '../widgets/common.dart';

enum _HabitMenuAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.onAddHabit,
    required this.onEditHabit,
  });

  final VoidCallback onAddHabit;
  final ValueChanged<Habit> onEditHabit;

  void _removeHabit(BuildContext context, HabitStore store, Habit habit) {
    final int index = store.habits.indexWhere((Habit item) => item.id == habit.id);
    final Habit? removed = store.removeHabit(habit.id);
    if (removed == null) {
      return;
    }
    HapticFeedback.mediumImpact();

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Removed “${removed.name}”.'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            store.restoreHabit(removed, atIndex: index);
            HapticFeedback.selectionClick();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = store.habits;

    return CustomScrollView(
      key: const PageStorageKey<String>('habits-scroll'),
      slivers: <Widget>[
        const SliverAppBar.large(
          pinned: true,
          title: Text('Habits'),
        ),
        if (habits.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.playlist_add_check_circle_outlined,
              title: 'No habits on your list',
              message:
                  'Start with one small thing you want to do each day. Add more whenever you are ready.',
              actionLabel: 'Create a habit',
              onAction: onAddHabit,
            ),
          )
        else ...<Widget>[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Tap a habit to edit it. Open the menu to remove one.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList.builder(
              itemCount: habits.length,
              itemBuilder: (BuildContext context, int index) {
                final Habit habit = habits[index];
                return Padding(
                  padding: EdgeInsets.only(bottom: index == habits.length - 1 ? 0 : 12),
                  child: _HabitListCard(
                    habit: habit,
                    store: store,
                    onEdit: () => onEditHabit(habit),
                    onDelete: () => _removeHabit(context, store, habit),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _HabitListCard extends StatelessWidget {
  const _HabitListCard({
    required this.habit,
    required this.store,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final HabitStore store;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int rate = store.habitRate(habit);
    final int streak = store.currentStreak(habit);
    final String streakLabel = streak == 0 ? 'No streak yet' : '$streak-day streak';

    return SurfaceCard(
      onTap: onEdit,
      padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
      child: Row(
        children: <Widget>[
          HabitGlyph(habit: habit, size: 48),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  habit.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$rate% this week · $streakLabel',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                WeekDots(habit: habit, store: store),
              ],
            ),
          ),
          PopupMenuButton<_HabitMenuAction>(
            tooltip: 'Options for ${habit.name}',
            icon: Icon(Icons.more_vert_rounded, color: scheme.onSurfaceVariant),
            onSelected: (_HabitMenuAction action) {
              switch (action) {
                case _HabitMenuAction.edit:
                  onEdit();
                case _HabitMenuAction.delete:
                  onDelete();
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<_HabitMenuAction>>[
              const PopupMenuItem<_HabitMenuAction>(
                value: _HabitMenuAction.edit,
                child: _MenuRow(
                  icon: Icons.edit_outlined,
                  label: 'Edit habit',
                ),
              ),
              PopupMenuItem<_HabitMenuAction>(
                value: _HabitMenuAction.delete,
                child: _MenuRow(
                  icon: Icons.delete_outline_rounded,
                  label: 'Remove habit',
                  color: scheme.error,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color effectiveColor = color ?? Theme.of(context).colorScheme.onSurface;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 20, color: effectiveColor),
        const SizedBox(width: 12),
        Flexible(child: Text(label, style: TextStyle(color: effectiveColor))),
      ],
    );
  }
}
