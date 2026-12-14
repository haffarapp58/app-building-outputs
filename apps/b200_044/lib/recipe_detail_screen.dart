import 'package:flutter/material.dart';

import 'recipe.dart';
import 'recipe_store.dart';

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
  final Set<int> _checkedIngredients = <int>{};

  Recipe? _findRecipe() {
    for (final recipe in widget.store.recipes) {
      if (recipe.id == widget.recipeId) return recipe;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final recipe = _findRecipe();
        if (recipe == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Recipe')),
            body: const Center(child: Text('This recipe is no longer available.')),
          );
        }
        final theme = Theme.of(context);
        final isFavorite = widget.store.isFavorite(recipe.id);
        return Scaffold(
          appBar: AppBar(
            title: Text(recipe.title, overflow: TextOverflow.ellipsis),
            actions: <Widget>[
              IconButton(
                tooltip: isFavorite ? 'Remove favorite' : 'Add favorite',
                onPressed: () => widget.store.toggleFavorite(recipe.id),
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'delete') {
                    widget.store.removeRecipe(recipe.id);
                    Navigator.of(context).pop();
                  }
                },
                itemBuilder: (context) => const <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Text('Delete recipe'),
                  ),
                ],
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: <Widget>[
              Container(
                height: 160,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  recipe.emoji,
                  style: const TextStyle(fontSize: 80),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                recipe.title,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(recipe.description, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  Chip(
                    avatar: const Icon(Icons.restaurant, size: 18),
                    label: Text(recipe.category.label),
                  ),
                  Chip(
                    avatar: const Icon(Icons.schedule, size: 18),
                    label: Text('${recipe.prepMinutes} min'),
                  ),
                  Chip(
                    avatar: const Icon(Icons.format_list_numbered, size: 18),
                    label: Text('${recipe.steps.length} steps'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _SectionTitle(
                title: 'Ingredients',
                trailing: Text(
                  '${_checkedIngredients.length}/${recipe.ingredients.length}',
                  style: theme.textTheme.labelMedium,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: <Widget>[
                    for (var i = 0; i < recipe.ingredients.length; i++)
                      CheckboxListTile(
                        value: _checkedIngredients.contains(i),
                        onChanged: (checked) {
                          setState(() {
                            if (checked ?? false) {
                              _checkedIngredients.add(i);
                            } else {
                              _checkedIngredients.remove(i);
                            }
                          });
                        },
                        title: Text(
                          recipe.ingredients[i],
                          style: TextStyle(
                            decoration: _checkedIngredients.contains(i)
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        controlAffinity:
                            ListTileControlAffinity.leading,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const _SectionTitle(title: 'Method'),
              const SizedBox(height: 8),
              for (var i = 0; i < recipe.steps.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Text(
                          '${i + 1}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            recipe.steps[i],
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ),
                    ],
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
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: <Widget>[
        Text(
          title,
          style: theme.textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        if (trailing != null) trailing!,
      ],
    );
  }
}
