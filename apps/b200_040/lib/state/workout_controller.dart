import 'package:flutter/foundation.dart';

import '../models/exercise.dart';

class WorkoutController extends ChangeNotifier {
  final List<Exercise> _exercises = <Exercise>[];

  List<Exercise> get exercises => List<Exercise>.unmodifiable(_exercises);

  bool get isEmpty => _exercises.isEmpty;

  int get totalSets =>
      _exercises.fold<int>(0, (sum, e) => sum + e.sets);

  int get completedSets =>
      _exercises.fold<int>(0, (sum, e) => sum + e.completedSets);

  int get totalReps =>
      _exercises.fold<int>(0, (sum, e) => sum + e.reps * e.sets);

  double get totalVolume =>
      _exercises.fold<double>(0, (sum, e) => sum + e.volume);

  void addExercise({
    required String name,
    required int sets,
    required int reps,
    double weight = 0,
  }) {
    _exercises.add(
      Exercise(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name,
        sets: sets,
        reps: reps,
        weight: weight,
      ),
    );
    notifyListeners();
  }

  void removeExercise(String id) {
    _exercises.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void toggleSet(String id, int index) {
    final i = _exercises.indexWhere((e) => e.id == id);
    if (i == -1) return;
    final exercise = _exercises[i];
    final target = index < exercise.completedSets ? index : index + 1;
    _exercises[i] = exercise.copyWith(
      completedSets: target.clamp(0, exercise.sets).toInt(),
    );
    notifyListeners();
  }

  void resetAll() {
    _exercises.clear();
    notifyListeners();
  }
}
