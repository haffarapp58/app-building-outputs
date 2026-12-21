import 'package:flutter/material.dart';

import 'screens/root_shell.dart';
import 'state/habit_tracker.dart';
import 'theme.dart';

void main() => runApp(const Stress75App());

class Stress75App extends StatefulWidget {
  const Stress75App({super.key});

  @override
  State<Stress75App> createState() => _Stress75AppState();
}

class _Stress75AppState extends State<Stress75App> {
  late final HabitTracker _tracker = HabitTracker.seeded();

  @override
  void dispose() {
    _tracker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 75',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: ThemeMode.system,
      home: RootShell(tracker: _tracker),
    );
  }
}
