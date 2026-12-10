import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:eventhub/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AttendeesHeaderWidget extends StatelessWidget {
  final VoidCallback onRefresh;

  const AttendeesHeaderWidget({
    super.key,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Guest list', style: theme.textTheme.headlineSmall),
              SizedBox(height: 2.h),
              Text(
                'Everyone registered for this event',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: onRefresh,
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
