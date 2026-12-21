import 'package:flutter/material.dart';

import 'habit_store.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

void main() {
  runApp(const Stress91App());
}

class Stress91App extends StatefulWidget {
  const Stress91App({super.key});

  @override
  State<Stress91App> createState() => _Stress91AppState();
}

class _Stress91AppState extends State<Stress91App> {
  final HabitStore _store = HabitStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 91',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeShell(store: _store),
    );
  }
}
