import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';

const List<String> habitEmojis = <String>[
  '💧',
  '📖',
  '🏃',
  '🧘',
  '🧹',
  '🥗',
  '😴',
  '🎯',
  '✍️',
  '🎸',
  '🌱',
  '☀️',
];

Future<void> showHabitSheet(
  BuildContext context, {
  Habit? habit,
  required void Function(String name, String emoji) onSubmit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: HabitForm(initial: habit, onSubmit: onSubmit),
      );
    },
  );
}

class HabitForm extends StatefulWidget {
  const HabitForm({super.key, this.initial, required this.onSubmit});

  final Habit? initial;
  final void Function(String name, String emoji) onSubmit;

  @override
  State<HabitForm> createState() => _HabitFormState();
}

class _HabitFormState extends State<HabitForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial?.name ?? '',
  );
  late String _emoji = widget.initial?.emoji ?? habitEmojis.first;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    HapticFeedback.mediumImpact();
    widget.onSubmit(_controller.text.trim(), _emoji);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool editing = widget.initial != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              editing ? 'Edit habit' : 'New habit',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              editing
                  ? 'Update the name or symbol for this habit.'
                  : 'Small daily actions add up. Pick a name and a symbol.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _controller,
              textCapitalization: TextCapitalization.sentences,
              autofocus: !editing,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Drink water',
              ),
              validator: (String? value) {
                final String trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) {
                  return 'Give this habit a name.';
                }
                if (trimmed.length > 40) {
                  return 'Keep it under 40 characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            Text(
              'Symbol',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final String emoji in habitEmojis)
                  ChoiceChip(
                    label: Text(
                      emoji,
                      style: const TextStyle(fontSize: 20),
                      textScaler: TextScaler.noScaling,
                    ),
                    selected: _emoji == emoji,
                    showCheckmark: false,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() => _emoji = emoji);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _submit,
              icon: Icon(editing ? Icons.check : Icons.add),
              label: Text(editing ? 'Save changes' : 'Create habit'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
