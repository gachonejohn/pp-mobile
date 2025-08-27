import 'package:dartz/dartz.dart';
import 'package:petropal/core/error/exceptions.dart';
import 'package:petropal/core/usecases/usecase.dart';
import 'package:petropal/features/auth/domain/entities/auth_entities.dart';
import 'package:petropal/features/auth/domain/repositories/auth_repository.dart';
import 'package:equatable/equatable.dart';

// ===========================
// EXISTING USE CASES (Updated)
// ===========================

/// Use case for user registration
class RegisterUseCase implements UseCase<OtpVerification, RegisterParams> {
  final AuthRepository repository;

  RegisterUseCase(this.repository);

  @override
  Future<Either<Failure, OtpVerification>> call(RegisterParams params) async {
    // Validate registration data
    final validation = _validateRegistrationData(params);
    if (validation.isLeft()) {
      return Left(validation.fold((l) => l, (r) => throw Exception()));
    }

    // Check network connectivity
    final hasConnection = await repository.hasNetworkConnection();
    if (!hasConnection) {
      return const Left(NetworkFailure('No internet connection'));
    }

    // Perform registration
    return await repository.register(
      email: params.email,
      phone: params.phone,
      password: params.password,
      fullName: params.fullName,
      deviceToken: params.deviceToken,
    );
  }

  /// Validate registration input data
  Either<Failure, void> _validateRegistrationData(RegisterParams params) {
    // Validate email format
    if (!_isValidEmail(params.email)) {
      return const Left(ValidationFailure('Please enter a valid email address'));
    }

    // Validate password strength
    if (!_isValidPassword(params.password)) {
      return const Left(ValidationFailure(
          'Password must be at least 8 characters with uppercase, lowercase, and number'));
    }

    // Validate phone if provided
    if (params.phone != null && !_isValidPhone(params.phone!)) {
      return const Left(ValidationFailure('Please enter a valid phone number'));
    }

    // Validate full name if provided
    if (params.fullName != null && params.fullName!.trim().isEmpty) {
      return const Left(ValidationFailure('Name cannot be empty'));
    }

    return const Right(null);
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(email);
  }

  bool _isValidPassword(String password) {
    return password.length >= 8 &&
        RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[a-z]').hasMatch(password) &&
        RegExp(r'[0-9]').hasMatch(password);
  }

  bool _isValidPhone(String phone) {
    return RegExp(r'^\+?1?\d{9,15}$').hasMatch(phone);
  }
}

/// Parameters for registration use case
class RegisterParams {
  final String email;
  final String? phone;
  final String password;
  final String? fullName;
  final String? deviceToken;

  const RegisterParams({
    required this.email,
    this.phone,
    required this.password,
    this.fullName,
    this.deviceToken,
  });
}

/// Use case for user login
/// Use case for user login - returns AuthStatus directly
class LoginUseCase implements UseCase<AuthStatus, LoginParams> {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  @override
  Future<Either<Failure, AuthStatus>> call(LoginParams params) async {
    // Validate login data
    final validation = _validateLoginData(params);
    if (validation.isLeft()) {
      return Left(validation.fold((l) => l, (r) => throw Exception()));
    }

    // Check network connectivity
    final hasConnection = await repository.hasNetworkConnection();
    if (!hasConnection) {
      return const Left(NetworkFailure('No internet connection'));
    }

    // Perform login
    return await repository.login(
      username: params.username,
      password: params.password,
      deviceToken: params.deviceToken,
    );
  }

  /// Validate login input data
  Either<Failure, void> _validateLoginData(LoginParams params) {
    // Validate username (email or phone)
    if (params.username.trim().isEmpty) {
      return const Left(ValidationFailure('Please enter your email or phone number'));
    }

    // Validate password
    if (params.password.trim().isEmpty) {
      return const Left(ValidationFailure('Please enter your password'));
    }

    if (params.password.length < 8) {
      return const Left(ValidationFailure('Password must be at least 8 characters'));
    }

    return const Right(null);
  }
}

/// Parameters for login use case
class LoginParams {
  final String username; // email or phone
  final String password;
  final String? deviceToken;

  const LoginParams({
    required this.username,
    required this.password,
    this.deviceToken,
  });
}

