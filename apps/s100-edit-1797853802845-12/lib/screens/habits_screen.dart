import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/habit_editor_sheet.dart';

enum _HabitAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _createHabit(BuildContext context) async {
    final draft = await showHabitEditor(context);
    if (draft == null) return;

    store.addHabit(title: draft.title, icon: draft.icon);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${draft.title} added to your checklist')),
    );
  }

  Future<void> _editHabit(BuildContext context, Habit habit) async {
    final draft = await showHabitEditor(context, habit: habit);
    if (draft == null) return;

    store.updateHabit(id: habit.id, title: draft.title, icon: draft.icon);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('${draft.title} updated')));
  }

  Future<void> _deleteHabit(BuildContext context, Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: const Text('Delete this habit?'),
          content: Text(
            '${habit.title} will be removed from your checklist and progress history.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    HapticFeedback.mediumImpact();
    store.deleteHabit(habit.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('${habit.title} deleted')));
  }

  Future<void> _handleAction(
    BuildContext context,
    Habit habit,
    _HabitAction action,
  ) async {
    switch (action) {
      case _HabitAction.edit:
        await _editHabit(context, habit);
      case _HabitAction.delete:
        await _deleteHabit(context, habit);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;

    return CustomScrollView(
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Habits')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              Text(
                'Shape a gentle routine that fits your real day.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Your habits',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${habits.length} active',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (habits.isEmpty)
                const EmptyStateCard(
                  icon: Icons.spa_outlined,
                  title: 'No habits yet',
                  message: 'Start with one small ritual. You can edit or remove it whenever you like.',
                )
              else
                ...habits.map((habit) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _HabitManagementCard(
                      habit: habit,
                      streak: store.habitStreak(habit.id),
                      weekCount: store.weekCountFor(habit.id),
                      onAction: (action) =>
                          _handleAction(context, habit, action),
                    ),
                  );
                }),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _createHabit(context),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(
                    habits.isEmpty ? 'Create your first habit' : 'New habit',
                  ),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _HabitManagementCard extends StatelessWidget {
  const _HabitManagementCard({
    required this.habit,
    required this.streak,
    required this.weekCount,
    required this.onAction,
  });

  final Habit habit;
  final int streak;
  final int weekCount;
  final ValueChanged<_HabitAction> onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
        child: Row(
          children: <Widget>[
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(habit.icon, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    habit.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${streak == 1 ? '1 day' : '$streak days'} streak  ·  $weekCount of 7 this week',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<_HabitAction>(
              tooltip: 'Habit options',
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: onAction,
              itemBuilder: (context) {
                return const <PopupMenuEntry<_HabitAction>>[
                  PopupMenuItem<_HabitAction>(
                    value: _HabitAction.edit,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.edit_outlined),
                      title: Text('Edit'),
                    ),
                  ),
                  PopupMenuItem<_HabitAction>(
                    value: _HabitAction.delete,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.delete_outline_rounded),
                      title: Text('Delete'),
                    ),
                  ),
                ];
              },
            ),
          ],
        ),
      ),
    );
  }
}
