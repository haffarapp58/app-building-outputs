import 'package:flutter/foundation.dart';

import 'recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore() : _recipes = _seedRecipes();

  final List<Recipe> _recipes;
  final Set<String> _favorites = <String>{};
  String _query = '';
  bool _favoritesOnly = false;

  String get query => _query;
  bool get favoritesOnly => _favoritesOnly;

  List<Recipe> get recipes => List<Recipe>.unmodifiable(_recipes);

  List<Recipe> get visibleRecipes {
    final query = _query.trim().toLowerCase();
    return _recipes.where((recipe) {
      final matchesQuery = query.isEmpty ||
          recipe.title.toLowerCase().contains(query) ||
          recipe.description.toLowerCase().contains(query) ||
          recipe.category.label.toLowerCase().contains(query) ||
          recipe.ingredients
              .any((ingredient) => ingredient.toLowerCase().contains(query));
      final matchesFavorite =
          !_favoritesOnly || _favorites.contains(recipe.id);
      return matchesQuery && matchesFavorite;
    }).toList();
  }

  bool isFavorite(String id) => _favorites.contains(id);

  void toggleFavorite(String id) {
    if (!_favorites.add(id)) {
      _favorites.remove(id);
    }
    notifyListeners();
  }

  void setQuery(String query) {
    if (_query == query) return;
    _query = query;
    notifyListeners();
  }

  void setFavoritesOnly(bool value) {
    if (_favoritesOnly == value) return;
    _favoritesOnly = value;
    notifyListeners();
  }

  void addRecipe(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  void removeRecipe(String id) {
    _recipes.removeWhere((recipe) => recipe.id == id);
    _favorites.remove(id);
    notifyListeners();
  }
}

List<Recipe> _seedRecipes() => <Recipe>[
      const Recipe(
        id: 'pancakes',
        title: 'Fluffy Banana Pancakes',
        description:
            'Light, golden pancakes with a hint of banana. Weekend breakfast sorted.',
        category: RecipeCategory.breakfast,
        prepMinutes: 20,
        emoji: '🥞',
        ingredients: <String>[
          '2 ripe bananas',
          '2 eggs',
          '1 cup flour',
          '1 tsp baking powder',
          '1/2 cup milk',
          'Pinch of salt',
        ],
        steps: <String>[
          'Mash the bananas in a large bowl until smooth.',
          'Whisk in the eggs and milk, then fold in the flour, baking powder and salt.',
          'Heat a lightly oiled pan over medium heat.',
          'Pour small ladles of batter and cook until bubbles form, then flip.',
          'Serve warm with fruit and syrup.',
        ],
      ),
      const Recipe(
        id: 'salad',
        title: 'Crunchy Rainbow Salad',
        description:
            'A fresh, colorful bowl packed with vegetables and a bright lemon dressing.',
        category: RecipeCategory.lunch,
        prepMinutes: 15,
        emoji: '🥗',
        ingredients: <String>[
          '2 cups mixed greens',
          '1 carrot, grated',
          '1/2 red cabbage, shredded',
          '1 cucumber, sliced',
          'Handful of cherry tomatoes',
          'Juice of 1 lemon',
          '2 tbsp olive oil',
        ],
        steps: <String>[
          'Wash and chop all the vegetables.',
          'Toss the greens, carrot, cabbage, cucumber and tomatoes together.',
          'Whisk the lemon juice and olive oil, then drizzle over the salad.',
          'Season to taste and serve immediately.',
        ],
      ),
      const Recipe(
        id: 'pasta',
        title: 'Creamy Tomato Pasta',
        description:
            'A comforting weeknight pasta with a rich tomato cream sauce and fresh basil.',
        category: RecipeCategory.dinner,
        prepMinutes: 30,
        emoji: '🍝',
        ingredients: <String>[
          '250 g pasta',
          '1 onion, diced',
          '2 garlic cloves',
          '400 g chopped tomatoes',
          '1/2 cup cream',
          'Fresh basil',
          'Parmesan to serve',
        ],
        steps: <String>[
          'Cook the pasta in salted water until al dente.',
          'Soften the onion and garlic in a pan with a little oil.',
          'Add the tomatoes and simmer for 10 minutes.',
          'Stir in the cream and basil, then season.',
          'Toss the pasta through the sauce and top with parmesan.',
        ],
      ),
      const Recipe(
        id: 'brownies',
        title: 'Fudgy Chocolate Brownies',
        description:
            'Dense, gooey brownies with crackly tops and pools of melted chocolate.',
        category: RecipeCategory.dessert,
        prepMinutes: 45,
        emoji: '🍫',
        ingredients: <String>[
          '200 g dark chocolate',
          '150 g butter',
          '200 g sugar',
          '3 eggs',
          '100 g flour',
          'Pinch of salt',
        ],
        steps: <String>[
          'Preheat the oven to 180°C and line a baking tin.',
          'Melt the chocolate and butter together, then let cool slightly.',
          'Whisk the sugar and eggs until pale, then stir in the chocolate mixture.',
          'Fold in the flour and salt until just combined.',
          'Bake for 25 minutes and cool before slicing.',
        ],
      ),
    ];
