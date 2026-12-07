import 'package:flutter/material.dart';
import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:go_router/go_router.dart';
import 'package:eventhub/core/widgets/floating_pill_navigation_bar.dart';

class AttendeeShellPage extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AttendeeShellPage({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: FloatingPillNavigationBar(
        navigationShell: navigationShell,
        items: const [
          PillNavItem(
            icon: AppIcons.home,
            activeIcon: AppIcons.home,
            label: 'Home',
          ),
          PillNavItem(
            icon: AppIcons.search,
            activeIcon: AppIcons.search,
            label: 'Explore',
          ),
          PillNavItem(
            icon: AppIcons.ticket,
            activeIcon: AppIcons.ticket,
            label: 'Tickets',
          ),
          PillNavItem(
            icon: AppIcons.user,
            activeIcon: AppIcons.user,
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
