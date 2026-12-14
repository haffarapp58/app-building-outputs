import 'package:flutter/material.dart';

class NewHabitDraft {
  const NewHabitDraft({required this.name, required this.emoji});

  final String name;
  final String emoji;
}

class AddHabitDialog extends StatefulWidget {
  const AddHabitDialog({super.key});

  @override
  State<AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends State<AddHabitDialog> {
  static const _emojis = [
    '💧',
    '📚',
    '🏃',
    '🧘',
    '🥗',
    '🛏️',
    '✍️',
    '🧹',
    '🎸',
    '🌱',
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _emoji = _emojis.first;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    Navigator.of(context)
        .pop(NewHabitDraft(name: _nameController.text.trim(), emoji: _emoji));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('New habit'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                maxLength: 40,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Stretch for 5 minutes',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Give your habit a name.';
                  }
                  if (value.trim().length < 2) {
                    return 'Use at least 2 characters.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Text('Pick an icon', style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final emoji in _emojis)
                    ChoiceChip(
                      label: Text(emoji, style: const TextStyle(fontSize: 20)),
                      selected: _emoji == emoji,
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => setState(() => _emoji = emoji),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}
