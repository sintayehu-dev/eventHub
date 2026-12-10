import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Bottom sheet-style panel: short guidance and two actions. Sized to its
/// content and padded for the system inset, so it can never overflow.
class ScannerControlsWidget extends StatelessWidget {
  final VoidCallback onReset;
  final VoidCallback onGoToDashboard;

  const ScannerControlsWidget({
    super.key,
    required this.onReset,
    required this.onGoToDashboard,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottom = MediaQuery.of(context).padding.bottom;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 20.h + bottom),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: scheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            'Align the ticket QR code in the frame',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          SizedBox(height: 4.h),
          Text(
            'Tickets are detected and validated automatically.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
          SizedBox(height: 18.h),
          Row(
            children: [
              Expanded(
                child: _Action(
                  icon: AppIcons.refresh,
                  label: 'Rescan',
                  filled: false,
                  onTap: onReset,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _Action(
                  icon: AppIcons.check,
                  label: 'Done',
                  filled: true,
                  onTap: onGoToDashboard,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final Object icon;
  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = filled ? scheme.primary : scheme.primaryContainer;
    final fg = filled ? scheme.onPrimary : scheme.primary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52.h,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(26.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIcon(icon, size: 18.sp, color: fg),
            SizedBox(width: 8.w),
            Text(label,
                style: theme.textTheme.titleSmall?.copyWith(color: fg)),
          ],
        ),
      ),
    );
  }
}
