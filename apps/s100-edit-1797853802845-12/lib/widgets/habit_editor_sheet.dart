import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';

class HabitIconChoice {
  const HabitIconChoice(this.icon, this.label);

  final IconData icon;
  final String label;
}

const List<HabitIconChoice> habitIconChoices = <HabitIconChoice>[
  HabitIconChoice(Icons.air_rounded, 'Breathe'),
  HabitIconChoice(Icons.water_drop_rounded, 'Water'),
  HabitIconChoice(Icons.directions_walk_rounded, 'Walk'),
  HabitIconChoice(Icons.self_improvement_rounded, 'Meditate'),
  HabitIconChoice(Icons.edit_note_rounded, 'Journal'),
  HabitIconChoice(Icons.bedtime_rounded, 'Sleep'),
  HabitIconChoice(Icons.spa_rounded, 'Self care'),
  HabitIconChoice(Icons.local_cafe_rounded, 'Coffee'),
  HabitIconChoice(Icons.music_note_rounded, 'Music'),
  HabitIconChoice(Icons.wb_sunny_rounded, 'Sunlight'),
  HabitIconChoice(Icons.favorite_rounded, 'Kindness'),
  HabitIconChoice(Icons.fitness_center_rounded, 'Movement'),
];

Future<HabitDraft?> showHabitEditor(BuildContext context, {Habit? habit}) {
  return showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.86,
          minChildSize: 0.62,
          maxChildSize: 0.96,
          snap: true,
          snapSizes: const <double>[0.62, 0.86, 0.96],
          builder: (context, scrollController) {
            return HabitEditorSheet(
              habit: habit,
              scrollController: scrollController,
            );
          },
        ),
      );
    },
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.scrollController,
    this.habit,
  });

  final Habit? habit;
  final ScrollController scrollController;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _titleController;
  late IconData _selectedIcon;

  bool get _isEditing => widget.habit != null;

  bool get _canSave => _titleController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.habit?.title ?? '');
    _selectedIcon = widget.habit?.icon ?? habitIconChoices.first.icon;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(HabitDraft(title: title, icon: _selectedIcon));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: scheme.surface,
      clipBehavior: Clip.antiAlias,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: Column(
        children: <Widget>[
          const SizedBox(height: 12),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: scheme.onSurfaceVariant.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        _isEditing ? 'Edit habit' : 'New habit',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Keep it small and doable.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'Close',
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: widget.scrollController,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  TextField(
                    controller: _titleController,
                    autofocus: !_isEditing,
                    maxLength: 48,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) {
                      if (_canSave) _save();
                    },
                    decoration: const InputDecoration(
                      labelText: 'Habit name',
                      hintText: 'e.g. Take five slow breaths',
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Choose an icon',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: habitIconChoices.map((choice) {
                      final selected = choice.icon == _selectedIcon;
                      return Tooltip(
                        message: choice.label,
                        child: Semantics(
                          button: true,
                          selected: selected,
                          label: choice.label,
                          child: InkWell(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _selectedIcon = choice.icon);
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: selected
                                    ? scheme.secondaryContainer
                                    : scheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: selected
                                      ? scheme.secondary
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                choice.icon,
                                color: selected
                                    ? scheme.onSecondaryContainer
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _canSave ? _save : null,
                  child: Text(_isEditing ? 'Save changes' : 'Add to checklist'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
