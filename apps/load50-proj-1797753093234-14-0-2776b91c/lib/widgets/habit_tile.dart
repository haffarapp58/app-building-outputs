import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.date,
    required this.onToggle,
    this.onDelete,
  });

  final Habit habit;
  final DateTime date;
  final VoidCallback onToggle;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool done = habit.isDone(date);
    final int streak = habit.streak(date);
    final Color success = AppColors.successOf(context);

    final String subtitle;
    if (done) {
      subtitle = streak > 1
          ? 'Done today, ${pluralDays(streak)} in a row'
          : 'Done today, nice work';
    } else if (streak > 0) {
      subtitle = '${pluralDays(streak)} in a row, keep it going';
    } else {
      subtitle = 'Tap to check off for today';
    }

    return Card(
      color: done
          ? Color.alphaBlend(
              scheme.primary.withValues(alpha: 0.10),
              scheme.surfaceContainer,
            )
          : scheme.surfaceContainer,
      child: Semantics(
        button: true,
        checked: done,
        label: '${habit.name}. $subtitle',
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            child: Row(
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: habit.color.withValues(alpha: done ? 0.28 : 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    habit.emoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (onDelete != null)
                  PopupMenuButton<String>(
                    tooltip: 'Habit options',
                    onSelected: (String value) {
                      if (value == 'delete') {
                        onDelete!();
                      }
                    },
                    itemBuilder: (BuildContext context) =>
                        <PopupMenuEntry<String>>[
                      const PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: <Widget>[
                            Icon(Icons.delete_outline_rounded),
                            SizedBox(width: 12),
                            Text('Remove habit'),
                          ],
                        ),
                      ),
                    ],
                  ),
                const SizedBox(width: 4),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? success : Colors.transparent,
                    border: Border.all(
                      color: done ? success : scheme.outline,
                      width: 2,
                    ),
                  ),
                  child: done
                      ? Icon(
                          Icons.check_rounded,
                          size: 24,
                          color: AppColors.onSuccessOf(context),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
