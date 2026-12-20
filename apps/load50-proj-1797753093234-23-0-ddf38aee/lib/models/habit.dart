class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorIndex,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String emoji;
  final int colorIndex;
  final DateTime createdAt;
}
