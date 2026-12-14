import 'package:flutter/foundation.dart';

import '../models/workout.dart';

/// In-memory source of truth for everything the user has logged.
class WorkoutStore extends ChangeNotifier {
  final List<WorkoutEntry> _entries = <WorkoutEntry>[];
  int _nextId = 0;

  List<WorkoutEntry> get entries {
    final sorted = List<WorkoutEntry>.of(_entries);
    sorted.sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : b.id.compareTo(a.id);
    });
    return List<WorkoutEntry>.unmodifiable(sorted);
  }

  bool get isEmpty => _entries.isEmpty;

  int get workoutCount => _entries.length;

  int get totalSets =>
      _entries.fold(0, (total, entry) => total + entry.sets.length);

  int get totalReps =>
      _entries.fold(0, (total, entry) => total + entry.totalReps);

  double get totalVolume =>
      _entries.fold(0.0, (total, entry) => total + entry.totalVolume);

  List<WorkoutDay> get days {
    final grouped = <String, List<WorkoutEntry>>{};
    for (final entry in entries) {
      final key = '${entry.date.year}-${entry.date.month}-${entry.date.day}';
      grouped.putIfAbsent(key, () => <WorkoutEntry>[]).add(entry);
    }
    return grouped.values
        .map(
          (group) => WorkoutDay(
            date: DateTime(
              group.first.date.year,
              group.first.date.month,
              group.first.date.day,
            ),
            entries: group,
          ),
        )
        .toList(growable: false);
  }

  WorkoutEntry addWorkout({
    required String exercise,
    required int sets,
    required int reps,
    double weight = 0,
    DateTime? date,
  }) {
    final entry = WorkoutEntry(
      id: _nextId++,
      exercise: exercise.trim(),
      date: date ?? DateTime.now(),
      sets: List<WorkoutSet>.generate(
        sets,
        (_) => WorkoutSet(reps: reps, weight: weight),
        growable: false,
      ),
    );
    _entries.add(entry);
    notifyListeners();
    return entry;
  }

  void removeWorkout(WorkoutEntry entry) {
    final index = _entries.indexWhere((item) => item.id == entry.id);
    if (index == -1) {
      return;
    }
    _entries.removeAt(index);
    notifyListeners();
  }

  void restoreWorkout(WorkoutEntry entry) {
    if (_entries.any((item) => item.id == entry.id)) {
      return;
    }
    _entries.add(entry);
    notifyListeners();
  }
}
