import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../habit_store.dart';
import '../theme.dart';

Future<void> showHabitEditor(
  BuildContext context, {
  required HabitStore store,
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        minChildSize: 0.55,
        maxChildSize: 0.96,
        snap: true,
        snapSizes: const <double>[0.88, 0.96],
        builder: (
          BuildContext context,
          ScrollController scrollController,
        ) {
          return HabitEditorSheet(
            store: store,
            habit: habit,
            scrollController: scrollController,
          );
        },
      );
    },
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.store,
    required this.scrollController,
    this.habit,
  });

  final HabitStore store;
  final Habit? habit;
  final ScrollController scrollController;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late IconData _selectedIcon;
  late Color _selectedColor;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final Habit? habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _selectedIcon = habit?.icon ?? habitIconOptions.first.icon;
    _selectedColor = habit?.color ?? habitColorChoices.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final bool valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;
    FocusScope.of(context).unfocus();
    final String name = _nameController.text.trim();
    final Habit? habit = widget.habit;
    if (habit == null) {
      widget.store.addHabit(
        name: name,
        icon: _selectedIcon,
        color: _selectedColor,
      );
    } else {
      widget.store.updateHabit(
        habit,
        name: name,
        icon: _selectedIcon,
        color: _selectedColor,
      );
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: SingleChildScrollView(
        controller: widget.scrollController,
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                _isEditing ? 'Edit habit' : 'New habit',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                _isEditing
                    ? 'Adjust the name, icon or accent for this daily habit.'
                    : 'Choose one small action you can repeat every day.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                key: const ValueKey<String>('habit-name-field'),
                controller: _nameController,
                autofocus: !_isEditing,
                maxLength: 40,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _save(),
                decoration: const InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Read 10 pages',
                  prefixIcon: Icon(Icons.edit_rounded),
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Give this habit a name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text('Choose an icon', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: <Widget>[
                  for (final HabitIconOption option in habitIconOptions)
                    _IconChoice(
                      option: option,
                      selected: _selectedIcon == option.icon,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedIcon = option.icon);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text('Pick an accent', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: <Widget>[
                  for (var index = 0; index < habitColorChoices.length; index += 1)
                    _ColorChoice(
                      color: habitColorChoices[index],
                      label: _colorLabels[index],
                      selected: _selectedColor == habitColorChoices[index],
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(
                          () => _selectedColor = habitColorChoices[index],
                        );
                      },
                    ),
                ],
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                key: const ValueKey<String>('save-habit-button'),
                onPressed: _save,
                icon: Icon(
                  _isEditing ? Icons.check_rounded : Icons.add_rounded,
                ),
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

const List<String> _colorLabels = <String>[
  'Blue',
  'Green',
  'Amber',
  'Violet',
  'Rose',
  'Teal',
];

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final HabitIconOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: option.label,
      child: Tooltip(
        message: option.label,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: selected
                  ? scheme.secondaryContainer
                  : scheme.surfaceContainerHigh,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant,
                width: selected ? 2 : 1,
              ),
            ),
            child: Icon(
              option.icon,
              color: selected
                  ? scheme.onSecondaryContainer
                  : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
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
    final Color accent = habitAccent(context, color);
    final Brightness accentBrightness =
        ThemeData.estimateBrightnessForColor(accent);
    final Color checkColor =
        accentBrightness == Brightness.dark ? Colors.white : Colors.black;
    return Semantics(
      button: true,
      selected: selected,
      label: '$label accent',
      child: Tooltip(
        message: label,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 52,
            height: 52,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? scheme.primary : Colors.transparent,
                width: 3,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
              child: selected
                  ? Icon(Icons.check_rounded, size: 22, color: checkColor)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
