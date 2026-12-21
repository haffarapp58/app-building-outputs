import 'package:flutter/material.dart';

const List<Color> kHabitColors = <Color>[
  Color(0xFF0F8B7A),
  Color(0xFF2F7D4F),
  Color(0xFF4F6BD8),
  Color(0xFFC76A2E),
  Color(0xFF9C4F7E),
  Color(0xFF3A7CA5),
];

class HabitIconChoice {
  const HabitIconChoice(this.icon, this.label);

  final IconData icon;
  final String label;
}

const List<HabitIconChoice> kHabitIconChoices = <HabitIconChoice>[
  HabitIconChoice(Icons.water_drop_rounded, 'Water'),
  HabitIconChoice(Icons.directions_walk_rounded, 'Walk'),
  HabitIconChoice(Icons.self_improvement_rounded, 'Breathe'),
  HabitIconChoice(Icons.menu_book_rounded, 'Read'),
  HabitIconChoice(Icons.bedtime_rounded, 'Sleep'),
  HabitIconChoice(Icons.restaurant_rounded, 'Eat well'),
  HabitIconChoice(Icons.edit_note_rounded, 'Journal'),
  HabitIconChoice(Icons.fitness_center_rounded, 'Workout'),
];

class Habit {
  Habit({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    Set<int>? completedDays,
  }) : completedDays = completedDays ?? <int>{};

  final String id;
  String title;
  IconData icon;
  Color color;
  final Set<int> completedDays;

  int get totalCheckIns => completedDays.length;

  bool isDone(int day) => completedDays.contains(day);

  void setDone(int day, bool done) {
    if (done) {
      completedDays.add(day);
    } else {
      completedDays.remove(day);
    }
  }

  int streakEndingAt(int day) {
    int cursor = day;
    if (!isDone(cursor)) {
      cursor -= 1;
    }
    int count = 0;
    while (cursor >= 0 && isDone(cursor)) {
      count += 1;
      cursor -= 1;
    }
    return count;
  }
}
