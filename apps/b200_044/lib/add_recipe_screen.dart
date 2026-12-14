import 'package:flutter/material.dart';

import 'recipe.dart';

class AddRecipeScreen extends StatefulWidget {
  const AddRecipeScreen({super.key, this.existingIds = const <String>{}});

  final Set<String> existingIds;

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _minutesController = TextEditingController(text: '20');
  final _emojiController = TextEditingController(text: '🍲');
  final _ingredientsController = TextEditingController();
  final _stepsController = TextEditingController();

  RecipeCategory _category = RecipeCategory.dinner;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _minutesController.dispose();
    _emojiController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  List<String> _splitLines(String value, {bool allowCommas = false}) {
    final parts = value.split(allowCommas ? RegExp(r'[\n,]') : RegExp(r'\n'));
    return parts
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
  }

  String _uniqueId(String title) {
    final base = title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final slug = base.isEmpty ? 'recipe' : base;
    var candidate = slug;
    var counter = 2;
    while (widget.existingIds.contains(candidate)) {
      candidate = '$slug-$counter';
      counter++;
    }
    return candidate;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final ingredients = _splitLines(
      _ingredientsController.text,
      allowCommas: true,
    );
    final steps = _splitLines(_stepsController.text);
    if (ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one ingredient.')),
      );
      return;
    }
    if (steps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one method step.')),
      );
      return;
    }
    final title = _titleController.text.trim();
    final minutes = int.tryParse(_minutesController.text.trim()) ?? 20;
    final emoji = _emojiController.text.trim().isEmpty
        ? '🍲'
        : _emojiController.text.trim();

    Navigator.of(context).pop<Recipe>(
      Recipe(
        id: _uniqueId(title),
        title: title,
        description: _descriptionController.text.trim().isEmpty
            ? 'A homemade recipe saved in your recipe box.'
            : _descriptionController.text.trim(),
        category: _category,
        prepMinutes: minutes,
        emoji: emoji,
        ingredients: ingredients,
        steps: steps,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Recipe'),
        actions: <Widget>[
          TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g. Lemon Garlic Chicken',
                border: OutlineInputBorder(),
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Please enter a title'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: DropdownButtonFormField<RecipeCategory>(
                    initialValue: _category,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: RecipeCategory.values
                        .map(
                          (category) => DropdownMenuItem<RecipeCategory>(
                            value: category,
                            child: Text(category.label),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _category = value);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 100,
                  child: TextFormField(
                    controller: _minutesController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Minutes',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final minutes = int.tryParse(value?.trim() ?? '');
                      if (minutes == null || minutes <= 0) {
                        return 'Invalid';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 72,
                  child: TextFormField(
                    controller: _emojiController,
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(
                      labelText: 'Icon',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ingredientsController,
              minLines: 4,
              maxLines: 8,
              decoration: const InputDecoration(
                labelText: 'Ingredients',
                hintText: 'One per line or separated by commas',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _stepsController,
              minLines: 4,
              maxLines: 10,
              decoration: const InputDecoration(
                labelText: 'Method',
                hintText: 'One step per line',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: const Text('Save recipe'),
            ),
          ],
        ),
      ),
    );
  }
}
