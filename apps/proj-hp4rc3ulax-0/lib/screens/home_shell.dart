import 'package:flutter/material.dart';

import '../state/lens_state.dart';
import '../widgets/compose_sheet.dart';
import '../widgets/nav_bar.dart';
import 'explore_screen.dart';
import 'feed_screen.dart';
import 'profile_screen.dart';
import 'reels_screen.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final LensState state = LensScope.of(context);
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: state.tabIndex,
        children: const <Widget>[
          FeedScreen(),
          ReelsScreen(),
          ExploreScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: LensNavBar(
        currentIndex: state.tabIndex,
        onSelect: state.setTab,
        onCreate: () => showComposeSheet(context),
      ),
    );
  }
}
