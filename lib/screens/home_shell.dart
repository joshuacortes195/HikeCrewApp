import 'package:flutter/material.dart';

import 'all_hikes_screen.dart';
import 'my_hikes_screen.dart';
import 'profile_screen.dart';

// home frame with three tabs and the bottom nav
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  // week 2: after publishing, jumps to my hikes
  void _showMyHikes() => setState(() => _currentIndex = 1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // shows the picked tab, keeps the others alive
      body: IndexedStack(
        index: _currentIndex,
        children: [
          AllHikesScreen(onHikePublished: _showMyHikes),
          MyHikesScreen(onHikePublished: _showMyHikes),
          const ProfileScreen(),
        ],
      ),

      // bottom nav with all hikes, my hikes and profile
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.landscape_outlined),
            selectedIcon: Icon(Icons.landscape),
            label: 'All hikes',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today),
            label: 'My hikes',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
