import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import 'common.dart';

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
    clipBehavior: Clip.antiAlias,
    builder: (sheetContext) {
      final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: DraggableScrollableSheet(
          initialChildSize: 0.88,
          minChildSize: 0.55,
          maxChildSize: 0.96,
          expand: false,
          snap: true,
          snapSizes: const [0.88, 0.96],
          builder: (context, scrollController) {
            return _HabitSheetBody(
              store: store,
              habit: habit,
              scrollController: scrollController,
            );
          },
        ),
      );
    },
  );
}

class _HabitSheetBody extends StatefulWidget {
  const _HabitSheetBody({
    required this.store,
    required this.habit,
    required this.scrollController,
  });

  final HabitStore store;
  final Habit? habit;
  final ScrollController scrollController;

  @override
  State<_HabitSheetBody> createState() => _HabitSheetBodyState();
}

class _HabitSheetBodyState extends State<_HabitSheetBody> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late HabitIcon _selectedIcon;
  late int _selectedMinutes;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _titleController = TextEditingController(text: habit?.title ?? '');
    _selectedIcon = habit?.icon ?? HabitIcon.breathe;
    _selectedMinutes = habit?.minutes ?? 1;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _save() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    final title = _titleController.text.trim();
    if (_isEditing) {
      widget.store.updateHabit(
        widget.habit!.id,
        title: title,
        icon: _selectedIcon,
        minutes: _selectedMinutes,
      );
    } else {
      widget.store.addHabit(
        title: title,
        icon: _selectedIcon,
        minutes: _selectedMinutes,
      );
    }
    HapticFeedback.lightImpact();
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final habit = widget.habit;
    if (habit == null) return;
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: const Text('Delete this habit?'),
          content: Text(
            'Delete "${habit.title}"? Its check-in history will be removed too.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && mounted) {
      widget.store.deleteHabit(habit.id);
      HapticFeedback.mediumImpact();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Form(
      key: _formKey,
      child: ListView(
        controller: widget.scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        children: [
          Text(
            _isEditing ? 'Edit habit' : 'New habit',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            _isEditing
                ? 'Adjust the name, icon, or time to fit your day.'
                : 'Choose one small action you can repeat each day.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _titleController,
            autofocus: !_isEditing,
            maxLength: 36,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Habit name',
              hintText: 'Take a slow breath',
            ),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return 'Give your habit a short name.';
              if (text.length > 36) return 'Keep it to 36 characters or fewer.';
              return null;
            },
            onFieldSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 16),
          Text('Pick an icon', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in HabitIcon.values)
                _Choice(
                  label: option.label,
                  icon: option.icon,
                  selected: _selectedIcon == option,
                  onSelected: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedIcon = option);
                  },
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Time needed', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final minutes in kHabitMinuteOptions)
                _Choice(
                  label: '$minutes min',
                  selected: _selectedMinutes == minutes,
                  onSelected: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedMinutes = minutes);
                  },
                ),
            ],
          ),
          const SizedBox(height: 32),
          PrimaryButton(
            label: _isEditing ? 'Save changes' : 'Add habit',
            icon: _isEditing ? Icons.check_rounded : Icons.add_rounded,
            onPressed: _save,
          ),
          if (_isEditing) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Delete habit'),
                style: TextButton.styleFrom(foregroundColor: scheme.error),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(label),
      avatar: icon == null
          ? null
          : Icon(
              icon,
              size: 18,
              color: selected
                  ? scheme.onSecondaryContainer
                  : scheme.onSurfaceVariant,
            ),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onSelected(),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
