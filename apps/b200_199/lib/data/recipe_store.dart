import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore() : _recipes = _seedRecipes();

  final List<Recipe> _recipes;
  int _sequence = 100;

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  int get favoriteCount => _recipes.where((recipe) => recipe.favorite).length;

  Recipe? findById(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) {
        return recipe;
      }
    }
    return null;
  }

  String nextId() => 'recipe-${_sequence++}';

  void toggleFavorite(String id) {
    final recipe = findById(id);
    if (recipe == null) {
      return;
    }
    recipe.favorite = !recipe.favorite;
    notifyListeners();
  }

  void addRecipe(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  void deleteRecipe(String id) {
    final removed = _recipes.length;
    _recipes.removeWhere((recipe) => recipe.id == id);
    if (_recipes.length != removed) {
      notifyListeners();
    }
  }
}

List<Recipe> _seedRecipes() {
  return <Recipe>[
    Recipe(
      id: 'recipe-1',
      title: 'Fluffy Buttermilk Pancakes',
      category: 'Breakfast',
      emoji: '🥞',
      minutes: 25,
      servings: 4,
      ingredients: const <String>[
        '2 cups all-purpose flour',
        '2 tbsp sugar',
        '2 tsp baking powder',
        '1/2 tsp salt',
        '2 cups buttermilk',
        '2 large eggs',
        '3 tbsp melted butter',
      ],
      steps: const <String>[
        'Whisk the flour, sugar, baking powder, and salt in a large bowl.',
        'In another bowl, beat the buttermilk, eggs, and melted butter.',
        'Fold the wet ingredients into the dry mix until just combined.',
        'Cook on a hot greased griddle until bubbles form, then flip.',
        'Serve warm with maple syrup and fresh fruit.',
      ],
      favorite: true,
    ),
    Recipe(
      id: 'recipe-2',
      title: 'Roasted Tomato Pasta',
      category: 'Dinner',
      emoji: '🍝',
      minutes: 40,
      servings: 2,
      ingredients: const <String>[
        '250 g spaghetti',
        '300 g cherry tomatoes',
        '3 cloves garlic, sliced',
        '3 tbsp olive oil',
        'Fresh basil leaves',
        'Salt and black pepper',
      ],
      steps: const <String>[
        'Heat the oven to 200°C and toss tomatoes with oil and garlic.',
        'Roast for 20 minutes until blistered and juicy.',
        'Boil the pasta in salted water until al dente.',
        'Toss the pasta with the roasted tomatoes and a splash of pasta water.',
        'Finish with basil, salt, and plenty of black pepper.',
      ],
    ),
    Recipe(
      id: 'recipe-3',
      title: 'Lemon Garlic Chicken',
      category: 'Dinner',
      emoji: '🍗',
      minutes: 35,
      servings: 4,
      ingredients: const <String>[
        '4 chicken thighs',
        '2 lemons, juiced',
        '4 cloves garlic, minced',
        '2 tbsp olive oil',
        '1 tsp dried oregano',
        'Salt and pepper to taste',
      ],
      steps: const <String>[
        'Marinate the chicken with lemon, garlic, oregano, and oil for 10 minutes.',
        'Sear the chicken skin-side down in a hot skillet until golden.',
        'Flip and cook through, about 8 minutes more.',
        'Spoon the pan juices over the chicken before serving.',
      ],
      favorite: true,
    ),
    Recipe(
      id: 'recipe-4',
      title: 'Chocolate Mug Cake',
      category: 'Dessert',
      emoji: '🍫',
      minutes: 5,
      servings: 1,
      ingredients: const <String>[
        '4 tbsp all-purpose flour',
        '2 tbsp cocoa powder',
        '3 tbsp sugar',
        '3 tbsp milk',
        '2 tbsp melted butter',
        '1/4 tsp baking powder',
      ],
      steps: const <String>[
        'Whisk all the ingredients together in a microwave-safe mug.',
        'Microwave on high for 70 to 90 seconds.',
        'Let it rest for a minute, then enjoy while warm.',
      ],
    ),
    Recipe(
      id: 'recipe-5',
      title: 'Garden Green Salad',
      category: 'Lunch',
      emoji: '🥗',
      minutes: 10,
      servings: 2,
      ingredients: const <String>[
        'Mixed salad greens',
        '1 cucumber, sliced',
        'Handful of cherry tomatoes',
        '1 avocado, cubed',
        '2 tbsp olive oil',
        '1 tbsp lemon juice',
      ],
      steps: const <String>[
        'Wash and dry the greens, then add them to a large bowl.',
        'Top with cucumber, tomatoes, and avocado.',
        'Whisk the olive oil and lemon juice with a pinch of salt.',
        'Drizzle the dressing over the salad and toss gently.',
      ],
    ),
  ];
}
