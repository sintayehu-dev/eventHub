import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:eventhub/core/router/route_name.dart';
import 'package:eventhub/features/attendee/ticket_purchase/domain/entities/ticket_entity.dart';
import 'package:eventhub/core/utils/app_helpers.dart';

class TicketDetailsActions extends StatelessWidget {
  final TicketEntity ticket;

  const TicketDetailsActions({
    super.key,
    required this.ticket,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _showQRCode(context),
            icon: const AppIcon(AppIcons.qr),
            label: const Text('Show QR Code'),
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.secondary,
              foregroundColor: colorScheme.onSecondary,
              padding: EdgeInsets.symmetric(vertical: 16.h),
              shape: const StadiumBorder(),
              elevation: 0,
            ),
          ),
        ),
        SizedBox(height: 12.h),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _shareTicket(context),
            icon: const AppIcon(AppIcons.share),
            label: const Text('Share Ticket'),
            style: OutlinedButton.styleFrom(
              foregroundColor: colorScheme.primary,
              side: BorderSide(color: colorScheme.outlineVariant, width: 1.5),
              padding: EdgeInsets.symmetric(vertical: 16.h),
              shape: const StadiumBorder(),
            ),
          ),
        ),
      ],
    );
  }

  void _showQRCode(BuildContext context) {
    context.pushNamed(
      RouteName.ticketQR,
      pathParameters: {'ticketId': ticket.id},
      extra: ticket,
    );
  }

  void _shareTicket(BuildContext context) {
    AppHelpers.showCheckFlash(context, 'Ticket sharing feature coming soon!');
  }
}
