import 'package:eventhub/core/presentation/widgets/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eventhub/core/utils/app_error_retry_widget.dart';
import 'package:eventhub/core/widgets/floating_pill_navigation_bar.dart';
import 'package:eventhub/features/shared/profile/application/user_profile/bloc/user_profile_bloc.dart';
import 'package:eventhub/features/shared/profile/domain/entities/user_profile_entity.dart';
import 'package:eventhub/features/shared/profile/presentation/pages/edit_profile_screen.dart';
import 'package:eventhub/core/di/dependancy_manager.dart';
import 'package:eventhub/features/auth/domain/user/user_service.dart';
import 'package:eventhub/core/application/app/bloc/app_bloc.dart';
import '../widgets/staff_profile_header.dart';
import '../widgets/staff_profile_menu_items.dart';
import '../widgets/staff_profile_logout_card.dart';
import '../widgets/staff_profile_shimmer.dart';

class StaffProfileScreen extends StatelessWidget {
  const StaffProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userService = getIt<UserService>();
    final currentUser = userService
        .getCurrentUser()!; // Safe to use ! since auth is checked at splash

    return BlocProvider(
      create: (_) => getIt<UserProfileBloc>()
        ..add(UserProfileEvent.loadUserProfile(userId: currentUser.uid)),
      child: const StaffProfileView(),
    );
  }
}

class StaffProfileView extends StatefulWidget {
  const StaffProfileView({super.key});

  @override
  State<StaffProfileView> createState() => _StaffProfileViewState();
}

class _StaffProfileViewState extends State<StaffProfileView> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 20.w,
        title: Text('Profile', style: theme.textTheme.titleMedium),
        actions: [
          _CircleAction(
            icon: AppIcons.edit,
            onTap: _showEditProfileDialog,
          ),
          SizedBox(width: 10.w),
          BlocBuilder<AppBloc, AppState>(
            builder: (context, appState) {
              return _CircleAction(
                icon: appState.isDarkMode
                    ? AppIcons.sun
                    : AppIcons.moon,
                onTap: () => context.read<AppBloc>().add(
                    AppEvent.changeTheme(isDarkMode: !appState.isDarkMode)),
              );
            },
          ),
          SizedBox(width: 20.w),
        ],
      ),
      body: BlocBuilder<UserProfileBloc, UserProfileState>(
        builder: (context, state) {
          return state.when(
            initial: () => const Center(child: Text('Welcome')),
            loading: () => const StaffProfileShimmer(),
            loaded: (profile) => _buildProfileContent(context, profile),
            profileUpdated: (profile) => _buildProfileContent(context, profile),
            error: (message) => AppErrorRetryWidget(
              errorMessage: message,
              onRetry: () {
                final uid = getIt<UserService>().getCurrentUser()?.uid ?? '';
                context.read<UserProfileBloc>().add(
                      UserProfileEvent.loadUserProfile(userId: uid),
                    );
              },
            ),
            preferencesUpdated: (preferences) =>
                const Center(child: Text('Preferences updated')),
            profileImageUpdated: (imageUrl) =>
                const Center(child: Text('Image updated')),
            statusUpdated: () => const Center(child: Text('Status updated')),
            eventAssignmentLoaded: (assignment) =>
                const Center(child: Text('Assignment loaded')),
            staffDataUpdated: (staffData) =>
                const Center(child: Text('Staff data updated')),
            organizerDataUpdated: (organizerData) =>
                const Center(child: Text('Organizer data updated')),
            attendeeDataUpdated: (attendeeData) =>
                const Center(child: Text('Attendee data updated')),
            profileRefreshed: (profile) => _buildProfileContent(context, profile),
          );
        },
      ),
    );
  }

  Widget _buildProfileContent(BuildContext context, UserProfileEntity profile) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20.w,
        12.h,
        20.w,
        FloatingPillNavigationBar.clearance(context),
      ),
      child: Column(
        children: [
          StaffProfileHeader(profile: profile),
          SizedBox(height: 24.h),
          const StaffProfileMenuItems(),
          SizedBox(height: 24.h),
          const StaffProfileLogoutCard(),
        ],
      ),
    );
  }

  void _showEditProfileDialog() {
    final currentState = context.read<UserProfileBloc>().state;
    UserProfileEntity? currentProfile;

    currentState.whenOrNull(
      loaded: (profile) => currentProfile = profile,
      profileUpdated: (profile) => currentProfile = profile,
      profileRefreshed: (profile) => currentProfile = profile,
    );

    final profileToEdit = currentProfile ??
        UserProfileEntity(
          id: getIt<UserService>().getCurrentUser()?.uid ?? '',
          email: getIt<UserService>().getCurrentUser()?.email ?? '',
          name: getIt<UserService>().getCurrentUser()?.displayName ?? '',
          role: UserRole.staff,
        );

    // Navigate to edit profile screen
    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(profile: profileToEdit),
      ),
    )
        .then((result) {
      // Refresh profile if edit was successful
      if (result == true && mounted) {
        final uid = getIt<UserService>().getCurrentUser()?.uid ?? '';
        context.read<UserProfileBloc>().add(
              UserProfileEvent.refreshProfile(userId: uid),
            );
      }
    });
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({required this.icon, required this.onTap});

  final Object icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42.w,
        height: 42.w,
        decoration: BoxDecoration(
          color: scheme.surface,
          shape: BoxShape.circle,
        ),
        child: AppIcon(icon, color: scheme.primary, size: 20.sp),
      ),
    );
  }
}
