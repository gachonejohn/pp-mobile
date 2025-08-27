import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:petropal/core/error/exceptions.dart';
import 'package:petropal/features/auth/domain/entities/auth_entities.dart';
import 'package:petropal/features/auth/domain/usecases/RequestPasswordResetUseCase.dart' as password_reset;
import 'package:petropal/features/auth/domain/usecases/auth_usecases.dart';

// ===========================
// AUTH EVENTS
// ===========================

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthStarted extends AuthEvent {
  const AuthStarted();
}

class AuthRegisterRequested extends AuthEvent {
  final String email;
  final String phone;
  final String password;
  final String fullName;

  const AuthRegisterRequested({
    required this.email,
    required this.phone,
    required this.password,
    required this.fullName,
  });

  @override
  List<Object?> get props => [email, phone, password, fullName];
}

class AuthLoginRequested extends AuthEvent {
  final String username;
  final String password;
  final bool rememberMe;

  const AuthLoginRequested({
    required this.username,
    required this.password,
    this.rememberMe = true,
  });

  @override
  List<Object?> get props => [username, password, rememberMe];
}

class AuthOtpVerificationRequested extends AuthEvent {
  final String accId;
  final String otpCode;

  const AuthOtpVerificationRequested({
    required this.accId,
    required this.otpCode,
  });

  @override
  List<Object?> get props => [accId, otpCode];
}

class AuthOtpResendRequested extends AuthEvent {
  final String accId;

  const AuthOtpResendRequested({
    required this.accId,
  });

  @override
  List<Object?> get props => [accId];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthTokenRefreshRequested extends AuthEvent {
  const AuthTokenRefreshRequested();
}

class AuthUserUpdated extends AuthEvent {
  final User user;

  const AuthUserUpdated({required this.user});

  @override
  List<Object?> get props => [user];
}

class AuthErrorCleared extends AuthEvent {
  const AuthErrorCleared();
}

// Change Password Event (for logged-in users)
class AuthChangePasswordRequested extends AuthEvent {
  final String accId;
  final String oldPassword;
  final String newPassword;

  const AuthChangePasswordRequested({
    required this.accId,
    required this.oldPassword,
    required this.newPassword,
  });

  @override
  List<Object?> get props => [accId, oldPassword, newPassword];
}

// Password Reset Events
class AuthPasswordResetRequested extends AuthEvent {
  final String email;

  const AuthPasswordResetRequested({
    required this.email,
  });

  @override
  List<Object?> get props => [email];
}

class AuthPasswordResetOtpVerificationRequested extends AuthEvent {
  final String accId;
  final String otpCode;

  const AuthPasswordResetOtpVerificationRequested({
    required this.accId,
    required this.otpCode,
  });

  @override
  List<Object?> get props => [accId, otpCode];
}

class AuthPasswordResetOtpResendRequested extends AuthEvent {
  final String accId;

  const AuthPasswordResetOtpResendRequested({
    required this.accId,
  });

  @override
  List<Object?> get props => [accId];
}

class AuthPasswordResetConfirmRequested extends AuthEvent {
  final String accId;
  final String newPassword;
  final String confirmPassword;

  const AuthPasswordResetConfirmRequested({
    required this.accId,
    required this.newPassword,
    required this.confirmPassword,
  });

  @override
  List<Object?> get props => [accId, newPassword, confirmPassword];
}

// ===========================
// AUTH STATES
// ===========================

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final User user;
  final String? message;

  const AuthAuthenticated({
    required this.user,
    this.message,
  });

  @override
  List<Object?> get props => [user, message];
}

class AuthUnauthenticated extends AuthState {
  final String? message;

  const AuthUnauthenticated({this.message});

  @override
  List<Object?> get props => [message];
}

class AuthOtpRequired extends AuthState {
  final String accId;
  final String purpose;
  final String message;
  final int? expiryMinutes;

  const AuthOtpRequired({
    required this.accId,
    required this.purpose,
    required this.message,
    this.expiryMinutes,
  });

