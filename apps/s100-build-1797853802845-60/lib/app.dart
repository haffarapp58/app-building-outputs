import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme.dart';

class Stress60App extends StatelessWidget {
  const Stress60App({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 60',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: ThemeMode.system,
      home: HomeShell(store: store),
    );
  }
}
