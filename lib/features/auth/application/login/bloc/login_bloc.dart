import 'package:eventhub/core/config/app_flavor.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:eventhub/core/handlers/app_connectivity.dart';
import 'package:eventhub/core/handlers/network_exceptions.dart';
import 'package:eventhub/core/router/route_name.dart';
import 'package:eventhub/core/value_object/value_objects.dart';
import 'package:eventhub/features/auth/application/login/bloc/login_event.dart';
import 'package:eventhub/features/auth/application/login/bloc/login_state.dart';
import 'package:eventhub/features/auth/domain/repositories/auth_repository.dart';
import 'package:eventhub/features/auth/domain/user/user_service.dart';

@injectable
class LoginBloc extends Bloc<LoginEvent, LoginState> {

  LoginBloc(this._authRepository, this._userService)
      : super(const LoginState()) {
    on<EmailChanged>(_onEmailChanged);
    on<PasswordChanged>(_onPasswordChanged);
    on<ToggleShowPassword>(_onToggleShowPassword);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<GoogleSignInSubmitted>(_onGoogleSignInSubmitted);
    on<PasswordResetRequested>(_onPasswordResetRequested);
  }
  
  final AuthRepository _authRepository;
  final UserService _userService;

  String _getRouteNameForRole(String? role) =>
      AppFlavor.routeForRole(role);

  /// Signs the user out again and reports that their account belongs to a
  /// different role app.
  Future<void> _rejectWrongRole(
    String? userRole,
    Emitter<LoginState> emit, {
    String? message,
  }) async {
    await _authRepository.signOut();
    await _userService.logout();
    if (!emit.isDone) {
      emit(state.copyWith(
        isLoading: false,
        isLoginError: true,
        errorMessage: message ?? AppFlavor.wrongRoleMessage(userRole),
      ));
    }
  }

  void _onEmailChanged(EmailChanged event, Emitter<LoginState> emit) {
    emit(state.copyWith(
      email: EmailAddress(event.email.trim()),
        isLoginError: false,
        errorMessage: '',
        isPasswordResetSent: false,
        successMessage: '',
        isLoginSuccessful: false,
        showErrorMessages: false, // Hide validation errors while typing
    ),);
  }

  void _onPasswordChanged(PasswordChanged event, Emitter<LoginState> emit) {
    emit(state.copyWith(
      password: Password(event.password.trim()),
        isLoginError: false,
        errorMessage: '',
        isLoginSuccessful: false,
        showErrorMessages: false, // Hide validation errors while typing
    ),);
  }

  void _onToggleShowPassword(ToggleShowPassword event, Emitter<LoginState> emit) {
    emit(state.copyWith(showPassword: !state.showPassword));
  }

  Future<void> _onLoginSubmitted(LoginSubmitted event, Emitter<LoginState> emit) async {
    final connected = await AppConnectivity.connectivity();
    
    if (connected) {
      // Initialize empty value objects if null to trigger validation
      final emailValue = state.email ?? EmailAddress('');
      final passwordValue = state.password ?? Password('');
      
      // Check if email and password are provided and valid
      if (!emailValue.isValid() || !passwordValue.isValid()) {
        emit(state.copyWith(
          email: emailValue,
          password: passwordValue,
          showErrorMessages: true,
        ));
        return;
      }
      
      emit(state.copyWith(isLoading: true));
      
      // Extract email and password from value objects
      final email = state.email!.value.getOrElse(() => '');
      final password = state.password!.value.getOrElse(() => '');
      
      final result =
          await _authRepository.signInWithEmailAndPassword(email, password);
      
      await result.fold(
        (failure) async {
          // Extract just the error message
          final errorMessage = NetworkExceptions.getRawErrorMessage(failure);
          
          emit(state.copyWith(
            isLoading: false,
            isLoginError: true,
            errorMessage: errorMessage,
          ));
        },
        (firebaseUser) async {
          try {
            // Store Firebase user data
            await _userService.saveUserData(firebaseUser);

            // Get user profile to determine role-based routing
            final userProfile =
                await _userService.getUserProfile(firebaseUser.uid);

            if (!AppFlavor.isRoleAllowed(userProfile?.role)) {
              await _rejectWrongRole(userProfile?.role, emit);
              return;
            }

            final routeName = _getRouteNameForRole(userProfile?.role);

            if (!emit.isDone) {
              emit(state.copyWith(
                isLoading: false,
                isLoginError: false,
                isLoginSuccessful: true,
                routeName: routeName,
              ));
            }
          } catch (e) {
            // Handle any errors during user profile retrieval
            final errorMessage = e.toString().contains('permission-denied')
                ? 'Access denied. Please contact support.'
                : 'Failed to load user profile: ${e.toString()}';

            if (!emit.isDone) {
              emit(state.copyWith(
                isLoading: false,
                isLoginError: true,
                errorMessage: errorMessage,
              ));
            }
          }
        },
      );
    } else {
      emit(state.copyWith(
        isLoading: false,
        isLoginError: true,
        errorMessage: "No internet connection. Please check your network.",
      ));
    }
  }

