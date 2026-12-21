import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../habit_scope.dart';
import '../models.dart';

Future<void> showHabitEditor(BuildContext context, {Habit? habit}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (BuildContext sheetContext) => HabitEditorSheet(habit: habit),
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late HabitIconOption _selectedIcon;
  late Color _selectedColor;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final Habit? habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _selectedIcon = habit?.icon ?? habitIcons.first;
    _selectedColor = habit?.color ?? habitColors.first.color;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _pickIcon(HabitIconOption option) {
    if (option == _selectedIcon) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _selectedIcon = option);
  }

  void _pickColor(HabitColorOption option) {
    if (option.color == _selectedColor) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _selectedColor = option.color);
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    final store = HabitScope.read(context);
    final String name = _nameController.text.trim();

    if (_isEditing) {
      store.updateHabit(
        widget.habit!.id,
        name: name,
        icon: _selectedIcon,
        color: _selectedColor,
      );
      HapticFeedback.lightImpact();
      navigator.pop();
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text('Updated “$name”.'),
          duration: const Duration(seconds: 3),
        ),
      );
    } else {
      store.addHabit(
        name: name,
        icon: _selectedIcon,
        color: _selectedColor,
      );
      HapticFeedback.mediumImpact();
      navigator.pop();
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text('Added “$name” to your checklist.'),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              _isEditing ? 'Edit habit' : 'New habit',
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              _isEditing
                  ? 'Update the name, symbol, or color for this daily habit.'
                  : 'Keep it small and specific. You can change it whenever you like.',
              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _nameController,
                autofocus: !_isEditing,
                maxLength: 40,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                inputFormatters: <TextInputFormatter>[
                  LengthLimitingTextInputFormatter(40),
                ],
                onFieldSubmitted: (_) => _submit(),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Give this habit a short name.';
                  }
                  return null;
                },
                decoration: const InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Stretch for 10 minutes',
                  prefixIcon: Icon(Icons.edit_outlined),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Pick a symbol',
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final HabitIconOption option in habitIcons)
                  _buildIconChoice(context, option),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Pick a color',
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final HabitColorOption option in habitColors)
                  _buildColorChoice(context, option),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _submit,
                icon: Icon(_isEditing ? Icons.check_rounded : Icons.add_rounded),
                label: Text(_isEditing ? 'Save changes' : 'Add habit'),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconChoice(BuildContext context, HabitIconOption option) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool selected = option == _selectedIcon;
    final BorderRadius radius = BorderRadius.circular(18);

    return Tooltip(
      message: option.label,
      excludeFromSemantics: true,
      child: Semantics(
        key: ValueKey<String>('habit-icon-${option.label}'),
        button: true,
        selected: selected,
        label: '${option.label} symbol',
        onTap: () => _pickIcon(option),
        child: ExcludeSemantics(
          child: Material(
            color: selected
                ? scheme.primary
                : scheme.surfaceContainerHighest.withValues(alpha: 0.75),
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(
                color: selected
                    ? scheme.primary
                    : scheme.outlineVariant.withValues(alpha: 0.7),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _pickIcon(option),
              child: SizedBox(
                width: 56,
                height: 56,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    Icon(
                      option.icon,
                      size: 26,
                      color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                    ),
                    if (selected)
                      Positioned(
                        right: 4,
                        bottom: 4,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: scheme.onPrimary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 12,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildColorChoice(BuildContext context, HabitColorOption option) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool selected = option.color == _selectedColor;

    return Tooltip(
      message: option.label,
      excludeFromSemantics: true,
      child: Semantics(
        key: ValueKey<String>('habit-color-${option.label}'),
        button: true,
        selected: selected,
        label: '${option.label} color',
        onTap: () => _pickColor(option),
        child: ExcludeSemantics(
          child: SizedBox(
            width: 52,
            height: 52,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: option.color,
                    shape: BoxShape.circle,
                    border: Border.all(color: scheme.outline),
                    boxShadow: selected
                        ? <BoxShadow>[
                            BoxShadow(
                              color: scheme.primary.withValues(alpha: 0.32),
                              spreadRadius: 3,
                            ),
                          ]
                        : null,
                  ),
                ),
                if (selected)
                  const Icon(Icons.check_rounded, color: Colors.white, size: 24),
                Positioned.fill(
                  child: Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _pickColor(option),
                      customBorder: const CircleBorder(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
