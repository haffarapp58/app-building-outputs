import '../utils/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  String emoji;
  int colorValue;
  final Set<String> completedDays;

  bool isCompletedOn(DateTime day) => completedDays.contains(dayKey(day));
}
