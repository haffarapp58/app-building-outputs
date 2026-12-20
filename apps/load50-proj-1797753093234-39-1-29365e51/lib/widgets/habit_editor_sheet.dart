import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/dates.dart';

sealed class HabitEditorResult {
  const HabitEditorResult();
}

final class HabitEditorSaved extends HabitEditorResult {
  const HabitEditorSaved(this.draft);

  final HabitDraft draft;
}

final class HabitEditorDeleted extends HabitEditorResult {
  const HabitEditorDeleted();
}

Future<void> openHabitEditor(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) async {
  final HabitEditorResult? result = await showModalBottomSheet<HabitEditorResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.92,
        minChildSize: 0.55,
        maxChildSize: 0.92,
        snap: true,
        snapSizes: const <double>[0.55, 0.92],
        builder: (BuildContext context, ScrollController scrollController) {
          return HabitEditorSheet(habit: habit, scrollController: scrollController);
        },
      );
    },
  );
  if (result == null || !context.mounted) return;

  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  switch (result) {
    case HabitEditorSaved(draft: final HabitDraft draft):
      if (habit == null) {
        final Habit created = store.addHabit(draft);
        HapticFeedback.mediumImpact();
        final bool scheduledToday = draft.weekdays.contains(store.today.weekday);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                scheduledToday
                    ? '${created.name} added to your checklist.'
                    : '${created.name} added for ${scheduleLabel(draft.weekdays).toLowerCase()}.',
              ),
            ),
          );
      } else {
        store.updateHabit(habit.id, draft);
        HapticFeedback.mediumImpact();
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text('Habit updated.')));
      }
    case HabitEditorDeleted():
      if (habit == null) return;
      final RemovedHabit? removed = store.removeHabit(habit.id);
      if (removed == null) return;
      HapticFeedback.mediumImpact();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('${removed.habit.name} deleted.'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => store.restoreHabit(removed),
            ),
          ),
        );
  }
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.scrollController,
    this.habit,
  });

  final ScrollController scrollController;
  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _nameController;
  late String _emoji;
  late int _colorValue;
  late Set<int> _weekdays;
  String? _nameError;
  String? _daysError;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final Habit? habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _emoji = habit?.emoji ?? habitEmojiOptions.first.emoji;
    _colorValue = habit?.colorValue ?? habitAccentValues.first;
    final Set<int>? existing = habit?.weekdays;
    _weekdays = existing != null && existing.isNotEmpty
        ? Set<int>.of(existing)
        : <int>{1, 2, 3, 4, 5, 6, 7};
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final String name = _nameController.text.trim();
    final bool hasDays = _weekdays.isNotEmpty;
    setState(() {
      _nameError = name.isEmpty ? 'Give this habit a short name.' : null;
      _daysError = hasDays ? null : 'Pick at least one day.';
    });
    if (name.isEmpty || !hasDays) {
      HapticFeedback.selectionClick();
      return;
    }
    final List<int> orderedDays = _weekdays.toList()..sort();
    Navigator.of(context).pop(
      HabitEditorSaved(
        HabitDraft(
          name: name,
          emoji: _emoji,
          colorValue: _colorValue,
          weekdays: orderedDays.toSet(),
        ),
      ),
    );
  }

  void _delete() {
    Navigator.of(context).pop(const HabitEditorDeleted());
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final TextTheme texts = context.texts;
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return ListView(
      controller: widget.scrollController,
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + bottomInset),
      children: <Widget>[
        Text(_isEditing ? 'Edit habit' : 'New habit', style: texts.headlineSmall),
        const SizedBox(height: 4),
        Text(
          _isEditing
              ? 'Adjust the details or remove this habit.'
              : 'Small steps, repeated daily. Set it up once and check it off each day.',
          style: texts.bodyMedium?.copyWith(color: colors.onSurfaceVariant, height: 1.4),
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          maxLength: 40,
          onChanged: (String value) {
            if (_nameError != null) {
              setState(() => _nameError = null);
            }
          },
          onSubmitted: (String value) => _save(),
          decoration: InputDecoration(
            labelText: 'Habit name',
            hintText: 'e.g. Drink a glass of water',
            prefixIcon: const Icon(Icons.edit_outlined),
            errorText: _nameError,
            counterText: '',
          ),
        ),
        const SizedBox(height: 24),
        const _FieldLabel(text: 'Pick an icon'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            for (final HabitEmojiOption option in habitEmojiOptions)
              _EmojiChoice(
                option: option,
                selected: _emoji == option.emoji,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _emoji = option.emoji);
                },
              ),
          ],
        ),
        const SizedBox(height: 24),
        const _FieldLabel(text: 'Accent color'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (int i = 0; i < habitAccentValues.length; i++)
              _ColorChoice(
                colorValue: habitAccentValues[i],
                name: habitAccentNames[i],
                selected: _colorValue == habitAccentValues[i],
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _colorValue = habitAccentValues[i]);
                },
              ),
          ],
        ),
        const SizedBox(height: 24),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: <Widget>[
            const _FieldLabel(text: 'Repeat on'),
            Wrap(
              children: <Widget>[
                TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _weekdays = <int>{1, 2, 3, 4, 5, 6, 7};
                      _daysError = null;
                    });
                  },
                  child: const Text('Every day'),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _weekdays = <int>{1, 2, 3, 4, 5};
                      _daysError = null;
                    });
                  },
                  child: const Text('Weekdays'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 4,
          runSpacing: 6,
          children: <Widget>[
            for (int day = 1; day <= 7; day++)
              _DayChoice(
                day: day,
                selected: _weekdays.contains(day),
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    if (_weekdays.contains(day)) {
                      _weekdays.remove(day);
                    } else {
                      _weekdays.add(day);
                    }
                    _daysError = null;
                  });
                },
              ),
          ],
        ),
        if (_daysError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: <Widget>[
                Icon(Icons.error_outline_rounded, size: 18, color: colors.error),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _daysError!,
                    style: texts.bodySmall?.copyWith(
                      color: colors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        Text(
          'Scheduled: ${scheduleLabel(_weekdays)}',
          style: texts.labelLarge?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 28),
        FilledButton.icon(
          onPressed: _save,
          icon: Icon(_isEditing ? Icons.check_rounded : Icons.add_rounded),
          label: Text(_isEditing ? 'Save changes' : 'Add habit'),
        ),
        const SizedBox(height: 8),
        if (_isEditing)
          TextButton.icon(
            onPressed: _delete,
            style: TextButton.styleFrom(foregroundColor: colors.error),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete habit'),
          )
        else
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: context.texts.titleSmall);
  }
}

