import 'package:flutter/material.dart';

import 'screens/root_shell.dart';
import 'state/habit_scope.dart';
import 'state/habit_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(Stress75App(store: HabitStore()));
}

class Stress75App extends StatelessWidget {
  const Stress75App({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return HabitScope(
      store: store,
      child: MaterialApp(
        title: 'Stress 75',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        home: const RootShell(),
      ),
    );
  }
}
