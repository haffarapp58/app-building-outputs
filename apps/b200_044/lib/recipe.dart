import 'package:flutter/foundation.dart';

enum RecipeCategory { breakfast, lunch, dinner, dessert }

extension RecipeCategoryLabel on RecipeCategory {
  String get label => switch (this) {
        RecipeCategory.breakfast => 'Breakfast',
        RecipeCategory.lunch => 'Lunch',
        RecipeCategory.dinner => 'Dinner',
        RecipeCategory.dessert => 'Dessert',
      };
}

@immutable
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.prepMinutes,
    required this.emoji,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String title;
  final String description;
  final RecipeCategory category;
  final int prepMinutes;
  final String emoji;
  final List<String> ingredients;
  final List<String> steps;
}
