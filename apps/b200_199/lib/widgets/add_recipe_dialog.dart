import 'package:flutter/material.dart';

import '../data/recipe_store.dart';
import '../models/recipe.dart';

Future<Recipe?> showAddRecipeDialog(BuildContext context, RecipeStore store) {
  return showDialog<Recipe>(
    context: context,
    builder: (BuildContext dialogContext) => _AddRecipeDialog(store: store),
  );
}

class _AddRecipeDialog extends StatefulWidget {
  const _AddRecipeDialog({required this.store});

  final RecipeStore store;

  @override
  State<_AddRecipeDialog> createState() => _AddRecipeDialogState();
}

class _AddRecipeDialogState extends State<_AddRecipeDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _categoryController =
      TextEditingController(text: 'Dinner');
  final TextEditingController _emojiController =
      TextEditingController(text: '🍲');
  final TextEditingController _minutesController =
      TextEditingController(text: '30');
  final TextEditingController _servingsController =
      TextEditingController(text: '2');
  final TextEditingController _ingredientsController = TextEditingController();
  final TextEditingController _stepsController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    _emojiController.dispose();
    _minutesController.dispose();
    _servingsController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  String? _requireText(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }
    return null;
  }

  String? _requireLines(String? value) {
    final bool hasLine = value != null &&
        value.split('\n').any((String line) => line.trim().isNotEmpty);
    return hasLine ? null : 'Add at least one line';
  }

  int _parseInt(String value, int fallback) {
    return int.tryParse(value.trim()) ?? fallback;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final List<String> ingredients = _ingredientsController.text
        .split('\n')
        .map((String line) => line.trim())
        .where((String line) => line.isNotEmpty)
        .toList();
    final List<String> steps = _stepsController.text
        .split('\n')
        .map((String line) => line.trim())
        .where((String line) => line.isNotEmpty)
        .toList();

    final Recipe recipe = Recipe(
      id: widget.store.nextId(),
      title: _titleController.text.trim(),
      category: _categoryController.text.trim().isEmpty
          ? 'Other'
          : _categoryController.text.trim(),
      emoji: _emojiController.text.trim().isEmpty
          ? '🍲'
          : _emojiController.text.trim(),
      minutes: _parseInt(_minutesController.text, 30),
      servings: _parseInt(_servingsController.text, 2),
      ingredients: ingredients,
      steps: steps,
    );
    Navigator.of(context).pop(recipe);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New recipe'),
      content: SizedBox(
        width: 380,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextFormField(
                  controller: _titleController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'Weeknight ramen',
                  ),
                  validator: _requireText,
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _categoryController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          hintText: 'Dinner',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _emojiController,
                        textAlign: TextAlign.center,
                        decoration: const InputDecoration(labelText: 'Emoji'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextFormField(
                        controller: _minutesController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Minutes',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _servingsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Servings',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _ingredientsController,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Ingredients',
                    hintText: 'One ingredient per line',
                    alignLabelWithHint: true,
                  ),
                  validator: _requireLines,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _stepsController,
                  minLines: 2,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Steps',
                    hintText: 'One step per line',
                    alignLabelWithHint: true,
                  ),
                  validator: _requireLines,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
