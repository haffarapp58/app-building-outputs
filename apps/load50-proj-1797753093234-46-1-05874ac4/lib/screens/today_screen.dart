import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.state});

  final HabitTrackerState state;

  Future<void> _addHabit(BuildContext context) async {
    final draft = await showAddHabitSheet(context);
    if (draft == null || !context.mounted) {
      return;
    }
    if (state.hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }
    state.addHabit(draft);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${draft.name} added to today')),
      );
  }

  Future<void> _confirmRemove(BuildContext context, Habit habit) async {
    final scheme = Theme.of(context).colorScheme;
    final shouldRemove = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: const Text('Remove habit?'),
          content: Text(
            '${habit.name} and its check-ins will be removed from your checklist.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
    if (shouldRemove != true || !context.mounted) {
      return;
    }
    if (state.hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }
    state.removeHabit(habit.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${habit.name} removed')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dateLabel = MaterialLocalizations.of(
      context,
    ).formatFullDate(state.today);

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar.large(
          title: const Text('Today'),
          actions: <Widget>[
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton.filledTonal(
                tooltip: 'Add habit',
                onPressed: () => _addHabit(context),
                icon: const Icon(Icons.add_rounded),
              ),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 36),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              Text(
                dateLabel,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              _TodayProgressCard(state: state),
              const SizedBox(height: 24),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Daily check-in',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  if (state.hasHabits)
                    Text(
                      '${state.completedToday} of ${state.habits.length}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (!state.hasHabits)
                _EmptyTodayState(onAdd: () => _addHabit(context))
              else ...<Widget>[
                for (final habit in state.habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: HabitTile(
                      key: ValueKey<String>(habit.id),
                      habit: habit,
                      completed: state.isCompletedToday(habit.id),
                      streak: state.streakFor(habit.id),
                      hapticsEnabled: state.hapticsEnabled,
                      onToggle: () => state.toggleHabit(habit.id),
                      onRemove: () => _confirmRemove(context, habit),
                    ),
                  ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => _addHabit(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add habit'),
                ),
                const SizedBox(height: 10),
                Text(
                  'Long press a habit to remove it',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({required this.state});

  final HabitTrackerState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = state.habits.length;
    final completed = state.completedToday;
    final remaining = total - completed;
    final allDone = state.allDoneToday;

    final String subtitle;
    if (!state.hasHabits) {
      subtitle = 'Add a habit to begin your daily rhythm.';
    } else if (allDone) {
      subtitle = 'Every habit is checked off. Take a moment to enjoy it.';
    } else if (remaining == 1) {
      subtitle = 'One habit left. You are almost there.';
    } else {
      subtitle = '$remaining habits left. One check at a time.';
    }

    final ring = ProgressRing(
      progress: state.todayProgress,
      completed: completed,
      total: total,
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          allDone ? 'All done for today' : 'Your daily rhythm',
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            _InsightPill(
              icon: Icons.local_fire_department_rounded,
              label: state.bestStreak == 1
                  ? '1 day streak'
                  : '${state.bestStreak} day streak',
            ),
            _InsightPill(
              icon: Icons.auto_awesome_rounded,
              label: state.perfectDays == 1
                  ? '1 perfect day'
                  : '${state.perfectDays} perfect days',
            ),
          ],
        ),
      ],
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(1);
            final stackVertically =
                constraints.maxWidth < 330 || textScale > 1.2;

            if (stackVertically) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(child: ring),
                  const SizedBox(height: 18),
                  details,
                ],
              );
            }

            return Row(
              children: <Widget>[
                ring,
                const SizedBox(width: 18),
                Expanded(child: details),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _InsightPill extends StatelessWidget {
  const _InsightPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: scheme.primary),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyTodayState extends StatelessWidget {
  const _EmptyTodayState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: <Widget>[
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.checklist_rounded,
                size: 38,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Start with one small thing',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Your daily checklist is ready when you are.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add your first habit'),
            ),
          ],
        ),
      ),
    );
  }
}
