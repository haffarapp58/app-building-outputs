import 'package:flutter/foundation.dart';

/// A single habit and the days it was completed.
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    Set<String>? completions,
  }) : completions = completions ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final int colorValue;

  /// Completion keys in `yyyy-MM-dd` form.
  final Set<String> completions;

  bool isCompletedOn(DateTime day) => completions.contains(dateKey(day));

  int get totalCompletions => completions.length;
}

/// A single day of aggregate progress.
class DayStat {
  const DayStat({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;
}

/// In-memory source of truth for habits and completions.
class HabitStore extends ChangeNotifier {
  HabitStore({bool seed = true}) {
    if (seed) _seed();
  }

  final List<Habit> _habits = <Habit>[];

  static const List<int> _palette = <int>[
    0xFF2E7D5B,
    0xFF3F6BD6,
    0xFFC77800,
    0xFFC2185B,
    0xFF7B4FBE,
  ];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  void _seed() {
    final now = DateTime.now();

    final water = Habit(
      id: 'seed-water',
      name: 'Drink water',
      emoji: '\u{1F4A7}',
      colorValue: _palette[0],
    );
    for (var i = 0; i <= 5; i++) {
      water.completions.add(dateKey(now.subtract(Duration(days: i))));
    }

    final read = Habit(
      id: 'seed-read',
      name: 'Read 10 pages',
      emoji: '\u{1F4D6}',
      colorValue: _palette[1],
    );
    for (final i in <int>[0, 1, 3]) {
      read.completions.add(dateKey(now.subtract(Duration(days: i))));
    }

    final move = Habit(
      id: 'seed-move',
      name: 'Move for 20 minutes',
      emoji: '\u{1F3C3}',
      colorValue: _palette[2],
    );
    for (final i in <int>[2, 4]) {
      move.completions.add(dateKey(now.subtract(Duration(days: i))));
    }

    _habits.addAll(<Habit>[water, read, move]);
  }

  bool isCompletedToday(Habit habit) => habit.isCompletedOn(DateTime.now());

  int get completedTodayCount =>
      _habits.where((Habit h) => h.isCompletedOn(DateTime.now())).length;

  double get todayRatio =>
      _habits.isEmpty ? 0 : completedTodayCount / _habits.length;

  int streakFor(Habit habit) {
    final now = DateTime.now();
    var day = DateTime(now.year, now.month, now.day);
    if (!habit.isCompletedOn(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (habit.isCompletedOn(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  void toggleToday(Habit habit) {
    final key = dateKey(DateTime.now());
    if (!habit.completions.remove(key)) {
      habit.completions.add(key);
    }
    notifyListeners();
  }

  Habit addHabit({required String name, required String emoji}) {
    final habit = Habit(
      id: 'h-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      emoji: emoji,
      colorValue: _palette[_habits.length % _palette.length],
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void deleteHabit(String id) {
    _habits.removeWhere((Habit h) => h.id == id);
    notifyListeners();
  }

  List<DayStat> lastSevenDays() {
    final now = DateTime.now();
    final days = <DayStat>[];
    for (var i = 6; i >= 0; i--) {
      final day = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: i));
      final completed = _habits.where((Habit h) => h.isCompletedOn(day)).length;
      days.add(
        DayStat(date: day, completed: completed, total: _habits.length),
      );
    }
    return days;
  }

  int completionsFor(Habit habit, {int days = 7}) {
    final now = DateTime.now();
    var count = 0;
    for (var i = 0; i < days; i++) {
      if (habit.isCompletedOn(now.subtract(Duration(days: i)))) {
        count++;
      }
    }
    return count;
  }

  int get checkInsThisWeek => lastSevenDays()
      .fold<int>(0, (int sum, DayStat day) => sum + day.completed);
}

const List<String> _monthNames = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<String> _weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

String dateKey(DateTime day) => '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

String prettyDate(DateTime day) => '${_weekdayNames[day.weekday - 1]}, '
    '${_monthNames[day.month - 1]} ${day.day}';

String weekdayLetter(DateTime day) => _weekdayNames[day.weekday - 1][0];

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
