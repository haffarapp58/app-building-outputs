import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme/app_theme.dart';

void main() => runApp(const Stress12App());

class Stress12App extends StatefulWidget {
  const Stress12App({super.key});

  @override
  State<Stress12App> createState() => _Stress12AppState();
}

class _Stress12AppState extends State<Stress12App> {
  late final HabitStore _store = HabitStore.seeded();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 12',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: HomeShell(store: _store),
    );
  }
}
