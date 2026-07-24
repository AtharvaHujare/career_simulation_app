import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';

class MainLayout extends StatefulWidget {
  final Widget child;
  const MainLayout({super.key, required this.child});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  final List<_NavItem> _items = const [
    _NavItem(icon: Icons.dashboard_rounded, label: 'Home', route: '/home'),
    _NavItem(icon: Icons.explore_rounded, label: 'Careers', route: '/careers'),
    _NavItem(icon: Icons.map_rounded, label: 'Roadmap', route: '/roadmap'),
    _NavItem(icon: Icons.chat_bubble_rounded, label: 'Mentor', route: '/mentor'),
    _NavItem(icon: Icons.person_rounded, label: 'Profile', route: '/profile'),
  ];

  void _onItemTapped(int index) {
    setState(() => _currentIndex = index);
    context.go(_items[index].route);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    // Use rail navigation for wide screens (tablet/desktop), bottom bar for mobile
    final isWide = screenWidth >= 600;

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              backgroundColor: AppTheme.surfaceDark,
              selectedIndex: _currentIndex,
              onDestinationSelected: _onItemTapped,
              labelType: NavigationRailLabelType.all,
              selectedIconTheme: const IconThemeData(color: AppTheme.primaryPurple),
              selectedLabelTextStyle: const TextStyle(color: AppTheme.primaryPurple, fontWeight: FontWeight.bold),
              unselectedIconTheme: const IconThemeData(color: Colors.white54),
              unselectedLabelTextStyle: const TextStyle(color: Colors.white54),
              destinations: _items.map((item) => NavigationRailDestination(
                icon: Icon(item.icon),
                label: Text(item.label),
              )).toList(),
            ),
            const VerticalDivider(width: 1, color: AppTheme.surfaceLight),
            Expanded(child: widget.child),
          ],
        ),
      );
    }

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.surfaceLight, width: 1)),
        ),
        child: SafeArea(
          child: BottomNavigationBar(
            backgroundColor: AppTheme.surfaceDark,
            type: BottomNavigationBarType.fixed,
            currentIndex: _currentIndex,
            selectedItemColor: AppTheme.primaryPurple,
            unselectedItemColor: Colors.white54,
            selectedFontSize: 11,
            unselectedFontSize: 10,
            iconSize: 22,
            onTap: _onItemTapped,
            items: _items
                .map((item) => BottomNavigationBarItem(
                      icon: Icon(item.icon),
                      label: item.label,
                    ))
                .toList(),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final String route;
  const _NavItem({required this.icon, required this.label, required this.route});
}
