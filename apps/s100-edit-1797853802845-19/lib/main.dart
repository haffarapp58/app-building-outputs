import 'package:flutter/material.dart';

import 'screens/app_shell.dart';
import 'state/habit_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const Stress19App());
}

class Stress19App extends StatefulWidget {
  const Stress19App({super.key});

  @override
  State<Stress19App> createState() => _Stress19AppState();
}

class _Stress19AppState extends State<Stress19App> {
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
      title: 'Stress 19',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: AppShell(store: _store),
    );
  }
}
