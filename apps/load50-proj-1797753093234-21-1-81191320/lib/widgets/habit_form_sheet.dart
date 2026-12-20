import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker.dart';
import '../theme/app_theme.dart';
import 'habit_badge.dart';

Future<void> showHabitFormSheet(
  BuildContext context,
  HabitTracker tracker, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (sheetContext) => HabitFormSheet(
      tracker: tracker,
      habit: habit,
    ),
  );
}

class HabitFormSheet extends StatefulWidget {
  const HabitFormSheet({
    super.key,
    required this.tracker,
    this.habit,
  });

  final HabitTracker tracker;
  final Habit? habit;

  @override
  State<HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<HabitFormSheet> {
  late final TextEditingController _controller;
  late HabitIcon _icon;
  late HabitTone _tone;
  bool _showError = false;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.habit?.name ?? '');
    _icon = widget.habit?.icon ?? HabitIcon.water;
    _tone = widget.habit?.tone ?? HabitTone.teal;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _showError = true);
      HapticFeedback.selectionClick();
      return;
    }

    FocusScope.of(context).unfocus();
    if (_isEditing) {
      widget.tracker.updateHabit(
        widget.habit!.id,
        name: name,
        icon: _icon,
        tone: _tone,
      );
    } else {
      widget.tracker.addHabit(name: name, icon: _icon, tone: _tone);
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;
    final media = MediaQuery.of(context);
    final bottomInset = media.viewInsets.bottom > 0
        ? media.viewInsets.bottom
        : media.padding.bottom;
    final previewName = _controller.text.trim();

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, bottomInset + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _isEditing ? 'Edit habit' : 'New habit',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            _isEditing
                ? 'Give it a clearer name, icon, or color.'
                : 'Pick one small thing to repeat every day.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                HabitBadge(icon: _icon, tone: _tone, size: 60),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        previewName.isEmpty ? 'Your new habit' : previewName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: previewName.isEmpty
                              ? scheme.onSurfaceVariant
                              : scheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.today_rounded,
                            size: 16,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Every day',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _controller,
            maxLength: 32,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() => _showError = false),
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Stretch for 5 minutes',
              prefixIcon: const Icon(Icons.edit_rounded),
              errorText: _showError ? 'Give your habit a name first' : null,
              counterText: '',
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child:
                    Text('Choose an icon', style: theme.textTheme.titleSmall),
              ),
              const SizedBox(width: 8),
              Text(
                _icon.label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in HabitIcon.values)
                Tooltip(
                  message: option.label,
                  excludeFromSemantics: true,
                  child: Semantics(
                    button: true,
                    selected: option == _icon,
                    label: '${option.label} icon',
                    child: Material(
                      color: option == _icon
                          ? _tone.background(brightness)
                          : scheme.surfaceContainerHighest,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: option == _icon
                              ? _tone.foreground(brightness)
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _icon = option);
                        },
                        child: SizedBox(
                          width: 56,
                          height: 56,
                          child: Icon(
                            option.iconData,
                            size: 26,
                            color: option == _icon
                                ? _tone.foreground(brightness)
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text('Pick a color', style: theme.textTheme.titleSmall),
              ),
              const SizedBox(width: 8),
              Text(
                _tone.label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 8,
            children: [
              for (final option in HabitTone.values)
                Tooltip(
                  message: option.label,
                  excludeFromSemantics: true,
                  child: Semantics(
                    button: true,
                    selected: option == _tone,
                    label: '${option.label} color',
                    child: Material(
                      color: option.background(brightness),
                      clipBehavior: Clip.antiAlias,
                      shape: CircleBorder(
                        side: BorderSide(
                          color: option == _tone
                              ? option.foreground(brightness)
                              : scheme.outlineVariant.withValues(alpha: 0.7),
                          width: option == _tone ? 3 : 1,
                        ),
                      ),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _tone = option);
                        },
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: option == _tone
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 24,
                                  color: option.foreground(brightness),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _save,
                  child: Text(_isEditing ? 'Save' : 'Add'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
