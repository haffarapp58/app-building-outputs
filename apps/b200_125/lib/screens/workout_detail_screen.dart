import 'package:flutter/material.dart';

import '../format.dart';
import '../models.dart';
import '../store.dart';
import '../widgets/add_exercise_dialog.dart';

class WorkoutDetailScreen extends StatelessWidget {
  const WorkoutDetailScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final session = store.sessionById(sessionId);
    if (session == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('This workout was deleted.')),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(session.title),
        actions: <Widget>[
          IconButton(
            tooltip: 'Delete workout',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context, store, session),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: <Widget>[
          _SessionSummary(session: session),
          const SizedBox(height: 16),
          if (session.exercises.isEmpty)
            const _EmptyExercises()
          else
            for (final exercise in session.exercises)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ExerciseCard(
                  sessionId: session.id,
                  exercise: exercise,
                ),
              ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final draft = await showAddExerciseDialog(context);
          if (draft == null) return;
          store.addExercise(
            session.id,
            name: draft.name,
            sets: draft.sets,
            reps: draft.reps,
            weight: draft.weight,
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add exercise'),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WorkoutStore store,
    WorkoutSession session,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete workout?'),
        content: Text(
          '“${session.title}” and its logged sets will be removed.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      store.deleteSession(session.id);
      if (context.mounted) Navigator.of(context).pop();
    }
  }
}

class _SessionSummary extends StatelessWidget {
  const _SessionSummary({required this.session});

  final WorkoutSession session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: <Widget>[
            _SummaryStat(
              value: '${session.exercises.length}',
              label: 'Exercises',
            ),
            _SummaryStat(
              value: '${session.completedSets}/${session.totalSets}',
              label: 'Sets done',
            ),
            _SummaryStat(
              value: formatWeight(session.completedVolume),
              label: 'Volume (kg)',
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: <Widget>[
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({required this.sessionId, required this.exercise});

  final String sessionId;
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        exercise.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${exercise.sets.length} sets · '
                        '${exercise.completedSets} done',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Exercise options',
                  onSelected: (value) {
                    if (value == 'delete') {
                      store.deleteExercise(sessionId, exercise.id);
                    }
                  },
                  itemBuilder: (_) => const <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.delete_outline),
                        title: Text('Remove'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 4),
            if (exercise.sets.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text('No sets yet', style: theme.textTheme.bodySmall),
              ),
            for (var i = 0; i < exercise.sets.length; i++)
              _SetRow(
                sessionId: sessionId,
                exerciseId: exercise.id,
                index: i,
                set: exercise.sets[i],
              ),
            TextButton.icon(
              onPressed: () => store.addSet(sessionId, exercise.id),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add set'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({
    required this.sessionId,
    required this.exerciseId,
    required this.index,
    required this.set,
  });

  final String sessionId;
  final String exerciseId;
  final int index;
  final ExerciseSet set;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final theme = Theme.of(context);
    final done = set.completed;
    final detail = set.weight > 0
        ? '${set.reps} reps · ${formatWeight(set.weight)} kg'
        : '${set.reps} reps';
    return Row(
      children: <Widget>[
        Checkbox(
          value: done,
          onChanged: (_) => store.toggleSet(sessionId, exerciseId, index),
        ),
        SizedBox(
          width: 28,
          child: Text(
            '${index + 1}',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Text(
            detail,
            style: theme.textTheme.bodyMedium?.copyWith(
              decoration: done ? TextDecoration.lineThrough : null,
              color: done ? theme.colorScheme.onSurfaceVariant : null,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Remove set',
          icon: const Icon(Icons.close, size: 18),
          onPressed: () =>
              store.removeSet(sessionId, exerciseId, index),
        ),
      ],
    );
  }
}

class _EmptyExercises extends StatelessWidget {
  const _EmptyExercises();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.playlist_add,
            size: 48,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text('No exercises yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Tap “Add exercise” to start logging sets.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
