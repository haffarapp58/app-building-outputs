import 'package:flutter/material.dart';

import 'screens/habit_home_page.dart';
import 'state/habit_tracker.dart';

void main() {
  runApp(const BoundApp());
}

class BoundApp extends StatefulWidget {
  const BoundApp({super.key});

  @override
  State<BoundApp> createState() => _BoundAppState();
}

class _BoundAppState extends State<BoundApp> {
  final HabitTracker _tracker = HabitTracker.seeded();

  @override
  void dispose() {
    _tracker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lightScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF3E7B5A),
    );
    final darkScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF6FC49A),
      brightness: Brightness.dark,
    );

    return MaterialApp(
      title: 'Bound b200_177',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: lightScheme,
        scaffoldBackgroundColor: lightScheme.surface,
        appBarTheme: AppBarTheme(
          backgroundColor: lightScheme.surface,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: darkScheme,
        scaffoldBackgroundColor: darkScheme.surface,
        appBarTheme: AppBarTheme(
          backgroundColor: darkScheme.surface,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
        ),
      ),
      themeMode: ThemeMode.system,
      home: HabitHomePage(tracker: _tracker),
    );
  }
}
