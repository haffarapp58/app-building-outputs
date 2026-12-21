import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'habit_scope.dart';
import 'habit_store.dart';
import 'home_shell.dart';

class Stress35App extends StatefulWidget {
  const Stress35App({super.key, this.store});

  final HabitStore? store;

  @override
  State<Stress35App> createState() => _Stress35AppState();
}

class _Stress35AppState extends State<Stress35App> {
  late final HabitStore _store;
  late final bool _ownsStore;

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? HabitStore();
  }

  @override
  void dispose() {
    if (_ownsStore) {
      _store.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HabitScope(
      store: _store,
      child: MaterialApp(
        title: 'Stress 35',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        home: const HomeShell(),
      ),
    );
  }
}
