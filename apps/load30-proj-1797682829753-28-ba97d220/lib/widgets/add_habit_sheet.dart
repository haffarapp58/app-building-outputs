import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

class HabitDraft {
  const HabitDraft({required this.name, required this.emoji});

  final String name;
  final String emoji;
}

Future<void> addHabitFlow(BuildContext context, HabitStore store) async {
  final ColorScheme scheme = Theme.of(context).colorScheme;
  final HabitDraft? draft = await showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: scheme.surfaceContainerLow,
    builder: (BuildContext sheetContext) => const AddHabitSheet(),
  );
  if (draft == null || !context.mounted) {
    return;
  }

  final Habit habit = store.addHabit(name: draft.name, emoji: draft.emoji);
  HapticFeedback.mediumImpact();
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text('Added "${habit.name}" to your checklist.'),
      ),
    );
}

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key});

  static const List<String> emojis = <String>[
    '🎯',
    '💧',
    '📚',
    '🏃',
    '🧘',
    '🥗',
    '😴',
    '✍️',
    '💪',
    '🌿',
    '☀️',
    '🎸',
  ];

  static const List<String> emojiLabels = <String>[
    'Target',
    'Water',
    'Reading',
    'Running',
    'Meditation',
    'Salad',
    'Sleep',
    'Writing',
    'Strength',
    'Plant',
    'Sunshine',
    'Music',
  ];

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  final TextEditingController _controller = TextEditingController();
  String _selectedEmoji = AddHabitSheet.emojis.first;

  bool get _canSubmit => _controller.text.trim().isNotEmpty;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _controller.text.trim();
    if (name.isEmpty) {
      return;
    }
    HapticFeedback.selectionClick();
    Navigator.of(context).pop<HabitDraft>(
      HabitDraft(name: name, emoji: _selectedEmoji),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'New habit',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Give it a short name and pick a symbol that fits.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 40,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Habit name',
                hintText: 'Stretch for 5 minutes',
                filled: true,
                fillColor: scheme.surfaceContainerHighest,
                prefixIcon: const Icon(Icons.edit_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: scheme.primary, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pick a symbol',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (int index = 0;
                    index < AddHabitSheet.emojis.length;
                    index++)
                  Semantics(
                    label: AddHabitSheet.emojiLabels[index],
                    selected:
                        _selectedEmoji == AddHabitSheet.emojis[index],
                    child: ChoiceChip(
                      label: Text(
                        AddHabitSheet.emojis[index],
                        style: const TextStyle(fontSize: 22),
                      ),
                      selected: _selectedEmoji == AddHabitSheet.emojis[index],
                      selectedColor: scheme.primaryContainer,
                      backgroundColor: scheme.surfaceContainerHighest,
                      side: BorderSide.none,
                      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _selectedEmoji = AddHabitSheet.emojis[index];
                        });
                      },
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _canSubmit ? _submit : null,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Add habit'),
            ),
          ],
        ),
      ),
    );
  }
}
