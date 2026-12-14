import 'package:flutter/material.dart';

/// Result returned by [AddHabitDialog] when the user confirms a new habit.
class HabitDraft {
  const HabitDraft({required this.name, required this.emoji, required this.color});

  final String name;
  final String emoji;
  final Color color;
}

class AddHabitDialog extends StatefulWidget {
  const AddHabitDialog({super.key});

  @override
  State<AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends State<AddHabitDialog> {
  static const List<String> _emojis = <String>[
    '💧', '📖', '🏃', '🧘', '🤸', '🥗',
    '😴', '🎯', '💪', '🎸', '🧹', '✍️',
  ];

  static const List<Color> _colors = <Color>[
    Color(0xFF6C5CE7),
    Color(0xFF12B5B0),
    Color(0xFF2ECC71),
    Color(0xFFF39C12),
    Color(0xFFE67E22),
    Color(0xFFE74C3C),
    Color(0xFF3498DB),
    Color(0xFF9B59B6),
  ];

  final TextEditingController _controller = TextEditingController();
  String _emoji = _emojis.first;
  Color _color = _colors.first;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(
      HabitDraft(name: name, emoji: _emoji, color: _color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canSubmit = _controller.text.trim().isNotEmpty;

    return AlertDialog(
      title: const Text('New habit'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Walk 8,000 steps',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Text('Pick an icon', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _emojis.map((emoji) {
                final selected = emoji == _emoji;
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setState(() => _emoji = emoji),
                  child: Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: selected
                          ? _color.withValues(alpha: 0.2)
                          : theme.colorScheme.surfaceContainerHighest,
                      border: Border.all(
                        color: selected ? _color : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Text(emoji, style: const TextStyle(fontSize: 20)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text('Pick a colour', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _colors.map((color) {
                final selected = color == _color;
                return GestureDetector(
                  onTap: () => setState(() => _color = color),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? theme.colorScheme.onSurface
                            : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: selected
                        ? const Icon(Icons.check, size: 18, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: canSubmit ? _submit : null,
          child: const Text('Add habit'),
        ),
      ],
    );
  }
}
