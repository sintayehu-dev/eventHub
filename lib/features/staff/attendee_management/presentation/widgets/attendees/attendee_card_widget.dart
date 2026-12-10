import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:eventhub/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:eventhub/features/staff/attendee_management/domain/entities/attendee_entity.dart';

class AttendeeCardWidget extends StatelessWidget {
  final AttendeeEntity attendee;
  final void Function(AttendeeEntity) onManualCheckIn;

  const AttendeeCardWidget({
    super.key,
    required this.attendee,
    required this.onManualCheckIn,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isCheckedIn = attendee.status == AttendeeStatus.checkedIn;
    final (statusColor, statusLabel) = _status(attendee.status);

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: AppColors.softShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isCheckedIn
                  ? AppColors.success.withValues(alpha: 0.14)
                  : scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: isCheckedIn
                ? AppIcon(AppIcons.check,
                    size: 22.sp,
                    color: AppColors.success,
                    weight: AppIconWeight.bold)
                : Text(
                    _initials(attendee.name),
                    style: theme.textTheme.titleSmall?.copyWith(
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
                Text(
                  attendee.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                SizedBox(height: 2.h),
                Text(
                  attendee.email.isEmpty ? 'No email' : attendee.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        attendee.ticketType,
                        style: theme.textTheme.labelMedium
                            ?.copyWith(color: scheme.primary),
                      ),
                    ),
                    if (isCheckedIn && attendee.checkInTime != null) ...[
                      SizedBox(width: 8.w),
                      Text(
                        _formatTime(attendee.checkInTime!),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          if (!isCheckedIn && attendee.status == AttendeeStatus.registered)
            GestureDetector(
              onTap: () => onManualCheckIn(attendee),
              child: Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  'Check in',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            )
          else
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Text(
                statusLabel,
                style: theme.textTheme.labelMedium
                    ?.copyWith(color: statusColor),
              ),
            ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  (Color, String) _status(AttendeeStatus status) {
    switch (status) {
      case AttendeeStatus.checkedIn:
        return (AppColors.success, 'Checked in');
      case AttendeeStatus.registered:
        return (AppColors.accentDark, 'Waiting');
      case AttendeeStatus.noShow:
        return (AppColors.error, 'No show');
      case AttendeeStatus.cancelled:
        return (AppColors.inkSoft, 'Cancelled');
    }
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }
}
