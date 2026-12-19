import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/progress_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/today_screen.dart';
import 'state/habit_store.dart';
import 'theme.dart';

void main() {
  runApp(const HabitTrackerApp());
}

class HabitTrackerApp extends StatefulWidget {
  const HabitTrackerApp({
    super.key,
    this.store,
    this.initialThemeMode = ThemeMode.system,
  });

  final HabitStore? store;
  final ThemeMode initialThemeMode;

  @override
  State<HabitTrackerApp> createState() => _HabitTrackerAppState();
}

class _HabitTrackerAppState extends State<HabitTrackerApp> {
  late final HabitStore _store = widget.store ?? HabitStore();
  late final ThemeData _lightTheme = buildAppTheme(Brightness.light);
  late final ThemeData _darkTheme = buildAppTheme(Brightness.dark);
  late ThemeMode _themeMode = widget.initialThemeMode;

  @override
  void dispose() {
    if (widget.store == null) {
      _store.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Habit Tracker',
      debugShowCheckedModeBanner: false,
      theme: _lightTheme,
      darkTheme: _darkTheme,
      themeMode: _themeMode,
      home: HomeShell(
        store: _store,
        themeMode: _themeMode,
        onThemeModeChanged: (ThemeMode mode) {
          setState(() => _themeMode = mode);
        },
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.store,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final HabitStore store;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const List<String> _titles = <String>[
    'Today',
    'Progress',
    'Settings',
  ];

  int _index = 0;

  void _onDestinationSelected(int index) {
    if (index != _index) {
      HapticFeedback.selectionClick();
    }
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
      ),
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          TodayScreen(store: widget.store),
          ProgressScreen(store: widget.store),
          SettingsScreen(
            store: widget.store,
            themeMode: widget.themeMode,
            onThemeModeChanged: widget.onThemeModeChanged,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _onDestinationSelected,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
