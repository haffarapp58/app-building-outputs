import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

const List<String> habitEmojiOptions = [
  '💧',
  '🏃',
  '📚',
  '🧘',
  '🥗',
  '😴',
  '✍️',
  '🎯',
  '🧹',
  '🎸',
];

Future<void> showHabitSheet(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  final scheme = Theme.of(context).colorScheme;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: scheme.surfaceContainerLow,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        minChildSize: 0.55,
        maxChildSize: 0.94,
        snap: true,
        snapSizes: const [0.72, 0.94],
        builder: (context, scrollController) {
          return HabitFormSheet(
            store: store,
            habit: habit,
            scrollController: scrollController,
          );
        },
      );
    },
  );
}

class HabitFormSheet extends StatefulWidget {
  const HabitFormSheet({
    super.key,
    required this.store,
    required this.habit,
    required this.scrollController,
  });

  final HabitStore store;
  final Habit? habit;
  final ScrollController scrollController;

  @override
  State<HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<HabitFormSheet> {
  late final TextEditingController _nameController;
  late String _selectedEmoji;
  String? _error;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _selectedEmoji = widget.habit?.emoji ?? habitEmojiOptions.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Give your habit a short name');
      HapticFeedback.heavyImpact();
      return;
    }
    if (_isEditing) {
      widget.store
          .updateHabit(widget.habit!, name: name, emoji: _selectedEmoji);
    } else {
      widget.store.addHabit(name: name, emoji: _selectedEmoji);
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final previewName = _nameController.text.trim().isEmpty
        ? 'Your new habit'
        : _nameController.text.trim();

    return SingleChildScrollView(
      controller: widget.scrollController,
      padding: EdgeInsets.fromLTRB(24, 4, 24, 24 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _isEditing ? 'Edit habit' : 'New habit',
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            _isEditing
                ? 'Update the name or symbol. Your history stays intact.'
                : 'Small and specific works best. You can check it off every day.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _nameController,
            autofocus: !_isEditing,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            maxLength: 40,
            onChanged: (_) {
              setState(() => _error = null);
            },
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Stretch for five minutes',
              errorText: _error,
              counterText: '',
              prefixIcon: const Icon(Icons.edit_outlined),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Choose a symbol',
            style: theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final emoji in habitEmojiOptions)
                ChoiceChip(
                  label: Text(
                    emoji,
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(fontSize: 22, height: 1.2),
                  ),
                  selected: _selectedEmoji == emoji,
                  showCheckmark: false,
                  selectedColor: scheme.secondaryContainer,
                  onSelected: (_) {
                    setState(() => _selectedEmoji = emoji);
                    HapticFeedback.selectionClick();
                  },
                ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    _selectedEmoji,
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(fontSize: 24, height: 1),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Preview',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        previewName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _save,
            icon: Icon(_isEditing ? Icons.save_outlined : Icons.check),
            label: Text(_isEditing ? 'Save changes' : 'Add habit'),
          ),
        ],
      ),
    );
  }
}
