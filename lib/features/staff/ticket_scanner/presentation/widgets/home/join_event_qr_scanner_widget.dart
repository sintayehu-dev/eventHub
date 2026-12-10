import 'package:eventhub/core/presentation/widgets/app_button.dart';
import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:eventhub/core/theme/app_colors.dart';
import 'package:eventhub/core/widgets/spinkit_loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:eventhub/core/di/dependancy_manager.dart';
import 'package:eventhub/core/utils/app_helpers.dart';
import 'package:eventhub/features/auth/domain/user/user_service.dart';
import 'package:eventhub/features/staff/ticket_scanner/domain/services/staff_qr_scanner_service.dart';
import 'package:eventhub/features/staff/ticket_scanner/presentation/pages/qr_scanner_screen.dart';

class JoinEventQRScannerWidget extends StatelessWidget {
  const JoinEventQRScannerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(28.r),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: AppIcon(AppIcons.qr, color: scheme.primary, size: 24.sp),
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Join an event', style: theme.textTheme.titleMedium),
                    SizedBox(height: 2.h),
                    Text("Scan the organizer's invite code",
                        style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 18.h),
          AppButton(
            label: 'Scan invite code',
            icon: AppIcons.scan,
            variant: AppButtonVariant.accent,
            onPressed: () => _scanQRCode(context),
          ),
        ],
      ),
    );
  }

  void _scanQRCode(BuildContext context) async {
    try {
      // Navigate to QR scanner screen with staff join mode
      final result = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (context) => const QRScannerScreen(
            mode: QRScannerMode.staffJoin,
          ),
        ),
      );

      if (result != null && context.mounted) {
        await _processStaffQRCode(context, result);
      }
    } catch (e) {
      if (context.mounted) {
        AppHelpers.showErrorSnackBar(context, 'Failed to scan QR code: $e');
      }
    }
  }

  Future<void> _processStaffQRCode(BuildContext context, String qrCodeData) async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: SpinKitLoadingWidget(color: AppColors.accent),
        ),
      );

      final userService = getIt<UserService>();
      final staffQRService = getIt<StaffQRScannerService>();
      final currentUser = userService.getCurrentUser()!;

      final result = await staffQRService.scanStaffQRCode(
        qrCodeData: qrCodeData,
        staffUserId: currentUser.uid,
      );

      // Close loading dialog
      if (context.mounted) {
        Navigator.pop(context);
      }

      result.fold(
        (failure) {
          if (context.mounted) {
            AppHelpers.showErrorSnackBar(context, failure.toString());
          }
        },
        (joinResult) {
          if (context.mounted) {
            _showJoinSuccessDialog(context, joinResult);
          }
        },
      );
    } catch (e) {
      // Close loading dialog
      if (context.mounted) {
        Navigator.pop(context);
        AppHelpers.showErrorSnackBar(context, 'Failed to join event: $e');
      }
    }
  }

  void _showJoinSuccessDialog(BuildContext context, dynamic joinResult) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: scheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64.w,
                height: 64.w,
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: AppIcon(AppIcons.checkCircle,
                      color: AppColors.success,
                      size: 34.sp,
                      weight: AppIconWeight.fill),
                ),
              ),
              SizedBox(height: 16.h),
              Text("You're in!", style: theme.textTheme.titleLarge),
              SizedBox(height: 6.h),
              Text(
                'You have joined this event as a staff member.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              SizedBox(height: 18.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(18.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${joinResult.eventTitle}',
                        style: theme.textTheme.titleSmall),
                    SizedBox(height: 2.h),
                    Text('Role: ${joinResult.role}',
                        style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              SizedBox(height: 20.h),
              AppButton(
                label: 'Continue',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum QRScannerMode {
  ticketScan,
  staffJoin,
}