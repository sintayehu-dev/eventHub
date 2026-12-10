import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:eventhub/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:eventhub/features/staff/event_assignment/application/staff_event_assignment/bloc/staff_event_assignment_bloc.dart';
import 'package:eventhub/features/staff/event_assignment/domain/entities/staff_event_assignment_entity.dart';
import 'package:eventhub/features/staff/ticket_scanner/presentation/widgets/home/start_scanning_button.dart';

/// Main scan card: event chip, a white viewfinder tile with a QR mark, a short
/// instruction and the "Start scanning" button, all on the teal hero surface.
class ScannerFrameWidget extends StatelessWidget {
  final List<StaffEventAssignmentEntity> events;
  final StaffEventAssignmentEntity? selectedEvent;

  const ScannerFrameWidget({
    super.key,
    required this.events,
    required this.selectedEvent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(32.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          if (selectedEvent != null)
            _EventChip(event: selectedEvent!, events: events),
          SizedBox(height: 20.h),
          Container(
            width: 200.w,
            height: 200.w,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(32.r),
            ),
            child: Stack(
              children: [
                for (final corner in _Corner.values)
                  Positioned(
                    top: corner.isTop ? 18.w : null,
                    bottom: corner.isTop ? null : 18.w,
                    left: corner.isLeft ? 18.w : null,
                    right: corner.isLeft ? null : 18.w,
                    child: _Bracket(corner: corner),
                  ),
                Center(
                  child: AppIcon(
                    AppIcons.qr,
                    size: 72.sp,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 20.h),
          Text(
            'Scan guest tickets',
            style:
                theme.textTheme.titleLarge?.copyWith(color: AppColors.white),
          ),
          SizedBox(height: 6.h),
          Text(
            "Point the camera at a guest's QR code to check them in.",
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.white.withValues(alpha: 0.8),
            ),
          ),
          SizedBox(height: 22.h),
          StartScanningButton(selectedEvent: selectedEvent),
        ],
      ),
    );
  }
}

/// Shows the active event; opens a menu to switch when there are several.
class _EventChip extends StatelessWidget {
  const _EventChip({required this.event, required this.events});

  final StaffEventAssignmentEntity event;
  final List<StaffEventAssignmentEntity> events;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canSwitch = events.length > 1;

    final chip = Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7.w,
            height: 7.w,
            decoration: const BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 8.w),
          Flexible(
            child: Text(
              event.eventTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: AppColors.white),
            ),
          ),
          if (canSwitch) ...[
            SizedBox(width: 6.w),
            AppIcon(AppIcons.caretDown, size: 14.sp, color: AppColors.white),
          ],
        ],
      ),
    );

    if (!canSwitch) return chip;

    return PopupMenuButton<String>(
      tooltip: 'Switch event',
      offset: Offset(0, 44.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      onSelected: (eventId) {
        context.read<StaffEventAssignmentBloc>().add(
              StaffEventAssignmentEvent.selectEvent(eventId: eventId),
            );
      },
      itemBuilder: (context) => events
          .map(
            (e) => PopupMenuItem<String>(
              value: e.eventId,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.eventTitle, style: theme.textTheme.titleSmall),
                  Text(e.eventLocation, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          )
          .toList(),
      child: chip,
    );
  }
}

enum _Corner {
  topLeft(true, true),
  topRight(true, false),
  bottomLeft(false, true),
  bottomRight(false, false);

  const _Corner(this.isTop, this.isLeft);
  final bool isTop;
  final bool isLeft;
}

class _Bracket extends StatelessWidget {
  const _Bracket({required this.corner});

  final _Corner corner;

  @override
  Widget build(BuildContext context) {
    const side = BorderSide(color: AppColors.accent, width: 4);
    const none = BorderSide.none;
    return Container(
      width: 34.w,
      height: 34.w,
      decoration: BoxDecoration(
        border: Border(
          top: corner.isTop ? side : none,
          bottom: corner.isTop ? none : side,
          left: corner.isLeft ? side : none,
          right: corner.isLeft ? none : side,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(corner == _Corner.topLeft ? 12.r : 0),
          topRight: Radius.circular(corner == _Corner.topRight ? 12.r : 0),
          bottomLeft: Radius.circular(corner == _Corner.bottomLeft ? 12.r : 0),
          bottomRight:
              Radius.circular(corner == _Corner.bottomRight ? 12.r : 0),
        ),
      ),
    );
  }
}
