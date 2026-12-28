import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_state.dart';
import 'core/theme.dart';
import 'screens/admin_login_screen.dart';
import 'screens/admin_shell.dart';
import 'screens/auth_screen.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';

void main() {
  runApp(const SodaBankApp());
}

class SodaBankApp extends StatefulWidget {
  const SodaBankApp({super.key});

  @override
  State<SodaBankApp> createState() => _SodaBankAppState();
}

class _SodaBankAppState extends State<SodaBankApp> {
  late final AppState _state;

  @override
  void initState() {
    super.initState();
    _state = AppState();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SODA BANK',
      debugShowCheckedModeBanner: false,
      theme: SodaTheme.light(),
      darkTheme: SodaTheme.dark(),
      themeMode: ThemeMode.system,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: _RootGate(state: _state),
    );
  }
}

class _RootGate extends StatelessWidget {
  final AppState state;

  const _RootGate({required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final Widget child;
        final String key;
        if (state.user != null) {
          key = 'user';
          child = MainShell(state: state);
        } else if (state.isAdminLoggedIn) {
          key = 'admin';
          child = AdminShell(state: state);
        } else {
          switch (state.stage) {
            case AuthStage.onboarding:
              key = 'onboarding';
              child = OnboardingScreen(state: state);
            case AuthStage.auth:
              key = 'auth';
              child = AuthScreen(state: state);
            case AuthStage.adminLogin:
              key = 'admin-login';
              child = AdminLoginScreen(state: state);
          }
        }

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          layoutBuilder: (currentChild, previousChildren) {
            return Stack(
              fit: StackFit.expand,
              children: [
                ...previousChildren,
                if (currentChild != null) currentChild,
              ],
            );
          },
          child: KeyedSubtree(key: ValueKey<String>(key), child: child),
        );
      },
    );
  }
}
