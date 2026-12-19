import 'package:flutter/widgets.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore.seeded() {
    _seed();
  }

  final List<Habit> _habits = [];
  int _idCounter = 0;

  List<Habit> get habits => List.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get doneToday {
    final today = dateOnly(DateTime.now());
    return _habits.where((habit) => habit.isDoneOn(today)).length;
  }

  double get todayProgress =>
      _habits.isEmpty ? 0 : doneToday / _habits.length;

  String _newId() =>
      'habit_${DateTime.now().microsecondsSinceEpoch}_${_idCounter++}';

  void addHabit({required String name, required String emoji}) {
    _habits.add(
      Habit(id: _newId(), name: name.trim(), emoji: emoji),
    );
    notifyListeners();
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required String emoji,
  }) {
    habit.name = name.trim();
    habit.emoji = emoji;
    notifyListeners();
  }

  void toggleHabit(Habit habit, DateTime day) {
    habit.toggle(day);
    notifyListeners();
  }

  Habit? deleteHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return null;
    final removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit, int index) {
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();
    final today = dateOnly(now);

    String key(int daysAgo) => Habit.dayKey(
          DateTime(today.year, today.month, today.day - daysAgo),
        );

    _habits.addAll([
      Habit(
        id: _newId(),
        name: 'Drink water',
        emoji: '💧',
        completedDays: {key(0), key(1), key(2), key(3), key(5)},
      ),
      Habit(
        id: _newId(),
        name: 'Read 10 pages',
        emoji: '📖',
        completedDays: {key(1), key(2), key(4), key(6)},
      ),
      Habit(
        id: _newId(),
        name: 'Move for 30 minutes',
        emoji: '🏃',
        completedDays: {key(1), key(3), key(5)},
      ),
      Habit(
        id: _newId(),
        name: 'No screens after 10pm',
        emoji: '🌙',
        completedDays: {key(2), key(5)},
      ),
    ]);
  }
}

class AppScope extends InheritedNotifier<HabitStore> {
  const AppScope({
    super.key,
    required HabitStore store,
    required super.child,
  }) : super(notifier: store);

  static HabitStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope?.notifier != null, 'AppScope was not found in the tree.');
    return scope!.notifier!;
  }
}
