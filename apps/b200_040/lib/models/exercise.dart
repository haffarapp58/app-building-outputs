class Exercise {
  Exercise({
    required this.id,
    required this.name,
    required this.sets,
    required this.reps,
    this.weight = 0,
    int completedSets = 0,
  }) : completedSets = completedSets.clamp(0, sets).toInt();

  final String id;
  final String name;
  final int sets;
  final int reps;
  final double weight;
  final int completedSets;

  bool get isDone => completedSets >= sets;

  double get volume => completedSets * reps * weight;

  Exercise copyWith({int? completedSets}) {
    return Exercise(
      id: id,
      name: name,
      sets: sets,
      reps: reps,
      weight: weight,
      completedSets: completedSets ?? this.completedSets,
    );
  }
}
