import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, required this.onSubmit, this.habit});

  final Habit? habit;
  final void Function(String name, IconData icon, Color color) onSubmit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  static const List<_HabitIcon> _icons = [
    _HabitIcon(Icons.self_improvement_rounded, 'Stretch'),
    _HabitIcon(Icons.menu_book_rounded, 'Reading'),
    _HabitIcon(Icons.water_drop_rounded, 'Water'),
    _HabitIcon(Icons.directions_walk_rounded, 'Walking'),
    _HabitIcon(Icons.bedtime_rounded, 'Sleep'),
    _HabitIcon(Icons.center_focus_strong_rounded, 'Focus'),
    _HabitIcon(Icons.fitness_center_rounded, 'Fitness'),
    _HabitIcon(Icons.spa_rounded, 'Calm'),
    _HabitIcon(Icons.local_cafe_rounded, 'Coffee'),
    _HabitIcon(Icons.code_rounded, 'Learning'),
  ];

  static const List<_HabitColor> _colors = [
    _HabitColor(Color(0xFF00695C), 'Teal'),
    _HabitColor(Color(0xFF1565C0), 'Blue'),
    _HabitColor(Color(0xFFB25E00), 'Amber'),
    _HabitColor(Color(0xFFAD1457), 'Rose'),
    _HabitColor(Color(0xFF5E35B1), 'Violet'),
    _HabitColor(Color(0xFF283593), 'Indigo'),
  ];

  late final TextEditingController _controller;
  late int _iconIndex;
  late int _colorIndex;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.habit?.name ?? '');
    _iconIndex = _icons.indexWhere(
      (item) => item.icon.codePoint == widget.habit?.icon.codePoint,
    );
    if (_iconIndex < 0) {
      _iconIndex = 0;
    }
    _colorIndex = _colors.indexWhere(
      (item) => item.color == widget.habit?.color,
    );
    if (_colorIndex < 0) {
      _colorIndex = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSave => _controller.text.trim().isNotEmpty;

  void _save() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      return;
    }
    FocusScope.of(context).unfocus();
    HapticFeedback.mediumImpact();
    widget.onSubmit(name, _icons[_iconIndex].icon, _colors[_colorIndex].color);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selectedColor = _colors[_colorIndex].color;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.habit == null ? 'New habit' : 'Edit habit',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  tooltip: 'Close',
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Choose a short name you will recognize at a glance.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              autofocus: false,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _canSave ? _save() : null,
              decoration: InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Read 10 pages',
                filled: true,
                fillColor: scheme.surfaceContainerHighest.withValues(
                  alpha: 0.4,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: scheme.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: scheme.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: scheme.primary, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pick an icon',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var index = 0; index < _icons.length; index += 1)
                  _IconChoice(
                    item: _icons[index],
                    selected: index == _iconIndex,
                    accent: selectedColor,
                    onTap: () => setState(() => _iconIndex = index),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Pick a color',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var index = 0; index < _colors.length; index += 1)
                  _ColorChoice(
                    item: _colors[index],
                    selected: index == _colorIndex,
                    onTap: () => setState(() => _colorIndex = index),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _canSave ? _save : null,
              icon: const Icon(Icons.check_rounded),
              label: Text(widget.habit == null ? 'Add habit' : 'Save changes'),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.item,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final _HabitIcon item;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      child: Tooltip(
        message: item.label,
        child: Material(
          color: selected
              ? accent.withValues(alpha: 0.16)
              : scheme.surfaceContainerHighest.withValues(alpha: 0.45),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: selected ? accent : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: 52,
              height: 52,
              child: Icon(
                item.icon,
                size: 25,
                color: selected ? accent : scheme.onSurfaceVariant,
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
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _HabitColor item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      child: Tooltip(
        message: item.label,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 52,
            height: 52,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: item.color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? scheme.onSurface : Colors.transparent,
                    width: 3,
                  ),
                ),
                child: selected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 22,
                        color: Colors.white,
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HabitIcon {
  const _HabitIcon(this.icon, this.label);

  final IconData icon;
  final String label;
}

class _HabitColor {
  const _HabitColor(this.color, this.label);

  final Color color;
  final String label;
}