  @override
  List<Object?> get props => [accId, purpose, message, expiryMinutes];
}

class AuthError extends AuthState {
  final String message;
  final String? errorCode;

  const AuthError({
    required this.message,
    this.errorCode,
  });

  @override
  List<Object?> get props => [message, errorCode];
}

class AuthSuccess extends AuthState {
  final String message;

  const AuthSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

// New Password Reset States
class AuthPasswordResetOtpSent extends AuthState {
  final String accId;
  final String message;
  final int otpExpiryMinutes;

  const AuthPasswordResetOtpSent({
    required this.accId,
    required this.message,
    required this.otpExpiryMinutes,
  });

  @override
  List<Object?> get props => [accId, message, otpExpiryMinutes];
}

class AuthPasswordResetOtpVerified extends AuthState {
  final String accId;
  final String message;

  const AuthPasswordResetOtpVerified({
    required this.accId,
    required this.message,
  });

  @override
  List<Object?> get props => [accId, message];
}

class AuthPasswordResetSuccess extends AuthState {
  final String message;

  const AuthPasswordResetSuccess({
    required this.message,
  });

  @override
  List<Object?> get props => [message];
}

// ===========================
// AUTH BLOC
// ===========================

/// Enhanced Authentication BLoC with complete password management
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final VerifyOtpUseCase _verifyOtpUseCase;
  final ResendOtpUseCase _resendOtpUseCase;
  final LogoutUseCase _logoutUseCase;
  final CheckAuthStatusUseCase _checkAuthStatusUseCase;
  final AutoLoginUseCase _autoLoginUseCase;
  final RefreshTokenUseCase _refreshTokenUseCase;
  
  // Password Management Use Cases
  final ChangePasswordUseCase _changePasswordUseCase;
  final RequestPasswordResetUseCase _requestPasswordResetUseCase;
  final VerifyPasswordResetOtpUseCase _verifyPasswordResetOtpUseCase;
  final ResendPasswordResetOtpUseCase _resendPasswordResetOtpUseCase;
  final ConfirmPasswordResetUseCase _confirmPasswordResetUseCase;

  StreamSubscription<AuthStatus>? _authStatusSubscription;
  Timer? _tokenRefreshTimer;

