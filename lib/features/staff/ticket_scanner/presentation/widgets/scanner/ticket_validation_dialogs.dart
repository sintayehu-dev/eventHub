import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:eventhub/core/presentation/widgets/app_button.dart';
import 'package:eventhub/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:eventhub/features/staff/ticket_scanner/application/ticket_scanner/bloc/ticket_scanner_bloc.dart';
import 'package:eventhub/features/staff/ticket_scanner/domain/entities/check_in_entity.dart';
import 'package:eventhub/core/utils/app_helpers.dart';

class TicketValidationDialogs {
  static void showValidationResult(
    BuildContext context,
    TicketValidationResult result,
    String eventId,
    String staffId,
    VoidCallback onReset,
  ) {
    if (result.isValid) {
      _showValidTicketDialog(context, result, eventId, staffId, onReset);
    } else {
      _showInvalidTicketDialog(context, result, onReset);
    }
  }

  static void _showValidTicketDialog(
    BuildContext context,
    TicketValidationResult result,
    String eventId,
    String staffId,
    VoidCallback onReset,
  ) {
    // Store reference to the bloc before showing dialog
    final ticketScannerBloc = context.read<TicketScannerBloc>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _ResultDialog(
        icon: AppIcons.checkCircle,
        tone: AppColors.success,
        title: 'Valid ticket',
        subtitle: 'Ready to check in',
        rows: [
          if (result.ticketHolderName != null)
            ('Holder', result.ticketHolderName!),
          if (result.ticketTypeName != null) ('Ticket', result.ticketTypeName!),
          if (result.eventTitle != null) ('Event', result.eventTitle!),
        ],
        primaryLabel: 'Check in',
        primaryVariant: AppButtonVariant.accent,
        onPrimary: () {
          Navigator.of(dialogContext).pop();
          ticketScannerBloc.add(
            TicketScannerEvent.checkInTicket(
              ticketId: result.ticketId,
              eventId: eventId,
              staffId: staffId,
            ),
          );
        },
        secondaryLabel: 'Cancel',
        onSecondary: () {
          Navigator.of(dialogContext).pop();
          onReset();
        },
      ),
    );
  }

  static void _showInvalidTicketDialog(
    BuildContext context,
    TicketValidationResult result,
    VoidCallback onReset,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => _ResultDialog(
        icon: AppIcons.error,
        tone: AppColors.error,
        title: result.status.displayName,
        subtitle: result.errorMessage ?? result.status.description,
        rows: const [],
        primaryLabel: 'Scan next',
        primaryVariant: AppButtonVariant.primary,
        onPrimary: () {
          Navigator.of(dialogContext).pop();
          onReset();
        },
      ),
    );
  }

  static void showCheckInSuccess(
      BuildContext context, CheckInEntity checkIn, VoidCallback onReset) {
    AppHelpers.showSuccessSnackBar(context, 'Check-in successful!');
    onReset();
  }

  static void showCheckInFailed(
    BuildContext context,
    TicketValidationResult result,
    VoidCallback onReset,
  ) {
    _showInvalidTicketDialog(context, result, onReset);
  }

  static void showError(
      BuildContext context, String message, VoidCallback onReset) {
    AppHelpers.showErrorSnackBar(context, 'Error: $message');
    onReset();
  }
}

class _ResultDialog extends StatelessWidget {
  const _ResultDialog({
    required this.icon,
    required this.tone,
    required this.title,
    required this.subtitle,
    required this.rows,
    required this.primaryLabel,
    required this.primaryVariant,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final Object icon;
  final Color tone;
  final String title;
  final String subtitle;
  final List<(String, String)> rows;
  final String primaryLabel;
  final AppButtonVariant primaryVariant;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Dialog(
      backgroundColor: scheme.surface,
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32.r)),
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72.w,
              height: 72.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tone.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: AppIcon(icon, size: 34.sp, color: tone),
            ),
            SizedBox(height: 16.h),
            Text(title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge),
            SizedBox(height: 4.h),
            Text(subtitle,
                textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
            if (rows.isNotEmpty) ...[
              SizedBox(height: 18.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Column(
                  children: [
                    for (final r in rows)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 5.h),
                        child: Row(
                          children: [
                            Text(r.$1, style: theme.textTheme.bodySmall),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Text(
                                r.$2,
                                textAlign: TextAlign.end,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
            SizedBox(height: 22.h),
            AppButton(
                onPressed: onPrimary,
                label: primaryLabel,
                variant: primaryVariant),
            if (secondaryLabel != null) ...[
              SizedBox(height: 8.h),
              TextButton(
                onPressed: onSecondary,
                child: Text(secondaryLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
