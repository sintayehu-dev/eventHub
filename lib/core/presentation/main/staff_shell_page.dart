import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:eventhub/core/di/dependancy_manager.dart';
import 'package:eventhub/features/auth/domain/user/user_service.dart';
import 'package:eventhub/features/staff/event_assignment/application/staff_event_assignment/bloc/staff_event_assignment_bloc.dart';
import 'package:eventhub/core/widgets/floating_pill_navigation_bar.dart';

class StaffShellPage extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const StaffShellPage({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context) {
    final userService = getIt<UserService>();
    final currentUser = userService.getCurrentUser()!;

    return BlocProvider(
      create: (context) => getIt<StaffEventAssignmentBloc>()
        ..add(StaffEventAssignmentEvent.loadStaffEvents(
            staffId: currentUser.uid)),
      child: Scaffold(
        extendBody: true,
        body: navigationShell,
        bottomNavigationBar: FloatingPillNavigationBar(
          navigationShell: navigationShell,
          items: const [
            PillNavItem(
              icon: AppIcons.scan,
              activeIcon: AppIcons.scan,
              label: 'Scan',
            ),
            PillNavItem(
              icon: AppIcons.users,
              activeIcon: AppIcons.users,
              label: 'Guests',
            ),
            PillNavItem(
              icon: AppIcons.user,
              activeIcon: AppIcons.user,
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
