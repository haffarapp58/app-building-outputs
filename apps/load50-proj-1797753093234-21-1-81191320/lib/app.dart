import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_tracker.dart';
import 'theme/app_theme.dart';

class LoadApp extends StatefulWidget {
  const LoadApp({super.key, this.tracker});

  final HabitTracker? tracker;

  @override
  State<LoadApp> createState() => _LoadAppState();
}

class _LoadAppState extends State<LoadApp> {
  late final HabitTracker _tracker;
  late final bool _ownsTracker;

  @override
  void initState() {
    super.initState();
    _ownsTracker = widget.tracker == null;
    _tracker = widget.tracker ?? HabitTracker();
  }

  @override
  void dispose() {
    if (_ownsTracker) {
      _tracker.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load 21-1',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeShell(tracker: _tracker),
    );
  }
}
