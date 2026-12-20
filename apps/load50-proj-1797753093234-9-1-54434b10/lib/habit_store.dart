import 'package:flutter/material.dart';

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime shiftDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

String weekdayShort(DateTime date) {
  const names = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return names[date.weekday - 1];
}

String formatLongDate(DateTime date) {
  const weekdays = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  const months = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]}';
}

@immutable
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.createdAt,
    Set<DateTime>? completedDays,
  }) : completedDays = completedDays ?? <DateTime>{};

  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final DateTime createdAt;
  final Set<DateTime> completedDays;

  bool isCompletedOn(DateTime date) =>
      completedDays.contains(dateOnly(date));

  Habit copyWith({
    String? name,
    IconData? icon,
    Color? color,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      createdAt: createdAt,
      completedDays: completedDays,
    );
  }
}

@immutable
class HabitIconOption {
  const HabitIconOption(this.icon, this.label);

  final IconData icon;
  final String label;
}

const List<HabitIconOption> habitIconOptions = <HabitIconOption>[
  HabitIconOption(Icons.water_drop_rounded, 'Water'),
  HabitIconOption(Icons.menu_book_rounded, 'Read'),
  HabitIconOption(Icons.directions_walk_rounded, 'Move'),
  HabitIconOption(Icons.self_improvement_rounded, 'Mindful'),
  HabitIconOption(Icons.bedtime_rounded, 'Sleep'),
  HabitIconOption(Icons.edit_note_rounded, 'Journal'),
  HabitIconOption(Icons.restaurant_rounded, 'Meals'),
  HabitIconOption(Icons.favorite_rounded, 'Health'),
];

const List<Color> habitColorChoices = <Color>[
  Color(0xFF2F6FED),
  Color(0xFF1D8A5B),
  Color(0xFFD97706),
  Color(0xFF7C5CE6),
  Color(0xFFD94F6A),
  Color(0xFF0E8A8A),
];

@immutable
class DayProgress {
  const DayProgress({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get rate => total == 0 ? 0 : completed / total;
}

class HabitStore extends ChangeNotifier {
  HabitStore({
    List<Habit>? habits,
    Duration hydrationDelay = const Duration(milliseconds: 350),
  })  : _habits = habits ?? <Habit>[],
        _hydrationDelay = hydrationDelay;

  final List<Habit> _habits;
  final Duration _hydrationDelay;

  bool _isLoading = false;
  bool _disposed = false;
  String? _error;
  int _idCounter = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasHabits => _habits.isNotEmpty;

  DateTime get today => dateOnly(DateTime.now());

  int completedOn(DateTime date) =>
      _habits.where((habit) => habit.isCompletedOn(date)).length;

  int get completedToday => completedOn(today);

  double get todayRate => _habits.isEmpty ? 0 : completedToday / _habits.length;

  int get totalCheckIns => _habits.fold<int>(
        0,
        (sum, habit) => sum + habit.completedDays.length,
      );

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = bestStreakFor(habit);
      if (streak > best) best = streak;
    }
    return best;
  }

  List<DayProgress> get lastSevenDays {
    final end = today;
    return List<DayProgress>.generate(7, (index) {
      final date = shiftDays(end, index - 6);
      return DayProgress(
        date: date,
        completed: completedOn(date),
        total: _habits.length,
      );
    });
  }

  double get weeklyRate {
    if (_habits.isEmpty) return 0;
    final completed = lastSevenDays.fold<int>(
      0,
      (sum, day) => sum + day.completed,
    );
    return completed / (_habits.length * 7);
  }

  int streakFor(Habit habit) {
    var cursor = today;
    var streak = 0;
    if (!habit.isCompletedOn(cursor)) {
      cursor = shiftDays(cursor, -1);
    }
    while (habit.isCompletedOn(cursor)) {
      streak += 1;
      cursor = shiftDays(cursor, -1);
    }
    return streak;
  }

  int bestStreakFor(Habit habit) {
    if (habit.completedDays.isEmpty) return 0;
    final days = habit.completedDays.toList()..sort();
    var best = 1;
    var current = 1;
    for (var index = 1; index < days.length; index += 1) {
      final expected = shiftDays(days[index - 1], 1);
      if (days[index] == expected) {
        current += 1;
        if (current > best) best = current;
      } else {
        current = 1;
      }
    }
    return best;
  }

  int weeklyCountFor(Habit habit) {
    final end = today;
    return List<int>.generate(7, (index) => index - 6)
        .where((offset) => habit.isCompletedOn(shiftDays(end, offset)))
        .length;
  }

  Future<void> hydrate() async {
    _error = null;
    _isLoading = true;
    notifyListeners();
    await Future<void>.delayed(_hydrationDelay);
    if (_disposed) return;
    try {
      if (_habits.isEmpty) {
        _habits.addAll(_starterHabits());
      }
    } catch (_) {
      _error = 'We could not load your checklist. Please try again.';
    }
    _isLoading = false;
    notifyListeners();
  }

  void retryHydration() {
    if (_isLoading) return;
    hydrate();
  }

  void toggleHabit(Habit habit, [DateTime? date]) {
    final day = dateOnly(date ?? today);
    if (habit.completedDays.contains(day)) {
      habit.completedDays.remove(day);
    } else {
      habit.completedDays.add(day);
    }
    notifyListeners();
  }

  void addHabit({
    required String name,
    required IconData icon,
    required Color color,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _idCounter += 1;
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}-$_idCounter',
        name: trimmed,
        icon: icon,
        color: color,
        createdAt: today,
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required IconData icon,
    required Color color,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final index = _habits.indexWhere((item) => item.id == habit.id);
    if (index == -1) return;
    _habits[index] = habit.copyWith(name: trimmed, icon: icon, color: color);
    notifyListeners();
  }

  void deleteHabit(Habit habit) {
    _habits.removeWhere((item) => item.id == habit.id);
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  static List<Habit> _starterHabits() {
    final start = dateOnly(DateTime.now());
    DateTime ago(int days) => shiftDays(start, -days);

    return <Habit>[
      Habit(
        id: 'starter-water',
        name: 'Drink 8 glasses',
        icon: Icons.water_drop_rounded,
        color: habitColorChoices[0],
        createdAt: ago(14),
        completedDays: <DateTime>{
          ago(1),
          ago(2),
          ago(3),
          ago(5),
          ago(6),
          ago(8),
        },
      ),
      Habit(
        id: 'starter-read',
        name: 'Read 10 pages',
        icon: Icons.menu_book_rounded,
        color: habitColorChoices[3],
        createdAt: ago(10),
        completedDays: <DateTime>{
          ago(1),
          ago(3),
          ago(4),
          ago(6),
          ago(9),
        },
      ),
      Habit(
        id: 'starter-walk',
        name: 'Evening walk',
        icon: Icons.directions_walk_rounded,
        color: habitColorChoices[1],
        createdAt: ago(21),
        completedDays: <DateTime>{
          ago(1),
          ago(2),
          ago(4),
          ago(5),
          ago(7),
        },
      ),
    ];
  }
}