/// Use case for OTP verification
class VerifyOtpUseCase implements UseCase<AuthStatus, VerifyOtpParams> {
  final AuthRepository repository;

  VerifyOtpUseCase(this.repository);

  @override
  Future<Either<Failure, AuthStatus>> call(VerifyOtpParams params) async {
    // Validate OTP code
    final validation = _validateOtpCode(params.otpCode);
    if (validation.isLeft()) {
      return Left(validation.fold((l) => l, (r) => throw Exception()));
    }

    // Check network connectivity
    final hasConnection = await repository.hasNetworkConnection();
    if (!hasConnection) {
      return const Left(NetworkFailure('No internet connection'));
    }

    // Verify OTP
    final result = await repository.verifyOtp(
      accId: params.accId,
      otpCode: params.otpCode,
    );

    // Save auth data if verification successful
    if (result.isRight()) {
      final authStatus = result.fold((l) => null, (r) => r);
      if (authStatus != null && 
          authStatus.isAuthenticated && 
          authStatus.user != null && 
          authStatus.tokens != null) {
        await repository.saveAuthData(
          user: authStatus.user!,
          tokens: authStatus.tokens!,
        );
      }
    }

    return result;
  }

  /// Validate OTP code format
  Either<Failure, void> _validateOtpCode(String otpCode) {
    if (otpCode.trim().isEmpty) {
      return const Left(ValidationFailure('Please enter the OTP code'));
    }

    if (otpCode.length != 6) {
      return const Left(ValidationFailure('OTP code must be 6 digits'));
    }

    if (!RegExp(r'^\d{6}$').hasMatch(otpCode)) {
      return const Left(ValidationFailure('OTP code must contain only numbers'));
    }

    return const Right(null);
  }
}

/// Parameters for OTP verification use case
class VerifyOtpParams {
  final String accId;
  final String otpCode;

  const VerifyOtpParams({
    required this.accId,
    required this.otpCode,
  });
}

/// Use case for resending OTP
class ResendOtpUseCase implements UseCase<String, ResendOtpParams> {
  final AuthRepository repository;

  ResendOtpUseCase(this.repository);

  @override
  Future<Either<Failure, String>> call(ResendOtpParams params) async {
    // Validate account ID
    if (params.accId.trim().isEmpty) {
      return const Left(ValidationFailure('Invalid account ID'));
    }

    // Check network connectivity
    final hasConnection = await repository.hasNetworkConnection();
    if (!hasConnection) {
      return const Left(NetworkFailure('No internet connection'));
    }

    // Resend OTP
    return await repository.resendOtp(accId: params.accId);
  }
}

/// Parameters for resend OTP use case
class ResendOtpParams {
  final String accId;

  const ResendOtpParams({required this.accId});
}

/// Use case for user logout
class LogoutUseCase implements UseCase<String, LogoutParams> {
  final AuthRepository repository;

  LogoutUseCase(this.repository);

 @override
Future<Either<Failure, String>> call(LogoutParams params) async {
  print("\n===== LOGOUT USE CASE START =====");
  try {
    // Get refresh token from storage
    print("[LogoutUseCase] Getting refresh token from storage");
    final refreshTokenResult = await repository.getRefreshToken();
    String? refreshToken;
    
    refreshTokenResult.fold(
      (failure) {
        print("[LogoutUseCase] Failed to get refresh token: ${failure.message}");
        refreshToken = null;
      },
      (token) {
        print("[LogoutUseCase] Retrieved refresh token: ${token?.substring(0, 10)}...");
        refreshToken = token;
      },
    );

    // Check network connectivity
    print("[LogoutUseCase] Checking network connectivity");
    final hasConnection = await repository.hasNetworkConnection();
    print("[LogoutUseCase] Network connection available: $hasConnection");

    // Logout from server if connected and have token
    if (hasConnection && refreshToken != null) {
      print("[LogoutUseCase] Attempting server-side logout");
      try {
        await repository.logout(refreshToken: refreshToken);
        print("[LogoutUseCase] Server-side logout successful");
      } catch (e) {
        print("[LogoutUseCase] ⚠️ Server-side logout failed: $e");
        print("[LogoutUseCase] Continuing with local logout anyway");
      }
    } else {
      print("[LogoutUseCase] Skipping server-side logout due to no connectivity or missing token");
    }

    // Always clear local auth data
    print("[LogoutUseCase] Clearing local auth data");
    final clearResult = await repository.clearAuthData();
    
    return clearResult.fold(
      (failure) {
        print("[LogoutUseCase] ❌ Failed to clear local auth data: ${failure.message}");
        return Left(failure);
      },
      (_) {
        print("[LogoutUseCase] ✅ Local auth data cleared successfully");
        print("===== LOGOUT USE CASE END =====\n");
        return const Right('Logged out successfully');
      },
    );
  } catch (e) {
    print("[LogoutUseCase] ❌ Unexpected error during logout: $e");
    print("===== LOGOUT USE CASE END WITH ERROR =====\n");
    return Left(UnexpectedFailure('Error during logout: $e'));
  }
}
}

