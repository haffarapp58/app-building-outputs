import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

const List<String> _emojiChoices = <String>[
  '💧',
  '📖',
  '🏃',
  '🧘',
  '🥗',
  '😴',
  '✍️',
  '💪',
  '🌱',
  '☀️',
  '🎯',
  '🧹',
];

const List<int> _colorChoices = <int>[
  0xFF4F5BD5,
  0xFF00796B,
  0xFFB4541F,
  0xFF7A5AF8,
  0xFFC2185B,
  0xFF2E7D32,
];

Future<void> showAddHabitSheet(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext context) =>
        AddHabitSheet(store: store, habit: habit),
  );
}

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({
    super.key,
    required this.store,
    this.habit,
  });

  final HabitStore store;
  final Habit? habit;

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  late final TextEditingController _controller;
  late String _emoji;
  late int _colorValue;

  bool get _isEditing => widget.habit != null;

  bool get _canSave => _controller.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.habit?.name ?? '');
    _emoji = widget.habit?.emoji ?? _emojiChoices.first;
    _colorValue = widget.habit?.colorValue ?? _colorChoices.first;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final String name = _controller.text.trim();
    if (name.isEmpty) {
      return;
    }
    HapticFeedback.lightImpact();
    final Habit? existing = widget.habit;
    if (existing == null) {
      widget.store.addHabit(
        name: name,
        emoji: _emoji,
        colorValue: _colorValue,
      );
    } else {
      widget.store.updateHabit(
        existing,
        name: name,
        emoji: _emoji,
        colorValue: _colorValue,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 8, 24, 24 + keyboardInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              _isEditing ? 'Edit habit' : 'New habit',
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Small steps, every day.',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _controller,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 40,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) {
                if (_canSave) {
                  _save();
                }
              },
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Drink a glass of water',
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Pick an icon',
              style: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final String emoji in _emojiChoices)
                  _EmojiChoice(
                    emoji: emoji,
                    selected: emoji == _emoji,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _emoji = emoji);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Pick a color',
              style: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final int value in _colorChoices)
                  _ColorChoice(
                    color: Color(value),
                    selected: value == _colorValue,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _colorValue = value);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _canSave ? _save : null,
              child: Text(_isEditing ? 'Save changes' : 'Add habit'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmojiChoice extends StatelessWidget {
  const _EmojiChoice({
    required this.emoji,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: 'Habit icon',
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? scheme.secondaryContainer
                : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? scheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: Text(emoji, style: const TextStyle(fontSize: 22)),
        ),
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color checkColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
            ? Colors.white
            : Colors.black;

    return Semantics(
      button: true,
      selected: selected,
      label: 'Habit color',
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? scheme.onSurface : Colors.transparent,
                  width: 2,
                ),
              ),
              alignment: Alignment.center,
              child: selected
                  ? Icon(Icons.check_rounded, size: 20, color: checkColor)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
