import 'package:flutter/material.dart';

import 'screens/root_shell.dart';
import 'state/habit_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const Stress56App());
}

class Stress56App extends StatefulWidget {
  const Stress56App({super.key});

  @override
  State<Stress56App> createState() => _Stress56AppState();
}

class _Stress56AppState extends State<Stress56App> {
  late final HabitStore _store;

  @override
  void initState() {
    super.initState();
    _store = HabitStore();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 56',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: RootShell(store: _store),
    );
  }
}