/// Parameters for logout use case
class LogoutParams {
  const LogoutParams();
}

/// Use case for checking authentication status
class CheckAuthStatusUseCase implements UseCase<AuthStatus, NoParams> {
  final AuthRepository repository;

  CheckAuthStatusUseCase(this.repository);

  @override
  Future<Either<Failure, AuthStatus>> call(NoParams params) async {
    // Get stored auth data
    final storedDataResult = await repository.getStoredAuthData();
    
    return storedDataResult.fold(
      (failure) => Left(failure),
      (authStatus) async {
        if (authStatus == null) {
          return const Right(AuthStatus.unauthenticated());
        }

        // Check if tokens exist and are valid
        if (authStatus.tokens == null) {
          await repository.clearAuthData();
          return const Right(AuthStatus.unauthenticated());
        }

        // Check if access token is expired
        if (authStatus.tokens!.isExpired) {
          // Try to refresh token if we have network
          if (await repository.hasNetworkConnection()) {
            final refreshResult = await repository.refreshToken(
              refreshToken: authStatus.tokens!.refreshToken,
            );
            
            return refreshResult.fold(
              (failure) async {
                // Refresh failed, clear auth data
                await repository.clearAuthData();
                return const Right(AuthStatus.unauthenticated());
              },
              (newTokens) async {
                // Save new tokens and return authenticated status
                final updatedStatus = authStatus.copyWith(tokens: newTokens);
                await repository.saveAuthData(
                  user: authStatus.user!,
                  tokens: newTokens,
                );
                return Right(updatedStatus);
              },
            );
          } else {
            // No network, but tokens are expired
            return const Right(AuthStatus.unauthenticated(
              error: 'Session expired. Please login again.',
            ));
          }
        }

        // Tokens are valid, user is authenticated
        return Right(authStatus);
      },
    );
  }
}

/// Use case for refreshing access token
class RefreshTokenUseCase implements UseCase<AuthTokens, RefreshTokenParams> {
  final AuthRepository repository;

  RefreshTokenUseCase(this.repository);

  @override
  Future<Either<Failure, AuthTokens>> call(RefreshTokenParams params) async {
    // Check network connectivity
    final hasConnection = await repository.hasNetworkConnection();
    if (!hasConnection) {
      return const Left(NetworkFailure('No internet connection'));
    }

    // Refresh token
    final result = await repository.refreshToken(
      refreshToken: params.refreshToken,
    );

    // Save new tokens if refresh successful
    if (result.isRight()) {
      final tokens = result.fold((l) => null, (r) => r);
      if (tokens != null) {
        // Get current user data
        final authDataResult = await repository.getStoredAuthData();
        authDataResult.fold(
          (failure) => null,
          (authStatus) async {
            if (authStatus?.user != null) {
              await repository.saveAuthData(
                user: authStatus!.user!,
                tokens: tokens,
              );
            }
          },
        );
      }
    }

    return result;
  }
}

/// Parameters for refresh token use case
class RefreshTokenParams {
  final String refreshToken;

  const RefreshTokenParams({required this.refreshToken});
}

/// Use case for automatic login
class AutoLoginUseCase implements UseCase<AuthStatus, NoParams> {
  final AuthRepository repository;

  AutoLoginUseCase(this.repository);

