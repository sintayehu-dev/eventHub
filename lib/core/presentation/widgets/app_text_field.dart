import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:eventhub/core/widgets/app_validation_error_widget.dart';

/// Soft, borderless field with a label above it. Colors and radius come from
/// the theme's [InputDecorationTheme].
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.hintText,
    this.controller,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.onChanged,
    this.errorText,
    this.trailingLabel,
  });

  final String label;
  final String hintText;
  final TextEditingController? controller;
  final Object? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final String? errorText;

  /// Optional widget shown on the label row, e.g. "Forgot password?".
  final Widget? trailingLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(32);
    final t = theme.inputDecorationTheme;
    InputBorder? round(InputBorder? b) =>
        b is OutlineInputBorder ? b.copyWith(borderRadius: radius) : b;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: theme.textTheme.labelMedium),
            if (trailingLabel != null) trailingLabel!,
          ],
        ),
        SizedBox(height: 8.h),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextFormField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            onChanged: onChanged,
            style: theme.textTheme.bodyLarge,
            decoration: InputDecoration(
              fillColor: theme.colorScheme.surface,
              border: round(t.border),
              enabledBorder: round(t.enabledBorder),
              focusedBorder: round(t.focusedBorder),
              errorBorder: round(t.errorBorder),
              focusedErrorBorder: round(t.focusedErrorBorder),
              hintText: hintText,
              hintStyle: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant
                    .withValues(alpha: 0.55),
              ),
              prefixIcon:
                  prefixIcon == null ? null : AppIcon(prefixIcon!, size: 20.sp),
              suffixIcon: suffixIcon,
            ),
          ),
        ),
        if (errorText != null && errorText!.isNotEmpty)
          AppValidationErrorWidget(errorMessage: errorText),
      ],
    );
  }
}
