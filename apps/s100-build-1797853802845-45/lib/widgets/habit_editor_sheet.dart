import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';

class HabitDraft {
  const HabitDraft({required this.name, required this.emoji});

  final String name;
  final String emoji;
}

const List<String> habitEmojiChoices = <String>[
  '💧',
  '🚶',
  '📖',
  '🧘',
  '🏃',
  '🥗',
  '😴',
  '✍️',
];

Future<HabitDraft?> showHabitEditor(
  BuildContext context, {
  Habit? initial,
}) {
  return showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext context) => HabitEditorSheet(initial: initial),
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, this.initial});

  final Habit? initial;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late String _selectedEmoji;

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initial?.name ?? '');
    _selectedEmoji = widget.initial?.emoji ?? habitEmojiChoices.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    HapticFeedback.selectionClick();
    Navigator.of(context).pop(
      HabitDraft(name: _nameController.text.trim(), emoji: _selectedEmoji),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final List<String> choices = <String>[
      ...habitEmojiChoices,
      if (!habitEmojiChoices.contains(_selectedEmoji)) _selectedEmoji,
    ];

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                _isEditing ? 'Edit habit' : 'New habit',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _isEditing
                    ? 'Adjust the name or icon. Your check-ins stay the same.'
                    : 'Choose one small action you can repeat each day.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                maxLength: 48,
                onFieldSubmitted: (_) => _save(),
                decoration: InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'For example, drink a glass of water',
                  counterText: '',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Give your habit a short name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Pick an icon',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: choices.map((String emoji) {
                  final bool selected = emoji == _selectedEmoji;
                  return Semantics(
                    label: 'Choose icon $emoji',
                    selected: selected,
                    button: true,
                    child: ChoiceChip(
                      label: Text(
                        emoji,
                        style: const TextStyle(fontSize: 22, height: 1.2),
                      ),
                      selected: selected,
                      showCheckmark: false,
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedEmoji = emoji);
                      },
                      selectedColor: scheme.secondaryContainer,
                      backgroundColor: scheme.surfaceContainerHighest,
                      side: BorderSide(
                        color: selected ? scheme.primary : scheme.outlineVariant,
                        width: selected ? 2 : 1,
                      ),
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _save,
                icon: Icon(_isEditing ? Icons.check : Icons.add),
                label: Text(_isEditing ? 'Save changes' : 'Add habit'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
