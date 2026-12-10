import 'package:eventhub/core/presentation/widgets/app_button.dart';
import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:eventhub/features/staff/event_assignment/domain/entities/staff_event_assignment_entity.dart';

class StartScanningButton extends StatelessWidget {
  final StaffEventAssignmentEntity? selectedEvent;

  const StartScanningButton({
    super.key,
    this.selectedEvent,
  });

  @override
  Widget build(BuildContext context) {
    final event = selectedEvent;
    return AppButton(
      label: 'Start scanning',
      icon: AppIcons.scan,
      variant: AppButtonVariant.accent,
      onPressed: event == null ? null : () => _startScanning(context, event),
    );
  }

  void _startScanning(BuildContext context, StaffEventAssignmentEntity event) {
    context.push(Uri(
      path: '/staff/qr-scanner',
      queryParameters: {
        'eventId': event.eventId,
        'eventTitle': event.eventTitle,
      },
    ).toString());
  }
}