  AuthBloc({
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required VerifyOtpUseCase verifyOtpUseCase,
    required ResendOtpUseCase resendOtpUseCase,
    required LogoutUseCase logoutUseCase,
    required CheckAuthStatusUseCase checkAuthStatusUseCase,
    required AutoLoginUseCase autoLoginUseCase,
    required RefreshTokenUseCase refreshTokenUseCase,
    required ChangePasswordUseCase changePasswordUseCase,
    required RequestPasswordResetUseCase requestPasswordResetUseCase,
    required VerifyPasswordResetOtpUseCase verifyPasswordResetOtpUseCase,
    required ResendPasswordResetOtpUseCase resendPasswordResetOtpUseCase,
    required ConfirmPasswordResetUseCase confirmPasswordResetUseCase,
  })  : _loginUseCase = loginUseCase,
        _registerUseCase = registerUseCase,
        _verifyOtpUseCase = verifyOtpUseCase,
        _resendOtpUseCase = resendOtpUseCase,
        _logoutUseCase = logoutUseCase,
        _checkAuthStatusUseCase = checkAuthStatusUseCase,
        _autoLoginUseCase = autoLoginUseCase,
        _refreshTokenUseCase = refreshTokenUseCase,
        _changePasswordUseCase = changePasswordUseCase,
        _requestPasswordResetUseCase = requestPasswordResetUseCase,
        _verifyPasswordResetOtpUseCase = verifyPasswordResetOtpUseCase,
        _resendPasswordResetOtpUseCase = resendPasswordResetOtpUseCase,
        _confirmPasswordResetUseCase = confirmPasswordResetUseCase,
        super(const AuthInitial()) {
    
    // Register all event handlers
    on<AuthStarted>(_onAuthStarted);
    on<AuthRegisterRequested>(_onAuthRegisterRequested);
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthOtpVerificationRequested>(_onAuthOtpVerificationRequested);
    on<AuthOtpResendRequested>(_onAuthOtpResendRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
    on<AuthTokenRefreshRequested>(_onAuthTokenRefreshRequested);
    on<AuthUserUpdated>(_onAuthUserUpdated);
    on<AuthErrorCleared>(_onAuthErrorCleared);
    
    // Password Management Event Handlers
    on<AuthChangePasswordRequested>(_onAuthChangePasswordRequested);
    on<AuthPasswordResetRequested>(_onPasswordResetRequested);
    on<AuthPasswordResetOtpVerificationRequested>(_onPasswordResetOtpVerificationRequested);
    on<AuthPasswordResetOtpResendRequested>(_onPasswordResetOtpResendRequested);
    on<AuthPasswordResetConfirmRequested>(_onPasswordResetConfirmRequested);
  }

  Future<void> _onAuthStarted(
    AuthStarted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _autoLoginUseCase.call(const NoParams());

    result.fold(
      (failure) => emit(AuthError(message: _mapFailureToMessage(failure))),
      (authStatus) {
        if (authStatus.isAuthenticated && authStatus.user != null) {
          emit(AuthAuthenticated(user: authStatus.user!));
          _startTokenRefreshTimer();
        } else {
          emit(const AuthUnauthenticated());
        }
      },
    );
  }

  Future<void> _onAuthRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final params = RegisterParams(
      email: event.email,
      phone: event.phone,
      password: event.password,
      fullName: event.fullName,
      deviceToken: '',
    );

    final result = await _registerUseCase.call(params);

    result.fold(
      (failure) => emit(AuthError(message: _mapFailureToMessage(failure))),
      (otpVerification) => emit(AuthOtpRequired(
        accId: otpVerification.accId,
        purpose: otpVerification.purpose,
        message: otpVerification.message ?? 'Please verify your email with the OTP sent.',
        expiryMinutes: otpVerification.expiryMinutes,
      )),
    );
  }

 // In auth_bloc.dart, modify _onAuthLoginRequested

Future<void> _onAuthLoginRequested(
  AuthLoginRequested event,
  Emitter<AuthState> emit,
) async {
  print('\n=== AUTH BLOC LOGIN REQUEST START ===');
  print('[AuthBloc] Login requested for username: ${event.username}');
  print('[AuthBloc] Current state before login: ${state.runtimeType}');
  
  // Emit loading state
  emit(const AuthLoading());
  
  print('[AuthBloc] AuthLoading state emitted successfully');
  print('[AuthBloc] Calling login use case with params: ${event.username}');
  
  // Call login use case
  final result = await _loginUseCase.call(LoginParams(
    username: event.username,
    password: event.password,
    deviceToken: null,
  ));
  
  print('[AuthBloc] Login use case call completed');
  
  // Handle result - fold pattern
  result.fold(
    (failure) {
      // Handle failure
      print('[AuthBloc] Login failed: ${failure.message}');
      final errorMessage = _mapFailureToMessage(failure);
      emit(AuthError(message: errorMessage));
    },
    (authStatus) {
      // Handle success directly - no async operations here
      print('[AuthBloc] Login successful, user authenticated: ${authStatus.user?.email}');
      
      if (authStatus.isAuthenticated && authStatus.user != null) {
        // Start token refresh timer and emit authenticated state directly
        _startTokenRefreshTimer();
        emit(AuthAuthenticated(
          user: authStatus.user!,
          message: 'Login successful',
        ));
      } else {
        // This shouldn't happen, but handle it just in case
        emit(const AuthError(message: 'Authentication failed. Please try again.'));
      }
    },
  );
  
  print('[AuthBloc] Auth login processing completed');
  print('=== END AUTH BLOC LOGIN REQUEST ===\n');
}

