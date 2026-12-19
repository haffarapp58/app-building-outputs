import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/app_empty_state.dart';
import '../widgets/emoji_badge.dart';
import '../widgets/section_header.dart';

enum _HabitAction { edit, togglePause, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.onCreateHabit,
    required this.onEditHabit,
  });

  final VoidCallback onCreateHabit;
  final ValueChanged<Habit> onEditHabit;

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final active = store.activeHabits;
    final paused = store.pausedHabits;
    final today = store.today;
    final scheduledToday = store.habitsForDay(today).length;

    return CustomScrollView(
      primary: false,
      slivers: [
        const SliverAppBar.large(
          pinned: true,
          automaticallyImplyLeading: false,
          title: Text('Habits'),
        ),
        if (store.allHabits.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: AppEmptyState(
                icon: Icons.checklist_rounded,
                title: 'Build your daily rhythm',
                message:
                    'Add a few habits you want to repeat. They will show up on Today whenever they are scheduled.',
                action: FilledButton.icon(
                  onPressed: onCreateHabit,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Create your first habit'),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            sliver: SliverList.list(
              children: [
                _HabitsSummaryCard(
                  activeCount: active.length,
                  pausedCount: paused.length,
                  scheduledToday: scheduledToday,
                ),
                if (active.isNotEmpty) ...[
                  SectionHeader(
                    title: 'Active',
                    icon: Icons.bolt_rounded,
                    countLabel: '${active.length}',
                    padding: const EdgeInsets.only(top: 24, bottom: 8),
                  ),
                  for (final habit in active)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _HabitManageCard(
                        habit: habit,
                        onEdit: () => onEditHabit(habit),
                      ),
                    ),
                ] else ...[
                  const SizedBox(height: 24),
                  const _AllPausedNote(),
                ],
                if (paused.isNotEmpty) ...[
                  SectionHeader(
                    title: 'Paused',
                    icon: Icons.pause_circle_outline_rounded,
                    countLabel: '${paused.length}',
                    padding: const EdgeInsets.only(top: 24, bottom: 8),
                  ),
                  for (final habit in paused)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _HabitManageCard(
                        habit: habit,
                        onEdit: () => onEditHabit(habit),
                      ),
                    ),
                ],
                const SizedBox(height: 104),
              ],
            ),
          ),
      ],
    );
  }
}

class _HabitsSummaryCard extends StatelessWidget {
  const _HabitsSummaryCard({
    required this.activeCount,
    required this.pausedCount,
    required this.scheduledToday,
  });

  final int activeCount;
  final int pausedCount;
  final int scheduledToday;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final noActive = activeCount == 0;

    final title = noActive
        ? 'No active habits'
        : '$activeCount active ${activeCount == 1 ? 'habit' : 'habits'}';
    final subtitle = noActive
        ? (pausedCount > 0
            ? '$pausedCount paused. Resume one below or add a new habit.'
            : 'Add a habit to start your daily checklist.')
        : '$scheduledToday scheduled for today${pausedCount > 0 ? ' · $pausedCount paused' : ''}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                noActive
                    ? Icons.pause_circle_outline_rounded
                    : Icons.checklist_rounded,
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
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

class _AllPausedNote extends StatelessWidget {
  const _AllPausedNote();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.pause_circle_outline_rounded,
              color: colors.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Every habit is paused. Resume one below and it will return to your daily checklist.',
              style: textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({required this.habit, required this.onEdit});

  final Habit habit;
  final VoidCallback onEdit;

  Future<void> _handleAction(BuildContext context, _HabitAction action) async {
    final store = HabitScope.read(context);

    switch (action) {
      case _HabitAction.edit:
        onEdit();
        return;
      case _HabitAction.togglePause:
        final pause = !habit.archived;
        HapticFeedback.selectionClick();
        store.setArchived(habit.id, pause);
        final messenger = ScaffoldMessenger.of(context);
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 3),
            persist: false,
            content: Text(
              pause ? '${habit.name} paused.' : '${habit.name} resumed.',
            ),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => store.setArchived(habit.id, !pause),
            ),
          ),
        );
        return;
      case _HabitAction.delete:
        final confirmed = await _confirmDelete(context);
        if (confirmed != true || !context.mounted) return;
        final deleted = store.removeHabit(habit.id);
        if (deleted == null) return;
        HapticFeedback.mediumImpact();
        final messenger = ScaffoldMessenger.of(context);
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 4),
            persist: false,
            content: Text('${habit.name} removed.'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => store.restoreHabit(deleted),
            ),
          ),
        );
        return;
    }
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    final colors = context.colors;
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: colors.error),
          title: Text('Remove ${habit.name}?'),
          content: const Text(
            'Its check-in history will be removed from your progress too. You can undo this right after.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep habit'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final paused = habit.archived;
    final meta = paused
        ? 'Paused · ${habit.scheduleLabel}'
        : '${habit.dayPart.label} · ${habit.scheduleLabel}';
    final metaColor = colors.onSurfaceVariant;

    return Material(
      color: colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onEdit,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                child: Row(
                  children: [
                    EmojiBadge(
                      emoji: habit.emoji,
                      size: 44,
                      backgroundColor: paused
                          ? colors.surfaceContainerHighest
                          : colors.secondaryContainer,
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
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 1),
                                child: Icon(
                                  paused
                                      ? Icons.pause_circle_outline_rounded
                                      : Icons.schedule_rounded,
                                  size: 15,
                                  color: metaColor,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  meta,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: metaColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          PopupMenuButton<_HabitAction>(
            tooltip: 'More options for ${habit.name}',
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (action) => _handleAction(context, action),
            itemBuilder: (context) => [
              const PopupMenuItem<_HabitAction>(
                value: _HabitAction.edit,
                child: _MenuRow(icon: Icons.edit_outlined, label: 'Edit'),
              ),
              PopupMenuItem<_HabitAction>(
                value: _HabitAction.togglePause,
                child: _MenuRow(
                  icon: paused
                      ? Icons.play_circle_outline_rounded
                      : Icons.pause_circle_outline_rounded,
                  label: paused ? 'Resume' : 'Pause',
                ),
              ),
              PopupMenuItem<_HabitAction>(
                value: _HabitAction.delete,
                child: _MenuRow(
                  icon: Icons.delete_outline_rounded,
                  label: 'Remove',
                  color: colors.error,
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
    final effectiveColor = color ?? context.colors.onSurface;
    return Row(
      children: [
        Icon(icon, size: 20, color: effectiveColor),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(color: effectiveColor, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
