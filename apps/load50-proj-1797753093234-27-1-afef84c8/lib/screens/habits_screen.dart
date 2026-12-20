import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';

enum _HabitAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final habits = store.habits;

        return CustomScrollView(
          slivers: [
            SliverAppBar.large(
              title: const Text('Habits'),
              actions: [
                IconButton(
                  tooltip: 'New habit',
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    showHabitSheet(context, store);
                  },
                  icon: const Icon(Icons.add),
                ),
                const SizedBox(width: 4),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text(
                    habits.isEmpty
                        ? 'Your routine lives here.'
                        : '${habits.length} habit${habits.length == 1 ? '' : 's'} in your daily routine. Tap one to edit it.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.playlist_add_check_circle_outlined,
                      title: 'No habits yet',
                      message:
                          'Start with one thing you can repeat tomorrow. You can always add more later.',
                      actionLabel: 'Create a habit',
                      onAction: () {
                        HapticFeedback.selectionClick();
                        showHabitSheet(context, store);
                      },
                    )
                  else ...[
                    for (final habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _HabitManageCard(
                          habit: habit,
                          store: store,
                          onEdit: () {
                            HapticFeedback.selectionClick();
                            showHabitSheet(context, store, habit: habit);
                          },
                          onDelete: () => _confirmDelete(context, store, habit),
                        ),
                      ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        showHabitSheet(context, store);
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('New habit'),
                    ),
                  ],
                ]),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    HabitStore store,
    Habit habit,
  ) async {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.delete_outline),
          title: Text('Delete "${habit.name}"?'),
          content: const Text(
            'Its check-in history will be removed. You can undo this right after.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    final index = store.habits.indexOf(habit);
    store.removeHabit(habit);
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(habit, index),
          ),
        ),
      );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = theme.extension<AppColors>()!;
    final habitColor = Color(habit.colorValue);
    final weekCount = habit.completionsInLast(store.today, 7);
    final streak = habit.currentStreak(store.today);

    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: habitColor.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: ExcludeSemantics(
                  child: Text(
                    habit.emoji,
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(fontSize: 24, height: 1),
                  ),
                ),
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
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.history,
                            size: 16, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '$weekCount of 7 days completed',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: streak > 0
                            ? colors.streakContainer
                            : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            streak > 0
                                ? Icons.local_fire_department
                                : Icons.local_fire_department_outlined,
                            size: 14,
                            color: streak > 0
                                ? colors.onStreakContainer
                                : scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              streak > 0
                                  ? '$streak day streak'
                                  : 'No active streak',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: streak > 0
                                    ? colors.onStreakContainer
                                    : scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_HabitAction>(
                tooltip: 'Habit options',
                onSelected: (action) {
                  switch (action) {
                    case _HabitAction.edit:
                      onEdit();
                      break;
                    case _HabitAction.delete:
                      onDelete();
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: _HabitAction.edit,
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined),
                        SizedBox(width: 12),
                        Text('Edit habit'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: _HabitAction.delete,
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, color: scheme.error),
                        SizedBox(width: 12),
                        Text('Delete habit',
                            style: TextStyle(color: scheme.error)),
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
