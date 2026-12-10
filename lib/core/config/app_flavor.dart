import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:eventhub/core/router/route_name.dart';

/// The role a build of the app is dedicated to.
enum AppRole { attendee, organizer, staff }

/// Describes which app this build is. The three role apps (attendee,
/// organizer, staff) share one codebase and one Firebase project; each
/// `main_<role>.dart` sets [role] before starting the app.
///
/// When [role] is null (plain `main.dart`) the app behaves as the original
/// all-in-one build and routes users by their stored role.
abstract final class AppFlavor {
  static AppRole? role;

  static bool get isDedicated => role != null;

  /// Name shown as the app title.
  static String get title => switch (role) {
        AppRole.attendee => 'Ethio Events',
        AppRole.organizer => 'Ethio Events Organizer',
        AppRole.staff => 'Ethio Events Staff',
        null => 'EventHub',
      };

  /// Line shown under the title on the splash screen.
  static String get tagline => switch (role) {
        AppRole.organizer => 'BRING YOUR EVENTS TO LIFE',
        AppRole.staff => 'SCAN. CHECK IN. CONNECT.',
        _ => 'WHERE EXPERIENCES CONNECT',
      };

  /// Small line above the title on the sign-in header.
  static String get signInEyebrow => switch (role) {
        AppRole.organizer => 'Manage your events',
        AppRole.staff => 'Ready to check guests in?',
        AppRole.attendee => 'Find your next event',
        null => 'Welcome back!',
      };

  /// Small line above the title on the sign-up header.
  static String get signUpEyebrow => switch (role) {
        AppRole.organizer => 'Create your organizer account',
        _ => 'Create your account',
      };

  /// Icon shown in the auth header's glowing orb (null in the all-in-one build).
  static String? get heroIcon => switch (role) {
        AppRole.attendee => AppIcons.ticket,
        AppRole.organizer => AppIcons.calendarPlus,
        AppRole.staff => AppIcons.scan,
        null => null,
      };

  /// Staff accounts are created by organizers, so the staff app has no
  /// public sign-up.
  static bool get allowsSignUp => role != AppRole.staff;

  /// Whether a user with [userRole] may use this build.
  static bool isRoleAllowed(String? userRole) {
    final current = role;
    if (current == null) return true;
    return (userRole ?? AppRole.attendee.name).toLowerCase() == current.name;
  }

  /// Message shown when a user signs in to the wrong app.
  static String wrongRoleMessage(String? userRole) {
    final theirs = (userRole ?? 'attendee').toLowerCase();
    return 'This account is registered as $theirs. '
        'Please use the Ethio Events $theirs app to sign in.';
  }

  /// Home route for [userRole]. In a dedicated build this is always the
  /// build's own home route.
  static String routeForRole(String? userRole) {
    final effective = role?.name ?? (userRole ?? 'attendee').toLowerCase();
    return switch (effective) {
      'organizer' => RouteName.organizerHome,
      'staff' => RouteName.staffScanner,
      _ => RouteName.attendeeHome,
    };
  }
}
