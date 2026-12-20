import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';

class HabitEditorResult {
  const HabitEditorResult.saved(this.draft) : deleted = false;

  const HabitEditorResult.deleted()
      : draft = null,
        deleted = true;

  final HabitDraft? draft;
  final bool deleted;
}

Future<void> showHabitEditor(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) async {
  final result = await showModalBottomSheet<HabitEditorResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.9,
          minChildSize: 0.55,
          maxChildSize: 0.96,
          builder: (context, scrollController) {
            return _HabitEditorSheet(
              habit: habit,
              scrollController: scrollController,
            );
          },
        ),
      );
    },
  );

  if (result == null || !context.mounted) {
    return;
  }

  final messenger = ScaffoldMessenger.of(context);

  if (result.deleted && habit != null) {
    final index = store.indexOfHabit(habit.id);
    if (index < 0) {
      return;
    }
    store.deleteHabit(habit.id);
    HapticFeedback.mediumImpact();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              store.restoreHabit(habit, index);
              HapticFeedback.selectionClick();
            },
          ),
        ),
      );
    return;
  }

  final draft = result.draft;
  if (draft == null) {
    return;
  }

  if (habit == null) {
    store.addHabit(draft);
  } else {
    store.updateHabit(habit.id, draft);
  }
  HapticFeedback.mediumImpact();
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          habit == null ? '${draft.name} added to today' : '${draft.name} updated',
        ),
      ),
    );
}

class _HabitEditorSheet extends StatefulWidget {
  const _HabitEditorSheet({
    required this.habit,
    required this.scrollController,
  });

  final Habit? habit;
  final ScrollController scrollController;

  @override
  State<_HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<_HabitEditorSheet> {
  late final TextEditingController _nameController;
  late HabitIconOption _icon;
  late HabitPeriod _period;
  late Color _color;
  String? _nameError;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _icon = habit?.icon ?? kHabitIcons.first;
    _period = habit?.period ?? HabitPeriod.morning;
    _color = habit?.color ?? kHabitAccents.first.color;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() {
        _nameError = 'Give this habit a short name.';
      });
      return;
    }
    Navigator.of(context).pop(
      HabitEditorResult.saved(
        HabitDraft(name: name, icon: _icon, color: _color, period: _period),
      ),
    );
  }

  void _delete() {
    Navigator.of(context).pop(const HabitEditorResult.deleted());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        controller: widget.scrollController,
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _isEditing ? 'Edit habit' : 'New habit',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              _isEditing
                  ? 'Adjust the details that keep you consistent.'
                  : 'Keep it small enough to finish on your busiest day.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              maxLength: 32,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onChanged: (_) {
                if (_nameError != null) {
                  setState(() {
                    _nameError = null;
                  });
                }
              },
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Stretch for five minutes',
                errorText: _nameError,
                prefixIcon: const Icon(Icons.edit_rounded),
                counterText: '',
              ),
            ),
            const SizedBox(height: 20),
            const _FieldLabel(label: 'Choose an icon'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final option in kHabitIcons)
                  _IconChoice(
                    option: option,
                    selected: option.id == _icon.id,
                    onSelected: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _icon = option;
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            const _FieldLabel(label: 'Time of day'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final period in HabitPeriod.values)
                  ChoiceChip(
                    label: Text(period.label),
                    selected: _period == period,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _period = period;
                      });
                    },
                    selectedColor: scheme.secondaryContainer,
                    checkmarkColor: scheme.onSecondaryContainer,
                    labelStyle: theme.textTheme.labelLarge?.copyWith(
                      color: _period == period
                          ? scheme.onSecondaryContainer
                          : scheme.onSurfaceVariant,
                      fontWeight: _period == period
                          ? FontWeight.w700
                          : FontWeight.w600,
                    ),
                    side: BorderSide(
                      color: _period == period
                          ? Colors.transparent
                          : scheme.outlineVariant,
                    ),
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                  ),
              ],
            ),
            const SizedBox(height: 20),
            const _FieldLabel(label: 'Accent color'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final accent in kHabitAccents)
                  _ColorChoice(
                    accent: accent,
                    selected: accent.color == _color,
                    onSelected: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _color = accent.color;
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _save,
              icon: Icon(_isEditing ? Icons.check_rounded : Icons.add_rounded),
              label: Text(_isEditing ? 'Save changes' : 'Add habit'),
            ),
            if (_isEditing) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _delete,
                style: TextButton.styleFrom(foregroundColor: scheme.error),
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Delete habit'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      label,
      style: theme.textTheme.titleSmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.option,
    required this.selected,
    required this.onSelected,
  });

  final HabitIconOption option;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      label: '${option.label} icon',
      selected: selected,
      button: true,
      onTap: onSelected,
      excludeSemantics: true,
      child: Tooltip(
        message: option.label,
        excludeFromSemantics: true,
        child: Material(
          color: selected
              ? scheme.primaryContainer
              : scheme.surfaceContainerHigh,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: selected
                  ? scheme.primary
                  : scheme.outlineVariant.withValues(alpha: 0.5),
              width: selected ? 2 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onSelected,
            child: SizedBox(
              width: 52,
              height: 52,
              child: Icon(
                option.icon,
                color: selected
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.accent,
    required this.selected,
    required this.onSelected,
  });

  final HabitAccentOption accent;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fill = habitAccentFor(accent.color, theme.brightness);

    return Semantics(
      label: '${accent.label} accent',
      selected: selected,
      button: true,
      onTap: onSelected,
      excludeSemantics: true,
      child: Tooltip(
        message: accent.label,
        excludeFromSemantics: true,
        child: InkResponse(
          onTap: onSelected,
          radius: 28,
          child: SizedBox(
            width: 52,
            height: 52,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? scheme.onSurface : Colors.transparent,
                      width: 2.5,
                    ),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: fill,
                    border: Border.all(
                      color: scheme.surface.withValues(alpha: 0.85),
                      width: 2,
                    ),
                  ),
                  child: selected
                      ? Icon(
                          Icons.check_rounded,
                          size: 22,
                          color: onHabitAccent(fill),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