  Future<void> _onGoogleSignInSubmitted(GoogleSignInSubmitted event, Emitter<LoginState> emit) async {
    final connected = await AppConnectivity.connectivity();
    
    if (connected) {
      emit(state.copyWith(isLoading: true));
      
      final result = await _authRepository.signInWithGoogle();

      await result.fold(
        (failure) async {
          final errorMessage = NetworkExceptions.getRawErrorMessage(failure);
          emit(state.copyWith(
            isLoading: false,
            isLoginError: true,
            errorMessage: errorMessage,
          ));
        },
        (firebaseUser) async {
          try {
            // Store Firebase user data
            await _userService.saveUserData(firebaseUser);

            // Check if user profile exists in Firestore
            final userProfile =
                await _userService.getUserProfile(firebaseUser.uid);

            if (userProfile == null && AppFlavor.role == AppRole.staff) {
              await _rejectWrongRole(null, emit,
                  message:
                      'Staff accounts are created by an organizer. Please sign in with the account you were given.');
              return;
            }

            if (userProfile == null) {
              // User doesn't exist in Firestore - navigate to role selection
              if (!emit.isDone) {
                emit(state.copyWith(
                  isLoading: false,
                  isLoginError: false,
                  isLoginSuccessful: true,
                  routeName: RouteName.roleSelection,
                ));
              }
            } else {
              if (!AppFlavor.isRoleAllowed(userProfile.role)) {
                await _rejectWrongRole(userProfile.role, emit);
                return;
              }

              // User exists - navigate based on role
              final routeName = _getRouteNameForRole(userProfile.role);

              if (!emit.isDone) {
                emit(state.copyWith(
                  isLoading: false,
                  isLoginError: false,
                  isLoginSuccessful: true,
                  routeName: routeName,
                ));
              }
            }
          } catch (e) {
            // Handle any errors during user profile retrieval
            final errorMessage = e.toString().contains('permission-denied')
                ? 'Access denied. Please contact support.'
                : 'Failed to load user profile: ${e.toString()}';

            if (!emit.isDone) {
              emit(state.copyWith(
                isLoading: false,
                isLoginError: true,
                errorMessage: errorMessage,
              ));
            }
          }
        },
      );
    } else {
      emit(state.copyWith(
        isLoading: false,
        isLoginError: true,
        errorMessage: "No internet connection. Please check your network.",
      ));
    }
  }

  Future<void> _onPasswordResetRequested(
      PasswordResetRequested event, Emitter<LoginState> emit) async {
    final connected = await AppConnectivity.connectivity();

    if (!connected) {
      emit(state.copyWith(
        isLoginError: true,
        errorMessage: "No internet connection. Please check your network.",
      ));
      return;
    }

    if (state.email == null || !state.email!.isValid()) {
      emit(state.copyWith(
        showErrorMessages: true,
        isLoginError: true,
        errorMessage: "Please enter a valid email address.",
      ));
      return;
    }

    emit(state.copyWith(isLoading: true));

    final email = state.email!.value.getOrElse(() => '');
    final result = await _authRepository.sendPasswordResetEmail(email);

    result.fold(
      (failure) {
        final errorMessage = NetworkExceptions.getRawErrorMessage(failure);
        emit(state.copyWith(
          isLoading: false,
          isLoginError: true,
          errorMessage: errorMessage,
        ));
      },
      (_) {
        emit(state.copyWith(
          isLoading: false,
          isLoginError: false,
          isPasswordResetSent: true,
          successMessage: "Password reset email sent. Please check your inbox.",
        ));
      },
    );
  }
}
