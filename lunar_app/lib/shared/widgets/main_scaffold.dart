// lib/shared/widgets/main_scaffold.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';

class MainScaffold extends StatelessWidget {
  final Widget child;
  const MainScaffold({super.key, required this.child});

  int _locationToIndex(String location) {
    if (location.startsWith('/catalogue')) return 1;
    if (location.startsWith('/orders'))    return 2;
    if (location.startsWith('/profile'))   return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location =
        GoRouterState.of(context).matchedLocation;
    final bottomPadding =
        MediaQuery.of(context).padding.bottom;
    final currentIndex = _locationToIndex(location);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          border: const Border(
              top: BorderSide(color: AppColors.divider, width: 1)),
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withValues(alpha: 0.08),
              blurRadius: 16, offset: const Offset(0, -4)),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomPadding),
          child: BottomNavigationBar(
            currentIndex: currentIndex,
            backgroundColor: Colors.transparent,
            elevation: 0,
            onTap: (idx) {
              switch (idx) {
                case 0: context.go('/home');      break;
                case 1: context.go('/catalogue'); break;
                case 2: context.go('/orders');    break;
                case 3: context.go('/profile');   break;
              }
            },
            items: [
              _navItem(Icons.home_outlined,  Icons.home,
                  'Home',      0 == currentIndex),
              _navItem(Icons.diamond_outlined, Icons.diamond,
                  'Catalogue', 1 == currentIndex),
              _navItem(Icons.receipt_long_outlined, Icons.receipt_long,
                  'Orders',    2 == currentIndex),
              _navItem(Icons.person_outline, Icons.person,
                  'Profile',   3 == currentIndex),
            ],
          ),
        ),
      ),
    );
  }

  BottomNavigationBarItem _navItem(
    IconData outlinedIcon,
    IconData filledIcon,
    String label,
    bool isSelected,
  ) {
    return BottomNavigationBarItem(
      icon: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 14, vertical: 5),
        decoration: isSelected
            ? BoxDecoration(
                color: AppColors.bgAccent,
                borderRadius: BorderRadius.circular(20))
            : null,
        child: Icon(outlinedIcon),
      ),
      activeIcon: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 14, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.bgAccent,
          borderRadius: BorderRadius.circular(20)),
        child: Icon(filledIcon),
      ),
      label: label,
    );
  }
}
