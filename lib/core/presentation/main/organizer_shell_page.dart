import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:eventhub/core/widgets/floating_pill_navigation_bar.dart';

class OrganizerShellPage extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const OrganizerShellPage({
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
            icon: AppIcons.event,
            activeIcon: AppIcons.event,
            label: 'Events',
          ),
          PillNavItem(
            icon: AppIcons.chartLineUp,
            activeIcon: AppIcons.chartLineUp,
            label: 'Insights',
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
