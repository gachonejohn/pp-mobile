import 'package:dartz/dartz.dart';
import 'package:petropal/core/error/exceptions.dart';
import 'package:petropal/features/auth/domain/entities/auth_entities.dart';
import 'package:petropal/features/auth/domain/usecases/auth_usecases.dart';

/// Abstract repository interface for authentication operations
/// Defines the contract for authentication data operations
/// Following clean architecture principles - domain layer interface
abstract class AuthRepository {
  /// Register a new user account
  /// Returns [OtpVerification] for email/phone verification
  Future<Either<Failure, OtpVerification>> register({
    required String email,
    String? phone,
    required String password,
    String? fullName,
    String? deviceToken,
  });

  /// Login with username (email or phone) and password
  /// Returns [OtpVerification] for 2FA verification if enabled
  Future<Either<Failure, AuthStatus>> login({
  required String username,
  required String password,
  String? deviceToken,
});

  /// Verify OTP code for registration, login, or password reset
  /// Returns [AuthStatus] indicating authentication state
  Future<Either<Failure, AuthStatus>> verifyOtp({
    required String accId,
    required String otpCode,
  });

  /// Resend OTP code for registration or login
  /// Returns success message
  Future<Either<Failure, String>> resendOtp({
    required String accId,
  });

  /// Logout user from the application
  /// Clears local data and invalidates server session
  Future<Either<Failure, String>> logout({
    String? refreshToken,
  });

  /// Refresh access token using refresh token
  /// Returns new [AuthTokens]
  Future<Either<Failure, AuthTokens>> refreshToken({
    required String refreshToken,
  });

  /// Get current user profile information
  /// Returns cached data if offline
  Future<Either<Failure, User>> getProfile();

  /// Update user profile information
  /// Returns updated [User] object
  Future<Either<Failure, User>> updateProfile({
    String? fullName,
    String? phone,
  });

  /// Change user password
  /// Returns success message
  Future<Either<Failure, String>> changePassword({
    required String accId,
    required String oldPassword,
    required String newPassword,
  });

  /// Request password reset via email
  /// Returns [PasswordResetResponse] with account ID and OTP requirements
  Future<Either<Failure, PasswordResetResponse>> requestPasswordReset({
    required String email,
  });

  /// Verify OTP for password reset
  /// Returns success message
  Future<Either<Failure, String>> verifyPasswordResetOtp({
    required String accId,
    required String otpCode,
  });

  /// Confirm password reset with new password
  /// Returns success message
  Future<Either<Failure, String>> confirmPasswordReset({
    required String accId,
    required String newPassword,
    required String confirmPassword,
  });

  /// Resend password reset OTP
  /// Returns success message
  Future<Either<Failure, String>> resendPasswordResetOtp({
    required String accId,
  });

  /// Check current authentication status
  /// Returns [AuthStatus] from local storage
  Future<Either<Failure, AuthStatus>> checkAuthStatus();

  /// Save authentication data locally
  /// Stores user and tokens in local storage
  Future<Either<Failure, void>> saveAuthData({
    required User user,
    required AuthTokens tokens,
  });

  /// Clear all authentication data
  /// Removes user and tokens from local storage
  Future<Either<Failure, void>> clearAuthData();

  /// Get stored authentication data
  /// Returns cached [AuthStatus] or null if not authenticated
  Future<Either<Failure, AuthStatus?>> getStoredAuthData();

  /// Check if current access token is valid (not expired)
  /// Returns boolean indicating token validity
  Future<Either<Failure, bool>> isTokenValid();

  /// Get current access token
  /// Returns access token string or null if not available
  Future<Either<Failure, String?>> getAccessToken();

  /// Get current refresh token
  /// Returns refresh token string or null if not available
  Future<Either<Failure, String?>> getRefreshToken();

  /// Update device token for push notifications
  /// Returns success message
  Future<Either<Failure, String>> updateDeviceToken({
    required String deviceToken,
  });

  /// Stream of authentication status changes
  /// Provides real-time updates of authentication state
  Stream<AuthStatus> get authStatusStream;

  /// Check if device has network connection
  /// Returns boolean indicating connectivity status
  Future<bool> hasNetworkConnection();
}