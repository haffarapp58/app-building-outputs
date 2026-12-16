import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/lens_state.dart';
import 'theme/lens_theme.dart';

class LensFlowApp extends StatefulWidget {
  const LensFlowApp({super.key});

  @override
  State<LensFlowApp> createState() => _LensFlowAppState();
}

class _LensFlowAppState extends State<LensFlowApp> {
  late final LensState _state;

  @override
  void initState() {
    super.initState();
    _state = LensState()..start();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LensScope(
      state: _state,
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: _state.themeMode,
        builder: (BuildContext context, ThemeMode mode, Widget? child) {
          return MaterialApp(
            title: 'LensFlow',
            debugShowCheckedModeBanner: false,
            theme: LensTheme.light(),
            darkTheme: LensTheme.dark(),
            themeMode: mode,
            builder: (BuildContext context, Widget? appChild) {
              return Directionality(
                textDirection: TextDirection.rtl,
                child: appChild ?? const SizedBox.shrink(),
              );
            },
            home: const HomeShell(),
          );
        },
      ),
    );
  }
}
