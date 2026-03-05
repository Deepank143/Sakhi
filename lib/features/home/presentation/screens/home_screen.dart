import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/providers/user_provider.dart';
import '../../../../core/theme/cultural_icons.dart';

/// Home screen with bottom navigation shell
class HomeScreen extends ConsumerStatefulWidget {
  final Widget child;

  const HomeScreen({super.key, required this.child});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;

  final List<_NavItem> _navItems = [
    _NavItem(
      iconWidget: CulturalIcons.lotus(color: Colors.grey),
      activeIconWidget: CulturalIcons.lotus(),
      label: 'Cycle',
      path: '/home',
    ),
    _NavItem(
      iconWidget: CulturalIcons.diya(color: Colors.grey),
      activeIconWidget: CulturalIcons.diya(),
      label: 'Mood',
      path: '/mental',
    ),
    _NavItem(
      icon: Icons.child_care_outlined,
      activeIcon: Icons.child_care,
      label: 'Pregnancy',
      path: '/pregnancy',
    ),
    _NavItem(
      icon: Icons.people_outline,
      activeIcon: Icons.people,
      label: 'Community',
      path: '/community',
    ),
    _NavItem(
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      label: 'Profile',
      path: '/profile',
    ),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateIndexFromPath();
  }

  void _updateIndexFromPath() {
    final location = GoRouterState.of(context).uri.path;
    int newIndex = 0;

    if (location.startsWith('/mental')) {
      newIndex = 1;
    } else if (location.startsWith('/pregnancy')) {
      newIndex = 2;
    } else if (location.startsWith('/community')) {
      newIndex = 3;
    } else if (location.startsWith('/profile')) {
      newIndex = 4;
    }

    if (newIndex != _currentIndex) {
      setState(() => _currentIndex = newIndex);
    }
  }

  void _onNavTap(int index) {
    if (index != _currentIndex) {
      context.go(_navItems[index].path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedGoals = ref.watch(userProfileProvider).selectedGoals;

    // Filter nav items based on selected goals
    final visibleItems = <int, _NavItem>{};
    visibleItems[0] = _navItems[0]; // Cycle always visible

    if (selectedGoals.contains('mental')) {
      visibleItems[1] = _navItems[1];
    }
    if (selectedGoals.contains('pregnancy')) {
      visibleItems[2] = _navItems[2];
    }
    visibleItems[3] = _navItems[3]; // Community always visible
    visibleItems[4] = _navItems[4]; // Profile always visible

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _getVisibleIndex(_currentIndex, visibleItems),
          onDestinationSelected: (index) {
            final actualIndex = visibleItems.keys.toList()[index];
            _onNavTap(actualIndex);
          },
          destinations: visibleItems.values.map((item) {
            return NavigationDestination(
              icon: item.iconWidget ?? Icon(item.icon),
              selectedIcon: item.activeIconWidget ?? Icon(item.activeIcon),
              label: item.label,
            );
          }).toList(),
        ),
      ),
    );
  }

  int _getVisibleIndex(int actualIndex, Map<int, _NavItem> visibleItems) {
    final keys = visibleItems.keys.toList();
    final visibleIndex = keys.indexOf(actualIndex);
    return visibleIndex >= 0 ? visibleIndex : 0;
  }
}

class _NavItem {
  final IconData? icon;
  final IconData? activeIcon;
  final Widget? iconWidget;
  final Widget? activeIconWidget;
  final String label;
  final String path;

  _NavItem({
    this.icon,
    this.activeIcon,
    this.iconWidget,
    this.activeIconWidget,
    required this.label,
    required this.path,
  });
}
