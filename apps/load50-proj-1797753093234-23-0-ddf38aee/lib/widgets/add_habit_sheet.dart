import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../theme.dart';

const List<String> _emojiChoices = <String>[
  '💧',
  '📚',
  '🚶',
  '🧘',
  '🏃',
  '🥗',
  '😴',
  '✍️',
  '🎯',
  '🎸',
  '🧹',
  '☀️',
];

const List<String> _colorNames = <String>[
  'Forest',
  'Blue',
  'Violet',
  'Amber',
  'Rose',
  'Teal',
  'Indigo',
  'Olive',
];

Future<void> showAddHabitSheet(BuildContext context, HabitStore store) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: AddHabitSheet(store: store),
      );
    },
  );
}

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key, required this.store});

  final HabitStore store;

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  final TextEditingController _controller = TextEditingController();
  int _emojiIndex = 0;
  int _colorIndex = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      return;
    }
    HapticFeedback.lightImpact();
    final messenger = ScaffoldMessenger.of(context);
    widget.store.addHabit(
      name: name,
      emoji: _emojiChoices[_emojiIndex],
      colorIndex: _colorIndex,
    );
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(content: Text('$name added to your checklist')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final canSubmit = _controller.text.trim().isNotEmpty;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'New habit',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pick a small action you can repeat every day.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _controller,
                  autofocus: true,
                  maxLength: 40,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: 'Habit name',
                    hintText: 'e.g. Read 10 pages',
                    filled: true,
                    fillColor: scheme.surfaceContainerHighest.withValues(
                      alpha: 0.5,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text('Icon', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (var i = 0; i < _emojiChoices.length; i++)
                      ChoiceChip(
                        showCheckmark: false,
                        selected: _emojiIndex == i,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _emojiIndex = i);
                        },
                        label: Text(
                          _emojiChoices[i],
                          style: const TextStyle(fontSize: 20),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Color', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: <Widget>[
                    for (var i = 0; i < kHabitPalette.length; i++)
                      _ColorDot(
                        index: i,
                        name: _colorNames[i],
                        selected: _colorIndex == i,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _colorIndex = i);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: canSubmit ? _submit : null,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add habit'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.index,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final int index;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = habitAccent(index, theme.brightness);
    final onAccent =
        ThemeData.estimateBrightnessForColor(accent) == Brightness.dark
            ? Colors.white
            : Colors.black87;

    return Semantics(
      button: true,
      selected: selected,
      label: '$name color',
      child: Tooltip(
        message: name,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? scheme.onSurface : Colors.transparent,
                    width: 3,
                  ),
                ),
                child: selected
                    ? Icon(Icons.check_rounded, size: 22, color: onAccent)
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
