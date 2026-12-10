import 'package:go_router/go_router.dart';
import 'package:eventhub/core/router/route_name.dart';
import 'package:eventhub/features/auth/presentation/pages/sign_in/sign_in_screen.dart';
import 'package:eventhub/features/auth/presentation/pages/sign_up/sign_up_screen.dart';
import 'package:eventhub/features/auth/presentation/pages/role_selection/role_selection_screen.dart';
import 'package:eventhub/features/auth/presentation/pages/onboarding/onboarding_screen.dart';
import 'package:eventhub/features/auth/presentation/pages/terms/terms_and_conditions_screen.dart';
import 'package:eventhub/features/auth/presentation/pages/privacy_policy/privacy_policy_screen.dart';
import 'package:eventhub/features/auth/presentation/pages/about/about_screen.dart';
import 'package:eventhub/features/auth/presentation/pages/splash/splash_screen.dart';
import 'package:eventhub/features/auth/presentation/providers/auth_providers.dart';
import 'package:eventhub/features/shared/event_details/presentation/pages/event_detail_screen.dart';

List<RouteBase> commonRoutes() => [
    // Splash
    GoRoute(
      name: RouteName.splash,
      path: '/${RouteName.splash}',
      builder: (context, state) => const SplashPage(),
    ),

    // Onboarding
    GoRoute(
      name: RouteName.onboarding,
      path: '/${RouteName.onboarding}',
      builder: (context, state) => const OnboardingPage(),
    ),

    // Sign Up
    GoRoute(
      name: RouteName.registrationScreen,
      path: '/${RouteName.registrationScreen}',
      builder: (context, state) => const AuthProviders(
        child: SignUpScreen(),
      ),
    ),

    // Sign Up (alternative route)
    GoRoute(
      name: RouteName.signUp,
      path: '/${RouteName.signUp}',
      builder: (context, state) => const AuthProviders(
        child: SignUpScreen(),
      ),
    ),

    // Sign In
    GoRoute(
      name: RouteName.login,
      path: '/${RouteName.login}',
      builder: (context, state) => const AuthProviders(
        child: SignInScreen(),
      ),
    ),

    // Sign In (alternative route)
    GoRoute(
      name: RouteName.signIn,
      path: '/${RouteName.signIn}',
      builder: (context, state) => const AuthProviders(
        child: SignInScreen(),
      ),
    ),

    // Role Selection
    GoRoute(
      name: RouteName.roleSelection,
      path: '/${RouteName.roleSelection}',
      builder: (context, state) => const AuthProviders(
        child: RoleSelectionScreen(),
      ),
    ),

    // Terms and Conditions
    GoRoute(
      name: RouteName.termsAndConditionsScreen,
      path: '/${RouteName.termsAndConditionsScreen}',
      builder: (context, state) => const TermsAndConditionsScreen(),
    ),

    // Terms (alternative route)
    GoRoute(
      name: RouteName.terms,
      path: '/${RouteName.terms}',
      builder: (context, state) => const TermsAndConditionsScreen(),
    ),

    // Privacy Policy
    GoRoute(
      name: RouteName.privacyPolicy,
      path: '/${RouteName.privacyPolicy}',
      builder: (context, state) => const PrivacyPolicyScreen(),
    ),

    // About
    GoRoute(
      name: RouteName.about,
      path: '/${RouteName.about}',
      builder: (context, state) => const AboutScreen(),
    ),

    // Event Detail (shared route)
    GoRoute(
      name: RouteName.eventDetail,
      path: '/event/:eventId',
      builder: (context, state) {
        final eventId = state.pathParameters['eventId'];
        return EventDetailScreen(eventId: eventId);
      },
    ),
];
