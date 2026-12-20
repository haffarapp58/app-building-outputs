import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.date,
    required this.onTap,
    this.onLongPress,
  });

  final Habit habit;
  final DateTime date;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HabitStore store = HabitScope.of(context);
    final bool done = store.isDone(habit, date);
    final int streak = store.streakFor(habit);

    final String subtitle;
    if (done) {
      subtitle = streak > 1 ? '$streak day streak' : 'Checked off';
    } else {
      subtitle = streak > 0 ? '$streak day streak' : 'Not done yet';
    }

    return Semantics(
      button: true,
      checked: done,
      label: '${habit.name}, ${done ? 'completed' : 'not completed'}',
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: <Widget>[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: done
                        ? habit.color
                        : habit.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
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
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: <Widget>[
                          if (streak > 0) ...<Widget>[
                            Icon(
                              Icons.local_fire_department_rounded,
                              size: 16,
                              color: scheme.tertiary,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Flexible(
                            child: Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ExcludeSemantics(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: done ? habit.color : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: done
                            ? habit.color
                            : scheme.outline.withValues(alpha: 0.7),
                        width: 2,
                      ),
                    ),
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 220),
                      scale: done ? 1 : 0,
                      child: Icon(
                        Icons.check_rounded,
                        size: 22,
                        color: Colors.white,
                      ),
                    ),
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
