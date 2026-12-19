import 'package:flutter/material.dart';

const List<IconData> habitIconChoices = <IconData>[
  Icons.water_drop_rounded,
  Icons.menu_book_rounded,
  Icons.directions_run_rounded,
  Icons.self_improvement_rounded,
  Icons.bedtime_rounded,
  Icons.restaurant_rounded,
  Icons.edit_note_rounded,
  Icons.fitness_center_rounded,
  Icons.spa_rounded,
  Icons.music_note_rounded,
];

const List<Color> habitColorChoices = <Color>[
  Color(0xFF0284C7),
  Color(0xFF7C3AED),
  Color(0xFF059669),
  Color(0xFFBE185D),
  Color(0xFFB45309),
  Color(0xFF0F766E),
];

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    Iterable<DateTime>? completed,
  }) : _completed = <DateTime>{
          ...?completed?.map(DateUtils.dateOnly),
        };

  final String id;
  String name;
  IconData icon;
  Color color;
  final Set<DateTime> _completed;

  bool isDone(DateTime day) => _completed.contains(DateUtils.dateOnly(day));

  void setDone(DateTime day, bool done) {
    final key = DateUtils.dateOnly(day);
    if (done) {
      _completed.add(key);
    } else {
      _completed.remove(key);
    }
  }

  void toggle(DateTime day) => setDone(day, !isDone(day));

  int currentStreak(DateTime today) {
    var day = DateUtils.dateOnly(today);
    if (!isDone(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (isDone(day)) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  int doneInLastDays(DateTime today, int days) {
    final end = DateUtils.dateOnly(today);
    var count = 0;
    for (var i = 0; i < days; i++) {
      if (isDone(end.subtract(Duration(days: i)))) count++;
    }
    return count;
  }
}
