import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:eventhub/core/theme/app_colors.dart';

class OrganizerHeader extends StatelessWidget {
  const OrganizerHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: AppIcon(
                AppIcons.ticket,
                color: AppColors.white,
                size: 20.sp,
              ),
            ),
            SizedBox(width: 12.w),
            Text('Ethio Events', style: theme.textTheme.titleLarge),
          ],
        ),
        Container(
          width: 42.w,
          height: 42.w,
          decoration: BoxDecoration(
            color: scheme.surface,
            shape: BoxShape.circle,
          ),
          child: AppIcon(
            AppIcons.bell,
            color: scheme.primary,
            size: 22.sp,
          ),
        ),
      ],
    );
  }
}