  Future<void> _onAuthOtpVerificationRequested(
    AuthOtpVerificationRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final params = VerifyOtpParams(
      accId: event.accId,
      otpCode: event.otpCode,
    );

    final result = await _verifyOtpUseCase.call(params);

    result.fold(
      (failure) => emit(AuthError(message: _mapFailureToMessage(failure))),
      (authStatus) {
        if (authStatus.isAuthenticated && authStatus.user != null) {
          emit(AuthAuthenticated(
            user: authStatus.user!,
            message: 'Verification successful!',
          ));
          _startTokenRefreshTimer();
        } else {
          emit(const AuthError(message: 'Verification failed. Please try again.'));
        }
      },
    );
  }

  Future<void> _onAuthOtpResendRequested(
    AuthOtpResendRequested event,
    Emitter<AuthState> emit,
  ) async {
    final params = ResendOtpParams(accId: event.accId);
    final result = await _resendOtpUseCase.call(params);

    result.fold(
      (failure) => emit(AuthError(message: _mapFailureToMessage(failure))),
      (message) => emit(AuthSuccess(message: message)),
    );
  }

 Future<void> _onAuthLogoutRequested(
  AuthLogoutRequested event,
  Emitter<AuthState> emit,
) async {
  print("\n===== AUTH BLOC LOGOUT HANDLER START =====");
  print("[AuthBloc] Logout requested, current state: ${state.runtimeType}");
  print("[AuthBloc] Emitting AuthLoading state");
  
  emit(const AuthLoading());
  print("[AuthBloc] AuthLoading state emitted successfully");

  _stopTokenRefreshTimer();
  print("[AuthBloc] Token refresh timer stopped");

  print("[AuthBloc] Calling LogoutUseCase");
  final result = await _logoutUseCase.call(const LogoutParams());
  print("[AuthBloc] LogoutUseCase completed with result type: ${result.runtimeType}");

  result.fold(
    (failure) {
      print("[AuthBloc] ❌ Logout failed: ${failure.message}");
      final errorMessage = _mapFailureToMessage(failure);
      emit(AuthError(message: errorMessage));
      print("[AuthBloc] Emitted AuthError state with message: $errorMessage");
    },
    (message) {
      print("[AuthBloc] ✅ Logout successful: $message");
      print("[AuthBloc] Emitting AuthUnauthenticated state");
      emit(const AuthUnauthenticated(message: 'Logged out successfully'));
      print("[AuthBloc] AuthUnauthenticated state emitted with message: 'Logged out successfully'");
    },
  );
  
  print("[AuthBloc] Final state after logout: ${state.runtimeType}");
  print("===== AUTH BLOC LOGOUT HANDLER END =====\n");
}

  Future<void> _onAuthTokenRefreshRequested(
    AuthTokenRefreshRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is! AuthAuthenticated) return;

    final authStatusResult = await _checkAuthStatusUseCase.call(const NoParams());
    
