import 'package:flutter/material.dart';

import 'screens/habit_shell.dart';
import 'theme/app_theme.dart';

class Stress37App extends StatelessWidget {
  const Stress37App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 37',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: const HabitShell(),
    );
  }
}
