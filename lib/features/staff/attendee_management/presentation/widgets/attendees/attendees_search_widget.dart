import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AttendeesSearchWidget extends StatelessWidget {
  final TextEditingController controller;
  final void Function(String) onSearch;

  const AttendeesSearchWidget({
    super.key,
    required this.controller,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(32.r);
    OutlineInputBorder none() =>
        OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none);

    return DecoratedBox(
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
      child: TextField(
        controller: controller,
        onChanged: onSearch,
        style: theme.textTheme.bodyMedium,
        decoration: InputDecoration(
          hintText: 'Search name, email or ticket ID',
          fillColor: scheme.surface,
          prefixIcon: Padding(
            padding: EdgeInsets.only(left: 6.w),
            child: AppIcon(AppIcons.search,
                size: 20.sp, color: scheme.onSurfaceVariant),
          ),
          border: none(),
          enabledBorder: none(),
          focusedBorder: none(),
        ),
      ),
    );
  }
}
