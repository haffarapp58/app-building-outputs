import 'package:flutter/material.dart';

import '../state/workout_controller.dart';
import '../widgets/exercise_tile.dart';
import 'add_exercise_sheet.dart';

class WorkoutHome extends StatefulWidget {
  const WorkoutHome({super.key});

  @override
  State<WorkoutHome> createState() => _WorkoutHomeState();
}

class _WorkoutHomeState extends State<WorkoutHome> {
  final WorkoutController _controller = WorkoutController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openAddSheet() async {
    final draft = await showModalBottomSheet<ExerciseDraft>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      builder: (_) => const AddExerciseSheet(),
    );
    if (draft != null) {
      _controller.addExercise(
        name: draft.name,
        sets: draft.sets,
        reps: draft.reps,
        weight: draft.weight,
      );
    }
  }

  Future<void> _confirmReset() async {
    final shouldReset = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear workout?'),
        content: const Text('This removes every exercise from today\'s log.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (shouldReset == true) {
      _controller.resetAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Workout Log'),
            centerTitle: false,
            actions: [
              if (!_controller.isEmpty)
                IconButton(
                  tooltip: 'Clear workout',
                  onPressed: _confirmReset,
                  icon: const Icon(Icons.restart_alt),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAddSheet,
            icon: const Icon(Icons.add),
            label: const Text('Add exercise'),
          ),
          body: _controller.isEmpty
              ? const _EmptyState()
              : Column(
                  children: [
                    _SummaryBar(controller: _controller),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.only(top: 4, bottom: 96),
                        itemCount: _controller.exercises.length,
                        itemBuilder: (context, index) {
                          final exercise = _controller.exercises[index];
                          return ExerciseTile(
                            exercise: exercise,
                            onSetTap: (setIndex) =>
                                _controller.toggleSet(exercise.id, setIndex),
                            onDelete: () =>
                                _controller.removeExercise(exercise.id),
                          );
                        },
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _SummaryBar extends StatelessWidget {
  const _SummaryBar({required this.controller});

  final WorkoutController controller;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _Stat(
              label: 'Exercises',
              value: '${controller.exercises.length}',
            ),
            _Stat(
              label: 'Sets',
              value: '${controller.completedSets}/${controller.totalSets}',
            ),
            _Stat(
              label: 'Volume (kg)',
              value: controller.totalVolume.toStringAsFixed(0),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.fitness_center,
              size: 72,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'No exercises yet',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap "Add exercise" to log your first lift, then tap the set '
              'numbers to mark them complete.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
