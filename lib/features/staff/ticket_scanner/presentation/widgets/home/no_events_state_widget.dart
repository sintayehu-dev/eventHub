import 'package:eventhub/core/presentation/widgets/app_button.dart';
import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:eventhub/core/theme/app_colors.dart';
import 'package:eventhub/core/widgets/floating_pill_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:eventhub/features/staff/event_assignment/application/staff_event_assignment/bloc/staff_event_assignment_bloc.dart';
import 'package:eventhub/features/staff/ticket_scanner/presentation/widgets/home/join_event_qr_scanner_widget.dart';

/// Shown when the staff member has no event yet. Offers the two ways forward:
/// scan an organizer's invite code, or wait for an assignment and refresh.
class NoEventsStateWidget extends StatelessWidget {
  final String staffId;

  const NoEventsStateWidget({
    super.key,
    required this.staffId,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20.w,
        16.h,
        20.w,
        FloatingPillNavigationBar.clearance(context),
      ),
      child: Column(
        children: [
          // Hero: soft teal card with a calendar mark.
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(24.w, 32.h, 24.w, 28.h),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(32.r),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryDark.withValues(alpha: 0.22),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 76.w,
                  height: 76.w,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: AppIcon(
                      AppIcons.calendarCheck,
                      size: 36.sp,
                      color: AppColors.accent,
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
                Text(
                  'No event yet',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(color: AppColors.white),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Once an organizer assigns you to an event, you can start '
                  'checking guests in from here.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.white.withValues(alpha: 0.82),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 20.h),
          const JoinEventQRScannerWidget(),
          SizedBox(height: 20.h),
          AppButton(
            label: 'Check for assignments',
            icon: AppIcons.refresh,
            variant: AppButtonVariant.soft,
            onPressed: () => context.read<StaffEventAssignmentBloc>().add(
                  StaffEventAssignmentEvent.loadStaffEvents(staffId: staffId),
                ),
          ),
          SizedBox(height: 16.h),
          Text(
            'Ask your event organizer to assign you, or use their invite code.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
