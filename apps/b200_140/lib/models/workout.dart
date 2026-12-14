import 'package:flutter/foundation.dart';

/// A single set performed during an exercise.
@immutable
class WorkoutSet {
  const WorkoutSet({required this.reps, this.weight = 0});

  final int reps;
  final double weight;

  double get volume => reps * weight;
}

/// One exercise logged at a specific time, made up of one or more sets.
@immutable
class WorkoutEntry {
  const WorkoutEntry({
    required this.id,
    required this.exercise,
    required this.sets,
    required this.date,
  });

  final int id;
  final String exercise;
  final List<WorkoutSet> sets;
  final DateTime date;

  int get totalReps => sets.fold(0, (total, item) => total + item.reps);

  double get totalVolume =>
      sets.fold(0.0, (total, item) => total + item.volume);
}

/// Entries grouped by calendar day.
@immutable
class WorkoutDay {
  const WorkoutDay({required this.date, required this.entries});

  final DateTime date;
  final List<WorkoutEntry> entries;

  int get totalSets =>
      entries.fold(0, (total, entry) => total + entry.sets.length);

  int get totalReps =>
      entries.fold(0, (total, entry) => total + entry.totalReps);
}
