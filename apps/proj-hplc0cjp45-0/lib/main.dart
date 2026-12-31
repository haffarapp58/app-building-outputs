import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_state.dart';
import 'screens/dashboard_screen.dart';
import 'screens/products_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/sales_screen.dart';
import 'theme.dart';

void main() {
  runApp(const DukkanApp());
}

class DukkanApp extends StatefulWidget {
  const DukkanApp({super.key});

  @override
  State<DukkanApp> createState() => _DukkanAppState();
}

class _DukkanAppState extends State<DukkanApp> {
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
      title: 'دكان بلس',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: ListenableBuilder(
        listenable: _state,
        builder: (context, child) => _AppShell(state: _state),
      ),
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell({required this.state});

  final AppState state;

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  int _index = 0;

  void _goTo(int index) {
    if (_index == index) return;
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return Scaffold(
      body: state.loading
          ? const _LoadingSkeleton()
          : IndexedStack(
              index: _index,
              children: <Widget>[
                DashboardScreen(
                  state: state,
                  onOpenProducts: () => _goTo(1),
                  onOpenSales: () => _goTo(2),
                ),
                ProductsScreen(state: state),
                SalesScreen(state: state, onOpenProducts: () => _goTo(1)),
                ReportsScreen(state: state, onOpenProducts: () => _goTo(1)),
              ],
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goTo,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2_rounded),
            label: 'المنتجات',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'المبيعات',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'التقارير',
          ),
        ],
      ),
    );
  }
}

class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          const SliverAppBar.large(title: Text('دكان بلس')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            sliver: SliverList.list(
              children: <Widget>[
                Text(
                  'جارٍ تجهيز الدكان...',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                const _SkeletonBox(height: 176, radius: 20),
                const SizedBox(height: 12),
                const Row(
                  children: <Widget>[
                    Expanded(child: _SkeletonBox(height: 52, radius: 26)),
                    SizedBox(width: 8),
                    Expanded(child: _SkeletonBox(height: 52, radius: 26)),
                  ],
                ),
                const SizedBox(height: 24),
                const Row(
                  children: <Widget>[
                    _SkeletonBox(width: 150, height: 22, radius: 8),
                    Spacer(),
                    _SkeletonBox(width: 72, height: 18, radius: 8),
                  ],
                ),
                const SizedBox(height: 12),
                const _SkeletonBox(height: 124, radius: 18),
                const SizedBox(height: 24),
                const Row(
                  children: <Widget>[
                    _SkeletonBox(width: 130, height: 22, radius: 8),
                    Spacer(),
                    _SkeletonBox(width: 72, height: 18, radius: 8),
                  ],
                ),
                const SizedBox(height: 12),
                const _SkeletonBox(height: 156, radius: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({this.width, required this.height, this.radius = 12});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
