import 'package:eventhub/core/presentation/widgets/app_back_button.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';

class EditEventHeader extends StatelessWidget {
  final bool hasChanges;
  final VoidCallback onBack;
  final VoidCallback onSave;

  const EditEventHeader({
    super.key,
    required this.hasChanges,
    required this.onBack,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leadingWidth: 64.w,
      leading: Padding(
        padding: EdgeInsets.only(left: 20.w),
        child: Center(child: AppBackButton(onPressed: onBack)),
      ),
      title: Text(
        'Edit Event',
        style: theme.textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        if (hasChanges)
          TextButton(
            onPressed: onSave,
            child: Text(
              'Save',
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}
