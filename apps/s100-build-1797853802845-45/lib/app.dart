import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'theme/app_theme.dart';

class Stress45App extends StatelessWidget {
  const Stress45App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 45',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const HomeShell(),
    );
  }
}
