import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:eventhub/core/presentation/widgets/user_avatar.dart';
import 'package:eventhub/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:eventhub/core/di/dependancy_manager.dart';
import 'package:eventhub/features/auth/domain/user/user_service.dart';
import 'package:eventhub/features/staff/event_assignment/application/staff_event_assignment/bloc/staff_event_assignment_bloc.dart';

/// Greeting row for the scan home page.
class StaffHomeHeader extends StatelessWidget {
  final String staffId;

  const StaffHomeHeader({super.key, required this.staffId});

  String _firstName() {
    try {
      final name = getIt<UserService>().getCurrentUser()?.displayName?.trim();
      if (name != null && name.isNotEmpty) return name.split(' ').first;
    } catch (_) {
      // Fall back to a generic greeting.
    }
    return 'there';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = _firstName();

    return Row(
      children: [
        UserAvatar(name: name),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hello, $name', style: theme.textTheme.bodySmall),
              SizedBox(height: 2.h),
              Text('Entry control', style: theme.textTheme.titleMedium),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => context.read<StaffEventAssignmentBloc>().add(
                StaffEventAssignmentEvent.loadStaffEvents(staffId: staffId),
              ),
          child: Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: scheme.surface,
              shape: BoxShape.circle,
              boxShadow: AppColors.softShadow,
            ),
            child: Center(
              child: AppIcon(AppIcons.refresh,
                  size: 20.sp, color: scheme.onSurface),
            ),
          ),
        ),
      ],
    );
  }
}