class _EmojiChoice extends StatelessWidget {
  const _EmojiChoice({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final HabitEmojiOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: '${option.label} icon',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? colors.primaryContainer : colors.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? colors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: Text(
                option.emoji,
                textScaler: TextScaler.noScaling,
                style: const TextStyle(fontSize: 24, height: 1.0),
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
    required this.colorValue,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final int colorValue;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final Color accent = habitAccent(colorValue, brightness);
    final Color checkColor =
        ThemeData.estimateBrightnessForColor(accent) == Brightness.dark
            ? Colors.white
            : Colors.black;
    final Color ring = brightness == Brightness.light
        ? Colors.black.withValues(alpha: 0.06)
        : Colors.white.withValues(alpha: 0.12);

    return Semantics(
      button: true,
      selected: selected,
      label: 'Accent color: $name',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected ? ring : Colors.transparent,
            border: Border.all(
              color: selected ? accent : Colors.transparent,
              width: 2,
            ),
          ),
          child: Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
            child: selected
                ? Icon(Icons.check_rounded, size: 20, color: checkColor)
                : null,
          ),
        ),
      ),
    );
  }
}

class _DayChoice extends StatelessWidget {
  const _DayChoice({
    required this.day,
    required this.selected,
    required this.onTap,
  });

  final int day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: weekdayLong(day),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? colors.primary : colors.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 48,
            child: Center(
              child: Text(
                weekdayNarrow(day),
                style: context.texts.labelLarge?.copyWith(
                  color: selected ? colors.onPrimary : colors.onSurfaceVariant,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
