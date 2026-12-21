import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_tracker.dart';

class HabitDraft {
  const HabitDraft({
    required this.title,
    required this.icon,
    required this.color,
  });

  final String title;
  final IconData icon;
  final Color color;
}

class HabitEditorResult {
  const HabitEditorResult.save(this.draft) : deleted = false;

  const HabitEditorResult.delete()
      : draft = null,
        deleted = true;

  final HabitDraft? draft;
  final bool deleted;
}

Future<void> openHabitEditor(
  BuildContext context,
  HabitTracker tracker, {
  Habit? habit,
}) async {
  final HabitEditorResult? result =
      await showModalBottomSheet<HabitEditorResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: HabitEditorSheet(habit: habit),
      );
    },
  );

  if (result == null) {
    return;
  }

  if (result.deleted) {
    if (habit != null) {
      tracker.deleteHabit(habit);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${habit.title} removed')),
        );
      }
    }
    return;
  }

  final HabitDraft? draft = result.draft;
  if (draft == null) {
    return;
  }

  if (habit == null) {
    tracker.addHabit(title: draft.title, icon: draft.icon, color: draft.color);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Habit added')),
      );
    }
  } else {
    tracker.updateHabit(
      habit,
      title: draft.title,
      icon: draft.icon,
      color: draft.color,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Habit updated')),
      );
    }
  }
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _controller;
  late IconData _icon;
  late Color _color;

  bool get _isEditing => widget.habit != null;

  bool get _canSave => _controller.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.habit?.title ?? '');
    _icon = widget.habit?.icon ?? kHabitIconChoices.first.icon;
    _color = widget.habit?.color ?? kHabitColors.first;
    _controller.addListener(_handleTextChanged);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_handleTextChanged)
      ..dispose();
    super.dispose();
  }

  void _handleTextChanged() {
    setState(() {});
  }

  void _save() {
    final String title = _controller.text.trim();
    if (title.isEmpty) {
      return;
    }
    Navigator.pop(
      context,
      HabitEditorResult.save(
        HabitDraft(title: title, icon: _icon, color: _color),
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final Habit? habit = widget.habit;
    if (habit == null) {
      return;
    }
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        final ColorScheme scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            'This removes "${habit.title}" and its history from this challenge.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Keep'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) {
      return;
    }
    Navigator.pop(context, const HabitEditorResult.delete());
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            _isEditing ? 'Edit habit' : 'New habit',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _isEditing
                ? 'Update the details for this daily habit.'
                : 'Keep it small and repeatable.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _controller,
            autofocus: !_isEditing,
            textCapitalization: TextCapitalization.sentences,
            maxLength: 40,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              if (_canSave) {
                _save();
              }
            },
            decoration: const InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Walk for 20 minutes',
              counterText: '',
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Icon',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final HabitIconChoice choice in kHabitIconChoices)
                FilterChip(
                  avatar: Icon(choice.icon, size: 18),
                  label: Text(choice.label),
                  selected: _icon == choice.icon,
                  onSelected: (_) {
                    setState(() {
                      _icon = choice.icon;
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Color',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (int index = 0; index < kHabitColors.length; index++)
                _ColorDot(
                  color: kHabitColors[index],
                  label: 'Color ${index + 1}',
                  selected: _color == kHabitColors[index],
                  onTap: () {
                    setState(() {
                      _color = kHabitColors[index];
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: <Widget>[
              if (_isEditing)
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: scheme.error,
                  ),
                  onPressed: _confirmDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Delete'),
                ),
              const Spacer(),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _canSave ? _save : null,
            child: Text(_isEditing ? 'Save changes' : 'Add habit'),
          ),
        ],
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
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
      label: label,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: Container(
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? scheme.onSurface : Colors.transparent,
              width: 2,
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: selected
                ? Icon(Icons.check_rounded, size: 20, color: checkColor)
                : null,
          ),
        ),
      ),
    );
  }
}
