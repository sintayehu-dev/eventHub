import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:eventhub/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:eventhub/core/di/dependancy_manager.dart';
import 'package:eventhub/features/auth/domain/user/user_service.dart';
import 'package:eventhub/features/staff/event_assignment/application/staff_event_assignment/bloc/staff_event_assignment_bloc.dart';
import 'package:eventhub/features/staff/event_assignment/domain/entities/staff_event_assignment_entity.dart';

/// Greeting row for the scan home page.
class StaffHomeHeader extends StatelessWidget {
  final String staffId;
  final List<StaffEventAssignmentEntity> events;
  final StaffEventAssignmentEntity? selectedEvent;

  const StaffHomeHeader({
    super.key,
    required this.staffId,
    required this.events,
    this.selectedEvent,
  });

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Text(
                name.characters.first.toUpperCase(),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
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
            _RoundAction(
              icon: AppIcons.refresh,
              onTap: () => context.read<StaffEventAssignmentBloc>().add(
                    StaffEventAssignmentEvent.loadStaffEvents(
                        staffId: staffId),
                  ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({required this.icon, required this.onTap});

  final Object icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44.w,
        height: 44.w,
        decoration: BoxDecoration(
          color: scheme.surface,
          shape: BoxShape.circle,
          boxShadow: AppColors.softShadow,
        ),
        child: Center(
          child: AppIcon(icon, size: 20.sp, color: scheme.onSurface),
        ),
      ),
    );
  }
}
