import 'package:go_router/go_router.dart';
import 'package:eventhub/core/config/app_flavor.dart';
import 'package:eventhub/core/navigation/navigation_service.dart';
import 'package:eventhub/core/router/route_name.dart';
import 'package:eventhub/core/router/routes/attendee_routes.dart';
import 'package:eventhub/core/router/routes/common_routes.dart';
import 'package:eventhub/core/router/routes/organizer_routes.dart';
import 'package:eventhub/core/router/routes/staff_routes.dart';

/// Builds the router for the current build. A dedicated role app only gets
/// its own role's routes (plus the shared auth/event routes); the all-in-one
/// build (no role) gets everything.
GoRouter buildRouter(AppRole? role) => GoRouter(
      navigatorKey: NavigationService.navigatorKey,
      initialLocation: '/${RouteName.splash}',
      routes: [
        ...commonRoutes(),
        if (role == null || role == AppRole.attendee) ...attendeeRoutes(),
        if (role == null || role == AppRole.organizer) ...organizerRoutes(),
        if (role == null || role == AppRole.staff) ...staffRoutes(),
      ],
    );

/// Lazily created on first use, i.e. after `AppFlavor.role` has been set.
final GoRouter router = buildRouter(AppFlavor.role);
