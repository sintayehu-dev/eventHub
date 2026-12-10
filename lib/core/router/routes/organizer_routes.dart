import 'package:go_router/go_router.dart';
import 'package:eventhub/core/router/route_name.dart';
import 'package:eventhub/core/presentation/main/organizer_shell_page.dart';
import 'package:eventhub/features/organizer/event_management/presentation/pages/organizer_home_screen.dart';
import 'package:eventhub/features/organizer/event_management/presentation/pages/organizer_events_screen.dart';
import 'package:eventhub/features/organizer/analytics/presentation/pages/organizer_analytics_screen.dart';
import 'package:eventhub/features/organizer/event_management/presentation/pages/create_event_screen.dart';
import 'package:eventhub/features/organizer/event_management/presentation/pages/edit_event_screen.dart';
import 'package:eventhub/features/organizer/event_management/presentation/pages/organizer_event_detail_screen.dart';
import 'package:eventhub/features/organizer/attendee_management/presentation/pages/event_attendees_screen.dart';
import 'package:eventhub/features/organizer/attendee_management/presentation/pages/attendee_list_screen.dart';
import 'package:eventhub/features/organizer/profile/presentation/pages/organizer_profile_screen.dart';
import 'package:eventhub/features/organizer/event_management/domain/entities/event_entity.dart';

List<RouteBase> organizerRoutes() => [
    // ORGANIZER ROUTES
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return OrganizerShellPage(navigationShell: navigationShell);
      },
      branches: [
        // Organizer Home Branch (index 0)
        StatefulShellBranch(
          routes: [
            GoRoute(
              name: RouteName.organizerHome,
              path: '/organizer/home',
              builder: (context, state) => const OrganizerHomeScreen(),
            ),
          ],
        ),
        // Organizer Events Branch (index 1)
        StatefulShellBranch(
          routes: [
            GoRoute(
              name: RouteName.organizerEvents,
              path: '/organizer/events',
              builder: (context, state) => const OrganizerEventsScreen(),
            ),
          ],
        ),
        // Organizer Analytics Branch (index 2)
        StatefulShellBranch(
          routes: [
            GoRoute(
              name: RouteName.organizerAnalytics,
              path: '/organizer/analytics',
              builder: (context, state) => const OrganizerAnalyticsScreen(),
            ),
          ],
        ),
        // Organizer Profile Branch (index 3)
        StatefulShellBranch(
          routes: [
            GoRoute(
              name: RouteName.organizerProfile,
              path: '/organizer/profile',
              builder: (context, state) => const OrganizerProfileScreen(),
            ),
          ],
        ),
      ],
    ),

    // Create Event Screen
    GoRoute(
      name: RouteName.createEventScreen,
      path: '/organizer/create-event',
      builder: (context, state) => const CreateEventScreen(),
    ),

    // Edit Event Screen
    GoRoute(
      name: RouteName.editEventScreen,
      path: '/organizer/event/:eventId/edit',
      builder: (context, state) {
        final event = state.extra as EventEntity;
        return EditEventScreen(event: event);
      },
    ),

    // Event Attendees Screen
    GoRoute(
      name: RouteName.eventAttendees,
      path: '/organizer/event/:eventId/attendees',
      builder: (context, state) {
        final eventId = state.pathParameters['eventId']!;
        return EventAttendeesScreen(eventId: eventId);
      },
    ),

    // Organizer Event Detail Screen
    GoRoute(
      name: RouteName.organizerEventDetail,
      path: '/organizer/event/:eventId/details',
      builder: (context, state) {
        final eventId = state.pathParameters['eventId']!;
        return OrganizerEventDetailScreen(eventId: eventId);
      },
    ),

    // Attendee List Screen
    GoRoute(
      name: RouteName.attendeeList,
      path: '/organizer/event/:eventId/attendee-list',
      builder: (context, state) {
        final eventId = state.pathParameters['eventId']!;
        return AttendeeListScreen(eventId: eventId);
      },
    ),
];
