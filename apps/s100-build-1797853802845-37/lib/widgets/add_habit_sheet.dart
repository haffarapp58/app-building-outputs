import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';

class HabitDraft {
  const HabitDraft({required this.title, required this.icon});

  final String title;
  final IconData icon;
}

Future<HabitDraft?> showAddHabitSheet(BuildContext context) {
  return showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      final insets = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return AnimatedPadding(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(bottom: insets),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.78,
          minChildSize: 0.55,
          maxChildSize: 0.95,
          snap: true,
          snapSizes: const [0.78, 0.95],
          builder: (context, scrollController) {
            return _AddHabitSheet(scrollController: scrollController);
          },
        ),
      );
    },
  );
}

class _AddHabitSheet extends StatefulWidget {
  const _AddHabitSheet({required this.scrollController});

  final ScrollController scrollController;

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  final TextEditingController _controller = TextEditingController();
  int _selectedIcon = 0;
  bool _showError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _controller.text.trim();
    if (title.isEmpty) {
      setState(() => _showError = true);
      HapticFeedback.selectionClick();
      return;
    }
    Navigator.of(context).pop(
      HabitDraft(title: title, icon: habitIconChoices[_selectedIcon].icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        Text(
          'New habit',
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          'Small, specific actions are easier to keep. Add one thing you can do today.',
          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          maxLength: 48,
          onChanged: (_) {
            if (_showError) {
              setState(() => _showError = false);
            }
          },
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: 'Habit name',
            hintText: 'For example, Walk after lunch',
            errorText: _showError ? 'Give your habit a name first' : null,
            prefixIcon: const Icon(Icons.edit_rounded),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Pick an icon',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < habitIconChoices.length; i++)
              ChoiceChip(
                avatar: Icon(
                  habitIconChoices[i].icon,
                  size: 18,
                  color: i == _selectedIcon ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
                ),
                label: Text(habitIconChoices[i].label),
                selected: i == _selectedIcon,
                showCheckmark: false,
                onSelected: (_) {
                  setState(() => _selectedIcon = i);
                  HapticFeedback.selectionClick();
                },
              ),
          ],
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.check_rounded),
          label: const Text('Add habit'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