  @override
  Future<Either<Failure, AuthStatus>> call(NoParams params) async {
    // Check stored authentication data
    final storedDataResult = await repository.getStoredAuthData();
    
    return storedDataResult.fold(
      (failure) => Left(failure),
      (authStatus) async {
        if (authStatus == null || authStatus.tokens == null) {
          return const Right(AuthStatus.unauthenticated());
        }

        // Check if access token needs refresh
        if (authStatus.tokens!.willExpireSoon && await repository.hasNetworkConnection()) {
          final refreshResult = await repository.refreshToken(
            refreshToken: authStatus.tokens!.refreshToken,
          );
          
          return refreshResult.fold(
            (failure) async {
              // Refresh failed, clear auth data
              await repository.clearAuthData();
              return const Right(AuthStatus.unauthenticated());
            },
            (newTokens) async {
              // Save new tokens and return authenticated status
              final updatedStatus = authStatus.copyWith(tokens: newTokens);
              await repository.saveAuthData(
                user: authStatus.user!,
                tokens: newTokens,
              );
              return Right(updatedStatus);
            },
          );
        }

        // Return current auth status
        return Right(authStatus);
      },
    );
  }
}

// ===========================
// NEW PASSWORD MANAGEMENT USE CASES
// ===========================

/// Use case for changing password (logged-in users)
/// Handles password change without OTP verification
/// Matches API: /acc/api/auth/change-password/
class ChangePasswordUseCase implements UseCase<String, ChangePasswordParams> {
  final AuthRepository repository;

  ChangePasswordUseCase(this.repository);

  @override
  Future<Either<Failure, String>> call(ChangePasswordParams params) async {
    print('\n=== CHANGE PASSWORD USE CASE START ===');
    print('[ChangePasswordUseCase] Changing password for accId: ${params.accId}');
    
    // Validate passwords
    final validation = _validatePasswords(params);
    if (validation.isLeft()) {
      print('[ChangePasswordUseCase] Validation failed');
      return Left(validation.fold((l) => l, (r) => throw Exception()));
    }

    // Check network connectivity
    final hasConnection = await repository.hasNetworkConnection();
    if (!hasConnection) {
      print('[ChangePasswordUseCase] No network connection');
      return const Left(NetworkFailure('No internet connection'));
    }

    print('[ChangePasswordUseCase] Calling repository changePassword');
    // Change password
    final result = await repository.changePassword(
      accId: params.accId,
      oldPassword: params.oldPassword,
      newPassword: params.newPassword,
    );
    
    print('[ChangePasswordUseCase] Repository call completed');
    print('=== END CHANGE PASSWORD USE CASE ===\n');
    
    return result;
  }

  /// Validate password change parameters
  Either<Failure, void> _validatePasswords(ChangePasswordParams params) {
    // Validate old password
    if (params.oldPassword.trim().isEmpty) {
      return const Left(ValidationFailure('Please enter your current password'));
    }

    // Validate new password strength
    if (!_isValidPassword(params.newPassword)) {
      return const Left(ValidationFailure(
          'Password must be at least 8 characters with uppercase, lowercase, number, and special character'));
    }

    // Check if new password is different from old password
    if (params.newPassword == params.oldPassword) {
      return const Left(ValidationFailure('New password must be different from current password'));
    }

    return const Right(null);
  }

  bool _isValidPassword(String password) {
    return password.length >= 8 &&
        RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[a-z]').hasMatch(password) &&
        RegExp(r'[0-9]').hasMatch(password) &&
        RegExp(r'[!@#$%^&*()_+\-=\[\]{}|;:,.<>?]').hasMatch(password);
  }
}

/// Parameters for change password use case
class ChangePasswordParams {
  final String accId;
  final String oldPassword;
  final String newPassword;

  const ChangePasswordParams({
    required this.accId,
    required this.oldPassword,
    required this.newPassword,
  });
}

/// Updated Use case for requesting password reset
/// Sends password reset OTP to user's email
/// Matches API: /acc/api/auth/password-reset/request/
class RequestPasswordResetUseCase implements UseCase<PasswordResetResponse, RequestPasswordResetParams> {
  final AuthRepository repository;

  RequestPasswordResetUseCase(this.repository);

