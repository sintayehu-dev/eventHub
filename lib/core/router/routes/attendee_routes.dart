import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:eventhub/core/di/dependancy_manager.dart';
import 'package:eventhub/core/router/route_name.dart';
import 'package:eventhub/core/presentation/main/attendee_shell_page.dart';
import 'package:eventhub/features/attendee/event_discovery/presentation/pages/attendee_home_screen.dart';
import 'package:eventhub/features/attendee/event_discovery/presentation/pages/discover_screen.dart';
import 'package:eventhub/features/attendee/profile/presentation/pages/attendee_profile_screen.dart';
import 'package:eventhub/features/attendee/ticket_purchase/presentation/pages/ticket_selection_screen.dart';
import 'package:eventhub/features/attendee/ticket_purchase/presentation/pages/purchase_confirmation_screen.dart';
import 'package:eventhub/features/attendee/ticket_purchase/presentation/pages/purchase_success_screen.dart';
import 'package:eventhub/features/attendee/ticket_purchase/application/ticket_purchase/bloc/ticket_purchase_bloc.dart';
import 'package:eventhub/features/attendee/ticket_wallet/presentation/pages/ticket_wallet_screen.dart';
import 'package:eventhub/features/attendee/ticket_wallet/presentation/pages/ticket_details_screen.dart';
import 'package:eventhub/features/attendee/ticket_wallet/presentation/pages/ticket_qr_screen.dart';
import 'package:eventhub/features/attendee/ticket_wallet/application/ticket_wallet/bloc/ticket_wallet_bloc.dart';
import 'package:eventhub/features/attendee/event_discovery/domain/entities/event_discovery_entity.dart';
import 'package:eventhub/features/attendee/ticket_purchase/domain/entities/ticket_entity.dart';

List<RouteBase> attendeeRoutes() => [
    // ATTENDEE ROUTES
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AttendeeShellPage(navigationShell: navigationShell);
      },
      branches: [
        // Attendee Home Branch (index 0)
        StatefulShellBranch(
          routes: [
            GoRoute(
              name: RouteName.attendeeHome,
              path: '/attendee/home',
              builder: (context, state) => const AttendeeHomeScreen(),
            ),
          ],
        ),
        // Attendee Discover Branch (index 1)
        StatefulShellBranch(
          routes: [
            GoRoute(
              name: RouteName.attendeeDiscover,
              path: '/attendee/discover',
              builder: (context, state) => const DiscoverScreen(),
            ),
          ],
        ),
        // Attendee Tickets Branch (index 2)
        StatefulShellBranch(
          routes: [
            GoRoute(
              name: RouteName.ticketWallet,
              path: '/attendee/tickets',
              builder: (context, state) => BlocProvider(
                create: (_) => getIt<TicketWalletBloc>(),
                child: const TicketWalletScreen(),
              ),
            ),
          ],
        ),
        // Attendee Profile Branch (index 3)
        StatefulShellBranch(
          routes: [
            GoRoute(
              name: RouteName.attendeeProfile,
              path: '/attendee/profile',
              builder: (context, state) => const AttendeeProfileScreen(),
            ),
          ],
        ),
      ],
    ),

    // Legacy home route (redirect to attendee for now)
    GoRoute(
      name: RouteName.home,
      path: '/${RouteName.home}',
      redirect: (context, state) => '/attendee/home',
    ),

    // TICKET PURCHASE ROUTES
    GoRoute(
      name: RouteName.ticketSelection,
      path: '/ticket-selection',
      builder: (context, state) {
        final event = state.extra as EventDiscoveryEntity;
        return TicketSelectionScreen(event: event);
      },
    ),

    GoRoute(
      name: RouteName.purchaseConfirmation,
      path: '/purchase-confirmation',
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>;
        return BlocProvider(
          create: (_) => getIt<TicketPurchaseBloc>(),
          child: PurchaseConfirmationScreen(
            event: data['event'] as EventDiscoveryEntity,
            selectedTickets:
                data['selectedTickets'] as List<Map<String, dynamic>>,
            totalAmount: data['totalAmount'] as double,
          ),
        );
      },
    ),

    GoRoute(
      name: RouteName.purchaseSuccess,
      path: '/purchase-success',
      builder: (context, state) {
        final result = state.extra as PurchaseResult;
        return PurchaseSuccessScreen(purchaseResult: result);
      },
    ),

    GoRoute(
      name: RouteName.ticketDetails,
      path: '/ticket/:ticketId/details',
      builder: (context, state) {
        final ticket = state.extra as TicketEntity;
        return TicketDetailsScreen(ticket: ticket);
      },
    ),

    GoRoute(
      name: RouteName.ticketQR,
      path: '/ticket/:ticketId/qr',
      builder: (context, state) {
        final ticket = state.extra as TicketEntity;
        return TicketQRScreen(ticket: ticket);
      },
    ),
];
