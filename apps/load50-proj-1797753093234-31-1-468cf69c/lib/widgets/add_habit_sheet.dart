import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.icon,
    required this.color,
  });

  final String name;
  final IconData icon;
  final Color color;
}

const List<IconData> habitIconChoices = <IconData>[
  Icons.check_circle_outline,
  Icons.water_drop,
  Icons.menu_book,
  Icons.directions_walk,
  Icons.self_improvement,
  Icons.fitness_center,
  Icons.bedtime,
  Icons.restaurant,
  Icons.edit_note,
];

const List<Color> habitColorChoices = <Color>[
  Color(0xFF3D5AFE),
  Color(0xFF00897B),
  Color(0xFFE65100),
  Color(0xFF8E24AA),
  Color(0xFFC2185B),
  Color(0xFF2E7D32),
];

Future<HabitDraft?> showAddHabitSheet(BuildContext context) {
  return showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    builder: (BuildContext context) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.74,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        snap: true,
        snapSizes: const <double>[0.74, 0.95],
        builder: (BuildContext context, ScrollController scrollController) {
          return _AddHabitForm(scrollController: scrollController);
        },
      );
    },
  );
}

class _AddHabitForm extends StatefulWidget {
  const _AddHabitForm({required this.scrollController});

  final ScrollController scrollController;

  @override
  State<_AddHabitForm> createState() => _AddHabitFormState();
}

class _AddHabitFormState extends State<_AddHabitForm> {
  final TextEditingController _nameController = TextEditingController();
  IconData _icon = habitIconChoices.first;
  Color _color = habitColorChoices.first;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      return;
    }
    HapticFeedback.selectionClick();
    Navigator.of(context).pop(
      HabitDraft(name: name, icon: _icon, color: _color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool canSubmit = _nameController.text.trim().isNotEmpty;

    return ListView(
      controller: widget.scrollController,
      padding: EdgeInsets.fromLTRB(
        24,
        4,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      children: <Widget>[
        Text(
          'New habit',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Keep it short and specific so it is easy to check off each day.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _nameController,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) {
            if (canSubmit) {
              _submit();
            }
          },
          decoration: const InputDecoration(
            labelText: 'Habit name',
            hintText: 'e.g. Read for 20 minutes',
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Icon',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            for (final IconData choice in habitIconChoices)
              _IconChoice(
                icon: choice,
                selected: choice == _icon,
                color: _color,
                onTap: () => setState(() => _icon = choice),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Color',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            for (final Color choice in habitColorChoices)
              _ColorChoice(
                color: choice,
                selected: choice == _color,
                onTap: () => setState(() => _color = choice),
              ),
          ],
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: canSubmit ? _submit : null,
            icon: const Icon(Icons.check_rounded),
            label: const Text('Add habit'),
          ),
        ),
      ],
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      label: 'Choose icon',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: selected
                ? color.withValues(alpha: 0.18)
                : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? color : Colors.transparent,
              width: 2,
            ),
          ),
          child: Icon(
            icon,
            color: selected ? color : scheme.onSurfaceVariant,
          ),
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
    return Semantics(
      selected: selected,
      button: true,
      label: 'Choose color',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? Theme.of(context).colorScheme.onSurface
                  : Colors.transparent,
              width: 3,
            ),
          ),
          child: selected
              ? const Icon(Icons.check_rounded, color: Colors.white)
              : null,
        ),
      ),
    );
  }
}
