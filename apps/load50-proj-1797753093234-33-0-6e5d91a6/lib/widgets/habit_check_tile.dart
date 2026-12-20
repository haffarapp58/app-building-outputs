import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitCheckTile extends StatelessWidget {
  const HabitCheckTile({
    super.key,
    required this.habit,
    required this.done,
    required this.onToggle,
  });

  final Habit habit;
  final bool done;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardColor = done
        ? Color.alphaBlend(
            scheme.primary.withValues(alpha: 0.09),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;
    final borderColor = done
        ? scheme.primary.withValues(alpha: 0.28)
        : scheme.outlineVariant.withValues(alpha: 0.7);
    final emojiTint = Color.alphaBlend(
      habit.color.withValues(alpha: isDark ? 0.34 : 0.18),
      scheme.surfaceContainerHighest,
    );

    return Semantics(
      button: true,
      toggled: done,
      label:
          '${habit.title}. ${done ? 'Done' : 'Not done'}. ${habit.dayPart.label} habit.',
      excludeSemantics: true,
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: done ? 0.72 : 1,
                    child: Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: emojiTint,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        habit.emoji,
                        style: const TextStyle(fontSize: 22, height: 1.0),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                            color: done
                                ? scheme.onSurfaceVariant
                                : scheme.onSurface,
                            decoration: done
                                ? TextDecoration.lineThrough
                                : null,
                            decorationColor: scheme.onSurfaceVariant,
                            decorationThickness: 1.6,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          done ? 'Done for today' : 'Daily habit',
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ExcludeSemantics(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: done ? scheme.primary : Colors.transparent,
                        shape: BoxShape.circle,
                        border: done
                            ? null
                            : Border.all(color: scheme.outline, width: 2),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        transitionBuilder: (child, animation) {
                          return ScaleTransition(scale: animation, child: child);
                        },
                        child: done
                            ? Icon(
                                Icons.check_rounded,
                                key: const ValueKey<String>('checked'),
                                color: scheme.onPrimary,
                                size: 28,
                              )
                            : const SizedBox.shrink(
                                key: ValueKey<String>('unchecked'),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
