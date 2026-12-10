import 'package:eventhub/core/presentation/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OrganizerWelcomeSection extends StatelessWidget {
  final String organizerName;

  const OrganizerWelcomeSection({
    super.key,
    required this.organizerName,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final firstName = organizerName.trim().split(' ').first;

    return Row(
      children: [
        UserAvatar(name: organizerName),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hello, $firstName', style: theme.textTheme.bodySmall),
              SizedBox(height: 2.h),
              Text('Your dashboard', style: theme.textTheme.titleMedium),
            ],
          ),
        ),
      ],
    );
  }
}
