import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.completed,
    required this.streak,
    required this.hapticsEnabled,
    required this.onToggle,
    required this.onRemove,
  });

  final Habit habit;
  final bool completed;
  final int streak;
  final bool hapticsEnabled;
  final VoidCallback onToggle;
  final VoidCallback onRemove;

  String get _subtitle {
    if (completed) {
      return streak > 1 ? 'Done today, $streak day streak' : 'Done today';
    }
    if (streak > 0) {
      return '$streak day streak';
    }
    return 'Tap to check off';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = habit.glyph.accent;

    return Semantics(
      button: true,
      checked: completed,
      label: '${habit.name}. $_subtitle.',
      child: Card(
        color: completed
            ? scheme.primaryContainer.withValues(alpha: 0.55)
            : scheme.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            if (hapticsEnabled) {
              HapticFeedback.selectionClick();
            }
            onToggle();
          },
          onLongPress: onRemove,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(habit.glyph.icon, color: accent, size: 25),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: completed ? scheme.primary : Colors.transparent,
                    border: Border.all(
                      color: completed ? scheme.primary : scheme.outline,
                      width: completed ? 0 : 1.6,
                    ),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    transitionBuilder: (child, animation) {
                      return ScaleTransition(scale: animation, child: child);
                    },
                    child: completed
                        ? Icon(
                            Icons.check_rounded,
                            key: const ValueKey<bool>(true),
                            color: scheme.onPrimary,
                            size: 24,
                          )
                        : const SizedBox(
                            key: ValueKey<bool>(false),
                            width: 0,
                            height: 0,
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
