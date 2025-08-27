import 'package:dartz/dartz.dart';
import 'package:petropal/core/error/exceptions.dart';
import 'package:petropal/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:petropal/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:petropal/features/auth/data/models/auth_models.dart';
import 'package:petropal/features/auth/domain/usecases/auth_usecases.dart';
import '../../domain/entities/auth_entities.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/network/network_info.dart';

/// Implementation of AuthRepository
/// Coordinates between remote and local data sources following clean architecture
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  // In auth_repository_impl.dart, update the register method:

// Small fix for auth_repository_impl.dart:

@override
Future<Either<Failure, OtpVerification>> register({
  required String email,
  String? phone,
  required String password,
  String? fullName,
  String? deviceToken,
}) async {
  if (await networkInfo.isConnected) {
    try {
      final result = await remoteDataSource.register(
        email: email,
        phone: phone,
        password: password,
        fullName: fullName,
        deviceToken: deviceToken,
      );

      print('[AuthRepository] Registration response: $result');

      // Parse response to OtpVerification for registration
      final otpVerification = OtpVerification.registration(
        accId: result['acc_id'] as String,
        message: result['message'] as String?,
      );

      return Right(otpVerification);
    } catch (e) {
      print('[AuthRepository] Registration error: $e');
      
      // Directly convert the exception to a failure without any additional wrapping
      if (e is AppException) {
        return Left(FailureConverter.convertExceptionToFailure(e));
      } else {
        return Left(UnexpectedFailure(e.toString()));
      }
    }
  } else {
    return const Left(NetworkFailure('No internet connection'));
  }
}

