import 'package:flutter/material.dart';

void main() {
  runApp(const WorkoutApp());
}

class WorkoutApp extends StatelessWidget {
  const WorkoutApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF00695C);
    return MaterialApp(
      title: 'Workout Log',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const WorkoutHomePage(),
    );
  }
}

class Exercise {
  Exercise({
    required this.id,
    required this.name,
    required this.sets,
    required this.reps,
    this.weight = 0,
    this.completedSets = 0,
  });

  final String id;
  String name;
  int sets;
  int reps;
  double weight;
  int completedSets;

  int get totalReps => sets * reps;
  int get completedReps => completedSets * reps;
  double get volume => completedReps * weight;
  bool get isComplete => completedSets >= sets;
}

class WorkoutLog extends ChangeNotifier {
  final List<Exercise> _exercises = <Exercise>[];

  List<Exercise> get exercises => List.unmodifiable(_exercises);
  bool get isEmpty => _exercises.isEmpty;

  int get exerciseCount => _exercises.length;
  int get totalSets => _exercises.fold(0, (sum, e) => sum + e.sets);
  int get completedSets => _exercises.fold(0, (sum, e) => sum + e.completedSets);
  int get totalReps => _exercises.fold(0, (sum, e) => sum + e.totalReps);
  int get completedReps =>
      _exercises.fold(0, (sum, e) => sum + e.completedReps);
  double get totalVolume =>
      _exercises.fold(0.0, (sum, e) => sum + e.volume);

  void add(Exercise exercise) {
    _exercises.add(exercise);
    notifyListeners();
  }

  void update(Exercise updated) {
    final index = _exercises.indexWhere((e) => e.id == updated.id);
    if (index == -1) return;
    final target = _exercises[index];
    target
      ..name = updated.name
      ..sets = updated.sets
      ..reps = updated.reps
      ..weight = updated.weight
      ..completedSets = updated.completedSets.clamp(0, updated.sets).toInt();
    notifyListeners();
  }

  void remove(String id) {
    _exercises.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void toggleSet(String id, int index) {
    final exercise = _exercises.firstWhere((e) => e.id == id);
    exercise.completedSets =
        exercise.completedSets > index ? index : index + 1;
    notifyListeners();
  }

  void resetProgress() {
    for (final exercise in _exercises) {
      exercise.completedSets = 0;
    }
    notifyListeners();
  }

  void clear() {
    _exercises.clear();
    notifyListeners();
  }
}

class WorkoutHomePage extends StatefulWidget {
  const WorkoutHomePage({super.key});

  @override
  State<WorkoutHomePage> createState() => _WorkoutHomePageState();
}

class _WorkoutHomePageState extends State<WorkoutHomePage> {
  final WorkoutLog _log = WorkoutLog();

  Future<void> _openExerciseSheet({Exercise? existing}) async {
    final result = await showModalBottomSheet<Exercise>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => ExerciseFormSheet(existing: existing),
    );
    if (result == null) return;
    if (existing == null) {
      _log.add(result);
    } else {
      _log.update(result);
    }
  }

