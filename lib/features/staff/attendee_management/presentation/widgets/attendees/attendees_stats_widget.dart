import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:eventhub/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:eventhub/features/staff/attendee_management/domain/entities/attendee_entity.dart';

/// Check-in progress: one headline number with a progress bar, and the
/// checked-in / waiting split underneath.
class AttendeesStatsWidget extends StatelessWidget {
  final AttendeeStats stats;

  const AttendeesStatsWidget({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = stats.totalRegistered;
    final waiting = (total - stats.checkedIn).clamp(0, total);
    final progress = total == 0 ? 0.0 : stats.checkedIn / total;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(28.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.2),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${stats.checkedIn}',
                style: theme.textTheme.displaySmall
                    ?.copyWith(color: AppColors.white, height: 1),
              ),
              SizedBox(width: 6.w),
              Padding(
                padding: EdgeInsets.only(bottom: 4.h),
                child: Text(
                  'of $total checked in',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.white.withValues(alpha: 0.8),
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Text(
                  '${(progress * 100).round()}%',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8.h,
              backgroundColor: AppColors.white.withValues(alpha: 0.16),
              valueColor: const AlwaysStoppedAnimation(AppColors.accent),
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: _Mini(
                  icon: AppIcons.checkCircle,
                  label: 'Checked in',
                  value: stats.checkedIn,
                  tint: scheme.surface,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _Mini(
                  icon: AppIcons.pending,
                  label: 'Waiting',
                  value: waiting,
                  tint: scheme.surface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Mini extends StatelessWidget {
  const _Mini({
    required this.icon,
    required this.label,
    required this.value,
    required this.tint,
  });

  final Object icon;
  final String label;
  final int value;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Row(
        children: [
          AppIcon(icon, size: 18.sp, color: AppColors.white),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: AppColors.white.withValues(alpha: 0.85),
              ),
            ),
          ),
          Text(
            '$value',
            style: theme.textTheme.titleSmall?.copyWith(color: AppColors.white),
          ),
        ],
      ),
    );
  }
}
