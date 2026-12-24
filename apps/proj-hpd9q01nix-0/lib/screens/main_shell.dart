import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/library_state.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'listen_screen.dart';
import 'shelves_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.state});

  final LibraryState state;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  String _selectedCategoryId = 'all';

  void _selectTab(int index) {
    if (index == _index) return;
    HapticFeedback.selectionClick();
    setState(() {
      _index = index;
    });
  }

  void _openCategory(String categoryId) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedCategoryId = categoryId;
      _index = 1;
    });
  }

  void _openLibrary() {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedCategoryId = 'all';
      _index = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop && _index != 0) {
          setState(() {
            _index = 0;
          });
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: <Widget>[
            HomeScreen(
              state: widget.state,
              onExplore: _openLibrary,
              onOpenCategory: _openCategory,
              onOpenListen: () => _selectTab(2),
              onOpenShelves: () => _selectTab(3),
            ),
            LibraryScreen(
              state: widget.state,
              selectedCategoryId: _selectedCategoryId,
              onCategoryChanged: (String categoryId) {
                setState(() {
                  _selectedCategoryId = categoryId;
                });
              },
            ),
            ListenScreen(state: widget.state),
            ShelvesScreen(
              state: widget.state,
              onExplore: _openLibrary,
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _selectTab,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'الرئيسية',
              tooltip: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.local_library_outlined),
              selectedIcon: Icon(Icons.local_library_rounded),
              label: 'المكتبة',
              tooltip: 'المكتبة',
            ),
            NavigationDestination(
              icon: Icon(Icons.headphones_outlined),
              selectedIcon: Icon(Icons.headphones_rounded),
              label: 'الاستماع',
              tooltip: 'الاستماع',
            ),
            NavigationDestination(
              icon: Icon(Icons.collections_bookmark_outlined),
              selectedIcon: Icon(Icons.collections_bookmark_rounded),
              label: 'رفوفي',
              tooltip: 'رفوفي',
            ),
          ],
        ),
      ),
    );
  }
}
