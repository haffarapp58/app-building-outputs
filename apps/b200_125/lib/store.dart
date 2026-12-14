import 'package:flutter/widgets.dart';

import 'models.dart';

class StoreScope extends InheritedNotifier<WorkoutStore> {
  const StoreScope({
    super.key,
    required WorkoutStore store,
    required super.child,
  }) : super(notifier: store);

  static WorkoutStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<StoreScope>();
    assert(scope != null, 'No StoreScope found in the widget tree.');
    return scope!.notifier!;
  }
}

class WorkoutStore extends ChangeNotifier {
  final List<WorkoutSession> _sessions = <WorkoutSession>[];
  int _idCounter = 0;

  List<WorkoutSession> get sessions => List<WorkoutSession>.unmodifiable(_sessions);

  String _nextId(String prefix) => '$prefix-${_idCounter++}';

  WorkoutSession? sessionById(String id) {
    for (final session in _sessions) {
      if (session.id == id) return session;
    }
    return null;
  }

  Exercise? _exerciseById(String sessionId, String exerciseId) {
    final session = sessionById(sessionId);
    if (session == null) return null;
    for (final exercise in session.exercises) {
      if (exercise.id == exerciseId) return exercise;
    }
    return null;
  }

  WorkoutSession createSession(String title) {
    final session = WorkoutSession(
      id: _nextId('session'),
      title: title,
      date: DateTime.now(),
    );
    _sessions.insert(0, session);
    notifyListeners();
    return session;
  }

  void deleteSession(String id) {
    _sessions.removeWhere((session) => session.id == id);
    notifyListeners();
  }

  void addExercise(
    String sessionId, {
    required String name,
    required int sets,
    required int reps,
    double weight = 0,
  }) {
    final session = sessionById(sessionId);
    if (session == null) return;
    final exercise = Exercise(id: _nextId('exercise'), name: name);
    for (var i = 0; i < sets; i++) {
      exercise.sets.add(ExerciseSet(reps: reps, weight: weight));
    }
    session.exercises.add(exercise);
    notifyListeners();
  }

  void deleteExercise(String sessionId, String exerciseId) {
    final session = sessionById(sessionId);
    if (session == null) return;
    session.exercises.removeWhere((exercise) => exercise.id == exerciseId);
    notifyListeners();
  }

  void addSet(String sessionId, String exerciseId) {
    final exercise = _exerciseById(sessionId, exerciseId);
    if (exercise == null) return;
    final last = exercise.sets.isEmpty ? null : exercise.sets.last;
    exercise.sets.add(
      ExerciseSet(reps: last?.reps ?? 10, weight: last?.weight ?? 0),
    );
    notifyListeners();
  }

  void removeSet(String sessionId, String exerciseId, int index) {
    final exercise = _exerciseById(sessionId, exerciseId);
    if (exercise == null || index < 0 || index >= exercise.sets.length) return;
    exercise.sets.removeAt(index);
    notifyListeners();
  }

  void toggleSet(String sessionId, String exerciseId, int index) {
    final exercise = _exerciseById(sessionId, exerciseId);
    if (exercise == null || index < 0 || index >= exercise.sets.length) return;
    final set = exercise.sets[index];
    set.completed = !set.completed;
    notifyListeners();
  }

  void seedSampleData() {
    if (_sessions.isNotEmpty) return;

    final today = WorkoutSession(
      id: _nextId('session'),
      title: 'Push Day',
      date: DateTime.now().subtract(const Duration(hours: 2)),
    );
    today.exercises.addAll(<Exercise>[
      _seedExercise('Bench Press', <int>[8, 8, 7], 60, completed: 2),
      _seedExercise('Overhead Press', <int>[10, 10, 8], 35, completed: 1),
      _seedExercise('Triceps Pushdown', <int>[12, 12, 12], 25),
    ]);

    final yesterday = WorkoutSession(
      id: _nextId('session'),
      title: 'Leg Day',
      date: DateTime.now().subtract(const Duration(days: 1)),
    );
    yesterday.exercises.addAll(<Exercise>[
      _seedExercise('Back Squat', <int>[8, 8, 8], 80, completed: 3),
      _seedExercise('Romanian Deadlift', <int>[10, 10], 60, completed: 2),
    ]);

    _sessions.addAll(<WorkoutSession>[today, yesterday]);
    notifyListeners();
  }

  Exercise _seedExercise(
    String name,
    List<int> reps,
    double weight, {
    int completed = 0,
  }) {
    final exercise = Exercise(id: _nextId('exercise'), name: name);
    for (var i = 0; i < reps.length; i++) {
      exercise.sets.add(
        ExerciseSet(
          reps: reps[i],
          weight: weight,
          completed: i < completed,
        ),
      );
    }
    return exercise;
  }
}
