import 'package:flutter/material.dart';

enum HabitIcon {
  water,
  reading,
  movement,
  mindfulness,
  sleep,
  journaling,
  tidy,
  nutrition,
}

extension HabitIconDetails on HabitIcon {
  IconData get iconData => switch (this) {
        HabitIcon.water => Icons.water_drop_rounded,
        HabitIcon.reading => Icons.menu_book_rounded,
        HabitIcon.movement => Icons.directions_run_rounded,
        HabitIcon.mindfulness => Icons.self_improvement_rounded,
        HabitIcon.sleep => Icons.bedtime_rounded,
        HabitIcon.journaling => Icons.edit_note_rounded,
        HabitIcon.tidy => Icons.cleaning_services_rounded,
        HabitIcon.nutrition => Icons.restaurant_rounded,
      };

  String get label => switch (this) {
        HabitIcon.water => 'Water',
        HabitIcon.reading => 'Reading',
        HabitIcon.movement => 'Movement',
        HabitIcon.mindfulness => 'Mindfulness',
        HabitIcon.sleep => 'Sleep',
        HabitIcon.journaling => 'Journaling',
        HabitIcon.tidy => 'Tidying',
        HabitIcon.nutrition => 'Food',
      };
}

enum HabitTone { blue, teal, green, amber, coral, purple }

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.tone,
    required this.createdAt,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  final String name;
  final HabitIcon icon;
  final HabitTone tone;
  final DateTime createdAt;
  final Set<String> completedDates;

  bool isCompletedOn(String dateKey) => completedDates.contains(dateKey);

  Habit copyWith({
    String? name,
    HabitIcon? icon,
    HabitTone? tone,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      tone: tone ?? this.tone,
      createdAt: createdAt,
      completedDates: Set<String>.of(completedDates),
    );
  }
}