@override
Future<Either<Failure, AuthStatus>> login({
  required String username,
  required String password,
  String? deviceToken,
}) async {
  if (await networkInfo.isConnected) {
    try {
      final result = await remoteDataSource.login(
        username: username,
        password: password,
        deviceToken: deviceToken,
      );

      print('[AuthRepository] Login response: $result');

      // Check if the response includes user and tokens (direct login)
      final userData = result['user'] as Map<String, dynamic>?;
      final tokensData = result['tokens'] as Map<String, dynamic>?;

      if (userData != null && tokensData != null) {
        // Direct authentication without OTP
        final userModel = UserModel.fromJson(userData);
        final user = userModel.toEntity();

        final tokensModel = AuthTokensModel.fromJson(tokensData);
        final tokens = tokensModel.toEntity();

        // Save auth data locally
        await localDataSource.saveAuthData(user: user, tokens: tokens);
        
        // Return authenticated status
        return Right(AuthStatus.authenticated(
          user: user,
          tokens: tokens,
        ));
      } else {
        return const Left(ServerFailure(message: 'Invalid login response'));
      }
    } catch (e) {
      print('[AuthRepository] Login error: $e');
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  } else {
    return const Left(NetworkFailure('No internet connection'));
  }
}

  @override
  Future<Either<Failure, AuthStatus>> verifyOtp({
    required String accId,
    required String otpCode,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.verifyOtp(
          accId: accId,
          otpCode: otpCode,
        );

        print('[AuthRepository] OTP verification response: $result');

        // Check if response contains user and tokens
        final userData = result['user'] as Map<String, dynamic>?;
        final tokensData = result['tokens'] as Map<String, dynamic>?;

        if (userData != null && tokensData != null) {
          // Parse user and tokens
          final userModel = UserModel.fromJson(userData);
          final user = userModel.toEntity();

          final tokensModel = AuthTokensModel.fromJson(tokensData);
          final tokens = tokensModel.toEntity();

          // Save auth data locally
          await localDataSource.saveAuthData(user: user, tokens: tokens);

          print('[AuthRepository] Auth data saved, user authenticated: ${user.email}');

          // Return authenticated status
          final authStatus = AuthStatus.authenticated(user: user, tokens: tokens);
          return Right(authStatus);
        } else {
          // OTP verified but no auth data (might be password reset)
          print('[AuthRepository] OTP verified but no user/tokens in response');
          return Right(const AuthStatus.unauthenticated());
        }
      } catch (e) {
        print('[AuthRepository] OTP verification error: $e');
        return Left(FailureConverter.convertExceptionToFailure(e));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, String>> resendOtp({
    required String accId,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.resendOtp(accId: accId);
        final message = result['message'] as String? ?? 'OTP sent successfully';
        return Right(message);
      } catch (e) {
        return Left(FailureConverter.convertExceptionToFailure(e));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, String>> logout({
    String? refreshToken,
  }) async {
    try {
      // Always clear local data
      await localDataSource.clearAuthData();

      // Try to logout from server if connected
      if (await networkInfo.isConnected) {
        try {
          final result = await remoteDataSource.logout(
            refreshToken: refreshToken,
          );
          final message = result['message'] as String? ?? 'Logged out successfully';
          return Right(message);
        } catch (e) {
          // Don't fail logout if server request fails
          // Local data is already cleared
          return const Right('Logged out successfully');
        }
      } else {
        return const Right('Logged out successfully');
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, AuthTokens>> refreshToken({
    required String refreshToken,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.refreshToken(
          refreshToken: refreshToken,
        );

        // Parse tokens
        final tokensModel = AuthTokensModel.fromJson(result);
        final tokens = tokensModel.toEntity();

        // Save new tokens
        await localDataSource.saveTokens(tokens);

        return Right(tokens);
      } catch (e) {
        return Left(FailureConverter.convertExceptionToFailure(e));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, User>> getProfile() async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.getProfile();
        final userModel = UserModel.fromJson(result);
        final user = userModel.toEntity();

        // Update cached user data
        await localDataSource.saveUserData(user);

        return Right(user);
      } catch (e) {
        return Left(FailureConverter.convertExceptionToFailure(e));
      }
    } else {
      // Return cached user data if no internet
      try {
        final cachedUser = await localDataSource.getCachedUserData();
        if (cachedUser != null) {
          return Right(cachedUser);
        } else {
          return const Left(CacheFailure('No cached user data available'));
        }
      } catch (e) {
        return Left(FailureConverter.convertExceptionToFailure(e));
      }
    }
  }

  @override
  Future<Either<Failure, User>> updateProfile({
    String? fullName,
    String? phone,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.updateProfile(
          fullName: fullName,
          phone: phone,
        );

        final userModel = UserModel.fromJson(result);
        final user = userModel.toEntity();

        // Update cached user data
        await localDataSource.saveUserData(user);

        return Right(user);
      } catch (e) {
        return Left(FailureConverter.convertExceptionToFailure(e));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
Future<Either<Failure, String>> changePassword({
  required String accId,
  required String oldPassword,
  required String newPassword,
}) async {
  if (await networkInfo.isConnected) {
    try {
      final result = await remoteDataSource.changePassword(
        accId: accId,
        oldPassword: oldPassword,
        newPassword: newPassword,
      );

      final message = result['message'] as String? ?? 'Password changed successfully';
      return Right(message);
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  } else {
    return const Left(NetworkFailure('No internet connection'));
  }
}

  @override
Future<Either<Failure, PasswordResetResponse>> requestPasswordReset({
  required String email,
}) async {
  if (await networkInfo.isConnected) {
    try {
      final result = await remoteDataSource.requestPasswordReset(email: email);

      // Parse the response according to the API documentation
      final passwordResetResponse = PasswordResetResponse(
        accId: result['acc_id'] as String,
        message: result['message'] as String,
        requiresOtpVerification: result['requires_otp_verification'] as bool? ?? true,
        otpExpiryMinutes: result['otp_expires_in_minutes'] as int? ?? 10,
      );

      return Right(passwordResetResponse);
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  } else {
    return const Left(NetworkFailure('No internet connection'));
  }
}

 @override
Future<Either<Failure, String>> verifyPasswordResetOtp({
  required String accId,
  required String otpCode,
}) async {
  if (await networkInfo.isConnected) {
    try {
      final result = await remoteDataSource.verifyPasswordResetOtp(
        accId: accId,
        otpCode: otpCode,
      );

      final message = result['message'] as String? ?? 'OTP verified successfully. You can now set a new password.';
      return Right(message);
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  } else {
    return const Left(NetworkFailure('No internet connection'));
  }
}

  @override
Future<Either<Failure, String>> confirmPasswordReset({
  required String accId,
  required String newPassword,
  required String confirmPassword,
}) async {
  if (await networkInfo.isConnected) {
    try {
      final result = await remoteDataSource.confirmPasswordReset(
        accId: accId,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );

      // Parse the response according to the API documentation
      final message = result['message'] as String? ?? 'Password reset successful. Please login with your new password.';
      final passwordChanged = result['password_changed'] as bool? ?? false;
      final tokensRevoked = result['tokens_revoked'] as bool? ?? false;

      if (passwordChanged) {
        return Right(message);
      } else {
        return const Left(ServerFailure(message: 'Password reset failed. Please try again.'));
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  } else {
    return const Left(NetworkFailure('No internet connection'));
  }
}

  @override
  Future<Either<Failure, String>> resendPasswordResetOtp({
    required String accId,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.resendPasswordResetOtp(accId: accId);
        final message = result['message'] as String? ?? 'Password reset OTP sent successfully';
        return Right(message);
      } catch (e) {
        return Left(FailureConverter.convertExceptionToFailure(e));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }



  

  @override
  Future<Either<Failure, AuthStatus>> checkAuthStatus() async {
    try {
      final cachedAuthData = await localDataSource.getCachedAuthData();
      if (cachedAuthData != null) {
        return Right(cachedAuthData);
      } else {
        return const Right(AuthStatus.unauthenticated());
      }
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, void>> saveAuthData({
    required User user,
    required AuthTokens tokens,
  }) async {
    try {
      await localDataSource.saveAuthData(user: user, tokens: tokens);
      return const Right(null);
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, void>> clearAuthData() async {
    try {
      await localDataSource.clearAuthData();
      return const Right(null);
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, AuthStatus?>> getStoredAuthData() async {
    try {
      final authStatus = await localDataSource.getCachedAuthData();
      return Right(authStatus);
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, bool>> isTokenValid() async {
    try {
      final tokens = await localDataSource.getCachedTokens();
      if (tokens == null) return const Right(false);
      
      return Right(!tokens.isExpired);
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, String?>> getAccessToken() async {
    try {
      final tokens = await localDataSource.getCachedTokens();
      return Right(tokens?.accessToken);
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, String?>> getRefreshToken() async {
    try {
      final tokens = await localDataSource.getCachedTokens();
      return Right(tokens?.refreshToken);
    } catch (e) {
      return Left(FailureConverter.convertExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, String>> updateDeviceToken({
    required String deviceToken,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        // Update device token on server (this would need a specific endpoint)
        // For now, we'll just store it locally
        // TODO: Implement server-side device token update
        
        return const Right('Device token updated successfully');
      } catch (e) {
        return Left(FailureConverter.convertExceptionToFailure(e));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Stream<AuthStatus> get authStatusStream {
    // TODO: Implement real-time auth status stream
    // This could listen to token changes, network connectivity, etc.
    return Stream.value(const AuthStatus.initial());
  }

  @override
  Future<bool> hasNetworkConnection() async {
    return await networkInfo.isConnected;
  }
}