import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';

class HabitEditorResult {
  const HabitEditorResult.save(this.draft) : deleted = false;

  const HabitEditorResult.delete()
    : draft = null,
      deleted = true;

  final HabitDraft? draft;
  final bool deleted;
}

Future<void> showHabitEditorFlow(BuildContext context, {Habit? habit}) async {
  final store = HabitScope.read(context);
  final result = await showModalBottomSheet<HabitEditorResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (sheetContext) {
      return AnimatedPadding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.9,
          minChildSize: 0.55,
          maxChildSize: 0.96,
          snap: true,
          snapSizes: const <double>[0.9],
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

  if (result == null || !context.mounted) return;

  if (result.deleted) {
    if (habit == null) return;
    final removal = store.removeHabit(habit.id);
    if (removal == null) return;
    if (store.hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('"${habit.title}" deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.restoreHabit(removal),
        ),
      ),
    );
    return;
  }

  final draft = result.draft;
  if (draft == null) return;

  if (habit == null) {
    store.addHabit(draft);
    if (store.hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text('"${draft.title}" added to today\'s checklist')),
    );
  } else {
    store.updateHabit(
      habit.copyWith(
        title: draft.title,
        emoji: draft.emoji,
        colorValue: draft.colorValue,
        dayPart: draft.dayPart,
      ),
    );
    if (store.hapticsEnabled) {
      HapticFeedback.lightImpact();
    }
  }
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
  late String _emoji;
  late int _colorValue;
  late DayPart _dayPart;
  bool _showTitleError = false;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _titleController = TextEditingController(text: habit?.title ?? '');
    _emoji = habit?.emoji ?? habitEmojiOptions.first.emoji;
    _colorValue = habit?.colorValue ?? habitColorOptions.first.value;
    _dayPart = habit?.dayPart ?? DayPart.morning;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  bool get _hapticsOn => HabitScope.read(context).hapticsEnabled;

  void _tapFeedback() {
    if (_hapticsOn) {
      HapticFeedback.selectionClick();
    }
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _showTitleError = true);
      if (_hapticsOn) {
        HapticFeedback.mediumImpact();
      }
      return;
    }
    _tapFeedback();
    Navigator.of(context).pop(
      HabitEditorResult.save(
        HabitDraft(
          title: title,
          emoji: _emoji,
          colorValue: _colorValue,
          dayPart: _dayPart,
        ),
      ),
    );
  }

  void _delete() {
    if (_hapticsOn) {
      HapticFeedback.mediumImpact();
    }
    Navigator.of(context).pop(const HabitEditorResult.delete());
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: ListView(
        controller: widget.scrollController,
        padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset),
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isEditing ? 'Edit habit' : 'New habit',
                      style: text.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _isEditing
                          ? 'Tune it so it fits your day.'
                          : 'Small, specific, and yours.',
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _FieldLabel(text: 'Habit name'),
          const SizedBox(height: 8),
          TextField(
            controller: _titleController,
            autofocus: !_isEditing,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            maxLength: 40,
            onSubmitted: (_) => _save(),
            onChanged: (_) {
              if (_showTitleError) {
                setState(() => _showTitleError = false);
              }
            },
            decoration: InputDecoration(
              hintText: 'e.g. Drink a glass of water',
              errorText: _showTitleError
                  ? 'Give this habit a short name.'
                  : null,
              counterText: '',
              prefixIcon: const Icon(Icons.edit_rounded),
            ),
          ),
          const SizedBox(height: 20),
          _FieldLabel(text: 'Pick an icon'),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: habitEmojiOptions.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemBuilder: (context, index) {
              final option = habitEmojiOptions[index];
              final selected = option.emoji == _emoji;
              void select() {
                _tapFeedback();
                setState(() => _emoji = option.emoji);
              }

              return Semantics(
                button: true,
                selected: selected,
                label: option.label,
                excludeSemantics: true,
                onTap: select,
                child: Tooltip(
                  message: option.label,
                  child: Material(
                    color: selected
                        ? scheme.primaryContainer
                        : scheme.surfaceContainerHighest.withValues(alpha: 0.7),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: selected ? scheme.primary : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: select,
                      child: Center(
                        child: Text(
                          option.emoji,
                          style: const TextStyle(fontSize: 24, height: 1.0),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          _FieldLabel(text: 'Choose a color'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final option in habitColorOptions)
                _ColorDot(
                  option: option,
                  selected: option.value == _colorValue,
                  onTap: () {
                    _tapFeedback();
                    setState(() => _colorValue = option.value);
                  },
                ),
            ],
          ),
          const SizedBox(height: 20),
          _FieldLabel(text: 'When'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final part in DayPart.values)
                _DayPartChip(
                  part: part,
                  selected: part == _dayPart,
                  onTap: () {
                    _tapFeedback();
                    setState(() => _dayPart = part);
                  },
                ),
            ],
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _save,
              icon: Icon(
                _isEditing ? Icons.check_rounded : Icons.add_rounded,
              ),
              label: Text(_isEditing ? 'Save changes' : 'Add habit'),
            ),
          ),
          if (_isEditing) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _delete,
                style: OutlinedButton.styleFrom(
                  foregroundColor: scheme.error,
                  side: BorderSide(
                    color: scheme.error.withValues(alpha: 0.55),
                  ),
                ),
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Delete habit'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Text(
      text,
      style: textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w800,
        color: scheme.onSurface,
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final HabitColorOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: '${option.label} accent',
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: option.label,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: option.color,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? scheme.onSurface : Colors.transparent,
                width: 3,
              ),
            ),
            child: selected
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 24)
                : null,
          ),
        ),
      ),
    );
  }
}

class _DayPartChip extends StatelessWidget {
  const _DayPartChip({
    required this.part,
    required this.selected,
    required this.onTap,
  });

  final DayPart part;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final foreground = selected
        ? scheme.onPrimaryContainer
        : scheme.onSurface;

    return Semantics(
      button: true,
      selected: selected,
      label: part.label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected
            ? scheme.primaryContainer
            : scheme.surfaceContainerHighest.withValues(alpha: 0.65),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? scheme.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    part.icon,
                    size: 18,
                    color: selected
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    part.label,
                    style: text.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: foreground,
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: 6),
                    Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: scheme.onPrimaryContainer,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