  @override
  Future<Either<Failure, PasswordResetResponse>> call(RequestPasswordResetParams params) async {
    print('\n=== REQUEST PASSWORD RESET USE CASE START ===');
    print('[RequestPasswordResetUseCase] Requesting password reset for email: ${params.email}');
    
    // Validate email
    if (!_isValidEmail(params.email)) {
      print('[RequestPasswordResetUseCase] Email validation failed');
      return const Left(ValidationFailure('Please enter a valid email address'));
    }

    // Check network connectivity
    final hasConnection = await repository.hasNetworkConnection();
    if (!hasConnection) {
      print('[RequestPasswordResetUseCase] No network connection');
      return const Left(NetworkFailure('No internet connection'));
    }

    print('[RequestPasswordResetUseCase] Calling repository requestPasswordReset');
    final result = await repository.requestPasswordReset(email: params.email);
    
    print('[RequestPasswordResetUseCase] Repository call completed');
    print('=== END REQUEST PASSWORD RESET USE CASE ===\n');
    
    // Map OtpVerification to PasswordResetResponse if needed
    return result.fold(
      (failure) => Left(failure),
      (otpVerification) => Right(
        PasswordResetResponse(
          accId: otpVerification.accId,
          message: otpVerification.message ?? 'OTP sent successfully',
          requiresOtpVerification: true,
          otpExpiryMinutes: otpVerification.otpExpiryMinutes ?? 5,
        ),
      ),
    );
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(email);
  }
}

/// Parameters for password reset request
class RequestPasswordResetParams {
  final String email;

  const RequestPasswordResetParams({required this.email});
}

/// Response model for password reset request
/// Matches API response format
class PasswordResetResponse extends Equatable {
  final String accId;
  final String message;
  final bool requiresOtpVerification;
  final int otpExpiryMinutes;

  const PasswordResetResponse({
    required this.accId,
    required this.message,
    required this.requiresOtpVerification,
    required this.otpExpiryMinutes,
  });

  @override
  List<Object?> get props => [accId, message, requiresOtpVerification, otpExpiryMinutes];
}

/// Use case for verifying password reset OTP
/// Matches API: /acc/api/auth/password-reset/verify-otp/
class VerifyPasswordResetOtpUseCase implements UseCase<String, VerifyPasswordResetOtpParams> {
  final AuthRepository repository;

  VerifyPasswordResetOtpUseCase(this.repository);

  @override
  Future<Either<Failure, String>> call(VerifyPasswordResetOtpParams params) async {
    print('\n=== VERIFY PASSWORD RESET OTP USE CASE START ===');
    print('[VerifyPasswordResetOtpUseCase] Verifying OTP for accId: ${params.accId}');
    
    // Validate OTP code
    final validation = _validateOtpCode(params.otpCode);
    if (validation.isLeft()) {
      print('[VerifyPasswordResetOtpUseCase] OTP validation failed');
      return Left(validation.fold((l) => l, (r) => throw Exception()));
    }

    // Check network connectivity
    final hasConnection = await repository.hasNetworkConnection();
    if (!hasConnection) {
      print('[VerifyPasswordResetOtpUseCase] No network connection');
      return const Left(NetworkFailure('No internet connection'));
    }

    print('[VerifyPasswordResetOtpUseCase] Calling repository verifyPasswordResetOtp');
    final result = await repository.verifyPasswordResetOtp(
      accId: params.accId,
      otpCode: params.otpCode,
    );
    
    print('[VerifyPasswordResetOtpUseCase] Repository call completed');
    print('=== END VERIFY PASSWORD RESET OTP USE CASE ===\n');
    
    return result;
  }

  /// Validate OTP code format
  Either<Failure, void> _validateOtpCode(String otpCode) {
    if (otpCode.trim().isEmpty) {
      return const Left(ValidationFailure('Please enter the OTP code'));
    }

    if (otpCode.length != 6) {
      return const Left(ValidationFailure('OTP code must be 6 digits'));
    }

    if (!RegExp(r'^\d{6}$').hasMatch(otpCode)) {
      return const Left(ValidationFailure('OTP code must contain only numbers'));
    }

    return const Right(null);
  }
}

/// Parameters for password reset OTP verification
class VerifyPasswordResetOtpParams {
  final String accId;
  final String otpCode;

  const VerifyPasswordResetOtpParams({
    required this.accId,
    required this.otpCode,
  });
}

