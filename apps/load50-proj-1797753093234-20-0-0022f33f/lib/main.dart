import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const Load20App());
}

class Load20App extends StatefulWidget {
  const Load20App({super.key, this.store});

  final HabitStore? store;

  @override
  State<Load20App> createState() => _Load20AppState();
}

class _Load20AppState extends State<Load20App> {
  late final HabitStore _store;

  @override
  void initState() {
    super.initState();
    _store = widget.store ?? HabitStore();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load 20-0',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeShell(store: _store),
    );
  }
}
