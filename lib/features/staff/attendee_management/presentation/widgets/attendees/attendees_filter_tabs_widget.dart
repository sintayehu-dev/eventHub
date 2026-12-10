import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:eventhub/features/staff/attendee_management/domain/entities/attendee_entity.dart';

/// Pill chips: All · Checked in · Waiting.
class AttendeesFilterTabsWidget extends StatelessWidget {
  final AttendeeStatus? selectedStatus;
  final void Function(AttendeeStatus?) onStatusFilter;

  const AttendeesFilterTabsWidget({
    super.key,
    required this.selectedStatus,
    required this.onStatusFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Chip(
          label: 'All',
          selected: selectedStatus == null,
          onTap: () => onStatusFilter(null),
        ),
        SizedBox(width: 8.w),
        _Chip(
          label: 'Checked in',
          selected: selectedStatus == AttendeeStatus.checkedIn,
          onTap: () => onStatusFilter(AttendeeStatus.checkedIn),
        ),
        SizedBox(width: 8.w),
        _Chip(
          label: 'Waiting',
          selected: selectedStatus == AttendeeStatus.registered,
          onTap: () => onStatusFilter(AttendeeStatus.registered),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : scheme.surface,
          borderRadius: BorderRadius.circular(22.r),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
