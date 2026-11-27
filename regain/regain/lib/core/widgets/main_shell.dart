import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/home/screens/home_screen.dart';
import '../../features/map/screens/map_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/rewards/screens/rewards_screen.dart';
import '../providers/nav_provider.dart';
import '../routes/app_routes.dart';
import 'bottom_nav_bar.dart';

class MainShell
    extends StatelessWidget {
  const MainShell({super.key});

  static const List<Widget> _pages = [
    HomeScreen(),
    MapScreen(),
    RewardsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final nav =
        context.watch<NavProvider>();
    return Scaffold(
      body: IndexedStack(
          index: nav.currentIndex,
          children: _pages),
      bottomNavigationBar: nav
                  .currentIndex ==
              1
          ? null
          : BottomNavBar(
              currentIndex:
                  nav.currentIndex,
              onTap: nav.setIndex,
              onScanTap: () =>
                  Navigator.pushNamed(
                      context,
                      AppRoutes.scan),
            ),
    );
  }
}
