import 'package:flutter/material.dart';

import '../state/workout_store.dart';
import '../utils/formats.dart';

class AddWorkoutSheet extends StatefulWidget {
  const AddWorkoutSheet({super.key, required this.store});

  final WorkoutStore store;

  @override
  State<AddWorkoutSheet> createState() => _AddWorkoutSheetState();
}

class _AddWorkoutSheetState extends State<AddWorkoutSheet> {
  static const List<String> _suggestions = <String>[
    'Bench Press',
    'Back Squat',
    'Deadlift',
    'Overhead Press',
    'Barbell Row',
    'Pull Up',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _exerciseController = TextEditingController();

  int _sets = 3;
  int _reps = 10;
  double _weight = 20;

  @override
  void dispose() {
    _exerciseController.dispose();
    super.dispose();
  }

  void _adjustWeight(double delta) {
    setState(() {
      _weight = (_weight + delta).clamp(0.0, 500.0).toDouble();
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    widget.store.addWorkout(
      exercise: _exerciseController.text,
      sets: _sets,
      reps: _reps,
      weight: _weight,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewInsets = MediaQuery.viewInsetsOf(context);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, viewInsets.bottom + 24),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Log a workout',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Track an exercise with sets, reps, and optional weight.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _exerciseController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Exercise',
                hintText: 'e.g. Bench Press',
                prefixIcon: Icon(Icons.fitness_center),
                border: OutlineInputBorder(),
              ),
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter an exercise name';
                }
                return null;
              },
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final suggestion in _suggestions)
                  ActionChip(
                    label: Text(suggestion),
                    onPressed: () => _exerciseController.text = suggestion,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            _CounterTile(
              icon: Icons.layers_outlined,
              label: 'Sets',
              value: '$_sets',
              onDecrease: _sets > 1 ? () => setState(() => _sets -= 1) : null,
              onIncrease: _sets < 20 ? () => setState(() => _sets += 1) : null,
            ),
            _CounterTile(
              icon: Icons.repeat,
              label: 'Reps per set',
              value: '$_reps',
              onDecrease: _reps > 1 ? () => setState(() => _reps -= 1) : null,
              onIncrease: _reps < 100 ? () => setState(() => _reps += 1) : null,
            ),
            _CounterTile(
              icon: Icons.scale_outlined,
              label: 'Weight',
              value:
                  _weight == 0 ? 'Bodyweight' : '${formatWeight(_weight)} kg',
              onDecrease: _weight > 0 ? () => _adjustWeight(-2.5) : null,
              onIncrease: _weight < 500 ? () => _adjustWeight(2.5) : null,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.check),
                label: const Text('Save workout'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CounterTile extends StatelessWidget {
  const _CounterTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onDecrease,
    required this.onIncrease,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
        decoration: BoxDecoration(
          color:
              theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  Text(
                    value,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Decrease $label',
              onPressed: onDecrease,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            IconButton(
              tooltip: 'Increase $label',
              onPressed: onIncrease,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ),
    );
  }
}