    authStatusResult.fold(
      (failure) => emit(AuthError(message: _mapFailureToMessage(failure))),
      (authStatus) async {
        if (authStatus.tokens?.refreshToken != null) {
          final params = RefreshTokenParams(
            refreshToken: authStatus.tokens!.refreshToken,
          );
          
          final result = await _refreshTokenUseCase.call(params);
          
          result.fold(
            (failure) {
              add(const AuthLogoutRequested());
            },
            (tokens) {
              // Token refreshed successfully
            },
          );
        }
      },
    );
  }

  Future<void> _onAuthUserUpdated(
    AuthUserUpdated event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthAuthenticated) {
      emit(AuthAuthenticated(user: event.user));
    }
  }

  Future<void> _onAuthErrorCleared(
    AuthErrorCleared event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthError) {
      emit(const AuthUnauthenticated());
    }
  }

  // ===========================
  // PASSWORD MANAGEMENT HANDLERS
  // ===========================

  Future<void> _onAuthChangePasswordRequested(
    AuthChangePasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    print('\n=== CHANGE PASSWORD REQUEST START ===');
    print('[AuthBloc] Change password requested for accId: ${event.accId}');
    
    emit(const AuthLoading());
    
    final params = ChangePasswordParams(
      accId: event.accId,
      oldPassword: event.oldPassword,
      newPassword: event.newPassword,
    );
    
    final result = await _changePasswordUseCase.call(params);
    
    result.fold(
      (failure) {
        print('[AuthBloc] Change password failed: ${failure.message}');
        emit(AuthError(message: _mapFailureToMessage(failure)));
      },
      (message) {
        print('[AuthBloc] Change password successful: $message');
        emit(AuthSuccess(message: message));
      },
    );
    
    print('=== END CHANGE PASSWORD REQUEST ===\n');
  }

  Future<void> _onPasswordResetRequested(
  AuthPasswordResetRequested event,
  Emitter<AuthState> emit,
) async {
  print('\n=== PASSWORD RESET REQUEST START ===');
  print('[AuthBloc] Password reset requested for email: ${event.email}');
  
  emit(const AuthLoading());
  
  final params = RequestPasswordResetParams(email: event.email);
  final result = await _requestPasswordResetUseCase.call(params);
  
  result.fold(
    (failure) {
      print('[AuthBloc] Password reset request failed: ${failure.message}');
      emit(AuthError(message: _mapFailureToMessage(failure)));
    },
    (response) {
      print('[AuthBloc] Password reset request successful');
      print('[AuthBloc] AccId: ${response.accId}');
      print('[AuthBloc] Message: ${response.message}');
      print('[AuthBloc] OTP Expiry: ${response.otpExpiryMinutes} minutes');
      
      emit(AuthPasswordResetOtpSent(
        accId: response.accId,
        message: response.message ?? 'Password reset OTP sent successfully.',
        otpExpiryMinutes: response.otpExpiryMinutes,
      ));
    },
  );
  
  print('=== END PASSWORD RESET REQUEST ===\n');
}

  Future<void> _onPasswordResetOtpVerificationRequested(
    AuthPasswordResetOtpVerificationRequested event,
    Emitter<AuthState> emit,
  ) async {
    print('\n=== PASSWORD RESET OTP VERIFICATION START ===');
    print('[AuthBloc] Password reset OTP verification for accId: ${event.accId}');
    
    emit(const AuthLoading());
    
    final params = VerifyPasswordResetOtpParams(
      accId: event.accId,
      otpCode: event.otpCode,
    );
    final result = await _verifyPasswordResetOtpUseCase.call(params);
    
    result.fold(
      (failure) {
        print('[AuthBloc] Password reset OTP verification failed: ${failure.message}');
        emit(AuthError(message: _mapFailureToMessage(failure)));
      },
      (message) {
        print('[AuthBloc] Password reset OTP verification successful: $message');
        emit(AuthPasswordResetOtpVerified(
          accId: event.accId,
          message: message,
        ));
      },
    );
    
    print('=== END PASSWORD RESET OTP VERIFICATION ===\n');
  }

  Future<void> _onPasswordResetOtpResendRequested(
    AuthPasswordResetOtpResendRequested event,
    Emitter<AuthState> emit,
  ) async {
    print('\n=== PASSWORD RESET OTP RESEND START ===');
    print('[AuthBloc] Password reset OTP resend for accId: ${event.accId}');
    
    final params = ResendPasswordResetOtpParams(accId: event.accId);
    final result = await _resendPasswordResetOtpUseCase.call(params);
    
    result.fold(
      (failure) {
        print('[AuthBloc] Password reset OTP resend failed: ${failure.message}');
        emit(AuthError(message: _mapFailureToMessage(failure)));
      },
      (message) {
        print('[AuthBloc] Password reset OTP resend successful: $message');
        emit(AuthSuccess(message: message));
      },
    );
    
    print('=== END PASSWORD RESET OTP RESEND ===\n');
  }

  Future<void> _onPasswordResetConfirmRequested(
    AuthPasswordResetConfirmRequested event,
    Emitter<AuthState> emit,
  ) async {
    print('\n=== PASSWORD RESET CONFIRM START ===');
    print('[AuthBloc] Password reset confirm for accId: ${event.accId}');
    
    emit(const AuthLoading());
    
    final params = ConfirmPasswordResetParams(
      accId: event.accId,
      newPassword: event.newPassword,
      confirmPassword: event.confirmPassword,
    );
    final result = await _confirmPasswordResetUseCase.call(params);
    
    result.fold(
      (failure) {
        print('[AuthBloc] Password reset confirm failed: ${failure.message}');
        emit(AuthError(message: _mapFailureToMessage(failure)));
      },
      (message) {
        print('[AuthBloc] Password reset confirm successful: $message');
        emit(AuthPasswordResetSuccess(message: message));
      },
    );
    
    print('=== END PASSWORD RESET CONFIRM ===\n');
  }

  void _startTokenRefreshTimer() {
    _stopTokenRefreshTimer();
    
    _tokenRefreshTimer = Timer.periodic(
      const Duration(minutes: 30),
      (_) {
        add(const AuthTokenRefreshRequested());
      },
    );
  }

  void _stopTokenRefreshTimer() {
    _tokenRefreshTimer?.cancel();
    _tokenRefreshTimer = null;
  }

  /// Enhanced failure to message mapping with user-friendly messages
  /// In auth_bloc.dart
