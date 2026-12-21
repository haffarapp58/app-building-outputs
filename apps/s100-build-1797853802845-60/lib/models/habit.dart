import 'package:flutter/material.dart';

enum HabitIcon {
  breathe(Icons.self_improvement_rounded, 'Breathe'),
  outside(Icons.wb_sunny_outlined, 'Outside'),
  tidy(Icons.cleaning_services_rounded, 'Tidy'),
  journal(Icons.edit_note_rounded, 'Journal'),
  pause(Icons.pause_circle_outline_rounded, 'Pause'),
  water(Icons.water_drop_outlined, 'Water'),
  move(Icons.directions_walk_rounded, 'Move'),
  read(Icons.menu_book_rounded, 'Read'),
  rest(Icons.bedtime_outlined, 'Rest'),
  music(Icons.music_note_rounded, 'Music'),
  focus(Icons.center_focus_strong_rounded, 'Focus'),
  connect(Icons.favorite_border_rounded, 'Connect');

  const HabitIcon(this.icon, this.label);

  final IconData icon;
  final String label;
}

const List<int> kHabitMinuteOptions = [1, 5, 10, 15];

String dateKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year.toString().padLeft(4, '0')}-$month-$day';
}

@immutable
class Habit {
  Habit({
    required this.id,
    required this.title,
    required this.icon,
    required this.minutes,
    Set<String> completedDays = const {},
  }) : completedDays = Set.unmodifiable(completedDays);

  final String id;
  final String title;
  final HabitIcon icon;
  final int minutes;
  final Set<String> completedDays;

  bool isCompletedOn(DateTime date) => completedDays.contains(dateKey(date));

  Habit copyWith({
    String? title,
    HabitIcon? icon,
    int? minutes,
    Set<String>? completedDays,
  }) {
    return Habit(
      id: id,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      minutes: minutes ?? this.minutes,
      completedDays: completedDays ?? this.completedDays,
    );
  }
}
