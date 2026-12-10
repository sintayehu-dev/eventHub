import 'package:go_router/go_router.dart';
import 'package:eventhub/core/router/route_name.dart';
import 'package:eventhub/core/presentation/main/staff_shell_page.dart';
import 'package:eventhub/features/staff/ticket_scanner/presentation/pages/staff_home_screen.dart';
import 'package:eventhub/features/staff/ticket_scanner/presentation/pages/qr_scanner_screen.dart';
import 'package:eventhub/features/staff/attendee_management/presentation/pages/staff_attendees_screen.dart';
import 'package:eventhub/features/staff/reports/presentation/pages/staff_reports_screen.dart';
import 'package:eventhub/features/staff/profile/presentation/pages/staff_profile_screen.dart';

List<RouteBase> staffRoutes() => [
    // STAFF ROUTES
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return StaffShellPage(navigationShell: navigationShell);
      },
      branches: [
        // Staff Scanner Branch (index 0)
        StatefulShellBranch(
          routes: [
            GoRoute(
              name: RouteName.staffScanner,
              path: '/staff/scanner',
              builder: (context, state) => const StaffHomeScreen(),
            ),
          ],
        ),
        // Staff Attendees Branch (index 1)
        StatefulShellBranch(
          routes: [
            GoRoute(
              name: RouteName.staffAttendees,
              path: '/staff/attendees',
              builder: (context, state) => const StaffAttendeesScreen(),
            ),
          ],
        ),
        // Staff Reports Branch (index 2)
        StatefulShellBranch(
          routes: [
            GoRoute(
              name: RouteName.staffReports,
              path: '/staff/reports',
              builder: (context, state) => const StaffReportsScreen(),
            ),
          ],
        ),
        // Staff Profile Branch (index 3)
        StatefulShellBranch(
          routes: [
            GoRoute(
              name: RouteName.staffProfile,
              path: '/staff/profile',
              builder: (context, state) => const StaffProfileScreen(),
            ),
          ],
        ),
      ],
    ),

    // QR Scanner Screen (separate from shell navigation)
    GoRoute(
      name: RouteName.qrScanner,
      path: '/staff/qr-scanner',
      builder: (context, state) {
        final eventId = state.uri.queryParameters['eventId'] ?? '';
        final eventTitle = state.uri.queryParameters['eventTitle'] ?? 'Event';
        return QRScannerScreen(
          eventId: eventId,
          eventTitle: eventTitle,
        );
      },
    ),
];
