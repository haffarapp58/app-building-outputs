import 'package:flutter/material.dart';

import 'date_helpers.dart';

@immutable
class HabitIconOption {
  const HabitIconOption(this.label, this.icon);

  final String label;
  final IconData icon;
}

const List<HabitIconOption> habitIcons = <HabitIconOption>[
  HabitIconOption('Water', Icons.water_drop_outlined),
  HabitIconOption('Calm', Icons.self_improvement),
  HabitIconOption('Walk', Icons.directions_walk),
  HabitIconOption('Sleep', Icons.bedtime_outlined),
  HabitIconOption('Read', Icons.menu_book_outlined),
  HabitIconOption('Move', Icons.fitness_center),
  HabitIconOption('Breathe', Icons.air),
  HabitIconOption('Journal', Icons.edit_note),
  HabitIconOption('Nourish', Icons.restaurant_outlined),
  HabitIconOption('Sun', Icons.wb_sunny_outlined),
  HabitIconOption('Heart', Icons.favorite_border),
  HabitIconOption('Focus', Icons.center_focus_strong_outlined),
];

@immutable
class HabitColorOption {
  const HabitColorOption(this.label, this.color);

  final String label;
  final Color color;
}

const List<HabitColorOption> habitColors = <HabitColorOption>[
  HabitColorOption('Teal', Color(0xFF00796B)),
  HabitColorOption('Indigo', Color(0xFF3949AB)),
  HabitColorOption('Amber', Color(0xFFB45309)),
  HabitColorOption('Green', Color(0xFF2E7D32)),
  HabitColorOption('Berry', Color(0xFFAD1457)),
  HabitColorOption('Violet', Color(0xFF6D28D9)),
];

Color accentColor(Color base, Brightness brightness) =>
    brightness == Brightness.dark ? Color.lerp(base, Colors.white, 0.36)! : base;

Color onAccentColor(Brightness brightness) =>
    brightness == Brightness.dark ? const Color(0xFF0C1412) : Colors.white;

@immutable
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.createdOn,
    required Set<String> completedDates,
  }) : completedDates = Set<String>.unmodifiable(completedDates);

  final String id;
  final String name;
  final HabitIconOption icon;
  final Color color;
  final DateTime createdOn;
  final Set<String> completedDates;

  bool isCompletedOn(DateTime day) => completedDates.contains(dateKey(day));

  Habit copyWith({
    String? name,
    HabitIconOption? icon,
    Color? color,
    Set<String>? completedDates,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      createdOn: createdOn,
      completedDates: completedDates ?? this.completedDates,
    );
  }
}