  Future<void> _handleMenu(String value) async {
    if (value == 'reset') {
      _log.resetProgress();
      return;
    }
    if (value == 'clear') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Clear workout?'),
          content: const Text(
            'This removes every exercise from the current session.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Clear'),
            ),
          ],
        ),
      );
      if (confirmed ?? false) {
        _log.clear();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Log'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Workout options',
            onSelected: _handleMenu,
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'reset', child: Text('Reset progress')),
              PopupMenuItem(value: 'clear', child: Text('Clear workout')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openExerciseSheet(),
        icon: const Icon(Icons.add),
        label: const Text('Add exercise'),
      ),
      body: ListenableBuilder(
        listenable: _log,
        builder: (context, _) {
          return Column(
            children: [
              _SummaryPanel(log: _log),
              Expanded(
                child: _log.isEmpty
                    ? const _EmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: _log.exercises.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final exercise = _log.exercises[index];
                          return _ExerciseCard(
                            exercise: exercise,
                            onToggleSet: (setIndex) =>
                                _log.toggleSet(exercise.id, setIndex),
                            onEdit: () =>
                                _openExerciseSheet(existing: exercise),
                            onDelete: () => _log.remove(exercise.id),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryPanel extends StatelessWidget {
  const _SummaryPanel({required this.log});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final progress =
        log.totalSets == 0 ? 0.0 : log.completedSets / log.totalSets;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.fitness_center, color: colors.onPrimaryContainer),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "Today's session",
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: colors.onPrimaryContainer.withValues(alpha: 0.15),
              color: colors.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Stat(label: 'Exercises', value: '${log.exerciseCount}'),
              _Stat(
                label: 'Sets',
                value: '${log.completedSets}/${log.totalSets}',
              ),
              _Stat(
                label: 'Reps',
                value: '${log.completedReps}/${log.totalReps}',
              ),
              _Stat(label: 'Volume', value: _formatVolume(log.totalVolume)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.onToggleSet,
    required this.onEdit,
    required this.onDelete,
  });

  final Exercise exercise;
  final ValueChanged<int> onToggleSet;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final progress =
        exercise.sets == 0 ? 0.0 : exercise.completedSets / exercise.sets;

    final detail = StringBuffer(
      '${exercise.sets} sets × ${exercise.reps} reps',
    );
    if (exercise.weight > 0) {
      detail.write(' · ${_formatWeight(exercise.weight)} kg');
    }

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: colors.secondaryContainer,
                  foregroundColor: colors.onSecondaryContainer,
                  child: Text(_initials(exercise.name)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        detail.toString(),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Exercise options',
                  onSelected: (value) {
                    if (value == 'edit') onEdit();
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${exercise.completedSets} of ${exercise.sets} sets complete · '
              '${exercise.completedReps} reps',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < exercise.sets; i++)
                  FilterChip(
                    selected: i < exercise.completedSets,
                    onSelected: (_) => onToggleSet(i),
                    avatar: Icon(
                      i < exercise.completedSets
                          ? Icons.check
                          : Icons.circle_outlined,
                      size: 18,
                    ),
                    label: Text('Set ${i + 1} · ${exercise.reps}'),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.fitness_center,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text('No exercises yet', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Add your first movement, then tap each set as you finish it.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ExerciseFormSheet extends StatefulWidget {
  const ExerciseFormSheet({super.key, this.existing});

  final Exercise? existing;

  @override
  State<ExerciseFormSheet> createState() => _ExerciseFormSheetState();
}

class _ExerciseFormSheetState extends State<ExerciseFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _sets;
  late final TextEditingController _reps;
  late final TextEditingController _weight;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _name = TextEditingController(text: existing?.name ?? '');
    _sets = TextEditingController(text: '${existing?.sets ?? 3}');
    _reps = TextEditingController(text: '${existing?.reps ?? 10}');
    _weight = TextEditingController(
      text: existing == null || existing.weight == 0
          ? ''
          : _formatWeight(existing.weight),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _sets.dispose();
    _reps.dispose();
    _weight.dispose();
    super.dispose();
  }

  int? _positiveInt(String? value) {
    final parsed = int.tryParse((value ?? '').trim());
    if (parsed == null || parsed < 1 || parsed > 99) return null;
    return parsed;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final sets = _positiveInt(_sets.text)!;
    final reps = _positiveInt(_reps.text)!;
    final weight = double.tryParse(_weight.text.trim()) ?? 0;
    final existing = widget.existing;
    final exercise = Exercise(
      id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim(),
      sets: sets,
      reps: reps,
      weight: weight < 0 ? 0 : weight,
      completedSets: (existing?.completedSets ?? 0).clamp(0, sets).toInt(),
    );
    Navigator.of(context).pop(exercise);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEditing ? 'Edit exercise' : 'New exercise',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Track working sets, reps, and an optional load.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('exerciseNameField'),
                controller: _name,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Exercise name',
                  hintText: 'e.g. Bench press',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.fitness_center),
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Enter an exercise name'
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _sets,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Sets',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          _positiveInt(value) == null ? '1-99' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _reps,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Reps per set',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          _positiveInt(value) == null ? '1-99' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _weight,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Weight per set (kg, optional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.scale_outlined),
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return null;
                  final parsed = double.tryParse(text);
                  if (parsed == null || parsed < 0) {
                    return 'Enter a valid weight';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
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
                    child: FilledButton.icon(
                      key: const Key('submitExerciseButton'),
                      onPressed: _submit,
                      icon: const Icon(Icons.check),
                      label: Text(
                        _isEditing ? 'Save changes' : 'Add exercise',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _initials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  final first = parts.first.substring(0, 1);
  final last = parts.last.substring(0, 1);
  return '$first$last'.toUpperCase();
}

String _formatWeight(double value) {
  return value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
}

String _formatVolume(double value) {
  if (value <= 0) return '0';
  if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}k';
  return value.toStringAsFixed(0);
}
