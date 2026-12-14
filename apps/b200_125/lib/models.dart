class ExerciseSet {
  ExerciseSet({required this.reps, this.weight = 0, this.completed = false});

  int reps;
  double weight;
  bool completed;
}

class Exercise {
  Exercise({required this.id, required this.name, List<ExerciseSet>? sets})
      : sets = sets ?? <ExerciseSet>[];

  final String id;
  final String name;
  final List<ExerciseSet> sets;

  int get completedSets => sets.where((set) => set.completed).length;

  double get completedVolume => sets
      .where((set) => set.completed)
      .fold(0.0, (sum, set) => sum + set.reps * set.weight);
}

class WorkoutSession {
  WorkoutSession({
    required this.id,
    required this.title,
    required this.date,
    List<Exercise>? exercises,
  }) : exercises = exercises ?? <Exercise>[];

  final String id;
  final String title;
  final DateTime date;
  final List<Exercise> exercises;

  int get totalSets =>
      exercises.fold(0, (sum, exercise) => sum + exercise.sets.length);

  int get completedSets =>
      exercises.fold(0, (sum, exercise) => sum + exercise.completedSets);

  double get completedVolume =>
      exercises.fold(0.0, (sum, exercise) => sum + exercise.completedVolume);
}