String _mapFailureToMessage(Failure failure) {
  // For most error types, simply use the message from the failure
  // as it should already contain the server's original error message
  
  // Only provide custom messages for connection-related errors
  if (failure is NetworkFailure) {
    return 'No internet connection. Please check your network and try again.';
  } else if (failure is TimeoutFailure) {
    return 'Request timed out. Please check your connection and try again.';
  } else if (failure is CacheFailure) {
    return 'Local storage error. Please restart the app and try again.';
  } else if (failure is UnexpectedFailure) {
    return 'An unexpected error occurred. Please try again.';
  }
  
  // For all other failures, use the message that came from the backend
  return failure.message.isNotEmpty ? failure.message : 'An error occurred. Please try again.';
}

  /// Handle specific error messages for better user experience
  String _handleSpecificErrors(String message) {
    final lowerMessage = message.toLowerCase();
    
    // Handle timeout errors
    if (lowerMessage.contains('timeout') || lowerMessage.contains('timed out')) {
      return 'Request timed out. Please check your connection and try again.';
    }
    
    // Handle network errors
    if (lowerMessage.contains('network') || lowerMessage.contains('connection')) {
      return 'Network connection error. Please check your internet connection.';
    }
    
    // Handle validation errors
    if (lowerMessage.contains('email') && lowerMessage.contains('invalid')) {
      return 'Please enter a valid email address.';
    }
    
    if (lowerMessage.contains('password') && lowerMessage.contains('weak')) {
      return 'Password is too weak. Please use a stronger password.';
    }
    
    // Handle conflict errors
    if (lowerMessage.contains('already exists') || lowerMessage.contains('conflict')) {
      return 'An account with this information already exists. Please try logging in instead.';
    }
    
    // Handle unauthorized errors
    if (lowerMessage.contains('unauthorized') || lowerMessage.contains('session expired')) {
      return 'Your session has expired. Please log in again.';
    }
    
    // Handle rate limit errors
    if (lowerMessage.contains('too many') || lowerMessage.contains('rate limit')) {
      return 'Too many requests. Please wait a moment and try again.';
    }
    
    // Default error message
    return message.isNotEmpty ? message : 'An unexpected error occurred. Please try again.';
  }

  @override
  Future<void> close() {
    _stopTokenRefreshTimer();
    _authStatusSubscription?.cancel();
    return super.close();
  }
}