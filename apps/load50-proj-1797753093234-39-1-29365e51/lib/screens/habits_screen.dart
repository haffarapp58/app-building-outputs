import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/emoji_badge.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final TextTheme texts = context.texts;
    final List<Habit> habits = store.habits;
    final int scheduledToday = store.scheduledCount(store.today);

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          const SliverAppBar.large(title: Text('Habits')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.list(
              children: <Widget>[
                if (habits.isEmpty)
                  EmptyState(
                    icon: Icons.checklist_rounded,
                    title: 'No habits yet',
                    message: 'Add a habit and it will appear on your daily checklist on the days you choose.',
                    action: FilledButton.icon(
                      onPressed: () => openHabitEditor(context, store),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Create a habit'),
                    ),
                  )
                else ...<Widget>[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      '${habits.length} ${habits.length == 1 ? 'habit' : 'habits'}, $scheduledToday scheduled today. Tap a habit to edit it.',
                      style: texts.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (int i = 0; i < habits.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: i == habits.length - 1 ? 0 : 10,
                      ),
                      child: _HabitCard(
                        habit: habits[i],
                        streak: store.currentStreak(habits[i]),
                        onTap: () => openHabitEditor(context, store, habit: habits[i]),
                      ),
                    ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () => openHabitEditor(context, store),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('New habit'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.habit,
    required this.streak,
    required this.onTap,
  });

  final Habit habit;
  final int streak;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final TextTheme texts = context.texts;
    final AppSemanticColors semantic = context.semantic;
    final String schedule = scheduleLabel(habit.weekdays);
    final String streakText = streak > 0 ? streakLabel(streak) : 'No streak yet';

    return Semantics(
      button: true,
      label: '${habit.name}. $schedule. $streakText.',
      hint: 'Double tap to edit.',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.45)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
            child: Row(
              children: <Widget>[
                EmojiBadge(emoji: habit.emoji, colorValue: habit.colorValue, size: 48),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: texts.titleMedium?.copyWith(height: 1.2),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        schedule,
                        style: texts.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.local_fire_department_rounded,
                            size: 16,
                            color: streak > 0
                                ? semantic.streak
                                : colors.onSurfaceVariant.withValues(alpha: 0.7),
                          ),
                          const SizedBox(width: 2),
                          Flexible(
                            child: Text(
                              streakText,
                              style: texts.labelMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(
                    Icons.edit_outlined,
                    size: 22,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
