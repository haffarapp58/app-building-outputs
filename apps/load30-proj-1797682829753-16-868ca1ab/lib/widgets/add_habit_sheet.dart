import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../habit_store.dart';

Future<void> showAddHabitSheet(
  BuildContext context,
  HabitStore store,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) => _AddHabitSheet(store: store),
  );
}

class _AddHabitSheet extends StatefulWidget {
  const _AddHabitSheet({required this.store});

  final HabitStore store;

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  static const List<String> _emojis = <String>[
    '\u{2728}',
    '\u{1F4A7}',
    '\u{1F4D6}',
    '\u{1F3C3}',
    '\u{1F9D8}',
    '\u{1F957}',
    '\u{1F319}',
    '\u{270D}',
    '\u{1F3AF}',
    '\u{1F3B8}',
  ];

  final TextEditingController _controller = TextEditingController();
  String _emoji = _emojis.first;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSubmit => _controller.text.trim().isNotEmpty;

  void _submit() {
    final String name = _controller.text.trim();
    if (name.isEmpty) return;
    HapticFeedback.mediumImpact();
    widget.store.addHabit(name: name, emoji: _emoji);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 8,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'New habit',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Give it a short name and pick an icon.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
            decoration: const InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Drink water',
            ),
          ),
          const SizedBox(height: 20),
          Text('Icon', style: theme.textTheme.titleSmall),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _emojis.map((String emoji) {
              final bool selected = emoji == _emoji;
              return ChoiceChip(
                label: Text(emoji, style: const TextStyle(fontSize: 20)),
                selected: selected,
                onSelected: (_) => setState(() => _emoji = emoji),
                showCheckmark: false,
                selectedColor: scheme.secondaryContainer,
                tooltip: 'Choose icon',
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _canSubmit ? _submit : null,
            icon: const Icon(Icons.check),
            label: const Text('Add habit'),
          ),
        ],
      ),
    );
  }
}
