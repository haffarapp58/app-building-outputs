import 'package:flutter/material.dart';

import '../data/recipe_store.dart';
import '../models/recipe.dart';

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
    required this.store,
    required this.recipeId,
  });

  final RecipeStore store;
  final String recipeId;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final Set<int> _checked = <int>{};

  Future<void> _confirmDelete(Recipe recipe) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Delete recipe?'),
        content: Text('Remove "${recipe.title}" from your recipe box?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    Navigator.of(context).pop();
    widget.store.deleteRecipe(recipe.id);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (BuildContext context, Widget? child) {
        final Recipe? recipe = widget.store.findById(widget.recipeId);
        if (recipe == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('This recipe was removed.')),
          );
        }

        final ColorScheme scheme = Theme.of(context).colorScheme;
        final TextTheme text = Theme.of(context).textTheme;

        return Scaffold(
          appBar: AppBar(
            title: Text(recipe.category),
            actions: <Widget>[
              IconButton(
                onPressed: () => widget.store.toggleFavorite(recipe.id),
                tooltip: recipe.favorite
                    ? 'Remove from favorites'
                    : 'Add to favorites',
                icon: Icon(
                  recipe.favorite ? Icons.favorite : Icons.favorite_border,
                  color: recipe.favorite ? scheme.primary : null,
                ),
              ),
              IconButton(
                onPressed: () => _confirmDelete(recipe),
                tooltip: 'Delete recipe',
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: <Widget>[
              Center(
                child: Hero(
                  tag: 'emoji-${recipe.id}',
                  child: CircleAvatar(
                    radius: 52,
                    backgroundColor: scheme.secondaryContainer,
                    child: Text(
                      recipe.emoji,
                      style: const TextStyle(fontSize: 52),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                recipe.title,
                textAlign: TextAlign.center,
                style: text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  Chip(
                    avatar: const Icon(Icons.timer_outlined, size: 18),
                    label: Text('${recipe.minutes} min'),
                  ),
                  Chip(
                    avatar: const Icon(Icons.people_outline, size: 18),
                    label: Text('${recipe.servings} servings'),
                  ),
                  Chip(
                    avatar: const Icon(Icons.local_dining_outlined, size: 18),
                    label: Text(recipe.category),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _SectionTitle(
                title: 'Ingredients',
                trailing:
                    '${_checked.length}/${recipe.ingredients.length} ready',
              ),
              const SizedBox(height: 4),
              Card(
                margin: EdgeInsets.zero,
                child: Column(
                  children: <Widget>[
                    for (int i = 0; i < recipe.ingredients.length; i++)
                      CheckboxListTile(
                        dense: true,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: _checked.contains(i),
                        title: Text(recipe.ingredients[i]),
                        onChanged: (bool? value) {
                          setState(() {
                            if (value == true) {
                              _checked.add(i);
                            } else {
                              _checked.remove(i);
                            }
                          });
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const _SectionTitle(title: 'Method'),
              const SizedBox(height: 8),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: <Widget>[
                      for (int i = 0; i < recipe.steps.length; i++)
                        Padding(
                          padding: EdgeInsets.only(
                            bottom: i == recipe.steps.length - 1 ? 0 : 16,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: scheme.primaryContainer,
                                child: Text(
                                  '${i + 1}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: scheme.onPrimaryContainer,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  recipe.steps[i],
                                  style: text.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          title,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }
}
