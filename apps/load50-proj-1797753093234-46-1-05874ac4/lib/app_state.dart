import 'package:flutter/material.dart';

enum HabitGlyph {
  walk,
  water,
  read,
  stretch,
  meditate,
  sleep,
  journal,
  focus,
}

extension HabitGlyphDetails on HabitGlyph {
  IconData get icon {
    switch (this) {
      case HabitGlyph.walk:
        return Icons.directions_walk_rounded;
      case HabitGlyph.water:
        return Icons.water_drop_rounded;
      case HabitGlyph.read:
        return Icons.menu_book_rounded;
      case HabitGlyph.stretch:
        return Icons.self_improvement_rounded;
      case HabitGlyph.meditate:
        return Icons.spa_rounded;
      case HabitGlyph.sleep:
        return Icons.bedtime_rounded;
      case HabitGlyph.journal:
        return Icons.edit_note_rounded;
      case HabitGlyph.focus:
        return Icons.center_focus_strong_rounded;
    }
  }

  String get label {
    switch (this) {
      case HabitGlyph.walk:
        return 'Walk';
      case HabitGlyph.water:
        return 'Water';
      case HabitGlyph.read:
        return 'Read';
      case HabitGlyph.stretch:
        return 'Stretch';
      case HabitGlyph.meditate:
        return 'Meditate';
      case HabitGlyph.sleep:
        return 'Sleep';
      case HabitGlyph.journal:
        return 'Journal';
      case HabitGlyph.focus:
        return 'Focus';
    }
  }

  Color get accent {
    switch (this) {
      case HabitGlyph.walk:
        return const Color(0xFF4F7B52);
      case HabitGlyph.water:
        return const Color(0xFF2F6F8F);
      case HabitGlyph.read:
        return const Color(0xFF9A6428);
      case HabitGlyph.stretch:
        return const Color(0xFF73558C);
      case HabitGlyph.meditate:
        return const Color(0xFF3D7A6E);
      case HabitGlyph.sleep:
        return const Color(0xFF5A648F);
      case HabitGlyph.journal:
        return const Color(0xFF8C4F5E);
      case HabitGlyph.focus:
        return const Color(0xFF4D6B3B);
    }
  }
}

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.glyph,
    required this.createdOn,
  });

  final String id;
  final String name;
  final HabitGlyph glyph;
  final String createdOn;
}

class HabitDraft {
  const HabitDraft({required this.name, required this.glyph});

  final String name;
  final HabitGlyph glyph;
}

class DaySummary {
  const DaySummary({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get progress => total == 0 ? 0 : completed / total;
  bool get isPerfect => total > 0 && completed == total;
}

String dayKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

class HabitTrackerState extends ChangeNotifier {
  HabitTrackerState({DateTime? now}) : _today = dateOnly(now ?? DateTime.now()) {
    _seed();
  }

  final DateTime _today;
  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completedByDay = <String, Set<String>>{};
  bool _hapticsEnabled = true;
  int _nextCustomId = 0;

  DateTime get today => _today;
  bool get hapticsEnabled => _hapticsEnabled;
  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  bool get hasHabits => _habits.isNotEmpty;

  int get completedToday {
    final count = _completedByDay[dayKey(_today)]?.length ?? 0;
    return count > _habits.length ? _habits.length : count;
  }

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  bool get allDoneToday => _habits.isNotEmpty && completedToday == _habits.length;

  bool isCompletedToday(String habitId) =>
      _completedByDay[dayKey(_today)]?.contains(habitId) ?? false;

  bool isCompletedOn(String habitId, DateTime day) =>
      _completedByDay[dayKey(day)]?.contains(habitId) ?? false;

  void toggleHabit(String habitId) {
    final completed = _completedByDay.putIfAbsent(
      dayKey(_today),
      () => <String>{},
    );
    if (!completed.remove(habitId)) {
      completed.add(habitId);
    }
    notifyListeners();
  }

  void addHabit(HabitDraft draft) {
    final trimmed = draft.name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: 'custom_${_nextCustomId++}',
        name: trimmed,
        glyph: draft.glyph,
        createdOn: dayKey(_today),
      ),
    );
    notifyListeners();
  }

  void removeHabit(String habitId) {
    _habits.removeWhere((habit) => habit.id == habitId);
    for (final completed in _completedByDay.values) {
      completed.remove(habitId);
    }
    notifyListeners();
  }

  void resetToday() {
    final completed = _completedByDay[dayKey(_today)];
    if (completed == null || completed.isEmpty) {
      return;
    }
    completed.clear();
    notifyListeners();
  }

  void setHapticsEnabled(bool enabled) {
    if (_hapticsEnabled == enabled) {
      return;
    }
    _hapticsEnabled = enabled;
    notifyListeners();
  }

  int streakFor(String habitId) {
    var cursor = _today;
    if (!isCompletedOn(habitId, cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isCompletedOn(habitId, cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int completionsInLastSevenDays(String habitId) {
    var total = 0;
    for (var offset = 0; offset < 7; offset += 1) {
      if (isCompletedOn(habitId, _today.subtract(Duration(days: offset)))) {
        total += 1;
      }
    }
    return total;
  }

  List<DaySummary> lastSevenDays() {
    return List<DaySummary>.generate(7, (index) {
      final day = _today.subtract(Duration(days: 6 - index));
      final completedIds = _completedByDay[dayKey(day)] ?? const <String>{};
      final knownIds = _habits.map((habit) => habit.id).toSet();
      final completed = completedIds.where(knownIds.contains).length;
      return DaySummary(
        date: day,
        completed: completed,
        total: _habits.length,
      );
    });
  }

  int get weeklyChecks {
    var total = 0;
    for (final day in lastSevenDays()) {
      total += day.completed;
    }
    return total;
  }

  double get weeklyAverage {
    if (_habits.isEmpty) {
      return 0;
    }
    final possible = _habits.length * 7;
    return possible == 0 ? 0 : weeklyChecks / possible;
  }

  int get perfectDays =>
      lastSevenDays().where((day) => day.isPerfect).length;

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = streakFor(habit.id);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  void _seed() {
    _habits.addAll(const <Habit>[
      Habit(
        id: 'walk',
        name: 'Morning walk',
        glyph: HabitGlyph.walk,
        createdOn: 'seed',
      ),
      Habit(
        id: 'water',
        name: 'Drink more water',
        glyph: HabitGlyph.water,
        createdOn: 'seed',
      ),
      Habit(
        id: 'read',
        name: 'Read ten pages',
        glyph: HabitGlyph.read,
        createdOn: 'seed',
      ),
      Habit(
        id: 'stretch',
        name: 'Evening stretch',
        glyph: HabitGlyph.stretch,
        createdOn: 'seed',
      ),
    ]);

    const patterns = <List<bool>>[
      <bool>[true, true, false, false],
      <bool>[true, true, true, true],
      <bool>[true, false, true, true],
      <bool>[true, true, true, true],
      <bool>[false, true, true, true],
      <bool>[true, true, true, false],
    ];

    for (var index = 0; index < patterns.length; index += 1) {
      final day = _today.subtract(Duration(days: 6 - index));
      final completed = <String>{};
      for (var habitIndex = 0; habitIndex < _habits.length; habitIndex += 1) {
        if (patterns[index][habitIndex]) {
          completed.add(_habits[habitIndex].id);
        }
      }
      _completedByDay[dayKey(day)] = completed;
    }

    _completedByDay[dayKey(_today)] = <String>{'walk'};
  }
}
