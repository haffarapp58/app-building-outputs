import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_colors.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.done,
    required this.streak,
    required this.onToggle,
  });

  final Habit habit;
  final bool done;
  final int streak;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final AppColors appColors = AppColors.of(context);
    final Color accent = Color(habit.colorValue);
    final String streakLabel =
        streak == 1 ? '1-day streak' : '$streak-day streak';
    final String status;
    if (done) {
      status = streak > 0 ? 'Done today · $streakLabel' : 'Done today';
    } else {
      status = streak > 0 ? streakLabel : 'Start a streak today';
    }

    return Semantics(
      button: true,
      toggled: done,
      label: '${habit.name}. $status',
      excludeSemantics: true,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.only(top: 1),
                            child: Icon(
                              done
                                  ? Icons.check_circle_rounded
                                  : Icons.local_fire_department_outlined,
                              size: 16,
                              color: done
                                  ? appColors.success
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              status,
                              style: text.bodySmall?.copyWith(
                                color: done
                                    ? appColors.success
                                    : scheme.onSurfaceVariant,
                                fontWeight: done ? FontWeight.w600 : null,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: done ? appColors.success : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: done ? appColors.success : scheme.outline,
                      width: 2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.check_rounded,
                    size: 22,
                    color: done ? appColors.onSuccess : scheme.outlineVariant,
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
