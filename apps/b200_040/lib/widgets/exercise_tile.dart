import 'package:flutter/material.dart';

import '../models/exercise.dart';

class ExerciseTile extends StatelessWidget {
  const ExerciseTile({
    super.key,
    required this.exercise,
    required this.onSetTap,
    required this.onDelete,
  });

  final Exercise exercise;
  final ValueChanged<int> onSetTap;
  final VoidCallback onDelete;

  String _formatWeight(double weight) {
    return weight == weight.roundToDouble()
        ? weight.toStringAsFixed(0)
        : weight.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtitleParts = <String>[
      '${exercise.sets} sets \u00d7 ${exercise.reps} reps',
      if (exercise.weight > 0) '${_formatWeight(exercise.weight)} kg',
    ];

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: exercise.isDone
                      ? scheme.primary
                      : scheme.primaryContainer,
                  foregroundColor: exercise.isDone
                      ? scheme.onPrimary
                      : scheme.onPrimaryContainer,
                  child: Text(
                    exercise.name.isEmpty
                        ? '?'
                        : exercise.name.characters.first.toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          decoration: exercise.isDone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitleParts.join(' \u2022 '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Delete exercise',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(left: 2, right: 4),
              child: Row(
                children: [
                  for (var i = 0; i < exercise.sets; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _SetDot(
                        index: i,
                        done: i < exercise.completedSets,
                        onTap: () => onSetTap(i),
                      ),
                    ),
                  const Spacer(),
                  Text(
                    '${exercise.completedSets}/${exercise.sets}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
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

class _SetDot extends StatelessWidget {
  const _SetDot({
    required this.index,
    required this.done,
    required this.onTap,
  });

  final int index;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: done ? scheme.primary : scheme.surfaceContainerHighest,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Center(
            child: Text(
              '${index + 1}',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: done ? scheme.onPrimary : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
