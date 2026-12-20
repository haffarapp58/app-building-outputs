import 'package:flutter/material.dart';

import '../theme.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorIndex,
    DateTime? createdAt,
    Set<String>? completedDays,
  })  : createdAt = createdAt ?? DateTime.now(),
        completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  String emoji;
  int colorIndex;
  final DateTime createdAt;
  final Set<String> completedDays;

  Color get color => habitPalette[colorIndex % habitPalette.length];

  bool isDone(String dateKey) => completedDays.contains(dateKey);
}