/// Use case for confirming password reset
/// Sets the new password after OTP verification
/// Matches API: /acc/api/auth/password-reset/confirm/
class ConfirmPasswordResetUseCase implements UseCase<String, ConfirmPasswordResetParams> {
  final AuthRepository repository;

  ConfirmPasswordResetUseCase(this.repository);

  @override
  Future<Either<Failure, String>> call(ConfirmPasswordResetParams params) async {
    print('\n=== CONFIRM PASSWORD RESET USE CASE START ===');
    print('[ConfirmPasswordResetUseCase] Confirming password reset for accId: ${params.accId}');
    
    // Validate passwords
    final validation = _validatePasswords(params);
    if (validation.isLeft()) {
      print('[ConfirmPasswordResetUseCase] Password validation failed');
      return Left(validation.fold((l) => l, (r) => throw Exception()));
    }

    // Check network connectivity
    final hasConnection = await repository.hasNetworkConnection();
    if (!hasConnection) {
      print('[ConfirmPasswordResetUseCase] No network connection');
      return const Left(NetworkFailure('No internet connection'));
    }

    print('[ConfirmPasswordResetUseCase] Calling repository confirmPasswordReset');
    // Confirm password reset
    final result = await repository.confirmPasswordReset(
      accId: params.accId,
      newPassword: params.newPassword,
      confirmPassword: params.confirmPassword,
    );
    
    print('[ConfirmPasswordResetUseCase] Repository call completed');
    print('=== END CONFIRM PASSWORD RESET USE CASE ===\n');
    
    return result;
  }

  /// Validate password reset parameters
  Either<Failure, void> _validatePasswords(ConfirmPasswordResetParams params) {
    // Validate new password strength
    if (!_isValidPassword(params.newPassword)) {
      return const Left(ValidationFailure(
          'Password must be at least 8 characters with uppercase, lowercase, number, and special character'));
    }

    // Check passwords match
    if (params.newPassword != params.confirmPassword) {
      return const Left(ValidationFailure('Passwords do not match'));
    }

    return const Right(null);
  }

  bool _isValidPassword(String password) {
    return password.length >= 8 &&
        RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[a-z]').hasMatch(password) &&
        RegExp(r'[0-9]').hasMatch(password) &&
        RegExp(r'[!@#$%^&*()_+\-=\[\]{}|;:,.<>?]').hasMatch(password);
  }
}

/// Parameters for password reset confirmation
class ConfirmPasswordResetParams {
  final String accId;
  final String newPassword;
  final String confirmPassword;

  const ConfirmPasswordResetParams({
    required this.accId,
    required this.newPassword,
    required this.confirmPassword,
  });
}

/// Use case for resending password reset OTP
/// Matches API: /acc/api/auth/password-reset/resend-otp/
class ResendPasswordResetOtpUseCase implements UseCase<String, ResendPasswordResetOtpParams> {
  final AuthRepository repository;

  ResendPasswordResetOtpUseCase(this.repository);

  @override
  Future<Either<Failure, String>> call(ResendPasswordResetOtpParams params) async {
    print('\n=== RESEND PASSWORD RESET OTP USE CASE START ===');
    print('[ResendPasswordResetOtpUseCase] Resending OTP for accId: ${params.accId}');
    
    // Validate account ID
    if (params.accId.trim().isEmpty) {
      print('[ResendPasswordResetOtpUseCase] AccId validation failed');
      return const Left(ValidationFailure('Invalid account ID'));
    }

    // Check network connectivity
    final hasConnection = await repository.hasNetworkConnection();
    if (!hasConnection) {
      print('[ResendPasswordResetOtpUseCase] No network connection');
      return const Left(NetworkFailure('No internet connection'));
    }

    print('[ResendPasswordResetOtpUseCase] Calling repository resendPasswordResetOtp');
    final result = await repository.resendPasswordResetOtp(accId: params.accId);
    
    print('[ResendPasswordResetOtpUseCase] Repository call completed');
    print('=== END RESEND PASSWORD RESET OTP USE CASE ===\n');
    
    return result;
  }
}

/// Parameters for password reset OTP resend
class ResendPasswordResetOtpParams {
  final String accId;

  const ResendPasswordResetOtpParams({required this.accId});
}

/// No parameters class for use cases that don't need parameters
class NoParams {
  const NoParams();
}