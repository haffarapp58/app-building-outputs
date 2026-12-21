import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

Future<void> showHabitSheet(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
        child: HabitSheet(store: store, habit: habit),
      );
    },
  );
}

class HabitSheet extends StatefulWidget {
  const HabitSheet({super.key, required this.store, this.habit});

  final HabitStore store;
  final Habit? habit;

  @override
  State<HabitSheet> createState() => _HabitSheetState();
}

class _HabitSheetState extends State<HabitSheet> {
  static const List<String> _emojis = <String>[
    '💧',
    '🚶',
    '📖',
    '🌿',
    '🏃',
    '🧘',
    '🥗',
    '😴',
    '✍️',
    '🎯',
    '☀️',
    '🎵',
  ];
  static const List<int> _colors = <int>[
    0xFF4F46E5,
    0xFF0D9488,
    0xFFDB2777,
    0xFFD97706,
    0xFF2563EB,
    0xFF7C3AED,
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;
  late String _emoji;
  late int _color;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.habit?.name ?? '');
    _emoji = widget.habit?.emoji ?? _emojis.first;
    _color = widget.habit?.colorValue ?? _colors.first;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final name = _controller.text.trim();
    if (widget.habit == null) {
      widget.store.addHabit(name: name, emoji: _emoji, colorValue: _color);
    } else {
      widget.store.updateHabit(
        widget.habit!,
        name: name,
        emoji: _emoji,
        colorValue: _color,
      );
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final editing = widget.habit != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  editing ? 'Edit habit' : 'New habit',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Keep it small and repeatable.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _controller,
                  autofocus: !editing,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  maxLength: 32,
                  onFieldSubmitted: (_) => _save(),
                  decoration: const InputDecoration(
                    labelText: 'Habit name',
                    hintText: 'e.g. Drink a glass of water',
                    counterText: '',
                  ),
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Give your habit a name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                Text(
                  'Pick an icon',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _emojis.map((String emoji) {
                    final selected = emoji == _emoji;
                    return ChoiceChip(
                      label: Text(emoji, style: const TextStyle(fontSize: 22)),
                      selected: selected,
                      showCheckmark: false,
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        setState(() => _emoji = emoji);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                Text(
                  'Accent color',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: _colors.map((int value) {
                    final selected = value == _color;
                    final color = Color(value);
                    final checkColor = color.computeLuminance() > 0.55
                        ? Colors.black87
                        : Colors.white;
                    return Semantics(
                      label: 'Accent color',
                      selected: selected,
                      button: true,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _color = value);
                        },
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected ? scheme.onSurface : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: selected
                              ? Icon(Icons.check_rounded, color: checkColor, size: 22)
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _save,
                  child: Text(editing ? 'Save changes' : 'Add habit'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
