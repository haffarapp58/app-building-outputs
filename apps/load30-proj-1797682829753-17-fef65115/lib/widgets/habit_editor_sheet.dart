import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../theme.dart';
import '../utils/date_helpers.dart';

Future<HabitDraft?> showHabitEditorSheet(
  BuildContext context, {
  Habit? habit,
}) {
  final colors = Theme.of(context).colorScheme;
  return showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: colors.surfaceContainerLow,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => HabitEditorSheet(habit: habit),
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late String _emoji;
  late DayPart _dayPart;
  late RepeatRule _repeatRule;
  late Set<int> _customDays;
  bool _showCustomError = false;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _emoji = habit?.emoji ?? habitEmojiOptions.first.emoji;
    _dayPart = habit?.dayPart ?? DayPart.morning;
    _repeatRule = habit?.repeatRule ?? RepeatRule.daily;
    final existingDays = habit?.customWeekdays ?? const <int>{};
    _customDays =
        existingDays.isNotEmpty ? Set<int>.from(existingDays) : {1, 2, 3, 4, 5};
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _selectEmoji(String emoji) {
    HapticFeedback.selectionClick();
    setState(() => _emoji = emoji);
  }

  void _selectRepeat(RepeatRule rule) {
    HapticFeedback.selectionClick();
    setState(() {
      _repeatRule = rule;
      if (rule == RepeatRule.custom && _customDays.isEmpty) {
        _customDays = {1, 2, 3, 4, 5};
      }
      if (rule != RepeatRule.custom) {
        _showCustomError = false;
      }
    });
  }

  void _toggleCustomDay(int day) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_customDays.contains(day)) {
        _customDays.remove(day);
      } else {
        _customDays.add(day);
      }
      _showCustomError = false;
    });
  }

  void _save() {
    final nameIsValid = _formKey.currentState?.validate() ?? false;
    final daysAreValid =
        _repeatRule != RepeatRule.custom || _customDays.isNotEmpty;
    if (!daysAreValid) {
      setState(() => _showCustomError = true);
    }
    if (!nameIsValid || !daysAreValid) return;

    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(
      HabitDraft(
        name: _nameController.text.trim(),
        emoji: _emoji,
        dayPart: _dayPart,
        repeatRule: _repeatRule,
        customWeekdays: Set<int>.unmodifiable(_customDays),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final textTheme = theme.textTheme;
    final media = MediaQuery.of(context);
    final keyboardInset = media.viewInsets.bottom;
    final maxContentHeight =
        ((media.size.height - keyboardInset) * 0.9 - 16).clamp(200.0, 900.0);

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxContentHeight),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _isEditing ? 'Edit habit' : 'New habit',
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                        tooltip: 'Close',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameController,
                    maxLength: 40,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _save(),
                    decoration: const InputDecoration(
                      labelText: 'Habit name',
                      hintText: 'e.g. Drink a glass of water',
                      counterText: '',
                      prefixIcon: Icon(Icons.edit_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Give this habit a name.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _FieldLabel(text: 'Icon', style: textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final option in habitEmojiOptions)
                        _EmojiOption(
                          emoji: option.emoji,
                          label: option.label,
                          selected: _emoji == option.emoji,
                          onTap: () => _selectEmoji(option.emoji),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _FieldLabel(text: 'Repeat', style: textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final rule in RepeatRule.values)
                        ChoiceChip(
                          label: Text(rule.label),
                          selected: _repeatRule == rule,
                          onSelected: (_) => _selectRepeat(rule),
                        ),
                    ],
                  ),
                  if (_repeatRule == RepeatRule.custom) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var day = 1; day <= 7; day++)
                          FilterChip(
                            label: Text(weekdayShortNames[day - 1]),
                            selected: _customDays.contains(day),
                            onSelected: (_) => _toggleCustomDay(day),
                          ),
                      ],
                    ),
                    if (_showCustomError) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: 18,
                            color: colors.error,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Pick at least one day.',
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.error,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                  const SizedBox(height: 24),
                  _FieldLabel(text: 'Time of day', style: textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final part in DayPart.values)
                        ChoiceChip(
                          label: Text(part.label),
                          selected: _dayPart == part,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setState(() => _dayPart = part);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _save,
                    icon: Icon(
                      _isEditing ? Icons.check_rounded : Icons.add_task_rounded,
                    ),
                    label: Text(_isEditing ? 'Save changes' : 'Add habit'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: style?.copyWith(
          fontWeight: FontWeight.w800,
          color: context.colors.onSurface,
        ),
      ),
    );
  }
}

class _EmojiOption extends StatelessWidget {
  const _EmojiOption({
    required this.emoji,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          width: 48,
          height: 48,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: selected
                ? colors.primaryContainer
                : colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? colors.primary
                  : colors.outlineVariant.withValues(alpha: 0.6),
              width: selected ? 2 : 1,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              child: Center(
                child: Text(
                  emoji,
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(fontSize: 22, height: 1),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
