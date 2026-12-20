import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_state.dart';
import 'screens/favorites_screen.dart';
import 'screens/matches_screen.dart';
import 'screens/news_screen.dart';
import 'theme.dart';

class MatchesNewsApp extends StatefulWidget {
  const MatchesNewsApp({super.key});

  @override
  State<MatchesNewsApp> createState() => _MatchesNewsAppState();
}

class _MatchesNewsAppState extends State<MatchesNewsApp> {
  final AppState _state = AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: 'المباريات والأخبار',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        locale: const Locale('ar'),
        supportedLocales: const <Locale>[Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const AppShell(),
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  void _selectTab(int index) {
    if (_index == index) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  void _exploreMatches() {
    final AppState app = AppScope.of(context, listen: false);
    app.clearMatchFilters();
    _selectTab(0);
  }

  @override
  Widget build(BuildContext context) {
    final AppState app = AppScope.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final int savedTotal = app.savedTotal;

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          const MatchesScreen(),
          const NewsScreen(),
          FavoritesScreen(onExplore: _exploreMatches),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectTab,
        destinations: <Widget>[
          const NavigationDestination(
            icon: Icon(Icons.sports_soccer_outlined),
            selectedIcon: Icon(Icons.sports_soccer_rounded),
            label: 'المباريات',
          ),
          const NavigationDestination(
            icon: Icon(Icons.newspaper_outlined),
            selectedIcon: Icon(Icons.newspaper_rounded),
            label: 'الأخبار',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: savedTotal,
              isLabelVisible: savedTotal > 0,
              backgroundColor: scheme.tertiaryContainer,
              textColor: scheme.onTertiaryContainer,
              child: const Icon(Icons.bookmarks_outlined),
            ),
            selectedIcon: Badge.count(
              count: savedTotal,
              isLabelVisible: savedTotal > 0,
              backgroundColor: scheme.tertiaryContainer,
              textColor: scheme.onTertiaryContainer,
              child: const Icon(Icons.bookmarks_rounded),
            ),
            label: 'المفضلة',
          ),
        ],
      ),
    );
  }
}
